# Build the aggregate-only Row 3 feed for dashboard_v2 from the onboarding_schema
# long tables. Written 2026-10-09 after the 2026-10-06e batch.
#
# What it produces: row3_scalars, row3_breakdown and row3_meta, in the shape
# dashboard_v2/app.R already reads. Counts only. The script loads none of the
# quote, safeguarding, PII or bug-text columns, and stops if any contact-level or
# free-text column ends up in the output.
#
# Same Row 3 logic as scripts/nigeria/05_dashboard.R (section 8, "Row 3"), with
# two deliberate corrections, both about history rows. (1) The breakdown keeps
# ONE row per never-started contact (the latest extraction) instead of every
# history row; the earlier rule counted 124 contacts more than once, so the bubble
# percentages summed to 115%. (2) "Completed" uses the latest reading of each
# episode, not any reading ever; 11 contacts were credited on an older reading.
# Separate episodes of one contact stay separate attempts. It also adds
# row3_attempts, an attempt-level view (completion per episode, and how many
# teachers needed a retry). Validated 2026-10-09: before these corrections, the
# same logic run on the 2026-10-03 copies of the long tables reproduced the
# deployed dashboard_v2_data.rds exactly.
#
# Dry run by default: it writes the feed to a scratch folder and stops. Set
# ROW3_SWAP=yes to also swap ONLY the three row3 elements into the two copies of
# dashboard_v2_data.rds in the pipeline repo (backups first). It never touches
# Rows 1 and 2, never runs 05_dashboard.R and never deploys.

suppressMessages(library(tidyverse))

analysis_dir <- "/Users/philipblue/Documents/RStudio/irc_aprendia_analysis"
# ROW3_PIPELINE_DIR exists so the swap can be tested on copies; leave it unset for real runs
pipeline_dir <- Sys.getenv(
  "ROW3_PIPELINE_DIR",
  unset = "/Users/philipblue/Documents/RStudio/irc_aprendia_pipeline"
)
production_dir <- file.path(analysis_dir, "onboarding_schema/production")
build_date <- Sys.Date()
out_dir <- file.path(analysis_dir, "scratch", paste0("row3_feed_", build_date))
dir.create(
  out_dir,
  showWarnings = FALSE,
  recursive = TRUE
)

# Items already done when the 2026-10-06 to-do files were drawn (the generator's
# count that day). Together with the rows in those files this gives the size of
# the draw, 7,364. Re-checks of contacts who have grown 15+ messages can move it.
done_before_to_do_2026_10_06 <- 5630

# ---- 1. Row 3 figures from the long tables ------------------------------

attempts_path <- file.path(production_dir, "onboarding_attempts.csv")
answers_path <- file.path(production_dir, "onboarding_answers.csv")

# Only the columns Row 3 needs are read
onb_all <- read_csv(
  attempts_path,
  col_select = c(
    contact_id,
    episode_number,
    source,
    agent_group,
    completeness,
    genuinely_never_onboarded,
    never_onboarded_category,
    furthest_question_reached,
    prompt_version,
    extracted_date,
    is_audit_pass
  ),
  col_types = cols(episode_number = col_character()),
  show_col_types = FALSE
)

# Added 2026-10-16. The pipeline's broadcast filter (01_clean.R) drops contacts who
# only ever received a broadcast and never replied, so they are no longer in the
# clean message data. The onboarding tables still hold their readings. Leave them
# out of Row 3, as the dashboard's other rows do. The first-message-date check
# further down still stops the build if any OTHER contact is missing from the data.
excluded_path <- file.path(pipeline_dir, "data/excluded_broadcast_only_contacts.csv")
if (file.exists(excluded_path)) {
  excluded_contacts <- read_csv(
    excluded_path,
    col_select = contact_id,
    show_col_types = FALSE
  )
  n_before_exclusion <- n_distinct(onb_all$contact_id)
  onb_all <- onb_all %>%
    filter(!contact_id %in% excluded_contacts$contact_id)
  cat(
    "Broadcast-only contacts left out of Row 3:",
    n_before_exclusion - n_distinct(onb_all$contact_id),
    "| contacts remaining:",
    n_distinct(onb_all$contact_id),
    "\n"
  )
}

