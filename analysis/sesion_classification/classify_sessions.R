
library(tidyverse)

source("functions/session_classifier_v2.1.R")

# Run algorithmic classification functione
classified_sessions <- classify_all_sessions(session_data)

# Generate stratified sample for validation
# Define error-prone types
strategic_sample <- classified_sessions %>%
  mutate(
    # Weight by likelihood of misclassification
    sampling_weight = case_when(
      session_type == "General engagement" ~ 3,  # Catch-all, likely mixed
      session_type == "Question asking" ~ 2,  # Uses first_user_messages
      session_type == "Lesson/Content request" ~ 2,  # Uses first_user_messages
      session_type == "Prayer/Religious request" ~ 3,  # We tightened pattern
      session_type == "User onboarding" ~ 2,  # New detection method
      session_type == "Module progression" ~ 1.5,  # Now includes strategies/quizzes
      TRUE ~ 1  # Normal sampling for others
    )
  ) %>%
  slice_sample(n = 1000, weight_by = sampling_weight)

# Check what you got
strategic_sample %>% count(session_type, sort = TRUE)

# Create clean sample for Claude
claude_validation <- strategic_sample %>%
#  mutate(
#    all_messages_truncated = if_else(
#      str_length(all_messages) > 5000,
#      paste0(str_sub(all_messages, 1, 5000), "... [truncated]"),
#      all_messages
#    )
#  ) %>%
  select(
    session_id, 
    r_function_type = session_type,
    r_function_subtype = subtype,
    msgs_per_session, in_msgs_per_session,
    start_direction, first_message_text, all_messages
  )

write_csv(claude_validation, "claude_validation_1000.csv")

################################################################################
# PART 2: QUICK ANALYSES FOR FLIGHT
################################################################################

#### Analysis 1: Session Types Over Time (Bubble Chart) ####

plot_session_evolution <- function(classified_df) {
  
  session_evolution <- classified_df %>%
    count(impl_week, session_type) %>%
    group_by(impl_week) %>%
    mutate(pct = n / sum(n) * 100)
  
  p <- ggplot(session_evolution, 
              aes(x = impl_week, y = fct_rev(session_type), size = pct, color = pct)) +
    geom_point(alpha = 0.7) +
    scale_size_continuous(range = c(2, 20), name = "% of week") +
    scale_color_viridis_c(option = "plasma", name = "% of week") +
    labs(
      title = "How teachers use aprendIA over time",
      x = "Implementation week",
      y = NULL
    ) +
    theme_minimal() +
    theme(legend.position = "right")
  
  return(p)
}

#### Analysis 2: Common Session Sequences ####

# Top sequences (first 3 sessions)
analyze_sequences_simple <- function(classified_df) {
  
  sequences <- classified_df %>%
    arrange(contact_id, session_start) %>%
    group_by(contact_id) %>%
    slice_head(n = 3) %>%
    summarise(
      n_sessions = n(),
      sequence = paste(session_type, collapse = " → "),
      .groups = "drop"
    )
  
  # Overall top sequences
  top_sequences <- sequences %>%
    count(sequence, sort = TRUE) %>%
    mutate(pct = round(n / sum(n) * 100, 2))
  
  return(top_sequences)
}

# By user cluster (if available)
analyze_sequences_by_cluster <- function(classified_df, user_clusters_df) {
  
  sequences <- classified_df %>%
    arrange(contact_id, session_start) %>%
    group_by(contact_id) %>%
    slice_head(n = 3) %>%
    summarise(
      sequence = paste(session_type, collapse = " → "),
      .groups = "drop"
    ) %>%
    left_join(user_clusters_df, by = "contact_id")
  
  # Top sequences by cluster
  by_cluster <- sequences %>%
    count(cluster, sequence, sort = TRUE) %>%
    group_by(cluster) %>%
    mutate(pct = round(n / sum(n) * 100, 1)) %>%
    slice_head(n = 10)
  
  return(by_cluster)
}

# Full user journey (all sessions, not just first 3)
analyze_full_journeys <- function(classified_df) {
  
  # Create full sequence string for each user
  full_journeys <- classified_df %>%
    arrange(contact_id, session_start) %>%
    group_by(contact_id) %>%
    summarise(
      total_sessions = n(),
      full_sequence = paste(session_type, collapse = " → "),
      .groups = "drop"
    )
  
  # For users with 5-10 sessions (not too short, not too long)
  medium_journeys <- full_journeys %>%
    filter(total_sessions >= 5, total_sessions <= 10) %>%
    count(full_sequence, sort = TRUE) %>%
    head(20)
  
  return(medium_journeys)
}

