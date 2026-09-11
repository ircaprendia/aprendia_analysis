# Dating the bot generation cutover from event first-appearance, not from text markers.
#
# The marker route is unusable: QF-003 is provisional because old-script events ROSE
# (148 -> 380) across the assumed 1 May cutover, which a genuine generation change cannot
# produce. So the markers do not separate the scripts.
#
# This uses a harder signal. New-generation-only features have first-appearance dates, and
# a date is a fact rather than a classification. Read-only.

suppressPackageStartupMessages({
  library(tidyverse)
})

es <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE) %>%
  mutate(event_date = as.Date(event_date)) %>%
  filter(!is.na(event_date))

cat("event_schema:", nrow(es), "rows |",
    format(min(es$event_date)), "to", format(max(es$event_date)), "\n\n")

# the four new-generation features, plus two old-generation baselines for contrast
new_features <- c("toolkit_content_delivered", "challenge_delivered",
                  "energizer_delivered", "wellbeing_moment_delivered")
baseline <- c("course_start", "quiz_interaction")

cat("=== First appearance and ramp, new-generation features ===\n")
es %>%
  filter(event_type %in% new_features) %>%
  group_by(event_type) %>%
  summarise(
    n = n(),
    first_seen = min(event_date),
    # first week in which the type reaches >=5 events: first appearance can be a stray
    .groups = "drop"
  ) %>%
  arrange(first_seen) %>%
  print()

cat("\n=== Weekly volume, new-generation features (first 16 non-zero weeks) ===\n")
es %>%
  filter(event_type %in% new_features) %>%
  mutate(week = floor_date(event_date, "week", week_start = 1)) %>%
  count(week, event_type) %>%
  pivot_wider(names_from = event_type, values_from = n, values_fill = 0) %>%
  arrange(week) %>%
  head(16) %>%
  print(n = 16)

cat("\n=== Sustained onset: first week each type reaches >=5, and >=20 ===\n")
es %>%
  filter(event_type %in% new_features) %>%
  mutate(week = floor_date(event_date, "week", week_start = 1)) %>%
  count(week, event_type) %>%
  group_by(event_type) %>%
  summarise(
    first_any = min(week),
    first_wk_5plus = suppressWarnings(min(week[n >= 5])),
    first_wk_20plus = suppressWarnings(min(week[n >= 20])),
    .groups = "drop"
  ) %>%
  arrange(first_any) %>%
  print()

cat("\n=== Baseline old-generation types, for contrast (weekly, Mar-Jun 2026) ===\n")
es %>%
  filter(event_type %in% baseline,
         event_date >= as.Date("2026-03-01"), event_date <= as.Date("2026-06-30")) %>%
  mutate(week = floor_date(event_date, "week", week_start = 1)) %>%
  count(week, event_type) %>%
  pivot_wider(names_from = event_type, values_from = n, values_fill = 0) %>%
  arrange(week) %>%
  print(n = 20)
