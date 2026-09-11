# Data-note refresh — message-level and survival reconstructions
# Manifest items C-01/03/05/12 (cumulative and weekly users), C-02/18/28/36
# (message volume), C-04/11 (median messages), C-08 (time of day),
# C-10/29/33 (survival), plus corrected units for C-41/42.
# Run from repo root with Rscript.

suppressMessages({
  library(data.table)
  library(tidyverse)
  library(survival)
})

msg <- fread(
  "data/nigeria/clean_message_data.csv",
  select = c("contact_id", "direction", "impl_week", "hour_num", "group",
             "cluster_label", "date"),
  showProgress = FALSE
) %>%
  as_tibble()

cat("messages on disk:", nrow(msg), "\n")
print(count(msg, direction))

cat("\n================ TMP-DN-01 : weekly and cumulative unique users ================\n")

weekly_users <- msg %>%
  group_by(impl_week) %>%
  summarise(active_users = n_distinct(contact_id), .groups = "drop")

cat("\n-- weekly unique users from message data, weeks 1-26 --\n")
weekly_users %>% filter(impl_week <= 26) %>% print(n = 30)

cat("\n-- cumulative unique users at selected week cut-offs --\n")
for (wk in c(8, 9, 10, 13, 15, 17, 24, 26)) {
  cat("to end of week", wk, ":", n_distinct(msg$contact_id[msg$impl_week <= wk]), "\n")
}

cat("\n-- weekly unique users by group, weeks 20-26 --\n")
msg %>%
  filter(impl_week %in% 20:26) %>%
  group_by(impl_week, group) %>%
  summarise(active_users = n_distinct(contact_id), .groups = "drop") %>%
  pivot_wider(names_from = group, values_from = active_users) %>%
  print(n = 10)

cat("\n-- pilot weekly actives by cluster label, weeks 14-26 --\n")
msg %>%
  filter(group == "Pilot", impl_week %in% 14:26) %>%
  group_by(impl_week, cluster_label) %>%
  summarise(active_users = n_distinct(contact_id), .groups = "drop") %>%
  pivot_wider(names_from = cluster_label, values_from = active_users) %>%
  print(n = 20)

cat("\n================ TMP-DN-02 : weekly message volume by direction ================\n")

msg %>%
  filter(impl_week <= 26) %>%
  count(impl_week, direction) %>%
  pivot_wider(names_from = direction, values_from = n) %>%
  print(n = 30)

cat("\n================ TMP-DN-09 : median messages per user (C-04, C-11) ================\n")

for (wk in c(8, 9)) {
  tot <- msg %>%
    filter(impl_week <= wk) %>%
    count(contact_id)
  cat("to end of week", wk, ": n users", nrow(tot),
      "| median total messages", median(tot$n), "\n")
}

tot_all <- count(msg, contact_id)
cat("full series: n users", nrow(tot_all), "| median total messages", median(tot_all$n), "\n")

cat("\n================ TMP-DN-06 : time of day (C-08) ================\n")

tod_published_window <- msg %>%
  filter(impl_week %in% 4:9) %>%
  count(hour_num) %>%
  mutate(pct = round(n / sum(n) * 100, 1))

cat("\n-- weeks 4-9 (published window), share of messages by Lagos hour --\n")
print(tod_published_window, n = 24)

cat("\n-- full series, share of messages by hour --\n")
msg %>%
  count(hour_num) %>%
  mutate(pct = round(n / sum(n) * 100, 1)) %>%
  print(n = 24)

cat("\n-- full series, incoming (user-sent) messages only --\n")
msg %>%
  filter(direction == "Incoming") %>%
  count(hour_num) %>%
  mutate(pct = round(n / sum(n) * 100, 1)) %>%
  arrange(desc(n)) %>%
  head(6) %>%
  print()

rm(msg); gc(verbose = FALSE)

cat("\n================ TMP-DN-08 : survival (C-10, C-29, C-33) ================\n")

long <- fread(
  "data/nigeria/session_data_long.csv",
  select = c("contact_id", "group", "session_start", "gap_secs", "churned",
             "reactivated"),
  showProgress = FALSE
) %>%
  as_tibble()

cat("session_data_long rows:", nrow(long), "\n")
print(count(long, churned))

# time to first churn, in days since first session, per contact
first_churn <- long %>%
  arrange(contact_id, session_start) %>%
  group_by(contact_id, group) %>%
  summarise(
    first_session = min(session_start),
    last_session = max(session_start),
    churn_time = suppressWarnings(min(session_start[churned == 1])),
    .groups = "drop"
  ) %>%
  mutate(
    event = is.finite(churn_time),
    time_days = if_else(
      event,
      as.numeric(difftime(churn_time, first_session, units = "days")),
      as.numeric(difftime(last_session, first_session, units = "days"))
    )
  ) %>%
  filter(time_days >= 0)

cat("contacts in survival frame:", nrow(first_churn),
    "| events:", sum(first_churn$event), "\n")

km <- survfit(Surv(time_days, event) ~ 1, data = first_churn)
cat("\n-- overall KM survival at selected day marks --\n")
print(summary(km, times = c(7, 14, 21, 30, 60, 70, 90, 120)))

km_pilot <- survfit(Surv(time_days, event) ~ 1,
                    data = filter(first_churn, group == "Pilot"))
cat("\n-- pilot-only KM at selected day marks --\n")
print(summary(km_pilot, times = c(7, 14, 30, 60, 70, 90)))

cat("\n================ TMP-DN-18 corrected units : gap regression ================\n")

sess <- fread(
  "data/nigeria/session_data.csv",
  select = c("contact_id", "group", "session_start", "impl_week",
             "time_since_prev_session", "cluster_label"),
  showProgress = FALSE
) %>%
  as_tibble()

gaps <- sess %>%
  arrange(contact_id, session_start) %>%
  group_by(contact_id) %>%
  mutate(
    session_number = row_number(),
    days_of_use = as.numeric(difftime(session_start, min(session_start), units = "days"))
  ) %>%
  ungroup() %>%
  filter(group == "Pilot", !is.na(time_since_prev_session), session_number > 1) %>%
  mutate(
    gap_days = time_since_prev_session / 86400,
    power = as.integer(cluster_label == "Power users")
  )

fit <- lm(gap_days ~ power + session_number + days_of_use + impl_week, data = gaps)
print(summary(fit))

cat("\ncoefficients translated:\n")
co <- coef(fit)
cat("base case (occasional, first gap, week 1):", round(co[1], 2), "days\n")
cat("power user:", round(co["power"], 2), "days\n")
cat("per additional session:", round(co["session_number"] * 24, 2), "hours\n")
cat("per day of total use:", round(co["days_of_use"] * 24 * 60, 1), "minutes\n")
cat("per implementation week:", round(co["impl_week"] * 24, 2), "hours\n")

cat("\n-- return rhythm, median gap in days by cluster (pilot) --\n")
gaps %>%
  group_by(cluster_label) %>%
  summarise(
    n = n(),
    median_gap_days = round(median(gap_days), 2),
    mean_gap_days = round(mean(gap_days), 2),
    .groups = "drop"
  ) %>%
  print(width = Inf)
