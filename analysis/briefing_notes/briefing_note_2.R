# Briefing Note: Session Pattern Analysis
# Data note on how teachers use aprendIA across the pilot period
#
# Outputs:
# 1. Bubble chart: Session types over time
# 2. Content gap analysis: Teacher demand vs module supply
# 3. Key statistics for narrative

library(tidyverse)
library(viridis)
library(scales)

#### CONFIGURATION ####
OUTPUT_DIR <- "../../output/briefing_notes"
if (!dir.exists(OUTPUT_DIR)) {
  dir.create(OUTPUT_DIR, recursive = TRUE)
}

NOTE_DATE <- Sys.Date()

#### LOAD OR CREATE CLASSIFICATIONS ####
cat("\n=== Loading Session Classifications ===\n")

cat("Classifying session_data...\n")
cat("Loading session_classifier.R...\n")
source("functions/session_classifier.R")  # Try from project root

classified_full2 <- classify_all_sessions(session_data)
cat("Classified:", format(nrow(classified_full), big.mark = ","), "sessions\n\n")

cat("Date range:", min(classified_full$session_start, na.rm = TRUE), "to",
    max(classified_full$session_start, na.rm = TRUE), "\n")
cat("Weeks:", min(classified_full$impl_week), "-", max(classified_full$impl_week), "\n\n")

#### KEY STATISTICS FOR NARRATIVE ####
cat("=== Generating Key Statistics ===\n\n")

# Overall distribution
overall_stats <- classified_full %>%
  count(session_type, sort = TRUE) %>%
  mutate(
    percentage = round(n / sum(n) * 100, 1),
    n = format(n, big.mark = ",")
  )

cat("SESSION TYPE DISTRIBUTION:\n")
print(overall_stats, n = Inf)

# Substantive engagement
substantive_types <- c("Module progression", "Question asking", "Quick question", 
                       "Lesson/Content request", "Quiz/Assessment", "Strategy/Domain work")
substantive_pct <- classified_full %>%
  summarise(pct = round(sum(session_type %in% substantive_types) / n() * 100, 1)) %>%
  pull(pct)

cat("\n\nKEY METRICS:\n")
cat("Substantive engagement:", substantive_pct, "%\n")
cat("  (Modules + Questions + Content requests + Assessments)\n")

# Module engagement specifically
module_stats <- classified_full %>%
  filter(session_type == "Module progression") %>%
  summarise(
    total = n(),
    pct = round(n() / nrow(classified_full) * 100, 1),
    avg_msgs = round(mean(msgs_per_session), 1)
  )

cat("Module progression:", module_stats$pct, "% (", format(module_stats$total, big.mark=","), 
    " sessions, avg ", module_stats$avg_msgs, " messages)\n", sep = "")

# Engagement levels
deep_pct <- classified_full %>%
  summarise(pct = round(sum(engagement_level == "Deep") / n() * 100, 1)) %>%
  pull(pct)

cat("Deep engagement (>30 msgs):", deep_pct, "%\n\n")

#### VISUALIZATION 1: SESSION TYPES OVER TIME (BUBBLE CHART) ####
cat("=== Creating Bubble Chart ===\n")

# Prepare data
session_evolution <- classified_full2 %>%
  filter(cluster_label == "Power users") %>%
  count(message_week, session_type) %>%
  group_by(message_week) %>%
  mutate(
    pct = n / sum(n) * 100,
    week_total = sum(n)
  ) %>%
  ungroup() %>%
  group_by(session_type) %>%
  mutate(order_number = sum(n)) %>%
  ungroup()

# Create bubble chart
bubble_plot <- session_evolution %>%
  ggplot(aes(
    x = factor(message_week), y = fct_reorder(session_type, order_number), 
    size = n, colour = session_type)) +
  geom_point(alpha = 0.7) +
  scale_x_discrete(
    breaks = c(0, 5, 10, 15, 20, 25, 30),
    expand = expansion(mult = c(0.05, 0.05))
  ) +
  scale_colour_discrete(palette = green_ramp(11)) +
  labs(
    x = NULL,
    y = NULL
  ) +
  theme_minimal() +
  theme(
    plot.background = element_rect(fill = "grey97", colour = NA),
    panel.grid.minor = element_blank(),
    panel.grid.major = element_line(colour = "grey90", linewidth = 0.4),
    axis.title.y = element_text(family = "Inter", size = 15, margin = margin(r = 12)),
    axis.title.x = element_text(family = "Inter", size = 15, margin = margin(t = 12)),
    axis.text.y = element_text(family = "Inter", size = 11),
    axis.text.x = element_text(family = "Roboto Mono", size = 11),
    strip.text = element_text(family = "Inter", size = 14, face = "bold"),
    legend.position = "none"
  )

