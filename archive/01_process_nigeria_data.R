# aprendIA Nigeria - Complete data wrangling
# This script processes raw message data and creates all analytical datasets

#### Setup ####
library(tidyverse)
library(janitor)

# Load configuration
source("config/nigeria_config.R")

# Load functions
source("functions/data_cleaning.R")
source("functions/message_processing.R")
source("functions/data_aggregation.R")

#### Load and clean message data ####
cat("Loading raw data...\n")

# Load all sources
raw_message_data <- read_csv(raw_data_path)
archive_data_1 <- read_csv(file.path(Sys.getenv("APRENDIA_DATA_PATH"), "2026.01.26_message_archive.csv"))
archive_data_2 <- read_csv(file.path(Sys.getenv("APRENDIA_DATA_PATH"), "2026.03.20_message_archive.csv"))

# Get date ranges for all sources
get_date_range <- function(data, source_name) {
  data %>%
    mutate(date = dmy_hms(Date)) %>%
    summarise(
      source = source_name,
      min = min(date, na.rm = TRUE),
      max = max(date, na.rm = TRUE),
      n_messages = n()
    )
}

all_ranges <- bind_rows(
  get_date_range(raw_message_data, "current"),
  get_date_range(archive_data_1, "archive_1"),
  get_date_range(archive_data_2, "archive_2")
) %>%
  arrange(min)  # Sort by start date

# Check gaps between consecutive datasets
cat("\n=== Dataset Coverage ===\n")
for (i in 1:nrow(all_ranges)) {
  cat(all_ranges$source[i], ":", 
      format(all_ranges$min[i], "%Y-%m-%d"), "to", 
      format(all_ranges$max[i], "%Y-%m-%d"),
      "(", all_ranges$n_messages[i], "messages )\n")
  
  if (i < nrow(all_ranges)) {
    gap <- as.numeric(difftime(all_ranges$min[i+1], all_ranges$max[i], units = "days"))
    if (gap > 1) {
      cat("  → GAP of", round(gap, 1), "days to next dataset!\n")
    } else if (gap < -1) {
      cat("  → Overlap of", round(abs(gap), 1), "days with next dataset\n")
    } else {
      cat("  → Continuous with next dataset\n")
    }
  }
}

# Store for final summary
gap_summary <- all_ranges

# Merge all data
cat("\nMerging all datasets...\n")
raw_message_data <- bind_rows(
  raw_message_data,
  archive_data_1,
  archive_data_2
) %>% unique()

cat("Total messages after merge:", nrow(raw_message_data), "\n\n")

#### Create test user lookup ####
cat("Creating test user lookup...\n")

# Look up contact IDs for test users from raw data
test_user_lookup <- raw_message_data %>%
  clean_names() %>%
  filter(contact_name %in% test_users) %>%
  select(contact_name, contact_id) %>%
  distinct()

# Get the IDs
test_user_ids <- test_user_lookup$contact_id

cat("Found", length(test_user_ids), "contact IDs for test users:\n")
print(test_user_lookup)
cat("\n")

cat("Cleaning message data...\n")
clean_message_data <- clean_messages(
  raw_data = raw_message_data,
  test_users = test_users,
  test_user_ids = test_user_ids,
  phone_num_from = "+234 810 866 9340",
  phone_num_to = "^2348108669340",
  female_options = female_options,
  source_timezone = source_timezone,
  target_timezone = target_timezone
)

# Add all computed variables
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

# If you have registration data, uncomment these lines:
# reg_data <- read_csv("data/nigeria/registration_data.csv")
# contacts_data <- create_contacts_data(clean_message_data, session_data_long, reg_data)

# Without registration data:
contacts_data <- create_contacts_data(clean_message_data, session_data_long)

#### Save all datasets ####
cat("Saving datasets...\n")
nigeria_data_path <- "data/nigeria/"
dir.create(nigeria_data_path, recursive = TRUE, showWarnings = FALSE)

write_csv(clean_message_data, paste0(nigeria_data_path, "clean_message_data.csv"))
write_csv(session_data, paste0(nigeria_data_path, "session_data.csv"))
write_csv(session_data_long, paste0(nigeria_data_path, "session_data_long.csv"))
write_csv(contacts_data, paste0(nigeria_data_path, "contacts_data.csv"))

#### Summary statistics ####
cat("\n=== Processing Summary ===\n")
cat("Messages processed:", nrow(clean_message_data), "\n")
cat("Sessions created:", nrow(session_data), "\n")
cat("Contacts:", nrow(contacts_data), "\n")
cat("Date range:", 
    format(min(clean_message_data$time_corrected), "%Y-%m-%d"), 
    "to", 
    format(max(clean_message_data$time_corrected), "%Y-%m-%d"), "\n")

cat("\nGroup distribution (contacts):\n")
group_summary <- contacts_data %>%
  count(group)
print(group_summary)

cat("\nSessions per contact:\n")
print(summary(contacts_data$num_sessions))

cat("\nMessages per contact:\n")
print(summary(contacts_data$num_messages))

cat("\nData saved to:\n")
cat("  -", paste0(nigeria_data_path, "clean_message_data.csv"), "\n")
cat("  -", paste0(nigeria_data_path, "session_data.csv"), "\n")
cat("  -", paste0(nigeria_data_path, "session_data_long.csv"), "\n")
cat("  -", paste0(nigeria_data_path, "contacts_data.csv"), "\n")

cat("\n=== Data Source Summary ===\n")
print(gap_summary)

# Check if any gaps exist
for (i in 1:(nrow(gap_summary) - 1)) {
  gap <- as.numeric(difftime(gap_summary$min[i+1], gap_summary$max[i], units = "days"))
  if (gap > 1) {
    cat("\n⚠️  WARNING: Gap of", round(gap, 1), "days between", 
        gap_summary$source[i], "and", gap_summary$source[i+1], "!\n")
  }
}

# Show final merged coverage
final_min <- min(gap_summary$min)
final_max <- max(gap_summary$max)
cat("\nFinal merged coverage:", format(final_min, "%Y-%m-%d"), "to", format(final_max, "%Y-%m-%d"), "\n")
