# aprendIA Nigeria — Step 1: Clean message data
# Outputs: data/nigeria/clean_message_data.csv

#### Setup ####
library(tidyverse)
library(janitor)

source("config/nigeria_config.R")
source("functions/data_cleaning.R")
source("functions/message_processing.R")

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

#### Save ####
cat("Saving clean message data...\n")
dir.create("data/nigeria", recursive = TRUE, showWarnings = FALSE)
write_csv(clean_message_data, "data/nigeria/clean_message_data.csv")

#### Summary ####
cat("\n=== Step 1 Summary ===\n")
cat("Messages processed:", nrow(clean_message_data), "\n")
cat("Date range:",
    format(min(clean_message_data$time_corrected), "%Y-%m-%d"),
    "to",
    format(max(clean_message_data$time_corrected), "%Y-%m-%d"), "\n")
cat("Saved: data/nigeria/clean_message_data.csv\n")
