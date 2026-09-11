# Data-note refresh — session-level reconstructions
# Manifest items C-06/14/20/40, C-07, C-10/29/33, C-17/24/30, C-21, C-22,
# C-23, C-41/42.
# Run from repo root with Rscript.

suppressMessages({
  library(data.table)
  library(tidyverse)
})

sess <- fread(
  "data/nigeria/session_data.csv",
  select = c(
    "contact_id", "group", "session_id", "session_start", "impl_week",
    "message_week", "start_direction", "started_with_reminder",
    "first_message_text", "msgs_per_session", "in_msgs_per_session",
    "out_msgs_per_session", "session_length", "interaction_ratio",
    "time_since_prev_session", "cluster_label"
  ),
  showProgress = FALSE
) %>%
  as_tibble()

cat("total sessions on disk:", nrow(sess), "\n")
cat("time_since_prev_session summary (raw units):\n")
print(summary(sess$time_since_prev_session))

cat("\n================ TMP-DN-03 : cumulative totals (C-17, C-24, C-30) ================\n")

# published cut-offs were stated as end of implementation week N, pilot-era only
for (wk in c(13, 15, 17)) {
  sub <- sess %>% filter(impl_week <= wk)
  cat(
    "to end of week", wk, ": sessions", nrow(sub),
    "| contacts", n_distinct(sub$contact_id),
    "| messages (sum msgs_per_session)", sum(sub$msgs_per_session, na.rm = TRUE),
    "\n"
  )
}

cat("\nfull series to 2026-08-31: sessions", nrow(sess),
    "| contacts", n_distinct(sess$contact_id),
    "| messages", sum(sess$msgs_per_session, na.rm = TRUE), "\n")

cat("\n================ TMP-DN-01 : weekly active users (C-39 series) ================\n")

weekly <- sess %>%
  group_by(impl_week, group) %>%
  summarise(active_users = n_distinct(contact_id), sessions = n(), .groups = "drop")

weekly %>%
  filter(impl_week %in% c(6:15, 16:26)) %>%
  pivot_wider(names_from = group, values_from = c(active_users, sessions)) %>%
  print(n = 40)

cat("\n-- weekly actives by cluster label, pilot only, weeks 14-26 --\n")
sess %>%
  filter(group == "Pilot", impl_week %in% 14:26) %>%
  group_by(impl_week, cluster_label) %>%
  summarise(active_users = n_distinct(contact_id), .groups = "drop") %>%
  pivot_wider(names_from = cluster_label, values_from = active_users) %>%
  print(n = 20)

cat("\n-- last 8 weeks on record --\n")
weekly %>%
  filter(impl_week > max(impl_week) - 8) %>%
  pivot_wider(names_from = group, values_from = c(active_users, sessions)) %>%
  print(n = 20)

cat("\n================ TMP-DN-04 : sessions per active user (C-40 series) ================\n")

spa <- sess %>%
  mutate(
    band = case_when(
      group == "Scale-up" ~ "Scale-up",
      cluster_label == "Power users" ~ "Pilot power",
      TRUE ~ "Pilot occasional"
    )
  ) %>%
  group_by(impl_week, band) %>%
  summarise(
    sessions_per_active_user = n() / n_distinct(contact_id),
    .groups = "drop"
  )

spa %>%
  filter(impl_week %in% c(1:9, 13, 15, 22:26)) %>%
  pivot_wider(names_from = band, values_from = sessions_per_active_user) %>%
  mutate(across(where(is.numeric), ~ round(.x, 2))) %>%
  print(n = 40)

cat("\n================ TMP-DN-05 : session characteristics by week (C-07) ================\n")

sess %>%
  filter(impl_week <= 9) %>%
  group_by(impl_week) %>%
  summarise(
    n_sessions = n(),
    avg_msgs = round(mean(msgs_per_session, na.rm = TRUE), 1),
    avg_length_min = round(mean(session_length, na.rm = TRUE), 1),
    avg_interaction_ratio = round(mean(interaction_ratio, na.rm = TRUE) * 100, 1),
    .groups = "drop"
  ) %>%
  print(n = 12)

cat("\n-- same, restricted to user-initiated sessions --\n")
sess %>%
  filter(impl_week <= 9, start_direction == "Incoming") %>%
  group_by(impl_week) %>%
  summarise(
    n_sessions = n(),
    avg_msgs = round(mean(msgs_per_session, na.rm = TRUE), 1),
    avg_length_min = round(mean(session_length, na.rm = TRUE), 1),
    avg_interaction_ratio = round(mean(interaction_ratio, na.rm = TRUE) * 100, 1),
    .groups = "drop"
  ) %>%
  print(n = 12)