ggsave(paste0(OUTPUT_DIR, "/session_types_over_time.png"), 
       bubble_plot, width = 12, height = 7, dpi = 300)

cat("✓ Saved: session_types_over_time.png\n\n")

print(bubble_plot)

classified_full2 %>%
  filter(message_day <= 65) %>%
  group_by(cluster_label) %>%
  mutate(group_users = n_distinct(contact_id)) %>%
  ungroup() %>%
  group_by(session_type, cluster_label) %>%
  summarise(
    sessions = n(),
    group_users = max(group_users),
    .groups = "drop"
  ) %>%
  mutate(sessions_per_user = sessions / group_users) %>%
  select(-c(sessions, group_users)) %>%
  group_by(session_type) %>%
  mutate(order_factor = max(sessions_per_user)) %>%
  ungroup() %>%
  ggplot(aes(
    x = fct_reorder(session_type, order_factor),
    y = sessions_per_user,
    fill = cluster_label
  )) +
  geom_col() +
  coord_flip() +
  facet_grid(cols = vars(cluster_label), scales = "free_x") +
  labs(y = "Avg sessions per user") +
  scale_fill_discrete(palette = green_ramp(2)) +
  dash_theme(base_size = 12) +
  theme(
    axis.title.y = element_blank(),
    axis.text.y = element_text(family = "Inter", size = 10),
    legend.position = "none"
  )

#### VISUALIZATION 2: CONTENT GAP ANALYSIS ####
cat("=== Analyzing Content Gaps ===\n")

# What teachers are asking about (demand)
question_demand <- classified_full %>%
  filter(session_type %in% c("Question asking", "Quick question")) %>%
  filter(!is.na(subtype), subtype != "General question") %>%
  count(subtype, name = "question_count") %>%
  mutate(demand_pct = question_count / sum(question_count) * 100)

cat("\nQuestion topics (demand):\n")
print(question_demand %>% mutate(demand_pct = round(demand_pct, 1)))

# What modules cover (supply)
module_supply <- classified_full %>%
  filter(session_type == "Module progression") %>%
  mutate(
    course = case_when(
      str_detect(subtype, "Reading") ~ "Reading instruction",
      str_detect(subtype, "Maths") ~ "Maths instruction",
      str_detect(subtype, "Classroom") ~ "Classroom management",
      TRUE ~ NA_character_
    )
  ) %>%
  filter(!is.na(course)) %>%
  count(course, name = "module_count") %>%
  mutate(supply_pct = module_count / sum(module_count) * 100)

cat("\nModule topics (supply):\n")
print(module_supply %>% mutate(supply_pct = round(supply_pct, 1)))

# Map question subtypes to course areas
topic_mapping <- tribble(
  ~subtype, ~course,
  "Classroom management", "Classroom management",
  "Reading instruction", "Reading instruction",
  "Maths instruction", "Maths instruction",
  "Curriculum/planning", "Curriculum/planning",
  "Student support", "Student support"
)

# Compare demand vs supply
gap_analysis <- question_demand %>%
  left_join(topic_mapping, by = "subtype") %>%
  filter(!is.na(course)) %>%
  left_join(module_supply, by = "course") %>%
  mutate(
    supply_pct = replace_na(supply_pct, 0),
    gap = demand_pct - supply_pct
  ) %>%
  arrange(desc(gap))

cat("\n\nCONTENT GAP ANALYSIS (Demand vs Supply):\n")
print(gap_analysis %>% 
        mutate(across(c(demand_pct, supply_pct, gap), ~round(., 1))) %>%
        select(topic = course, demand_pct, supply_pct, gap))

