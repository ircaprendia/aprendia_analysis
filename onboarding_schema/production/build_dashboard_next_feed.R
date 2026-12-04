# build_dashboard_next_feed.R
# Question: what aggregate tables does the draft dashboard need for (1) Row 3's window cards and weekly outcome chart and
#   (2) Row 1's time-of-day ridgeline?
# Date: 2026-10-23
# Run from the analysis repository root:
#   Rscript onboarding_schema/production/build_dashboard_next_feed.R            (dry run: builds and prints, writes nothing)
#   FEED_WRITE=yes Rscript onboarding_schema/production/build_dashboard_next_feed.R   (adds the objects to the DRAFT data file)
# Writes ONLY to the draft copy, ../irc_aprendia_pipeline/dashboard_v2_next/data/nigeria/dashboard_v2_data.rds, after saving a
#   backup beside it. It never touches dashboard_v2/, never deploys, and does not edit build_row3_feed.R or 05_dashboard.R.
# Aggregate counts only: no contact ids, no message text, no timestamps finer than the hour.
#
# New objects added to the draft data file:
#   row3_window_weekly   one row per implementation week (Friday start, the same weeks as Rows 1 and 2) and outcome: n teachers, and n_fast = completed within 1 hour of
#                        their first message. Seven outcomes, checked in this order, one per teacher:
#                          Completed | Completed, an answer missing | Partly bypassed onboarding | Stopped during onboarding |
#                          Stalled at consent | Bypassed onboarding | Other
#   row3_breakdown_weekly  one row per week and reason, for teachers whose outcome is Stalled at consent, Bypassed onboarding or
#                        Other (ie, "Never started" on this base): n teachers, one reason each. Feeds the bubble chart.
#   row3_window_meta     rules and notes for the page
#   activity_hourly      incoming messages by week (Monday), weekday (1 = Monday), hour (Lagos time), cluster_label
#   activity_meta        rules and notes
# Teachers with no agent reading yet ("unread": no row in the onboarding attempts table, so the intake has not reached them) are
#   LEFT OUT of both weekly tables and counted in row3_window_meta (added 2026-11-14). Before that they fell through to "Other",
#   which the chart labels "Never started", and the last weeks showed a false surge of teachers who never started.
# Rules: a teacher is eligible once they have seven days of history and one incoming message; the week is that of their first
#   message; only complete weeks are kept. "Onboarding found" means the detector found an episode or an agent found one by
#   reading. "Partly bypassed" = found, not completed, and 3 or more incoming messages after the last attempted answer (a proxy,
#   checked on 20 teachers only). Labels are extraction agents' readings, not validated facts. These counts use every eligible
#   teacher and the current reading of each episode, so they differ from the older Row 3 funnel (the "legacy" audit rule).
suppressPackageStartupMessages(library(tidyverse))

target_rds <- "../irc_aprendia_pipeline/dashboard_v2_next/data/nigeria/dashboard_v2_data.rds"
do_write <- identical(Sys.getenv("FEED_WRITE"), "yes")
cat("target:", target_rds, "| write:", do_write, "\n")
stopifnot(file.exists(target_rds))

# ---- 1. messages, eligible contacts, week of first message ---------------------------------------------------
msgs <- read_csv(
  "data/nigeria/clean_message_data.csv",
  col_select = c(contact_id, message_id, time_corrected, direction, date, impl_week),
  show_col_types = FALSE
)
data_end <- max(msgs$time_corrected)

# Row 1's weeks: implementation weeks, labelled by the earliest incoming message date in the week (a Friday). Row 3 uses the same,
# so "w/c" labels line up across the dashboard. (Until 2026-11-10 Row 3 used Monday weeks.)
impl_week_starts <- msgs %>%
  filter(direction == "Incoming") %>%
  group_by(impl_week) %>%
  summarise(week_start = min(as.Date(date)), .groups = "drop")
stopifnot(all(weekdays(impl_week_starts$week_start) == "Friday"))
cutoff <- data_end - lubridate::days(7)

contacts <- msgs %>%
  group_by(contact_id) %>%
  summarise(
    first_time = min(time_corrected),
    first_impl_week = impl_week[which.min(time_corrected)],
    n_incoming = sum(direction == "Incoming")
  ) %>%
  filter(
    first_time <= cutoff,
    n_incoming > 0
  ) %>%
  left_join(impl_week_starts, by = c("first_impl_week" = "impl_week"))
stopifnot(!any(is.na(contacts$week_start)))
cat("data ends:", format(data_end), "| eligible contacts:", nrow(contacts), "\n")