# Which rows count as a reading. The 10% audit sample carries is_audit_pass = TRUE
# on the FIRST (and often only) reading, so dropping every flagged row also drops
# the whole sample from the funnel: 797 contacts at 2026-10-09 appear ONLY in
# flagged rows. Two rules:
#   legacy      = drop every flagged row (what 05_dashboard.R does; the default
#                 until Philip decides)
#   first_reads = keep flagged rows from ordinary K#/Z# groups, drop only rows
#                 from dedicated audit groups (second reads)
# Set ROW3_AUDIT_RULE=first_reads to use the second.
audit_rule <- Sys.getenv("ROW3_AUDIT_RULE", unset = "legacy")
if (!audit_rule %in% c("legacy", "first_reads")) stop("ROW3_AUDIT_RULE must be legacy or first_reads.")

onb <- if (audit_rule == "first_reads") {
  onb_all %>%
    filter(str_detect(agent_group, "^[KZ][0-9]+$"))
} else {
  onb_all %>%
    filter(!is_audit_pass)
}

contacts_left_out <- setdiff(unique(onb_all$contact_id), unique(onb$contact_id))
cat("Audit rule:", audit_rule, "| contacts in the long tables:", n_distinct(onb_all$contact_id),
    "| left out by this rule (no usable reading):", length(contacts_left_out), "\n")

known_rows <- onb %>%
  filter(source == "known_episode")
nostart_rows <- onb %>%
  filter(source == "no_start_found")

# Re-readings of the SAME episode collapse to the latest reading. Separate
# episodes of one contact are separate attempts and are all kept. (The earlier
# rule counted a contact as completed if ANY reading of ANY episode said so,
# which credited 11 contacts on an older reading that a later one overturned.)
known_latest <- known_rows %>%
  group_by(contact_id, episode_number) %>%
  arrange(desc(extracted_date), desc(prompt_version), .by_group = TRUE) %>%
  slice_head(n = 1) %>%
  ungroup()

known_contacts <- unique(known_rows$contact_id)

known_completed_contacts <- known_latest %>%
  filter(completeness %in% c("completed", "complete")) %>%
  pull(contact_id) %>%
  unique()

known_nc_contacts <- setdiff(known_contacts, known_completed_contacts)

# Zero-match contacts are re-readings of one contact, so the latest reading
# decides. "TRUE"/"yes" = genuinely never onboarded; "FALSE"/"no" = the agents
# found real onboarding the detector had missed. Those contacts were left out of
# the funnel altogether (211 at 2026-10-09); they now count as started or
# completed. A contact with a detected episode counts as started, whatever the
# zero-match reading says.
nostart_latest <- nostart_rows %>%
  filter(!contact_id %in% known_contacts) %>%
  group_by(contact_id) %>%
  arrange(desc(extracted_date), desc(prompt_version), .by_group = TRUE) %>%
  slice_head(n = 1) %>%
  ungroup()

never_started_contacts <- nostart_latest %>%
  filter(genuinely_never_onboarded %in% c("TRUE", "yes")) %>%
  pull(contact_id)

onboarded_zero <- nostart_latest %>%
  filter(genuinely_never_onboarded %in% c("FALSE", "no")) %>%
  mutate(completed = completeness %in% c("completed", "complete"))

# No usable never-onboarded value: reported, never silently dropped
n_zero_unclassified <- nrow(nostart_latest) - length(never_started_contacts) - nrow(onboarded_zero)

completed_contacts <- union(
  known_completed_contacts,
  onboarded_zero %>% filter(completed) %>% pull(contact_id)
)
started_not_completed_contacts <- setdiff(
  union(known_contacts, onboarded_zero$contact_id),
  completed_contacts
)