# Visualize gaps
gap_plot <- gap_analysis %>%
  select(topic = course, Demand = demand_pct, Supply = supply_pct) %>%
  pivot_longer(cols = c(Demand, Supply), names_to = "type", values_to = "percentage") %>%
  ggplot(aes(x = percentage, y = fct_reorder(topic, percentage), fill = type)) +
  geom_col(position = "dodge", alpha = 0.8) +
  scale_fill_manual(values = c("Demand" = "#E63946", "Supply" = "#457B9D")) +
  labs(
    title = "Teacher needs vs module coverage",
    subtitle = "Demand (question topics) compared to supply (module content)",
    x = "% of sessions",
    y = NULL,
    fill = NULL
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(size = 14, face = "bold"),
    legend.position = "top"
  )

ggsave(paste0(OUTPUT_DIR, "/content_gap_analysis.png"), 
       gap_plot, width = 10, height = 6, dpi = 300)

cat("\n✓ Saved: content_gap_analysis.png\n")

print(gap_plot)

#### ACTIONABLE INSIGHT: EARLY SESSION PATTERNS ####
cat("\n\n=== Analyzing Early Engagement Patterns ===\n")

# What do users do in their first 3 sessions?
early_patterns <- classified_full %>%
  arrange(contact_id, session_start) %>%
  group_by(contact_id) %>%
  slice_head(n = 3) %>%
  summarise(
    first_session_type = first(session_type),
    had_onboarding = any(session_type == "User onboarding"),
    selected_course = any(session_type == "Course selection"),
    started_module = any(session_type == "Module progression"),
    asked_question = any(session_type %in% c("Question asking", "Quick question")),
    only_micro = all(session_type == "Micro-session"),
    avg_msgs_first_3 = mean(msgs_per_session),
    .groups = "drop"
  )

# Outcome: Are they still active?
# Using week of last session as proxy for retention
user_outcomes <- classified_full %>%
  group_by(contact_id) %>%
  summarise(
    last_week = max(impl_week),
    total_sessions = n(),
    completed_module = any(str_detect(all_messages, "completed|congratulations|you've finished")),
    .groups = "drop"
  ) %>%
  mutate(
    still_active = last_week >= (max(classified_full$impl_week) - 2)  # Active in last 2 weeks
  )

# Combine
prediction_data <- early_patterns %>%
  left_join(user_outcomes, by = "contact_id")

# Analyze by first session type
first_session_outcomes <- prediction_data %>%
  group_by(first_session_type) %>%
  summarise(
    users = n(),
    pct_still_active = round(mean(still_active, na.rm = TRUE) * 100, 1),
    pct_completed = round(mean(completed_module, na.rm = TRUE) * 100, 1),
    avg_total_sessions = round(mean(total_sessions), 1)
  ) %>%
  filter(users >= 10) %>%  # Only types with sufficient sample
  arrange(desc(pct_still_active))

cat("\nRETENTION BY FIRST SESSION TYPE:\n")
print(first_session_outcomes)

# Micro-session only pattern
micro_only_outcomes <- prediction_data %>%
  group_by(only_micro) %>%
  summarise(
    users = n(),
    pct_still_active = round(mean(still_active, na.rm = TRUE) * 100, 1),
    avg_total_sessions = round(mean(total_sessions), 1)
  )

cat("\n\nMICRO-SESSION ONLY (first 3 sessions):\n")
print(micro_only_outcomes)

# Module starters
module_start_outcomes <- prediction_data %>%
  group_by(started_module) %>%
  summarise(
    users = n(),
    pct_still_active = round(mean(still_active, na.rm = TRUE) * 100, 1),
    pct_completed = round(mean(completed_module, na.rm = TRUE) * 100, 1)
  )

cat("\n\nSTARTED MODULE IN FIRST 3 SESSIONS:\n")
print(module_start_outcomes)

#### SAVE KEY FINDINGS ####
cat("\n\n=== Saving Key Findings for Briefing Note ===\n\n")

# Create summary for narrative
key_findings <- list(
  total_sessions = format(nrow(classified_full), big.mark = ","),
  total_users = format(n_distinct(classified_full$contact_id), big.mark = ","),
  substantive_pct = substantive_pct,
  module_pct = module_stats$pct,
  top_session_type = overall_stats$session_type[1],
  top_session_pct = overall_stats$percentage[1],
  content_gaps = gap_analysis %>% 
    select(topic = course, gap) %>%
    mutate(gap = round(gap, 1)),
  retention_by_first_type = first_session_outcomes,
  micro_only_churn = micro_only_outcomes %>% 
    filter(only_micro == TRUE) %>% 
    pull(pct_still_active)
)

