# aprendIA Nigeria — Step 2: Aggregate to session and contact level
# Optionally classifies sessions first (session_classification flag in config)
# Outputs: data/nigeria/session_data.csv, session_data_long.csv, contacts_data.csv

#### Setup ####
library(tidyverse)

source("config/nigeria_config.R")
source("functions/data_aggregation.R")

if (session_classification == TRUE) {
  source("functions/session_classification.R")
}

#### Load data ####
if (!exists("clean_message_data")) {
  clean_message_data <- read_csv("data/nigeria/clean_message_data.csv")
}

#### Create session-level data ####
cat("Creating session-level datasets...\n")
session_datasets <- create_session_data(clean_message_data, churn_threshold)
session_data <- session_datasets$session_data
session_data_long <- session_datasets$session_data_long

#### Classify sessions ####
if (session_classification == TRUE) {
  cat("\nRunning session classification...\n")
  session_data <- classify_all_sessions(session_data)

  cat("Session type distribution:\n")
  print(session_data %>% dplyr::count(session_type) %>% arrange(desc(n)))
  cat("\n")
}

#### Create contact-level data ####
cat("Creating contact-level dataset...\n")

# If you have registration data, uncomment these lines:
# reg_data <- read_csv("data/nigeria/registration_data.csv")
# contacts_data <- create_contacts_data(clean_message_data, session_data_long, reg_data)

contacts_data <- create_contacts_data(clean_message_data, session_data_long)

# Join session-type features onto contacts_data
if (session_classification == TRUE) {
  cat("Adding session-type features to contacts...\n")
  session_type_features <- session_data %>%
    group_by(contact_id) %>%
    summarise(
      n_module_sessions        = sum(session_type == "Module progression",    na.rm = TRUE),
      n_question_sessions      = sum(session_type %in% c("Question asking", "Quick question"), na.rm = TRUE),
      n_lesson_sessions        = sum(session_type == "Lesson/Content request", na.rm = TRUE),
      n_onboarding_sessions    = sum(session_type == "User onboarding",        na.rm = TRUE),
      pct_substantive_sessions = mean(session_type %in% c(
        "Module progression", "Question asking", "Quick question",
        "Lesson/Content request", "User onboarding"
      ), na.rm = TRUE),
      n_session_types             = n_distinct(session_type),
      ever_completed_quiz         = as.integer(any(completed_quiz, na.rm = TRUE)),
      pct_sessions_with_reminder  = mean(started_with_reminder == TRUE, na.rm = TRUE),
      n_bot_outreach_sessions     = sum(session_type == "Bot outreach (unanswered)", na.rm = TRUE),
      .groups = "drop"
    )

  contacts_data <- contacts_data %>%
    left_join(session_type_features, by = "contact_id")
}

#### Save ####
cat("Saving datasets...\n")
write_csv(session_data,      "data/nigeria/session_data.csv")
write_csv(session_data_long, "data/nigeria/session_data_long.csv")
write_csv(contacts_data,     "data/nigeria/contacts_data.csv")

#### Summary ####
cat("\n=== Step 2 Summary ===\n")
cat("Sessions:", nrow(session_data), "\n")
cat("Contacts:", nrow(contacts_data), "\n")

cat("\nGroup distribution:\n")
print(contacts_data %>% dplyr::count(group))

cat("\nSessions per contact:\n")
print(summary(contacts_data$num_sessions))

cat("\nSaved:\n")
cat("  - data/nigeria/session_data.csv\n")
cat("  - data/nigeria/session_data_long.csv\n")
cat("  - data/nigeria/contacts_data.csv\n")