answers <- read_csv(
  answers_path,
  col_select = c(
    contact_id,
    episode_number,
    field,
    missing_reason,
    agent_group,
    prompt_version,
    extracted_date,
    is_audit_pass
  ),
  col_types = cols(episode_number = col_character()),
  show_col_types = FALSE
) %>%
  # Same audit rule as the attempts table above
  filter(if (audit_rule == "first_reads") str_detect(agent_group, "^[KZ][0-9]+$") else !is_audit_pass) %>%
  # Genuine reprocessing under more than one prompt version: keep the latest
  group_by(contact_id, episode_number, field) %>%
  arrange(desc(extracted_date), desc(prompt_version), .by_group = TRUE) %>%
  slice_head(n = 1) %>%
  ungroup()

known_fields <- c(
  "gender",
  "students_grade_level",
  "class_size",
  "instructional_materials_tier",
  "materials_freetext",
  "learner_level_descriptor",
  "student_ages",
  "main_challenge",
  "priority_outcome",
  "main_subject_taught"
)

# The bot-bug floor reads the stall field, which only contacts with a detected
# episode have, so it is computed over those contacts alone
started_nc_rows <- known_latest %>%
  filter(contact_id %in% known_nc_contacts) %>%
  mutate(
    fq_norm = sub(" [(].*$", "", furthest_question_reached),
    fq_norm = if_else(fq_norm %in% known_fields, fq_norm, NA_character_)
  )

bot_caused_reasons <- c(
  "answered_but_rejected_by_bot",
  "skipped_by_bot_error",
  "derailed_by_bot_bug"
)

# Bot-bug floor: the field at the point of stall carries a bot-caused tag
stall_joined <- started_nc_rows %>%
  left_join(
    answers,
    by = c("contact_id", "episode_number", "fq_norm" = "field")
  ) %>%
  mutate(bot_caused_at_stall = missing_reason %in% bot_caused_reasons)

n_completed <- length(completed_contacts)
n_started_nc <- length(started_not_completed_contacts)
n_never <- length(never_started_contacts)

row3_scalars <- list(
  n_total = n_completed + n_started_nc + n_never,
  n_completed = n_completed,
  n_started_nc = n_started_nc,
  n_never = n_never,
  n_bot_bug_floor = stall_joined %>%
    filter(bot_caused_at_stall) %>%
    pull(contact_id) %>%
    n_distinct(),
  n_started_nc_denom = length(known_nc_contacts),
  n_stall_unresolved = length(known_nc_contacts) -
    (stall_joined %>%
      filter(!is.na(fq_norm)) %>%
      pull(contact_id) %>%
      n_distinct())
)

# ---- 1b. Attempt-level view: how well the process works -----------------
# Row 3's funnel is per contact ("ever completed"), which answers "has this
# teacher got through". This block answers "how often does an attempt work", and
# how many teachers needed more than one try. Contacts with a blank episode
# number cannot be put in order, so they count as attempts but are left out of
# the retry figures.

episode_order <- known_latest %>%
  mutate(
    done = completeness %in% c("completed", "complete"),
    ep = suppressWarnings(as.integer(episode_number))
  ) %>%
  filter(!is.na(ep))

per_contact <- episode_order %>%
  group_by(contact_id) %>%
  summarise(
    n_ep = n(),
    n_done = sum(done),
    fails_before_first_done = if (any(done)) sum(!done & ep < min(ep[done])) else NA_integer_,
    fails_after_first_done = if (any(done)) sum(!done & ep > min(ep[done])) else NA_integer_,
    .groups = "drop"
  )

# Each zero-match contact the agents found onboarded counts as one attempt
row3_attempts <- list(
  n_episodes = nrow(known_latest) + nrow(onboarded_zero),
  n_episodes_completed = sum(known_latest$completeness %in% c("completed", "complete")) +
    sum(onboarded_zero$completed),
  n_contacts_with_retry = sum(per_contact$n_ep > 1),
  n_completed_after_failed_try = sum(per_contact$n_done > 0 & per_contact$fails_before_first_done > 0),
  n_tried_again_still_stuck = sum(per_contact$n_done == 0 & per_contact$n_ep > 1),
  n_later_episode_not_completed_after_success = sum(per_contact$n_done > 0 & per_contact$fails_after_first_done > 0)
)

