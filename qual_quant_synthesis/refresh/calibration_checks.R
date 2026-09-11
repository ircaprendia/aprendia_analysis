# Calibration checks against the IRC implementation research report (draft 2, 3 Sep 2026)
# Re-derives the four platform figures the report quotes, using the same dashboard
# definitions where they exist, plus alternative definitions to test sensitivity.
# Output: ai_led_analysis/qual_quant_synthesis/findings/calibration_checks.md (written by hand
# from the console output this script produces).

library(tidyverse)
library(data.table)

out <- function(...) cat(..., "\n", sep = "")

# ── 1. Contact populations ────────────────────────────────────
# Three different populations get called "users". Count all three.

contacts_ng <- fread(
  "data/nigeria/contacts_data.csv",
  select = c("contact_id", "country", "group", "num_messages", "num_sessions")
)

contacts_all <- fread(
  "data/contacts_data.csv",
  select = c("contact_id", "country", "num_messages", "num_sessions")
)

event_schema <- fread(
  "data/nigeria/event_schema.csv",
  select = "contact_id"
)

out("== POPULATION COUNTS ==")
out("nigeria contacts_data rows: ", nrow(contacts_ng))
out("nigeria contacts, distinct ids: ", n_distinct(contacts_ng$contact_id))
out("nigeria contacts with >=1 message: ", sum(contacts_ng$num_messages > 0, na.rm = TRUE))
out("nigeria contacts with >=1 session: ", sum(contacts_ng$num_sessions > 0, na.rm = TRUE))
print(contacts_all[, .(contacts = uniqueN(contact_id)), by = country])
out("event_schema distinct contacts: ", n_distinct(event_schema$contact_id))

# ── 2. Rebuild the dashboard's active-message population ──────
# 05_dashboard.R defines active_messages as messages in sessions where the user
# sent at least one message, truncated to complete implementation weeks.

msgs <- fread(
  "data/nigeria/clean_message_data.csv",
  select = c("contact_id", "session_id", "direction", "impl_week", "time_corrected")
)

first_message_date <- as.Date(min(msgs$time_corrected, na.rm = TRUE))
latest_message <- max(msgs$time_corrected, na.rm = TRUE)
complete_weeks <- floor(as.numeric(difftime(latest_message, first_message_date, units = "weeks")))

out("\n== DATE FRAME ==")
out("first message: ", as.character(first_message_date))
out("latest message: ", as.character(latest_message))
out("complete implementation weeks: ", complete_weeks)

# sessions in which the user sent at least one message
interactive_sessions <- msgs %>%
  group_by(contact_id, session_id) %>%
  summarise(
    session_interaction_ratio = mean(direction == "Incoming"),
    .groups = "drop"
  ) %>%
  filter(session_interaction_ratio > 0)

active_messages <- msgs %>%
  semi_join(interactive_sessions, by = c("contact_id", "session_id")) %>%
  filter(impl_week <= complete_weeks)

total_users <- n_distinct(active_messages$contact_id)
out("dashboard total_users (interactive, complete weeks): ", total_users)

# same count censored at the report's extract date of 18 August 2026
total_users_18aug <- msgs %>%
  semi_join(interactive_sessions, by = c("contact_id", "session_id")) %>%
  filter(as.Date(time_corrected) <= as.Date("2026-08-18")) %>%
  summarise(n = n_distinct(contact_id)) %>%
  pull(n)
out("same, censored at 2026-08-18: ", total_users_18aug)

rm(msgs, active_messages)
gc()

# ── 3. Sessions per active user per week ──────────────────────

sessions <- fread(
  "data/nigeria/session_data.csv",
  select = c("contact_id", "group", "cluster_label", "cluster_group_label",
             "session_start", "impl_week", "in_msgs_per_session")
)

active_sessions <- sessions %>%
  filter(in_msgs_per_session > 0, impl_week <= complete_weeks, !is.na(group))

last_four <- max(active_sessions$impl_week, na.rm = TRUE) - 3
prev_four_end <- last_four - 1
prev_four_start <- prev_four_end - 3

out("\n== SESSIONS PER ACTIVE USER PER WEEK ==")
out("most recent four implementation weeks: ", last_four, "-", max(active_sessions$impl_week))
out("window dates: ",
    as.character(min(as.Date(active_sessions$session_start[active_sessions$impl_week >= last_four]))),
    " to ",
    as.character(max(as.Date(active_sessions$session_start[active_sessions$impl_week >= last_four]))))

# definition A — the dashboard's own: mean of group x cluster cell means, then across weeks
dash_avg <- function(data, weeks) {
  data %>%
    filter(impl_week %in% weeks) %>%
    group_by(impl_week, group, cluster_label, cluster_group_label, contact_id) %>%
    summarise(n_sessions = n(), .groups = "drop") %>%
    group_by(impl_week, group, cluster_label, cluster_group_label) %>%
    summarise(avg_sessions = mean(n_sessions), .groups = "drop") %>%
    group_by(impl_week) %>%
    summarise(avg_sessions = mean(avg_sessions), .groups = "drop") %>%
    summarise(avg = mean(avg_sessions)) %>%
    pull(avg)
}