cat("\n================ TMP-DN-13 : session initiation and dud/lively (C-21, C-22) ================\n")

init <- sess %>%
  mutate(user_started = start_direction == "Incoming")

cat("\noverall user-initiated share, to end of week 13:",
    round(mean(init$user_started[init$impl_week <= 13]) * 100, 1), "%\n")
cat("bot-started sessions to week 13:",
    sum(!init$user_started & init$impl_week <= 13), "of",
    sum(init$impl_week <= 13), "\n")
cat("overall user-initiated share, full series:",
    round(mean(init$user_started) * 100, 1), "%\n")

init %>%
  filter(impl_week <= 26) %>%
  group_by(impl_week) %>%
  summarise(pct_user_started = round(mean(user_started) * 100, 1), n = n(), .groups = "drop") %>%
  print(n = 30)

cat("\n-- dud (no user message) vs lively, by initiator, full series --\n")
init %>%
  mutate(dud = in_msgs_per_session == 0) %>%
  group_by(start_direction) %>%
  summarise(
    n = n(),
    pct_dud = round(mean(dud) * 100, 1),
    .groups = "drop"
  ) %>%
  print(width = Inf)

cat("\n================ TMP-DN-14 : reminder message performance (C-23) ================\n")

reminder_strings <- c(
  "Hi again",
  "I was having some technical issues",
  "Sorry, I missed your last message",
  "\U0001F440"
)

bot_started <- init %>%
  filter(start_direction == "Outgoing") %>%
  mutate(
    opener = case_when(
      str_detect(first_message_text, fixed("Hi again")) ~ "Hi again!",
      str_detect(first_message_text, fixed("technical issues")) ~ "Technical issues",
      str_detect(first_message_text, fixed("missed your last message")) ~ "Missed your message",
      str_detect(first_message_text, fixed("\U0001F440")) ~ "Eyes emoji",
      TRUE ~ "other"
    ),
    responded = in_msgs_per_session > 0,
    campaign_1500 = format(session_start, "%H") == "15"
  )

cat("\n-- to end of week 13 (published window) --\n")
bot_started %>%
  filter(impl_week <= 13) %>%
  group_by(opener) %>%
  summarise(
    sends = n(),
    pct_response = round(mean(responded) * 100, 1),
    avg_msgs = round(mean(msgs_per_session, na.rm = TRUE), 1),
    .groups = "drop"
  ) %>%
  arrange(desc(sends)) %>%
  print(n = 10)

cat("\n-- full series, all bot-started --\n")
bot_started %>%
  group_by(opener) %>%
  summarise(
    sends = n(),
    pct_response = round(mean(responded) * 100, 1),
    avg_msgs = round(mean(msgs_per_session, na.rm = TRUE), 1),
    .groups = "drop"
  ) %>%
  arrange(desc(sends)) %>%
  print(n = 10)

cat("\n-- full series, restricted to the 15:00 campaign hour (RM-1 guard) --\n")
bot_started %>%
  filter(campaign_1500) %>%
  group_by(opener) %>%
  summarise(
    sends = n(),
    pct_response = round(mean(responded) * 100, 1),
    avg_msgs = round(mean(msgs_per_session, na.rm = TRUE), 1),
    .groups = "drop"
  ) %>%
  arrange(desc(sends)) %>%
  print(n = 10)

cat("\n================ TMP-DN-18 : gap regression (C-41, C-42) ================\n")

gaps <- sess %>%
  arrange(contact_id, session_start) %>%
  group_by(contact_id) %>%
  mutate(
    session_number = row_number(),
    days_of_use = as.numeric(difftime(session_start, min(session_start), units = "days"))
  ) %>%
  ungroup() %>%
  filter(group == "Pilot", !is.na(time_since_prev_session), session_number > 1)

cat("n sessions in regression frame:", nrow(gaps), "\n")
cat("median / mean gap (raw units):",
    median(gaps$time_since_prev_session), mean(gaps$time_since_prev_session), "\n")

# time_since_prev_session is recorded in hours in the pipeline; convert to days
gap_model <- gaps %>%
  mutate(
    gap_days = time_since_prev_session / 24,
    power = as.integer(cluster_label == "Power users")
  )

fit <- lm(
  gap_days ~ power + session_number + days_of_use + impl_week,
  data = gap_model
)
print(summary(fit))

cat("\n-- return rhythm: median gap in days by cluster, pilot (C-42) --\n")
gap_model %>%
  group_by(cluster_label) %>%
  summarise(
    n = n(),
    median_gap_days = round(median(gap_days), 2),
    mean_gap_days = round(mean(gap_days), 2),
    .groups = "drop"
  ) %>%
  print(width = Inf)