# ---- 2. one current reading per contact, episode and source ---------------------------------------------------
attempts <- read_csv(
  "onboarding_schema/production/onboarding_attempts.csv",
  col_types = cols(.default = col_character()),
  col_select = c(
    contact_id, episode_number, source, is_audit_pass, extracted_date, prompt_version, source_file, completeness,
    genuinely_never_onboarded, never_onboarded_category_clean, detector_start_time, detector_ended_at, n_accepted, n_script_questions
  )
)
current <- attempts %>%
  mutate(
    ext_date = lubridate::as_date(extracted_date),
    pv_rank = replace_na(as.numeric(str_extract(prompt_version, "[0-9.]+$")), 0),
    audit_rank = if_else(is_audit_pass == "FALSE", 1, 0)
  ) %>%
  group_by(contact_id, episode_number, source) %>%
  arrange(desc(audit_rank), desc(ext_date), desc(pv_rank), desc(source_file), .by_group = TRUE) %>%
  slice(1) %>%
  ungroup()
completed_values <- c("completed", "complete", "5/5", "6/6")

known <- current %>%
  filter(source == "known_episode") %>%
  group_by(contact_id) %>%
  summarise(
    known_completed = any(completeness %in% completed_values),
    known_stored = any(
      completeness %in% completed_values &
        (is.na(suppressWarnings(as.numeric(n_accepted))) |
           suppressWarnings(as.numeric(n_accepted)) >= suppressWarnings(as.numeric(n_script_questions)))
    ),
    detector_start = suppressWarnings(min(lubridate::ymd_hms(detector_start_time, quiet = TRUE), na.rm = TRUE))
  )
no_start <- current %>%
  filter(source == "no_start_found") %>%
  group_by(contact_id) %>%
  arrange(episode_number, .by_group = TRUE) %>%
  summarise(
    ns_genuine = first(genuinely_never_onboarded),
    ns_category = first(never_onboarded_category_clean),
    ns_completed = first(completeness) %in% completed_values
  )

# ---- 3. answers: the last attempt (any status) and the last accepted answer ----------------------------------------
answers <- read_csv(
  "onboarding_schema/production/onboarding_answers.csv",
  col_types = cols(.default = col_character()),
  col_select = c(contact_id, episode_number, source, answer_status, message_id)
) %>%
  filter(!is.na(message_id)) %>%
  inner_join(msgs %>% select(message_id, t = time_corrected), by = "message_id")
last_attempt <- answers %>% group_by(contact_id) %>% summarise(last_attempt = max(t))
last_accepted <- answers %>%
  filter(answer_status == "accepted") %>%
  group_by(contact_id, episode_number, source) %>%
  summarise(last_accepted = max(t), .groups = "drop")

incoming <- msgs %>% filter(direction == "Incoming") %>% select(contact_id, t = time_corrected)

cs <- contacts %>%
  left_join(known, by = "contact_id") %>%
  left_join(no_start, by = "contact_id") %>%
  left_join(last_attempt, by = "contact_id") %>%
  mutate(
    found = !is.na(known_completed) | ns_genuine %in% c("no", "FALSE"),
    found_completed = coalesce(known_completed, FALSE) | (ns_genuine %in% c("no", "FALSE") & coalesce(ns_completed, FALSE)),
    anchor = coalesce(last_attempt, detector_start, first_time)
  )
after <- cs %>%
  filter(found, !found_completed) %>%
  select(contact_id, anchor) %>%
  inner_join(incoming, by = "contact_id") %>%
  filter(t > anchor) %>%
  count(contact_id, name = "n_after")

status_levels <- c("Completed", "Completed, an answer missing", "Partly bypassed onboarding", "Stopped during onboarding",
                   "Stalled at consent", "Bypassed onboarding", "Other")
cs <- cs %>%
  left_join(after, by = "contact_id") %>%
  mutate(
    n_after = replace_na(n_after, 0L),
    status = case_when(
      found_completed & coalesce(known_stored, TRUE) ~ status_levels[1],
      found_completed ~ status_levels[2],
      found & n_after >= 3 ~ status_levels[3],
      found ~ status_levels[4],
      ns_category == "stalled_at_consent" ~ status_levels[5],
      ns_category %in% c("consent_gate_bypassed", "bypassed_via_adhoc_qa") ~ status_levels[6],
      TRUE ~ status_levels[7]
    ),
    status = factor(status, levels = status_levels)
  )

# an agent has read the contact if the attempts table has any row for them (known episode or no start found)
cs <- cs %>% mutate(read = contact_id %in% current$contact_id)
cat("eligible contacts with no agent reading yet:", sum(!cs$read), "of", nrow(cs), "\n")

# ---- 4. time to complete: detector end, else the last accepted answer; earliest per contact -------------------------
completion <- current %>%
  filter(
    completeness %in% completed_values,
    source == "known_episode" | genuinely_never_onboarded %in% c("no", "FALSE")
  ) %>%
  left_join(last_accepted, by = c("contact_id", "episode_number", "source")) %>%
  mutate(complete_time = coalesce(lubridate::ymd_hms(detector_ended_at, quiet = TRUE), last_accepted)) %>%
  filter(!is.na(complete_time)) %>%
  group_by(contact_id) %>%
  summarise(complete_time = min(complete_time))