# definition B — user-level: total sessions divided by user-weeks active
user_avg <- function(data, weeks) {
  data %>%
    filter(impl_week %in% weeks) %>%
    group_by(impl_week, contact_id) %>%
    summarise(n_sessions = n(), .groups = "drop") %>%
    summarise(avg = mean(n_sessions)) %>%
    pull(avg)
}

# definition C — sessions per user across the whole window, divided by 4
# (denominator = users active at any point in the window, so inactive weeks count)
window_avg <- function(data, weeks) {
  data %>%
    filter(impl_week %in% weeks) %>%
    count(contact_id) %>%
    summarise(avg = mean(n) / length(weeks)) %>%
    pull(avg)
}

recent <- last_four:max(active_sessions$impl_week)
prev <- prev_four_start:prev_four_end

out("A dashboard method, recent 4wk: ", round(dash_avg(active_sessions, recent), 2))
out("A dashboard method, prev 4wk:   ", round(dash_avg(active_sessions, prev), 2))
out("A change: ", round((dash_avg(active_sessions, recent) / dash_avg(active_sessions, prev) - 1) * 100), "%")
out("B user-level method, recent 4wk: ", round(user_avg(active_sessions, recent), 2))
out("B user-level method, prev 4wk:   ", round(user_avg(active_sessions, prev), 2))
out("C window method (/4), recent: ", round(window_avg(active_sessions, recent), 2))
out("C window method (/4), prev:   ", round(window_avg(active_sessions, prev), 2))

# weekly active user counts, for context on the composition of the base
weekly_users <- active_sessions %>%
  group_by(impl_week) %>%
  summarise(n_users = n_distinct(contact_id), .groups = "drop")
out("\nweekly active users, recent 4: ",
    paste(weekly_users$n_users[weekly_users$impl_week %in% recent], collapse = ", "))
out("weekly active users, prev 4: ",
    paste(weekly_users$n_users[weekly_users$impl_week %in% prev], collapse = ", "))

# sensitivity — window as the last 28 calendar days rather than 4 implementation weeks
active_sessions <- active_sessions %>%
  mutate(session_date = as.Date(session_start))

max_date <- max(active_sessions$session_date, na.rm = TRUE)
cal_window <- active_sessions %>%
  filter(session_date > max_date - 28)

cal_avg <- cal_window %>%
  mutate(cal_week = as.integer(floor(as.numeric(max_date - session_date) / 7))) %>%
  group_by(cal_week, contact_id) %>%
  summarise(n_sessions = n(), .groups = "drop") %>%
  summarise(avg = mean(n_sessions)) %>%
  pull(avg)
out("\nsensitivity: last 28 calendar days, user-level: ", round(cal_avg, 2))

# sensitivity — window ending on the report's extract date
rep_window <- active_sessions %>%
  filter(session_date > as.Date("2026-08-18") - 28, session_date <= as.Date("2026-08-18"))
rep_avg <- rep_window %>%
  mutate(cal_week = as.integer(floor(as.numeric(as.Date("2026-08-18") - session_date) / 7))) %>%
  group_by(cal_week, contact_id) %>%
  summarise(n_sessions = n(), .groups = "drop") %>%
  summarise(avg = mean(n_sessions)) %>%
  pull(avg)
out("sensitivity: 28 days to 2026-08-18, user-level: ", round(rep_avg, 2))

# ── 4. Observed frequency distribution vs self-report ─────────
# Report categories: at least weekly 42.2% (of which several times per week 25.0%),
# two or three times over the four weeks 43.8%, not at all 1.6%.

freq_table <- function(data, label, denom_ids) {
  per_user <- data %>%
    group_by(contact_id) %>%
    summarise(
      n_sessions = n(),
      n_weeks = n_distinct(impl_week),
      .groups = "drop"
    )

  per_user <- tibble(contact_id = denom_ids) %>%
    left_join(per_user, by = "contact_id") %>%
    mutate(
      n_sessions = replace_na(n_sessions, 0),
      n_weeks = replace_na(n_weeks, 0)
    )

  n <- nrow(per_user)
  out("\n-- ", label, " (n = ", n, ") --")
  out("active in all 4 weeks (strict 'at least weekly'): ",
      round(mean(per_user$n_weeks == 4) * 100, 1), "%")
  out("active in >=3 of 4 weeks: ", round(mean(per_user$n_weeks >= 3) * 100, 1), "%")
  out(">=4 sessions in window (loose 'at least weekly'): ",
      round(mean(per_user$n_sessions >= 4) * 100, 1), "%")
  out(">=8 sessions in window ('several times per week'): ",
      round(mean(per_user$n_sessions >= 8) * 100, 1), "%")
  out("2-3 sessions in window: ",
      round(mean(per_user$n_sessions %in% 2:3) * 100, 1), "%")
  out("exactly 1 session: ", round(mean(per_user$n_sessions == 1) * 100, 1), "%")
  out("0 sessions ('not at all'): ", round(mean(per_user$n_sessions == 0) * 100, 1), "%")
  out("median sessions: ", median(per_user$n_sessions),
      "; mean: ", round(mean(per_user$n_sessions), 2))
  invisible(per_user)
}

