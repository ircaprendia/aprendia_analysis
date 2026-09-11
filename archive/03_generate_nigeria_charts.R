# AprendIA Nigeria - Generate standard charts

#### Setup ####
library(tidyverse)
library(showtext)

# Load fonts
font_add_google(name = "Roboto Mono", family = "Roboto Mono")
font_add_google(name = "Inter", family = "Inter")
showtext_auto()

# Load configuration
source("config/nigeria_config.R")

# Load functions
source("functions/visualisations.R")

# Create output directory
dir.create(output_path, recursive = TRUE, showWarnings = FALSE)

#### Load processed data ####
clean_message_data <- read_csv("data/nigeria/clean_message_data.csv")
session_data <- read_csv("data/nigeria/session_data.csv")
session_data_long <- read_csv("data/nigeria/session_data_long.csv")
contacts_data <- read_csv("data/nigeria/contacts_data.csv")

#### Chart 1: Weekly users by group ####
cat("Creating weekly users by group...\n")

plot_weekly_users(
  data = clean_message_data,
  time_var = "impl_week",
  facet_var = "group",
  week_range = 1:latest_week
)

ggsave(paste0(output_path, "weekly_users_by_group.png"), width = 10, height = 6)

#### Chart 2: Weekly users by cluster ####
cat("Creating weekly users by cluster...\n")

plot_weekly_users(
  data = clean_message_data %>% filter(group == "Pilot"),  # Only pilot has clusters
  time_var = "impl_week",
  facet_var = "cluster",
  week_range = 1:latest_week
)

ggsave(paste0(output_path, "weekly_users_by_cluster.png"), width = 10, height = 6)

#### Chart 3: Weekly users overall (no faceting) ####
cat("Creating overall weekly users...\n")

plot_weekly_users(
  data = clean_message_data,
  time_var = "impl_week",
  facet_var = NULL,
  week_range = 1:latest_week
)

ggsave(paste0(output_path, "weekly_users_overall.png"), width = 10, height = 6)

#### Chart 4: User-relative timeline (message_week) by group ####
cat("Creating user-relative timeline...\n")

plot_weekly_users(
  data = clean_message_data,
  time_var = "message_week",  # Changed to message_week
  facet_var = "group",
  x_label = "Weeks since user started"
)

ggsave(paste0(output_path, "weekly_users_relative_by_group.png"), width = 10, height = 6)

#### More charts would go here ####
# - Session distributions
# - Module starts
# - Retention curves
# - Time of day patterns
# - Question themes
# etc.

cat("\nCharts saved to:", output_path, "\n")