# ---- 2. Breakdown: one row per never-started contact --------------------

known_categories <- c(
  "consent_gate_bypassed",
  "too_few_messages",
  "bypassed_via_adhoc_qa",
  "stalled_at_consent",
  "used_confound_feature",
  "went_straight_to_course",
  "affirmed_no_access_granted",
  "genuine_trigger_boilerplate_reuse"
)

# Categories where no validly affirmed consent exists, pooled so the unsettled
# module-introduction convention does not drive a single headline number
no_valid_consent_shown <- c(
  "consent_gate_bypassed",
  "stalled_at_consent",
  "bypassed_via_adhoc_qa"
)

# nostart_latest already holds one row per contact (the latest reading)
row3_breakdown_by_contact <- nostart_latest %>%
  filter(contact_id %in% never_started_contacts) %>%
  mutate(
    category = sub(" \\(.*$", "", never_onboarded_category),
    category = if_else(category %in% known_categories, category, "other / uncategorized")
  ) %>%
  select(contact_id, category)

row3_breakdown <- row3_breakdown_by_contact %>%
  count(
    category,
    name = "n"
  ) %>%
  arrange(desc(n)) %>%
  mutate(
    pct_of_never_started = round(100 * n / row3_scalars$n_never, 1),
    pooled_group = if_else(category %in% no_valid_consent_shown, "no_valid_consent_shown", "other_never_started"),
    provisional = TRUE
  )

# ---- 2b. Weekly cohorts, for a date-range filter ------------------------
# A contact belongs to the week they FIRST used aprendIA, whenever their
# onboarding attempts happened. Filtering to a date range then means "teachers
# who joined in these weeks, and everything that happened to their onboarding".
# Each contact sits in exactly one week, so the weekly counts add up across any
# range, and the weeks are Row 1's own, so the filter lines up with week_date.

# "Started using aprendIA" and the week bins both follow Row 1 exactly
# (scripts/nigeria/05_dashboard.R, section 8): a contact's week is the lowest
# impl_week of their INCOMING messages (the first thing they sent), and a week's
# date is the earliest incoming message in that impl_week. A contact with no
# incoming message falls back to their first message of any kind, and is counted
# so the fallback is visible.
messages_path <- file.path(analysis_dir, "data/nigeria/clean_message_data.csv")
messages <- data.table::fread(
  messages_path,
  select = c("contact_id", "direction", "date", "impl_week")
) %>%
  as_tibble() %>%
  mutate(date = as.Date(date))

week_dates <- messages %>%
  filter(direction == "Incoming") %>%
  group_by(impl_week) %>%
  summarise(
    week_date = min(date),
    .groups = "drop"
  )

first_msg_all <- messages %>%
  group_by(contact_id) %>%
  summarise(
    first_any = min(date),
    first_week_any = min(impl_week),
    first_incoming = if (any(direction == "Incoming")) min(date[direction == "Incoming"]) else as.Date(NA),
    first_week_incoming = if (any(direction == "Incoming")) min(impl_week[direction == "Incoming"]) else NA_real_,
    .groups = "drop"
  ) %>%
  mutate(
    used_fallback = is.na(first_incoming),
    first_msg = coalesce(first_incoming, first_any),
    week = coalesce(first_week_incoming, first_week_any)
  )

# New users per week across ALL contacts, the denominator for coverage
new_users_by_week <- first_msg_all %>%
  filter(!used_fallback) %>%
  count(
    week,
    name = "n_new_users"
  )

# One row per contact in the funnel, with its status and attempts
att_known <- known_latest %>%
  group_by(contact_id) %>%
  summarise(
    n_attempts = n(),
    n_attempts_completed = sum(completeness %in% c("completed", "complete")),
    .groups = "drop"
  )
att_zero <- onboarded_zero %>%
  transmute(
    contact_id,
    n_attempts = 1L,
    n_attempts_completed = as.integer(completed)
  )