cs <- cs %>%
  left_join(completion, by = "contact_id") %>%
  mutate(
    hours_to_complete = as.numeric(difftime(complete_time, first_time, units = "hours")),
    fast = status %in% status_levels[1:2] & !is.na(hours_to_complete) & hours_to_complete >= 0 & hours_to_complete <= 1
  )

row3_window_weekly <- cs %>%
  filter(week_start + 7 <= as.Date(cutoff), read) %>%
  count(week_start, status, name = "n", .drop = FALSE) %>%
  left_join(
    cs %>% filter(week_start + 7 <= as.Date(cutoff), read) %>% group_by(week_start, status) %>% summarise(n_fast = sum(fast), .groups = "drop"),
    by = c("week_start", "status")
  ) %>%
  mutate(
    n_fast = replace_na(n_fast, 0L),
    status = as.character(status)
  ) %>%
  complete(week_start = seq(min(week_start), max(week_start), by = "week"), status = status_levels, fill = list(n = 0L, n_fast = 0L)) %>%
  arrange(week_start, match(status, status_levels))

# the reason behind each never-started teacher (same categories as the older bubble chart; anything else is "other / uncategorized")
known_categories <- c("consent_gate_bypassed", "too_few_messages", "bypassed_via_adhoc_qa", "stalled_at_consent", "used_confound_feature",
                      "went_straight_to_course", "affirmed_no_access_granted", "genuine_trigger_boilerplate_reuse")
row3_breakdown_weekly <- cs %>%
  filter(
    week_start + 7 <= as.Date(cutoff),
    read,
    status %in% status_levels[5:7]
  ) %>%
  mutate(
    category = sub(" \\(.*$", "", ns_category),
    category = if_else(category %in% known_categories, category, "other / uncategorized")
  ) %>%
  count(week_start, category, name = "n") %>%
  arrange(week_start, desc(n))

unread_by_week <- cs %>%
  filter(week_start + 7 <= as.Date(cutoff), !read) %>%
  count(week_start, name = "n_unread")
n_unread_window <- sum(unread_by_week$n_unread)
# Wording for the unread note depends on how many teachers are unread and how many weeks they span.
# The "which is why the lines stop early" clause only holds for a real backlog, so it is kept for
# more than unread_note_small_limit teachers (the same figure as unread_limit in reswap_row3.R).
unread_note_small_limit <- 10
format_unread_week <- function(week_start_date) {
  paste(as.integer(format(week_start_date, "%d")), format(week_start_date, "%B"))
}
unread_note_start <- paste0(
  "Teachers the extraction agents have not yet read are left out: ", format(n_unread_window, big.mark = ","),
  " so far, "
)
unread_note <- if (n_unread_window == 0) {
  NULL
} else if (n_distinct(unread_by_week$week_start) == 1) {
  # All unread teachers fall in one week
  paste0(unread_note_start, "from the week beginning ", format_unread_week(min(unread_by_week$week_start)), ".")
} else if (n_unread_window <= unread_note_small_limit) {
  # A few unread teachers across several weeks: give the span, no claim about the lines
  paste0(
    unread_note_start, "from the weeks beginning ", format_unread_week(min(unread_by_week$week_start)),
    " to ", format_unread_week(max(unread_by_week$week_start)), "."
  )
} else {
  # A real backlog: the original wording
  paste0(
    unread_note_start, "from the weeks beginning ", format_unread_week(min(unread_by_week$week_start)),
    " to ", format_unread_week(max(unread_by_week$week_start)),
    ", mostly the latest weeks, which is why the lines stop early."
  )
}
cat("unread teachers by week (in the window weeks):\n"); print(unread_by_week, n = 40)

row3_window_meta <- list(
  built_on = Sys.Date(),
  data_end = as.Date(data_end),
  cutoff = as.Date(cutoff),
  provisional = TRUE,
  status_levels = status_levels,
  rule = "One outcome per teacher, in the week of their first message, with at least seven days of history. Seven outcomes: Completed; Completed, an answer missing; Partly bypassed onboarding (began, did not finish, and sent 3 or more messages after the last attempted answer: a proxy checked on 20 teachers only); Stopped during onboarding; Stalled at consent; Bypassed onboarding; Other. Labels are extraction agents' readings, not validated facts.",
  basis_note = "Counts every eligible teacher and the current reading of each episode, so totals differ from the older funnel above (the legacy audit rule leaves out 812 contacts).",
  n_eligible = nrow(cs),
  n_read_in_window = sum(cs$week_start + 7 <= as.Date(cutoff) & cs$read),
  n_unread_in_window = n_unread_window,
  unread_note = unread_note
)

