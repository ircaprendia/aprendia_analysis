# Session Classification - Validation (Simple Version)
# Works directly with your session_sample object

library(tidyverse)

#### Load Classification Functions ####
source("analysis/session_classifier.R")

set.seed(506)
session_sample <- session_data %>%
  sample_n(1000)

# Verify it's correct
session_sample %>%
  mutate(
    separator_count = str_count(all_messages, fixed(" | ")),
    expected = msgs_per_session - 1
  ) %>%
  filter(separator_count != expected)  # Should be empty!

#### Use Your Sample Data ####
cat("\n=== Starting Validation ===\n")
cat("Using session_sample from your environment\n")
cat("Loaded", nrow(session_sample), "sessions\n\n")

#### Apply Classification ####
cat("=== Classifying Sessions ===\n\n")
classified_sample <- classify_all_sessions(session_sample)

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

if (length(general_pct) > 0 && general_pct > 30) {
  cat("⚠️  WARNING: 'General engagement' is", round(general_pct, 1), 
      "% of sessions (>30%)\n")
  cat("   This suggests rules may need refinement.\n")
  cat("   Review the 'General engagement' samples carefully.\n\n")
} else if (length(general_pct) > 0) {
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

# Sample for manual review
validation_samples <- classified_sample %>%
  group_by(session_type) %>%
  slice_sample(prop = 1) %>%     # Shuffle all rows in each group
  slice_head(n = 10) %>%          # Take up to 10 (or all if fewer)
  ungroup() %>%
  arrange(session_type, session_id)

cat("Sampled", nrow(validation_samples), "sessions for manual review\n")
cat("Distributed across", n_distinct(validation_samples$session_type), "session types\n\n")

# Save for manual review
write_csv(validation_samples, "analysis/validation_samples.csv")
cat("Saved to: validation_samples.csv\n")
cat("Open this file to manually review classifications\n\n")

#### Show Examples in Console ####
cat("=== Sample Sessions by Type (showing 2 examples each) ===\n\n")

for (type in unique(validation_samples$session_type)) {
  samples_of_type <- validation_samples %>%
    filter(session_type == type) %>%
    slice_head(n = 2)  # Show 2 examples of each type
  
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
      cat("\n    First message:\n    ", 
          str_trunc(row$first_message_text, 120), "\n")
      cat("\n    All messages (excerpt):\n    ", 
          str_trunc(row$all_messages, 200), "\n")
    }
  }
}

cat("\n\n", rep("=", 80), "\n", sep = "")

#### Save Results ####
cat("\n=== Saving Results ===\n\n")

write_csv(classified_sample, "classified_sample_999.csv")
cat("Full classified sample saved to: classified_sample_999.csv\n")

write_csv(summaries$by_type, "classification_summary_sample.csv")
cat("Summary statistics saved to: classification_summary_sample.csv\n")

#### Create Visualisation ####
cat("\n=== Creating Visualisation ===\n\n")

dist_plot <- plot_session_distribution(classified_sample)
ggsave("session_distribution_sample.png", dist_plot, 
       width = 10, height = 6, dpi = 150)
cat("Distribution plot saved to: session_distribution_sample.png\n")

#### Next Steps ####
cat("\n\n", rep("=", 80), "\n", sep = "")
cat("VALIDATION COMPLETE!\n")
cat(rep("=", 80), "\n", sep = "")
cat("\nFiles created:\n")
cat("  1. validation_samples.csv - Review these manually\n")
cat("  2. classified_sample_999.csv - Full results\n")
cat("  3. classification_summary_sample.csv - Summary stats\n")
cat("  4. session_distribution_sample.png - Visualisation\n\n")

cat("NEXT STEPS:\n")
cat("  1. Open validation_samples.csv\n")
cat("  2. Review 50-100 sessions manually\n")
cat("  3. Check: Does session_type match actual content?\n")
cat("  4. Calculate accuracy: correct / reviewed\n")
cat("  5. If accuracy ≥90%: Ready for full dataset!\n")
cat("  6. If accuracy <90%: Note errors, refine rules, re-run\n\n")

cat(rep("=", 80), "\n\n")