# Save as text summary
sink(paste0(OUTPUT_DIR, "/key_findings_", NOTE_DATE, ".txt"))
cat("KEY FINDINGS FOR BRIEFING NOTE\n")
cat("Generated:", as.character(NOTE_DATE), "\n\n")
cat("=== OVERVIEW ===\n")
cat("Total sessions analyzed:", key_findings$total_sessions, "\n")
cat("Unique teachers:", key_findings$total_users, "\n")
cat("Substantive engagement:", key_findings$substantive_pct, "%\n")
cat("Module progression sessions:", key_findings$module_pct, "%\n\n")

cat("=== CONTENT GAPS ===\n")
cat("Teacher demand vs module supply:\n")
print(key_findings$content_gaps)

cat("\n=== EARLY ENGAGEMENT PATTERNS ===\n")
cat("Users with only micro-sessions in first 3 sessions:\n")
cat("  Retention rate:", key_findings$micro_only_churn, "%\n\n")

cat("Retention by first session type:\n")
print(key_findings$retention_by_first_type)

sink()

cat("✓ Saved: key_findings_", NOTE_DATE, ".txt\n", sep = "")

# Also save data tables as CSVs
write_csv(overall_stats, paste0(OUTPUT_DIR, "/session_distribution.csv"))
write_csv(gap_analysis, paste0(OUTPUT_DIR, "/content_gaps.csv"))
write_csv(first_session_outcomes, paste0(OUTPUT_DIR, "/retention_by_first_session.csv"))

cat("✓ Saved data tables to:", OUTPUT_DIR, "\n\n")

#### SUMMARY FOR BRIEFING ####
cat("\n", rep("=", 80), "\n", sep = "")
cat("BRIEFING NOTE NARRATIVE ELEMENTS\n")
cat(rep("=", 80), "\n\n", sep = "")

cat("HEADLINE FINDING:\n")
cat("Over", key_findings$total_sessions, "sessions,", key_findings$total_users, 
    "teachers used aprendIA primarily for\n")
cat("structured learning (", key_findings$module_pct, "% module sessions) and seeking teaching support\n", sep = "")
cat("(", round(overall_stats %>% filter(session_type %in% c("Question asking", "Quick question")) %>% 
                 pull(percentage) %>% as.numeric() %>% sum(), 1), 
    "% question sessions).\n\n", sep = "")

cat("CONTENT MISMATCH:\n")
biggest_gap <- gap_analysis %>% slice_max(gap, n = 1)
cat("Teachers ask", round(biggest_gap$demand_pct, 1), "% of questions about", 
    biggest_gap$course, "\n")
cat("but only", round(biggest_gap$supply_pct, 1), "% of module sessions cover this topic.\n")
cat("Recommendation: Expand", biggest_gap$course, "module content.\n\n")

cat("EARLY ENGAGEMENT SIGNAL:\n")
best_starter <- first_session_outcomes %>% slice_max(pct_still_active, n = 1)
cat("Users whose first session is '", best_starter$first_session_type, "' have ", 
    best_starter$pct_still_active, "% retention.\n", sep = "")
worst_starter <- first_session_outcomes %>% slice_min(pct_still_active, n = 1)
cat("Users starting with '", worst_starter$first_session_type, "' have only ", 
    worst_starter$pct_still_active, "% retention.\n", sep = "")
cat("Recommendation: Encourage", best_starter$first_session_type, "as entry point.\n\n")

cat(rep("=", 80), "\n\n", sep = "")

cat("FILES READY FOR BRIEFING NOTE:\n")
cat("  • session_types_over_time.png - Temporal evolution bubble chart\n")
cat("  • content_gap_analysis.png - Demand vs supply comparison\n")
cat("  • key_findings_", NOTE_DATE, ".txt - Statistics for narrative\n", sep = "")
cat("  • session_distribution.csv - Full distribution table\n")
cat("  • content_gaps.csv - Gap analysis data\n")
cat("  • retention_by_first_session.csv - Retention data\n\n")

cat("All files saved to:", OUTPUT_DIR, "\n\n")
cat("Briefing note analysis complete!\n\n")