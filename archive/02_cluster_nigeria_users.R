# AprendIA Nigeria - User clustering analysis

#### Setup ####
library(tidyverse)

# Load configuration
source("config/nigeria_config.R")

# Load functions
source("functions/clustering.R")

#### Load data if needed ####
if (!exists("contacts_data")) contacts_data <- read_csv("data/nigeria/contacts_data.csv")
if (!exists("clean_message_data")) clean_message_data <- read_csv("data/nigeria/clean_message_data.csv")
if (!exists("session_data")) session_data <- read_csv("data/nigeria/session_data.csv")
if (!exists("session_data_long")) session_data_long <- read_csv("data/nigeria/session_data_long.csv")

# ── Cap outlier before clustering ─────────────────────────────
contacts_data <- contacts_data %>%
  mutate(avg_time_btwn_msgs = pmin(avg_time_btwn_msgs, 3600))

# ── 1. Full population clustering ─────────────────────────────
cat("Clustering all users...\n")
overall_clustering <- run_user_clustering(
  data         = contacts_data,
  exclude_vars = clustering_exclude_vars,
  k_range      = clustering_k_range,
  seed         = clustering_seed,
  iter_max     = clustering_iter_max,
  runs         = clustering_runs
)
contacts_data$cluster <- overall_clustering$assignments

cat("\n=== Overall Cluster Profiles ===\n")
print(summarise_cluster_profiles(contacts_data))

# ── 2. Pilot clustering ───────────────────────────────────────
cat("\nClustering Pilot users...\n")
pilot_data <- contacts_data %>% filter(group == "Pilot")
pilot_clustering <- run_user_clustering(
  data         = pilot_data,
  exclude_vars = clustering_exclude_vars,
  k_range      = clustering_k_range,
  seed         = clustering_seed,
  iter_max     = clustering_iter_max,
  runs         = clustering_runs
)
pilot_data$cluster_group <- pilot_clustering$assignments

cat("\n=== Pilot Cluster Profiles ===\n")
print(summarise_cluster_profiles(
  pilot_data %>% select(-cluster) %>% rename(cluster = cluster_group)
))

# ── 3. Scale-up clustering ────────────────────────────────────
scaleup_data <- contacts_data %>% filter(group == "Scale-up")

if (nrow(scaleup_data) >= 50) {
  cat("\nClustering Scale-up users...\n")
  scaleup_clustering <- run_user_clustering(
    data         = scaleup_data,
    exclude_vars = clustering_exclude_vars,
    k_range      = clustering_k_range,
    seed         = clustering_seed,
    iter_max     = clustering_iter_max,
    runs         = clustering_runs
  )
  scaleup_data$cluster_group <- scaleup_clustering$assignments
  
  cat("\n=== Scale-up Cluster Profiles ===\n")
  print(summarise_cluster_profiles(
    scaleup_data %>% select(-cluster) %>% rename(cluster = cluster_group)
  ))
} else {
  cat("\nNot enough Scale-up users (n =", nrow(scaleup_data), "), skipping.\n")
  scaleup_data$cluster_group <- NA
}

# ══════════════════════════════════════════════════════════════
# MANUAL STEP — review profiles above, then update cluster_lookup
# in config/nigeria_config.R before running the rest of this script
# ══════════════════════════════════════════════════════════════
stop("Review cluster profiles above, update cluster_lookup in config/nigeria_config.R, then comment out this stop() and continue.")

# ── 4. Merge and apply labels ─────────────────────────────────
cluster_group_assignments <- bind_rows(
  pilot_data   %>% select(contact_id, cluster_group),
  scaleup_data %>% select(contact_id, cluster_group)
)

contacts_data <- contacts_data %>%
  select(-any_of(c("cluster_group", "cluster_label", "cluster_order"))) %>%
  left_join(cluster_group_assignments, by = "contact_id") %>%
  apply_cluster_labels()

clean_message_data <- clean_message_data %>%
  select(-any_of(c("cluster", "cluster_group", "cluster_label", "cluster_order"))) %>%
  left_join(contacts_data %>% select(contact_id, cluster, cluster_group), by = "contact_id") %>%
  apply_cluster_labels()

session_data <- session_data %>%
  select(-any_of(c("cluster", "cluster_group", "cluster_label", "cluster_order"))) %>%
  left_join(contacts_data %>% select(contact_id, cluster, cluster_group), by = "contact_id") %>%
  apply_cluster_labels()

session_data_long <- session_data_long %>%
  select(-any_of(c("cluster", "cluster_group", "cluster_label", "cluster_order"))) %>%
  left_join(contacts_data %>% select(contact_id, cluster, cluster_group), by = "contact_id") %>%
  apply_cluster_labels()

# ── 5. Save ───────────────────────────────────────────────────
write_csv(contacts_data,      "data/nigeria/contacts_data.csv")
write_csv(clean_message_data, "data/nigeria/clean_message_data.csv")
write_csv(session_data,       "data/nigeria/session_data.csv")
write_csv(session_data_long,  "data/nigeria/session_data_long.csv")

cat("\nClustering complete! All datasets updated.\n")