contact_table <- bind_rows(
  tibble(contact_id = completed_contacts, status = "completed"),
  tibble(contact_id = started_not_completed_contacts, status = "started_not_completed"),
  tibble(contact_id = never_started_contacts, status = "never_started")
) %>%
  left_join(
    bind_rows(att_known, att_zero),
    by = "contact_id"
  ) %>%
  mutate(
    n_attempts = coalesce(n_attempts, 0L),
    n_attempts_completed = coalesce(n_attempts_completed, 0L)
  ) %>%
  left_join(
    per_contact %>%
      transmute(
        contact_id,
        completed_after_failed_try = n_done > 0 & fails_before_first_done > 0,
        tried_again_still_stuck = n_done == 0 & n_ep > 1
      ),
    by = "contact_id"
  ) %>%
  mutate(
    completed_after_failed_try = coalesce(completed_after_failed_try, FALSE),
    tried_again_still_stuck = coalesce(tried_again_still_stuck, FALSE)
  ) %>%
  left_join(
    row3_breakdown_by_contact,
    by = "contact_id"
  ) %>%
  left_join(
    first_msg_all %>%
      select(contact_id, first_msg, week, used_fallback),
    by = "contact_id"
  )

n_cohort_fallback <- sum(contact_table$used_fallback, na.rm = FALSE)
if (any(is.na(contact_table$first_msg))) stop("A funnel contact has no first-message date. Nothing written.")
if (anyDuplicated(contact_table$contact_id) > 0) stop("A contact is in the cohort table twice. Nothing written.")

row3_cohort_weekly <- contact_table %>%
  group_by(week) %>%
  summarise(
    n_contacts = n(),
    n_completed = sum(status == "completed"),
    n_started_nc = sum(status == "started_not_completed"),
    n_never = sum(status == "never_started"),
    n_attempts = sum(n_attempts),
    n_attempts_completed = sum(n_attempts_completed),
    n_completed_after_failed_try = sum(completed_after_failed_try),
    n_tried_again_still_stuck = sum(tried_again_still_stuck),
    .groups = "drop"
  ) %>%
  # Coverage: the share of each week's new users that is in the funnel
  left_join(
    new_users_by_week,
    by = "week"
  ) %>%
  left_join(
    week_dates,
    by = c("week" = "impl_week")
  ) %>%
  mutate(
    n_new_users = coalesce(n_new_users, 0L),
    coverage_pct = if_else(n_new_users > 0, round(100 * n_contacts / n_new_users, 1), NA_real_)
  ) %>%
  select(week, week_date, everything()) %>%
  arrange(week)

row3_cohort_breakdown_weekly <- contact_table %>%
  filter(status == "never_started") %>%
  count(
    week,
    category,
    name = "n"
  ) %>%
  arrange(week, desc(n))

row3_cohort_meta <- list(
  week_rule = "impl_week from the cleaned message data, with week_date the earliest incoming message in that week: the same as Row 1's week and week_date",
  cohort_rule = "a contact is in the week of their first incoming message, as in Row 1's new users; all of their onboarding attempts are included, whenever they happened",
  n_contacts_first_message_fallback = n_cohort_fallback,
  coverage_note = "n_contacts is the funnel; n_new_users is every contact who joined that week, so coverage_pct shows how much of a week has been read (contacts not yet extracted, or with no usable reading under the audit rule, are missing). Recent cohorts have also had less time to onboard or retry, and weekly cells are small."
)

# ---- 3. Backlog progress for the dashboard text -------------------------

todo_known <- read_csv(
  file.path(production_dir, "batch_history/todo/todo_known_episodes_2026-10-06.csv"),
  col_select = c(contact_id, episode_number, start_message_num, end_message_num),
  col_types = cols(episode_number = col_character()),
  show_col_types = FALSE
)
todo_zero <- read_csv(
  file.path(production_dir, "batch_history/todo/todo_zero_match_2026-10-06.csv"),
  col_select = c(contact_id),
  show_col_types = FALSE
)
ledger_known <- read_csv(
  file.path(production_dir, "known_episode_extractions.csv"),
  col_select = c(contact_id, episode_number, start_message_num, end_message_num),
  col_types = cols(episode_number = col_character()),
  show_col_types = FALSE
)
ledger_zero <- read_csv(
  file.path(production_dir, "no_start_found_extractions.csv"),
  col_select = c(contact_id),
  show_col_types = FALSE
)

