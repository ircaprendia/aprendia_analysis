# Session Classification - Validation on Sample Data
# Run this on the 999-row sample to manually check classifications
# before scaling to the full dataset

library(tidyverse)

#### Load Classification Functions ####
source("analysis/session_classifier.R")

#### Load Sample Data ####
cat("\n=== Loading Sample Data ===\n")
#sample_data <- read_csv("/sample_for_claude.csv", show_col_types = FALSE)
sample_data <- session_data

cat("Loaded", nrow(sample_data), "sessions\n")
cat("Date range:", min(sample_data$session_start, na.rm = TRUE), "to", 
    max(sample_data$session_start, na.rm = TRUE), "\n\n")

#### Apply Classification ####
cat("=== Classifying Sessions ===\n\n")
classified_sample <- classify_all_sessions(sample_data)

#### Generate Summary Statistics ####
cat("\n=== CLASSIFICATION SUMMARY ===\n\n")

summaries <- summarise_classification(classified_sample)

cat("Overall distribution:\n")
print(summaries$by_type %>% 
        mutate(across(where(is.numeric), ~round(., 1))), 
      n = Inf)

cat("\n\nBy engagement level:\n")
classified_sample %>%
  count(engagement_level) %>%
  mutate(percentage = round(n / sum(n) * 100, 1)) %>%
  arrange(match(engagement_level, c("No response", "Minimal", "Brief", "Moderate", "Deep"))) %>%
  print()

#### Flag Potential Issues ####
cat("\n=== VALIDATION FLAGS ===\n\n")

general_pct <- summaries$by_type %>% 
  filter(session_type == "General engagement") %>% 
  pull(percentage)

if (general_pct > 30) {
  cat("⚠️  WARNING: 'General engagement' is", round(general_pct, 1), 
      "% of sessions (>30%)\n")
  cat("   This suggests rules may need refinement.\n")
  cat("   Review the 'General engagement' samples carefully.\n\n")
} else {
  cat("✓  'General engagement' is", round(general_pct, 1), 
      "% (acceptable, <30%)\n\n")
}

# Check if any categories are unexpectedly empty or very small
small_categories <- summaries$by_type %>%
  filter(count < 3) %>%
  pull(session_type)

if (length(small_categories) > 0) {
  cat("ℹ️  Note: These categories have <3 sessions in the sample:\n")
  cat("  ", paste(small_categories, collapse = ", "), "\n")
  cat("   This is normal for rare session types.\n\n")
}

#### Create Validation Samples ####
cat("\n=== Creating Validation Samples ===\n\n")

# Sample more from common types, fewer from rare types
validation_samples <- classified_sample %>%
  group_by(session_type) %>%
  slice_sample(n = min(n(), 10)) %>%  # Up to 10 per type
  ungroup() %>%
  arrange(session_type, session_id) %>%
  select(session_id, session_type, subtype, engagement_level,
         msgs_per_session, in_msgs_per_session, interaction_ratio,
         session_length, impl_week, start_direction,
         first_message_text, all_messages)

cat("Sampled", nrow(validation_samples), "sessions for manual review\n")
cat("Distributed across", n_distinct(validation_samples$session_type), "session types\n\n")

# Save for manual review
write_csv(validation_samples, "validation_samples.csv")
cat("Saved to: validation_samples.csv\n")
cat("Open this file to manually review classifications\n\n")

#### Create Review-Friendly Output ####

# Also create a more readable format for reviewing in R
cat("=== Sample Sessions by Type (for quick review) ===\n\n")

for (type in unique(validation_samples$session_type)) {
  samples_of_type <- validation_samples %>%
    filter(session_type == type) %>%
    slice_head(n = 3)  # Show 3 examples of each type
  
  if (nrow(samples_of_type) > 0) {
    cat("\n", rep("=", 80), "\n", sep = "")
    cat("SESSION TYPE:", type, "\n")
    cat("(Showing", nrow(samples_of_type), "of", 
        sum(classified_sample$session_type == type), "sessions)\n")
    cat(rep("=", 80), "\n", sep = "")
    
    for (i in 1:nrow(samples_of_type)) {
      row <- samples_of_type[i, ]
      cat("\n[", i, "] Session ID:", row$session_id, "\n")
      if (!is.na(row$subtype)) {
        cat("    Subtype:", row$subtype, "\n")
      }
      cat("    Engagement:", row$engagement_level, "\n")
      cat("    Messages:", row$msgs_per_session, 
          "(", row$in_msgs_per_session, "from user)\n")
      cat("    Duration:", round(as.numeric(row$session_length) / 60, 1), "minutes\n")
      cat("    Week:", row$impl_week, "\n")
      cat("\n    First message:\n    ", 
          str_trunc(row$first_message_text, 120), "\n")
      cat("\n    All messages (excerpt):\n    ", 
          str_trunc(row$all_messages, 200), "\n")
    }
  }
}

cat("\n\n", rep("=", 80), "\n", sep = "")

#### Save Full Classified Dataset ####
cat("\n=== Saving Results ===\n\n")

write_csv(classified_sample, "classified_sample_999.csv")
cat("Full classified sample saved to: classified_sample_999.csv\n")

write_csv(summaries$by_type, "classification_summary_sample.csv")
cat("Summary statistics saved to: classification_summary_sample.csv\n")

#### Create Simple Visualisation ####
cat("\n=== Creating Visualisation ===\n\n")

dist_plot <- plot_session_distribution(classified_sample)
ggsave("session_distribution_sample.png", dist_plot, 
       width = 10, height = 6, dpi = 150)
cat("Distribution plot saved to: session_distribution_sample.png\n")

#### Instructions for Manual Review ####
cat("\n\n", rep("=", 80), "\n", sep = "")
cat("NEXT STEPS FOR VALIDATION\n")
cat(rep("=", 80), "\n", sep = "")
cat("\n1. REVIEW VALIDATION SAMPLES\n")
cat("   Open: validation_samples.csv\n")
cat("   Check: Does the classification match the actual content?\n")
cat("   Focus on: Most common types first, then edge cases\n\n")

cat("2. TRACK MISCLASSIFICATIONS\n")
cat("   Create a list of incorrectly classified sessions\n")
cat("   Note the patterns that caused the error\n")
cat("   Example: 'Session 145 is a question but classified as micro-session'\n\n")

cat("3. CALCULATE ACCURACY\n")
cat("   Reviewed sessions: [count]\n")
cat("   Correctly classified: [count]\n")
cat("   Accuracy: [correct / reviewed]\n")
cat("   Target: ≥90% accuracy\n\n")

cat("4. IF ACCURACY < 90%\n")
cat("   - Identify common error patterns\n")
cat("   - Adjust rules in session_classifier.R\n")
cat("   - Re-run this script\n")
cat("   - Compare before/after results\n\n")

cat("5. IF ACCURACY ≥90%\n")
cat("   - Ready to scale to full dataset!\n")
cat("   - Apply same classifier to all 24,426 sessions\n")
cat("   - Generate final analysis and visualisations\n\n")

cat(rep("=", 80), "\n\n")

cat("Review complete! Check the output files above.\n\n")

