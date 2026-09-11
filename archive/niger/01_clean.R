# aprendIA Niger — Step 1: Load and clean message data

#### Setup ####
library(tidyverse)
library(janitor)

source("config/niger_config.R")
source("functions/data_cleaning.R")
source("functions/message_processing.R")
source("functions/data_aggregation.R")

if (!exists("raw_message_data")) source("scripts/00_load_raw_data.R")

#### Clean and engineer features ####
cat("Cleaning message data...\n")
clean_message_data <- clean_messages(
  raw_data = raw_message_data,
  phone_num_from = phone_num_from,
  phone_num_to = phone_num_to,
  female_options = female_options,
  source_timezone = source_timezone,
  target_timezone = target_timezone
)

cat("Adding computed variables...\n")
clean_message_data <- add_selection_indicators(clean_message_data)
clean_message_data <- add_implementation_timing(clean_message_data)
clean_message_data <- add_message_sequencing(clean_message_data, session_timeout)
clean_message_data <- add_module_signposts(clean_message_data)

clean_message_data <- add_group_variable(clean_message_data, group_definitions)

#### Create session-level data ####
cat("Creating session-level datasets...\n")
session_datasets <- create_session_data(clean_message_data, churn_threshold)
session_data <- session_datasets$session_data
session_data_long <- session_datasets$session_data_long

#### Create person-level data ####
cat("Creating person-level dataset...\n")
contacts_data <- create_contacts_data(clean_message_data, session_data_long)

#### Save ####
cat("Saving datasets...\n")
dir.create(processed_data_path, recursive = TRUE, showWarnings = FALSE)

write_csv(clean_message_data, paste0(processed_data_path, "message_data_cleaned.csv"))
write_csv(session_data,       paste0(processed_data_path, "session_data.csv"))
write_csv(session_data_long,  paste0(processed_data_path, "session_data_long.csv"))
write_csv(contacts_data,      paste0(processed_data_path, "contacts_data.csv"))

#### Summary ####
cat("\n=== Processing Summary ===\n")
cat("Messages processed:", nrow(clean_message_data), "\n")
cat("Sessions created:", nrow(session_data), "\n")
cat("Contacts:", nrow(contacts_data), "\n")
cat("Date range:",
    format(min(clean_message_data$time_corrected), "%Y-%m-%d"),
    "to",
    format(max(clean_message_data$time_corrected), "%Y-%m-%d"), "\n")
cat("\nData saved to:", processed_data_path, "\n")