outstanding_known <- todo_known %>%
  anti_join(
    ledger_known,
    by = c("contact_id", "episode_number", "start_message_num", "end_message_num")
  ) %>%
  nrow()
outstanding_zero <- todo_zero %>%
  distinct(contact_id) %>%
  anti_join(
    ledger_zero,
    by = "contact_id"
  ) %>%
  nrow()
backlog_total <- done_before_to_do_2026_10_06 + nrow(todo_known) + nrow(todo_zero)
backlog_outstanding <- outstanding_known + outstanding_zero

row3_meta <- list(
  built_on = build_date,
  provisional = TRUE,
  source_tables = "onboarding_schema/production/onboarding_attempts.csv and onboarding_answers.csv",
  audit_passes_excluded = TRUE,
  breakdown_rule = "one row per never-started contact, latest extraction (extracted_date, then prompt_version)",
  no_valid_consent_shown_definition = paste(no_valid_consent_shown, collapse = " + "),
  n_no_valid_consent_shown = sum(row3_breakdown$n[row3_breakdown$pooled_group == "no_valid_consent_shown"]),
  backlog_total = backlog_total,
  backlog_outstanding = backlog_outstanding,
  backlog_pct_done = round(100 * (backlog_total - backlog_outstanding) / backlog_total),
  backlog_basis = "share of the 7,364-item draw of 2026-10-06 that is ledgered; re-checks of contacts who have grown 15+ messages can move it",
  agreement_note = "category agreement between first and second reads: 84.3% at the formal audit of 2026-09-17; not recomputed since",
  audit_rule = audit_rule,
  contacts_left_out_by_audit_rule = length(contacts_left_out),
  n_zero_match_unclassified = n_zero_unclassified,
  funnel_note = "the funnel includes zero-match contacts the agents found genuinely onboarded (detector misses); n_started_nc_denom and the bot-bug floor cover contacts with a detected episode only",
  attempt_note = "row3_attempts counts onboarding attempts (episodes, latest reading of each), not contacts. A later episode after a completion may be the bot replaying onboarding, not a teacher retrying, so n_later_episode_not_completed_after_success is not a failure count. Episodes come from the detector and completeness is agent-judged. Retry figures leave out contacts with a blank episode number.",
  contested_note = "consent_gate_bypassed includes cases resting on a module introduction alone, a convention not yet settled: 5 of 16 in batch 2026-10-06d and 9 of 18 in 2026-10-06e. Categories are agent-coded and provisional."
)

feed <- list(
  row3_scalars = row3_scalars,
  row3_breakdown = row3_breakdown,
  row3_meta = row3_meta,
  row3_attempts = row3_attempts,
  row3_cohort_weekly = row3_cohort_weekly,
  row3_cohort_breakdown_weekly = row3_cohort_breakdown_weekly,
  row3_cohort_meta = row3_cohort_meta
)
row3_elements <- names(feed)

# ---- 4. Checks before anything is written -------------------------------