# ---- 5. hourly activity for the ridgeline (incoming messages, Lagos time, with cluster) -----------------------------
clusters <- read_csv("data/nigeria/contacts_data.csv", col_select = c(contact_id, cluster_label), show_col_types = FALSE)
# the last complete week of the dashboard bundle's Row 1 data, plus six days
dashboard_cutoff <- max(readRDS(target_rds)$active_users_weekly$week_date) + 6
activity_hourly <- msgs %>%
  filter(direction == "Incoming") %>%
  left_join(clusters, by = "contact_id") %>%
  mutate(
    local = lubridate::with_tz(time_corrected, "Africa/Lagos"),
    week_start = as.Date(lubridate::floor_date(local, "week", week_start = 1)),
    weekday = lubridate::wday(local, week_start = 1),
    hour = lubridate::hour(local)
  ) %>%
  # dashboard cut-off: nothing after the last complete implementation week (the Friday-to-Thursday week ending before "Last updated")
  filter(week_start + weekday - 1 <= dashboard_cutoff) %>%
  count(week_start, weekday, hour, cluster_label, name = "n")
# validate NA patterns in the cluster label before any aggregation is trusted
cat("incoming messages:", sum(activity_hourly$n), "| with no cluster label:", sum(activity_hourly$n[is.na(activity_hourly$cluster_label)]), "\n")
stopifnot(!any(is.na(activity_hourly$cluster_label)))
activity_meta <- list(
  built_on = Sys.Date(),
  data_end = as.Date(data_end),
  rule = "Incoming messages only, time_corrected converted from UTC to Africa/Lagos; counts by week (Monday start), weekday (1 = Monday), hour and cluster. These follow when teachers wrote, which can follow the bot's own reminders and broadcasts."
)

# ---- 6. checks and (optionally) write -------------------------------------------------------------------------------
tot <- row3_window_weekly %>% group_by(status) %>% summarise(n = sum(n), n_fast = sum(n_fast))
cat("\nrow3_window_weekly by outcome:\n"); print(tot)
cat("sum:", sum(tot$n), "| eligible, read and in a complete week:", sum(cs$week_start + 7 <= as.Date(cutoff) & cs$read), "| unread and left out:", n_unread_window, "\n")
stopifnot(sum(tot$n) == sum(cs$week_start + 7 <= as.Date(cutoff) & cs$read))
stopifnot(sum(tot$n) + n_unread_window == sum(cs$week_start + 7 <= as.Date(cutoff)))
never_total <- sum(tot$n[tot$status %in% status_levels[5:7]])
cat("never started on this base:", never_total, "| in breakdown:", sum(row3_breakdown_weekly$n), "\n")
stopifnot(sum(row3_breakdown_weekly$n) == never_total)
cat("reasons, all weeks:\n"); print(row3_breakdown_weekly %>% group_by(category) %>% summarise(n = sum(n)) %>% arrange(desc(n)))
cat("weeks:", n_distinct(row3_window_weekly$week_start), "| activity rows:", nrow(activity_hourly), "\n")

if (do_write) {
  rd <- readRDS(target_rds)
  backup <- sub("\\.rds$", paste0("_BACKUP_before_next_feed_", format(Sys.time(), "%Y%m%d_%H%M"), ".rds"), target_rds)
  file.copy(target_rds, backup)
  rd$row3_window_weekly <- row3_window_weekly
  rd$row3_breakdown_weekly <- row3_breakdown_weekly
  rd$row3_window_meta <- row3_window_meta
  # Backlog wording on the page: share of teachers in the chart window that an agent has read. Replaces the fixed
  # 7,364-item base of the 2026-10-06 draw, which stayed at 100% whatever came in afterwards. floor() so that one
  # unread teacher never shows as 100%.
  if (!is.null(rd$row3_meta)) {
    n_window_total <- row3_window_meta$n_read_in_window + row3_window_meta$n_unread_in_window
    rd$row3_meta$backlog_total <- n_window_total
    rd$row3_meta$backlog_outstanding <- row3_window_meta$n_unread_in_window
    rd$row3_meta$backlog_pct_done <- floor(100 * row3_window_meta$n_read_in_window / n_window_total)
    rd$row3_meta$backlog_basis <- "share of teachers in the chart window (first message at least seven days before the cutoff) that an extraction agent has read; set by build_dashboard_next_feed.R"
  }
  rd$activity_hourly <- activity_hourly
  rd$activity_meta <- activity_meta
  saveRDS(rd, target_rds)
  cat("written to", target_rds, "| backup:", backup, "\n")
} else {
  cat("dry run: nothing written\n")
}