# Transition matrix (what typically follows what)
analyze_transitions <- function(classified_df) {
  
  transitions <- classified_df %>%
    arrange(contact_id, session_start) %>%
    group_by(contact_id) %>%
    mutate(next_type = lead(session_type)) %>%
    ungroup() %>%
    filter(!is.na(next_type))
  
  # Overall transition matrix
  transition_matrix <- transitions %>%
    count(session_type, next_type) %>%
    group_by(session_type) %>%
    mutate(pct = round(n / sum(n) * 100, 1)) %>%
    arrange(session_type, desc(n))
  
  return(transition_matrix)
}

# What follows specific types?
what_follows <- function(classified_df, type_name) {
  
  classified_df %>%
    arrange(contact_id, session_start) %>%
    group_by(contact_id) %>%
    mutate(next_type = lead(session_type)) %>%
    ungroup() %>%
    filter(session_type == type_name, !is.na(next_type)) %>%
    count(next_type, sort = TRUE) %>%
    mutate(pct = round(n / sum(n) * 100, 1))
}

#### Analysis 3: Entry Point Outcomes ####

analyze_entry_points <- function(classified_df) {
  
  # First session type for each user
  first_sessions <- classified_df %>%
    filter(session_id == 1) %>%
    select(contact_id, first_type = session_type)
  
  # Outcomes
  user_outcomes <- classified_df %>%
    group_by(contact_id) %>%
    summarise(
      total_sessions = n(),
      last_week = max(impl_week),
      started_module = any(session_type == "Module progression"),
      completed_quiz = any(completed_quiz),
      .groups = "drop"
    )
  
  # Combine
  entry_analysis <- first_sessions %>%
    left_join(user_outcomes, by = "contact_id") %>%
    group_by(first_type) %>%
    summarise(
      users = n(),
      avg_sessions = round(mean(total_sessions), 1),
      pct_multisession = round(mean(total_sessions > 1) * 100, 1),
      pct_started_module = round(mean(started_module) * 100, 1),
      pct_completed_quiz = round(mean(completed_quiz) * 100, 1),
      .groups = "drop"
    ) %>%
    filter(users >= 20) %>%
    arrange(desc(pct_started_module))
  
  return(entry_analysis)
}

#### Analysis 4: Flag Patterns ####

# Course selection patterns
analyze_course_selections <- function(classified_df) {
  
  classified_df %>%
    filter(course_selected == TRUE) %>%
    count(session_type, which_course) %>%
    arrange(which_course, desc(n))
}

# Quiz completion patterns
analyze_quiz_completions <- function(classified_df) {
  
  classified_df %>%
    filter(completed_quiz == TRUE) %>%
    count(session_type, subtype) %>%
    arrange(session_type, desc(n))
}

# Reminder effectiveness
analyze_reminders <- function(classified_df) {
  
  classified_df %>%
    filter(started_with_reminder == TRUE) %>%
    count(session_type) %>%
    mutate(pct = round(n / sum(n) * 100, 1)) %>%
    arrange(desc(n))
}

################################################################################
# PART 3: RUN ALL ANALYSES
################################################################################

cat("\n=== Running Complete Analysis Package ===\n\n")

# Step 1: Classify
#cat("Step 1: Classifying sessions...\n")
#classified_full <- classify_all_sessions(session_data)

# Step 2: Summary
cat("\nStep 2: Generating summary...\n")
summaries <- summarise_classification(classified_full)
print(summaries$by_type %>% mutate(across(where(is.numeric), ~round(., 1))))

# Step 3: Sequences
cat("\n\nStep 3: Analyzing sequences...\n")
top_sequences <- analyze_sequences_simple(classified_full)
cat("\nTop 10 sequences (first 3 sessions):\n")
print(head(top_sequences, 10))

# If you have user clusters
if (exists("user_clusters")) {
  sequences_by_cluster <- analyze_sequences_by_cluster(classified_full, user_clusters)
  cat("\nSequences by cluster:\n")
  print(sequences_by_cluster)
}

# Step 4: Transitions
cat("\n\nStep 4: Analyzing transitions...\n")
transitions <- analyze_transitions(classified_full)
cat("\nWhat typically follows User onboarding:\n")
print(what_follows(classified_full, "User onboarding"))

cat("\nWhat typically follows Module progression:\n")
print(what_follows(classified_full, "Module progression"))

# Step 5: Entry points
cat("\n\nStep 5: Entry point analysis...\n")
entry_outcomes <- analyze_entry_points(classified_full)
print(entry_outcomes)

# Step 6: Flags
cat("\n\nStep 6: Flag patterns...\n")
cat("\nCourse selections:\n")
print(analyze_course_selections(classified_full))

cat("\nQuiz completions:\n")
print(analyze_quiz_completions(classified_full))

cat("\nReminder effectiveness:\n")
print(analyze_reminders(classified_full))

# Step 7: Visualizations
cat("\n\nStep 7: Creating visualizations...\n")
bubble_plot <- plot_session_evolution(classified_full)
ggsave("session_evolution.png", bubble_plot, width = 12, height = 7)
cat("Saved: session_evolution.png\n")
