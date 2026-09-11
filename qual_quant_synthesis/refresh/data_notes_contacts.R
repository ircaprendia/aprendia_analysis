# Data-note refresh — contact-level reconstructions
# Phase 2, batch: data note reconstruction. Manifest items C-09, C-13, C-16,
# C-26, C-27, C-37, C-38.
# Run from repo root with Rscript.

suppressMessages(library(tidyverse))

contacts <- read_csv(
  "data/nigeria/contacts_data.csv",
  show_col_types = FALSE
)

cat("\n================ TMP-DN-10 : cluster profile (C-13) ================\n")

# published: k-means k=2 on week-1-10 pilot data; cluster one n=121, 389 msgs,
# 28.6 sessions; cluster two n=447, 72 msgs, 6.6 sessions.
# Current labels are from the full-history clustering recipe, not a re-fit on
# the first ten weeks, so this is a description of the current label set only.
contacts %>%
  group_by(cluster_label) %>%
  summarise(
    n = n(),
    mean_msgs = mean(num_messages),
    mean_sessions = mean(num_sessions),
    mean_emojis = mean(avg_emojis, na.rm = TRUE),
    mean_interaction_ratio = mean(interaction_ratio, na.rm = TRUE),
    mean_select_course = mean(select_course, na.rm = TRUE),
    mean_select_question = mean(select_question, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  print(width = Inf)

# same, restricted to the pilot cohort so the population matches the published one
cat("\n-- pilot only --\n")
contacts %>%
  filter(group == "Pilot") %>%
  group_by(cluster_label) %>%
  summarise(
    n = n(),
    mean_msgs = mean(num_messages),
    mean_sessions = mean(num_sessions),
    .groups = "drop"
  ) %>%
  print(width = Inf)

# how many pilot contacts sent 10 or fewer messages (published: 101 of 568)
cat("\npilot contacts with <=10 messages:",
    sum(contacts$group == "Pilot" & contacts$num_messages <= 10), "of",
    sum(contacts$group == "Pilot"), "\n")

cat("\n================ TMP-DN-12 : module-start funnel (C-16, C-27) ================\n")

module_cols <- contacts %>%
  select(contact_id, group, cluster_label, matches("^(classroom|maths|reading)_mod[0-9]_start$"))

# total starts by course and module number, pilot only (published population)
module_long <- module_cols %>%
  pivot_longer(
    cols = -c(contact_id, group, cluster_label),
    names_to = "flag",
    values_to = "starts"
  ) %>%
  mutate(
    course = str_extract(flag, "^[a-z]+"),
    module = as.integer(str_extract(flag, "(?<=mod)[0-9]"))
  )

cat("\n-- total module STARTS by course and module, pilot only (C-27 spec) --\n")
module_long %>%
  filter(group == "Pilot") %>%
  group_by(course, module) %>%
  summarise(starts = sum(starts), .groups = "drop") %>%
  pivot_wider(names_from = module, values_from = starts, names_prefix = "mod") %>%
  print(width = Inf)

cat("\n-- total module STARTS by course and module, all contacts --\n")
module_long %>%
  group_by(course, module) %>%
  summarise(starts = sum(starts), .groups = "drop") %>%
  pivot_wider(names_from = module, values_from = starts, names_prefix = "mod") %>%
  print(width = Inf)

cat("\n-- mod2 as share of mod1 starts, pilot / all --\n")
module_long %>%
  group_by(pilot = group == "Pilot", module) %>%
  summarise(starts = sum(starts), .groups = "drop") %>%
  group_by(pilot) %>%
  mutate(share_of_mod1 = starts / starts[module == 1]) %>%
  print(n = 20)

cat("\n-- module starts by CLUSTER, pilot only (C-16 spec) --\n")
module_long %>%
  filter(group == "Pilot") %>%
  group_by(cluster_label, module) %>%
  summarise(starts = sum(starts), .groups = "drop") %>%
  pivot_wider(names_from = module, values_from = starts, names_prefix = "mod") %>%
  print(width = Inf)

cat("\n================ TMP-DN-15 : cohort x cluster (C-26) ================\n")

# cohort defined on start_week: 1 = wks 1-3, 2 = wks 4-6, 3 = wks 7-9, 4 = wk 10+
cohort_tab <- contacts %>%
  filter(group == "Pilot") %>%
  mutate(
    cohort = case_when(
      start_week <= 3 ~ "Cohort 1 (wks 1-3)",
      start_week <= 6 ~ "Cohort 2 (wks 4-6)",
      start_week <= 9 ~ "Cohort 3 (wks 7-9)",
      TRUE ~ "Cohort 4 (wk 10+)"
    )
  )

cohort_tab %>%
  count(cohort, cluster_label) %>%
  pivot_wider(names_from = cluster_label, values_from = n, values_fill = 0) %>%
  mutate(total = `Occasional users` + `Power users`) %>%
  print(width = Inf)

cat("\ncohort 1 share of all pilot contacts:",
    round(mean(cohort_tab$start_week <= 3) * 100, 1), "%\n")
cat("cohort 1 share of pilot power users:",
    round(mean(cohort_tab$start_week[cohort_tab$cluster_label == "Power users"] <= 3) * 100, 1), "%\n")

cat("\n================ TMP-DN-17 : pilot vs scale-up (C-37, C-38) ================\n")

contacts %>%
  group_by(group) %>%
  summarise(
    n = n(),
    mean_week_one_msgs = mean(week_one_message_count, na.rm = TRUE),
    median_week_one_msgs = median(week_one_message_count, na.rm = TRUE),
    pct_female_flag = mean(female == 1) * 100,
    n_200plus = sum(num_messages >= 200),
    pct_200plus = mean(num_messages >= 200) * 100,
    pct_power = mean(cluster_label == "Power users") * 100,
    .groups = "drop"
  ) %>%
  print(width = Inf)

# scale-up subset matching the published week-24 population (start_week <= 24)
cat("\n-- scale-up contacts whose start_week <= 24, to approximate the Jan 2026 population --\n")
contacts %>%
  filter(group == "Scale-up", start_week <= 24) %>%
  summarise(
    n = n(),
    mean_week_one_msgs = mean(week_one_message_count, na.rm = TRUE),
    pct_female_flag = mean(female == 1) * 100,
    n_200plus = sum(num_messages >= 200)
  ) %>%
  print(width = Inf)

cat("\n================ TMP-DN-07 : churn and reactivation counts (C-09) ================\n")

contacts %>%
  mutate(
    churn_band = case_when(
      churn_count == 0 ~ "never churned",
      churn_count == 1 ~ "churned once",
      TRUE ~ "churned more than once"
    )
  ) %>%
  group_by(group, churn_band) %>%
  summarise(n = n(), .groups = "drop") %>%
  group_by(group) %>%
  mutate(pct = round(n / sum(n) * 100, 1)) %>%
  print(n = 20)

cat("\ncontacts reactivating at least once, by group:\n")
contacts %>%
  group_by(group) %>%
  summarise(
    n = n(),
    ever_reactivated = sum(reactivate_count > 0),
    pct = round(mean(reactivate_count > 0) * 100, 1),
    .groups = "drop"
  ) %>%
  print(width = Inf)

cat("\nmedian total messages, all contacts:", median(contacts$num_messages),
    "| pilot:", median(contacts$num_messages[contacts$group == "Pilot"]), "\n")