forbidden <- c("contact_id", "quoted_text", "safeguarding", "pii", "possible_bot_bug", "message_id", "opening_text")
all_names <- tolower(c(
  names(row3_breakdown),
  names(row3_scalars),
  names(row3_meta),
  names(row3_attempts),
  names(row3_cohort_weekly),
  names(row3_cohort_breakdown_weekly),
  names(row3_cohort_meta)
))
# The weekly cohorts must add up to the headline figures exactly
if (sum(row3_cohort_weekly$n_contacts) != row3_scalars$n_total) stop("Weekly cohorts do not sum to n_total. Nothing written.")
if (sum(row3_cohort_weekly$n_completed) != row3_scalars$n_completed) stop("Weekly cohorts do not sum to n_completed. Nothing written.")
if (sum(row3_cohort_weekly$n_never) != row3_scalars$n_never) stop("Weekly cohorts do not sum to n_never. Nothing written.")
if (sum(row3_cohort_weekly$n_attempts) != row3_attempts$n_episodes) stop("Weekly cohorts do not sum to n_episodes. Nothing written.")
if (sum(row3_cohort_breakdown_weekly$n) != row3_scalars$n_never) stop("Weekly breakdown does not sum to n_never. Nothing written.")
if (row3_attempts$n_episodes_completed > row3_attempts$n_episodes) stop("More completed episodes than episodes. Nothing written.")
if (any(str_detect(all_names, paste(forbidden, collapse = "|")))) stop("Contact-level or free-text column in the feed. Nothing written.")
if (sum(row3_breakdown$n) != row3_scalars$n_never) stop("Breakdown does not sum to the never-started total. Nothing written.")
if (row3_scalars$n_total != row3_scalars$n_completed + row3_scalars$n_started_nc + row3_scalars$n_never) stop("Scalars do not add up. Nothing written.")
overlap <- length(intersect(completed_contacts, never_started_contacts)) +
  length(intersect(started_not_completed_contacts, never_started_contacts))
if (overlap > 0) stop("A contact is in two Row 3 groups. Nothing written.")

cat("=== Row 3 feed ===\n")
print(unlist(row3_scalars))
print(as.data.frame(row3_breakdown))
cat("\nAttempt level:\n")
print(unlist(row3_attempts))
cat("\nBacklog:", backlog_total - backlog_outstanding, "of", backlog_total, "done (", row3_meta$backlog_pct_done, "%)\n")

saveRDS(
  feed,
  file.path(out_dir, "row3_feed.rds")
)
write_csv(
  as_tibble(row3_scalars),
  file.path(out_dir, "row3_scalars.csv")
)
write_csv(
  row3_breakdown,
  file.path(out_dir, "row3_breakdown.csv")
)
cat("Feed written to", out_dir, "\n")

# ---- 5. Swap into the dashboard data (only with ROW3_SWAP=yes) ----------

if (Sys.getenv("ROW3_SWAP") != "yes") {
  cat("\nDRY RUN: feed written to scratch, dashboard files untouched. Set ROW3_SWAP=yes to swap.\n")
  quit(save = "no")
}

targets <- c(
  file.path(pipeline_dir, "data/nigeria/dashboard_v2_data.rds"),
  file.path(pipeline_dir, "dashboard_v2/data/nigeria/dashboard_v2_data.rds")
)

for (target in targets) {
  # The backup is made once per date, from the untouched file, and never
  # overwritten, so a same-day re-run still leaves the pre-swap original intact
  backup <- sub("\\.rds$", paste0("_BACKUP_pre_", build_date, ".rds"), target)
  if (!file.exists(backup)) {
    file.copy(target, backup)
    if (!identical(readRDS(target), readRDS(backup))) stop("Backup differs from target. Nothing swapped: ", target)
  } else {
    cat("Backup already exists, kept:", basename(backup), "\n")
  }

  before <- readRDS(target)
  after <- before
  after$row3_scalars <- feed$row3_scalars
  after$row3_breakdown <- feed$row3_breakdown
  for (element in row3_elements) after[[element]] <- feed[[element]]
  saveRDS(after, target)

  # Only the Row 3 elements may differ from the backup
  check <- readRDS(target)
  other <- setdiff(names(before), row3_elements)
  if (!identical(check[other], before[other])) stop("A non-Row-3 element changed in ", target)
  if (!identical(check$row3_scalars, feed$row3_scalars)) stop("Row 3 scalars not written correctly in ", target)
  cat("Swapped Row 3 into", target, "| backup:", basename(backup), "\n")
}
if (!identical(readRDS(targets[1]), readRDS(targets[2]))) stop("The two dashboard data copies differ after the swap.")
cat("Both copies identical after the swap. Not deployed.\n")