window_sessions <- active_sessions %>% filter(impl_week %in% recent)

# denominator 1 — users with at least one session in the window
d1 <- unique(window_sessions$contact_id)
freq_table(window_sessions, "D1: users active in the 4-week window", d1)

# denominator 2 — users active at any point in the preceding 12 weeks (a
# reachable, enrolled-like base, closest available analogue to a surveyed cohort)
d2 <- active_sessions %>%
  filter(impl_week >= last_four - 12, impl_week <= max(active_sessions$impl_week)) %>%
  pull(contact_id) %>%
  unique()
freq_table(window_sessions, "D2: users active in the preceding 12 weeks", d2)

# denominator 3 — every Nigeria contact ever active
d3 <- unique(active_sessions$contact_id)
freq_table(window_sessions, "D3: all ever-active Nigeria contacts", d3)

# ── 5. Historic four-week windows ─────────────────────────────
# The endline survey followed classroom observations run in May and June 2026, so the
# respondents' "previous four weeks" is likely June, not late August. Recompute the
# frequency distribution across five consecutive windows to show the range.

window_summary <- function(weeks, base_weeks) {
  win <- active_sessions %>% filter(impl_week %in% weeks)
  denom <- active_sessions %>%
    filter(impl_week %in% base_weeks) %>%
    pull(contact_id) %>%
    unique()

  per_user <- tibble(contact_id = denom) %>%
    left_join(win %>% count(contact_id, name = "n_sessions"), by = "contact_id") %>%
    left_join(
      win %>% group_by(contact_id) %>% summarise(n_weeks = n_distinct(impl_week)),
      by = "contact_id"
    ) %>%
    mutate(
      n_sessions = replace_na(n_sessions, 0),
      n_weeks = replace_na(n_weeks, 0)
    )

  tibble(
    window = paste0("wk", min(weeks), "-", max(weeks)),
    n = nrow(per_user),
    weekly_strict = round(mean(per_user$n_weeks == 4) * 100, 1),
    ge4_sessions = round(mean(per_user$n_sessions >= 4) * 100, 1),
    ge8_sessions = round(mean(per_user$n_sessions >= 8) * 100, 1),
    two_three = round(mean(per_user$n_sessions %in% 2:3) * 100, 1),
    one = round(mean(per_user$n_sessions == 1) * 100, 1),
    zero = round(mean(per_user$n_sessions == 0) * 100, 1)
  )
}

out("\n== HISTORIC FOUR-WEEK WINDOWS ==")
print(as.data.frame(bind_rows(
  window_summary(51:54, 51:54),
  window_summary(47:50, 47:50),
  window_summary(43:46, 43:46),
  window_summary(39:42, 39:42),
  window_summary(35:38, 35:38),
  window_summary(43:46, 31:46)
)))

# week-to-date map, so windows can be read as calendar dates
print(
  active_sessions %>%
    group_by(impl_week) %>%
    summarise(
      from = min(session_date),
      to = max(session_date),
      users = n_distinct(contact_id),
      sessions = n(),
      .groups = "drop"
    ) %>%
    filter(impl_week >= 36) %>%
    as.data.frame()
)

# Pilot vs Scale-up in the most recent window — the Pilot cohort is the closest
# available analogue to a trained, supported group, though it is small.
out("\n== RECENT WINDOW BY COHORT ==")
print(
  window_sessions %>%
    group_by(contact_id, group) %>%
    summarise(n_sessions = n(), n_weeks = n_distinct(impl_week), .groups = "drop") %>%
    group_by(group) %>%
    summarise(
      n = n(),
      weekly_strict = round(mean(n_weeks == 4) * 100, 1),
      ge4_sessions = round(mean(n_sessions >= 4) * 100, 1),
      two_three = round(mean(n_sessions %in% 2:3) * 100, 1),
      one = round(mean(n_sessions == 1) * 100, 1),
      .groups = "drop"
    )
)

# ── 6. Commissioner report figures (week 17, Dec 2025) ────────

msgs2 <- fread(
  "data/nigeria/clean_message_data.csv",
  select = c("contact_id", "impl_week", "time_corrected", "direction")
)

w17 <- msgs2 %>% filter(impl_week <= 17)
out("\n== COMMISSIONER REPORT, WEEK 17 ==")
out("messages: ", nrow(w17), "; distinct contacts: ", n_distinct(w17$contact_id))
out("sessions: ", nrow(sessions %>% filter(impl_week <= 17)),
    "; with a user reply: ",
    nrow(sessions %>% filter(impl_week <= 17, in_msgs_per_session > 0)))
out("all-time messages: ", nrow(msgs2), "; all-time sessions: ", nrow(sessions))

# hour of day for inbound messages; time_corrected round-trips through the CSV as UTC,
# so add one hour for West Africa Time
print(
  w17 %>%
    filter(direction == "Incoming") %>%
    mutate(hour_wat = hour(as.POSIXct(time_corrected, tz = "UTC")) + 1) %>%
    count(hour_wat, sort = TRUE) %>%
    head(6)
)

out("\n== DONE ==")
