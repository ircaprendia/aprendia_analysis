# aprendIA Nigeria — Cluster cross-validation diagnostics
# Compares k-means against hierarchical (Ward's), hierarchical (complete),
# PAM, DBSCAN, and GMM on the same normalised feature matrix.
#
# Reads from data/nigeria/ — run after 02_aggregate.R.
# Pilot users are capped to the same message_week range as scale-up before clustering.
# Does NOT write back to any data files.
#
# Output: summary table, pairwise ARI matrix, silhouette comparison,
#         cluster profiles per method.

#### Setup ####
library(tidyverse)
library(tidymodels)
library(cluster)    # PAM, silhouette
library(dbscan)     # DBSCAN, kNN distances
library(mclust)     # GMM, adjustedRandIndex
library(fpc)        # kmeansruns

source("config/nigeria_config.R")
source("functions/clustering.R")

#### Load and prepare data ####
contacts_data      <- read_csv("data/nigeria/contacts_data.csv")
clean_message_data <- read_csv("data/clean_message_data.csv") %>% filter(country == "nigeria")
session_data       <- read_csv("data/nigeria/session_data.csv")
session_data_long  <- read_csv("data/session_data_long.csv")  %>% filter(country == "nigeria")

# ── Cap pilot users to scale-up week count ────────────────────
# message_week is relative to each user's own journey, so capping
# at max scale-up message_week puts both groups on equal footing.
max_scaleup_weeks <- session_data_long %>%
  filter(group == "Scale-up") %>%
  summarise(max = max(message_week, na.rm = TRUE)) %>%
  pull(max)

cat("Capping pilot users to", max_scaleup_weeks, "weeks (max scale-up message_week)\n")

clean_message_capped <- clean_message_data %>%
  filter(group == "Scale-up" | (group == "Pilot" & message_week <= max_scaleup_weeks))

session_data_long_capped <- session_data_long %>%
  filter(group == "Scale-up" | (group == "Pilot" & message_week <= max_scaleup_weeks))

session_data_capped <- session_data %>%
  filter(group == "Scale-up" | (group == "Pilot" & message_week <= max_scaleup_weeks))

# Recompute contact-level features on capped data (no session features)
source("functions/data_aggregation.R")
contacts_data_baseline <- create_contacts_data(clean_message_capped, session_data_long_capped)

cat("Contacts after capping:", nrow(contacts_data_baseline), "\n\n")

# ── Run 1: K-means on capped data WITHOUT session features ────
cat("── Baseline k-means (capped, no session features) ───────\n")

baseline_prepped <- recipe(~ ., data = contacts_data_baseline) %>%
  step_rm(any_of(clustering_exclude_vars)) %>%
  step_rm(contains("_start")) %>%
  step_normalize(all_numeric_predictors()) %>%
  prep() %>%
  bake(new_data = NULL)

baseline_matrix <- baseline_prepped %>% select(where(is.numeric)) %>% as.matrix()

set.seed(clustering_seed)
baseline_km_fit <- kmeansruns(
  data     = baseline_matrix,
  krange   = clustering_k_range,
  iter.max = clustering_iter_max,
  runs     = clustering_runs
)
baseline_km_assignments <- baseline_km_fit$cluster
k_baseline <- length(unique(baseline_km_assignments))
cat("k =", k_baseline, "\n\n")

# Add baseline assignments to baseline contacts for profile comparison
contacts_data_baseline <- contacts_data_baseline %>%
  mutate(km_baseline = baseline_km_assignments)

# ── Now add session features for run 2 ───────────────────────
# Drop km_baseline so it doesn't contaminate the run 2 feature matrix
contacts_data <- contacts_data_baseline %>% select(-km_baseline)

if (exists("session_classification") && session_classification == TRUE) {
  session_type_features <- session_data_capped %>%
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

# Same preprocessing pipeline as run_user_clustering()
contacts_prepped <- recipe(~ ., data = contacts_data) %>%
  step_rm(any_of(clustering_exclude_vars)) %>%
  step_rm(contains("_start")) %>%
  step_normalize(all_numeric_predictors()) %>%
  prep() %>%
  bake(new_data = NULL)

contacts_matrix <- contacts_prepped %>% select(where(is.numeric)) %>% as.matrix()
dist_matrix <- dist(contacts_matrix)

cat("Feature matrix:", nrow(contacts_matrix), "users ×", ncol(contacts_matrix), "features\n\n")

#### Helper: silhouette score for a set of assignments ####
sil_score <- function(assignments, dist_mat) {
  if (length(unique(assignments)) < 2) return(NA_real_)
  mean(silhouette(assignments, dist_mat)[, 3])
}

#### Block 1 — Validate existing solution ───────────────────
cat("══════════════════════════════════════════════════════════\n")
cat("BLOCK 1 — VALIDATE EXISTING SOLUTION\n")
cat("══════════════════════════════════════════════════════════\n\n")

# ── Silhouette + within-cluster SS sweep k=2..4 ───────────────
cat("── Silhouette scores and within-cluster SS (k = 2, 3, 4) ─\n")

k_sweep <- 2:4
sweep_results <- map_dfr(k_sweep, function(k) {
  set.seed(clustering_seed)
  fit <- kmeans(contacts_matrix, centers = k, nstart = 25, iter.max = clustering_iter_max)
  tibble(
    k              = k,
    tot_withinss   = round(fit$tot.withinss, 1),
    avg_silhouette = round(sil_score(fit$cluster, dist_matrix), 3)
  )
})
print(sweep_results)
cat("\n")

print(
  ggplot(sweep_results, aes(x = k, y = tot_withinss)) +
    geom_line() + geom_point(size = 3) +
    scale_x_continuous(breaks = k_sweep) +
    labs(title = "Elbow plot — within-cluster SS", x = "k", y = "Total within-cluster SS") +
    theme_minimal()
)

# ── Cluster profiles: mean ± SD (k=2) ────────────────────────
cat("── Cluster profiles: mean ± SD (k=2) ───────────────────\n")

set.seed(clustering_seed)
km2_fit <- kmeans(contacts_matrix, centers = 2, nstart = 25, iter.max = clustering_iter_max)

km2_power_id <- contacts_data %>%
  mutate(.cluster = km2_fit$cluster) %>%
  group_by(.cluster) %>%
  summarise(avg_msgs = mean(num_messages, na.rm = TRUE), .groups = "drop") %>%
  arrange(desc(avg_msgs)) %>%
  pull(.cluster) %>%
  first()

profile_sd_vars <- c(
  "num_messages", "num_sessions", "avg_time_btwn_msgs", "interaction_ratio",
  "churn_count", "week_one_session_count", "pct_substantive_sessions",
  "pct_sessions_with_reminder", "n_bot_outreach_sessions"
)
profile_sd_vars <- profile_sd_vars[profile_sd_vars %in% names(contacts_data)]

contacts_data %>%
  mutate(cluster_label = if_else(km2_fit$cluster == km2_power_id,
                                 "Power users", "Occasional users")) %>%
  select(cluster_label, all_of(profile_sd_vars)) %>%
  pivot_longer(-cluster_label, names_to = "variable") %>%
  group_by(cluster_label, variable) %>%
  summarise(
    mean_val = round(mean(value, na.rm = TRUE), 2),
    sd_val   = round(sd(value,   na.rm = TRUE), 2),
    .groups  = "drop"
  ) %>%
  mutate(mean_sd = paste0(mean_val, " ± ", sd_val)) %>%
  select(cluster_label, variable, mean_sd) %>%
  pivot_wider(names_from = cluster_label, values_from = mean_sd) %>%
  print(n = Inf)

cat("\n")

#### Multi-method comparison ─────────────────────────────────
cat("══════════════════════════════════════════════════════════\n")
cat("MULTI-METHOD COMPARISON\n")
cat("══════════════════════════════════════════════════════════\n\n")

#### 1. K-means ──────────────────────────────────────────────
cat("── 1. K-means ───────────────────────────────────────────\n")
set.seed(clustering_seed)
km_fit <- kmeansruns(
  data     = contacts_matrix,
  krange   = clustering_k_range,
  iter.max = clustering_iter_max,
  runs     = clustering_runs
)
km_assignments <- km_fit$cluster
k_km <- length(unique(km_assignments))
sil_km <- sil_score(km_assignments, dist_matrix)
cat("k =", k_km, "| avg silhouette =", round(sil_km, 3), "\n\n")

#### 2. Hierarchical — Ward's ────────────────────────────────
cat("── 2. Hierarchical (Ward's) ─────────────────────────────\n")
hc_ward <- hclust(dist_matrix, method = "ward.D2")

ward_sil <- sapply(clustering_k_range, function(k) {
  sil_score(cutree(hc_ward, k = k), dist_matrix)
})
k_ward <- clustering_k_range[which.max(ward_sil)]
ward_assignments <- cutree(hc_ward, k = k_ward)
sil_ward <- ward_sil[which.max(ward_sil)]
cat("k =", k_ward, "| avg silhouette =", round(sil_ward, 3), "\n")
cat("Silhouette by k:", paste(clustering_k_range, "→", round(ward_sil, 3), collapse = ", "), "\n\n")

#### 3. Hierarchical — Complete linkage ──────────────────────
cat("── 3. Hierarchical (Complete linkage) ───────────────────\n")
hc_complete <- hclust(dist_matrix, method = "complete")

complete_sil <- sapply(clustering_k_range, function(k) {
  sil_score(cutree(hc_complete, k = k), dist_matrix)
})
k_complete <- clustering_k_range[which.max(complete_sil)]
complete_assignments <- cutree(hc_complete, k = k_complete)
sil_complete <- complete_sil[which.max(complete_sil)]
cat("k =", k_complete, "| avg silhouette =", round(sil_complete, 3), "\n")
cat("Silhouette by k:", paste(clustering_k_range, "→", round(complete_sil, 3), collapse = ", "), "\n\n")

#### 4. PAM (k-medoids) ──────────────────────────────────────
cat("── 4. PAM (k-medoids) ───────────────────────────────────\n")
pam_sil <- sapply(clustering_k_range, function(k) {
  pam(contacts_matrix, k = k, metric = "euclidean")$silinfo$avg.width
})
k_pam <- clustering_k_range[which.max(pam_sil)]
pam_fit <- pam(contacts_matrix, k = k_pam, metric = "euclidean")
pam_assignments <- pam_fit$clustering
sil_pam <- pam_sil[which.max(pam_sil)]
cat("k =", k_pam, "| avg silhouette =", round(sil_pam, 3), "\n")
cat("Silhouette by k:", paste(clustering_k_range, "→", round(pam_sil, 3), collapse = ", "), "\n\n")

#### 5. DBSCAN ───────────────────────────────────────────────
cat("── 5. DBSCAN ────────────────────────────────────────────\n")

# Estimate epsilon from the kNN distance elbow (minPts = 5)
minPts <- 5
knn_dists <- sort(kNNdist(contacts_matrix, k = minPts))

# Find elbow: point of maximum curvature in kNN distance plot
n <- length(knn_dists)
line_start <- c(1, knn_dists[1])
line_end   <- c(n, knn_dists[n])
line_vec   <- line_end - line_start
curvature  <- sapply(seq_along(knn_dists), function(i) {
  point <- c(i, knn_dists[i]) - line_start
  abs(line_vec[1] * point[2] - line_vec[2] * point[1]) / sqrt(sum(line_vec^2))
})
eps_auto <- knn_dists[which.max(curvature)]

cat("Auto-selected epsilon:", round(eps_auto, 4), "(minPts =", minPts, ")\n")

dbscan_fit <- dbscan::dbscan(contacts_matrix, eps = eps_auto, minPts = minPts)
dbscan_assignments <- dbscan_fit$cluster
n_noise   <- sum(dbscan_assignments == 0)
k_dbscan  <- length(unique(dbscan_assignments[dbscan_assignments > 0]))
pct_noise <- round(n_noise / nrow(contacts_matrix) * 100, 1)

cat("Clusters found:", k_dbscan, "| Noise points:", n_noise, "(", pct_noise, "% of users)\n")
if (pct_noise > 30) cat("⚠️  High noise — data may not have strong density-based structure\n")
cat("\n")

#### 6. GMM (Gaussian Mixture Models) ───────────────────────
cat("── 6. GMM (mclust) ──────────────────────────────────────\n")
gmm_fit <- Mclust(contacts_matrix, G = clustering_k_range, verbose = FALSE)
k_gmm <- gmm_fit$G
gmm_assignments <- gmm_fit$classification
sil_gmm <- sil_score(gmm_assignments, dist_matrix)
cat("k =", k_gmm, "| BIC-selected model:", gmm_fit$modelName,
    "| avg silhouette =", round(sil_gmm, 3), "\n\n")

#### Summary table ───────────────────────────────────────────
cat("══════════════════════════════════════════════════════════\n")
cat("SUMMARY\n")
cat("══════════════════════════════════════════════════════════\n")

summary_table <- tibble(
  method     = c("K-means", "Hierarchical (Ward's)", "Hierarchical (Complete)",
                 "PAM", "DBSCAN", "GMM"),
  k_selected = c(k_km, k_ward, k_complete, k_pam, k_dbscan, k_gmm),
  avg_sil    = round(c(sil_km, sil_ward, sil_complete, sil_pam, NA, sil_gmm), 3),
  notes      = c("", "", "", "",
                 paste0(n_noise, " noise pts (", pct_noise, "%)"),
                 paste0("model: ", gmm_fit$modelName))
)
print(summary_table, n = Inf)
cat("\n")

#### Pairwise ARI matrix ─────────────────────────────────────
cat("── Pairwise ARI (Adjusted Rand Index) ───────────────────\n")
cat("   1 = perfect agreement, 0 = random\n\n")

# For DBSCAN: compute ARI only on non-noise users
dbscan_in_cluster <- dbscan_assignments > 0

method_labels <- c("K-means", "Ward", "Complete", "PAM", "DBSCAN*", "GMM")
assignments_list <- list(
  km_assignments,
  ward_assignments,
  complete_assignments,
  pam_assignments,
  dbscan_assignments,
  gmm_assignments
)

n_methods <- length(assignments_list)
ari_matrix <- matrix(NA, nrow = n_methods, ncol = n_methods,
                     dimnames = list(method_labels, method_labels))

for (i in 1:n_methods) {
  for (j in 1:n_methods) {
    if (i == j) {
      ari_matrix[i, j] <- 1.0
    } else {
      # If either method is DBSCAN, restrict to non-noise users
      if (i == 5 || j == 5) {
        mask <- dbscan_in_cluster
        ari_matrix[i, j] <- adjustedRandIndex(
          assignments_list[[i]][mask],
          assignments_list[[j]][mask]
        )
      } else {
        ari_matrix[i, j] <- adjustedRandIndex(
          assignments_list[[i]],
          assignments_list[[j]]
        )
      }
    }
  }
}

print(round(ari_matrix, 3))
cat("* DBSCAN ARI computed on non-noise users only (", sum(dbscan_in_cluster), "users)\n\n")

#### Interpretation guide ────────────────────────────────────
cat("── Interpretation ───────────────────────────────────────\n")

# Agreement on k
k_votes <- c(k_km, k_ward, k_complete, k_pam, k_dbscan, k_gmm)
k_consensus <- names(sort(table(k_votes), decreasing = TRUE))[1]
cat("k consensus:", k_consensus, "(", sum(k_votes == as.integer(k_consensus)),
    "of", n_methods, "methods agree)\n")

# ARI between k-means and all others (off-diagonal, row 1)
ari_vs_km <- ari_matrix[1, -1]
cat("\nARI vs k-means:\n")
for (i in seq_along(ari_vs_km)) {
  rating <- case_when(
    ari_vs_km[i] >= 0.8 ~ "strong agreement",
    ari_vs_km[i] >= 0.6 ~ "moderate agreement",
    ari_vs_km[i] >= 0.4 ~ "weak agreement",
    TRUE                ~ "methods disagree"
  )
  cat(" ", method_labels[-1][i], ":", round(ari_vs_km[i], 3), "—", rating, "\n")
}

#### Cluster profiles per method ─────────────────────────────
cat("\n── Cluster profiles by method ───────────────────────────\n")

profile_vars <- c("num_messages", "num_sessions", "week_one_session_count",
                  "interaction_ratio", "churn_count")
profile_vars <- profile_vars[profile_vars %in% names(contacts_data)]

print_profiles <- function(assignments, method_name, exclude_zero = FALSE) {
  df <- contacts_data %>% mutate(.cluster = assignments)
  if (exclude_zero) df <- df %>% filter(.cluster > 0)
  cat("\n", method_name, ":\n", sep = "")
  df %>%
    group_by(.cluster) %>%
    summarise(
      n       = n(),
      msgs    = round(mean(num_messages,  na.rm = TRUE)),
      sessions = round(mean(num_sessions, na.rm = TRUE), 1),
      .groups = "drop"
    ) %>%
    arrange(desc(msgs)) %>%
    print()
}

print_profiles(km_assignments,       "K-means")
print_profiles(ward_assignments,     "Hierarchical (Ward's)")
print_profiles(complete_assignments, "Hierarchical (Complete)")
print_profiles(pam_assignments,      "PAM")
print_profiles(dbscan_assignments,   "DBSCAN", exclude_zero = TRUE)
print_profiles(gmm_assignments,      "GMM")

#### Cross-tabulation: GMM (run 2) vs baseline k-means (run 1) ─
cat("\n── GMM clusters vs baseline k-means ────────────────────\n")
cat("Shows how GMM's 3 groups map onto the original 2-cluster boundary\n\n")

# Identify which baseline k-means cluster is "power users"
# (higher avg messages = power users)
baseline_profiles <- contacts_data_baseline %>%
  group_by(km_baseline) %>%
  summarise(avg_msgs = mean(num_messages, na.rm = TRUE), .groups = "drop") %>%
  arrange(desc(avg_msgs))

power_cluster_id <- baseline_profiles$km_baseline[1]

contacts_data_baseline <- contacts_data_baseline %>%
  mutate(baseline_label = if_else(km_baseline == power_cluster_id, "Power", "Occasional"))

# Match GMM assignments back to the same contacts
cross_tab_df <- contacts_data_baseline %>%
  select(contact_id, group, baseline_label) %>%
  mutate(gmm_cluster = gmm_assignments)

# GMM profile labels (ordered by avg messages)
gmm_profiles <- contacts_data %>%
  mutate(gmm_cluster = gmm_assignments) %>%
  group_by(gmm_cluster) %>%
  summarise(avg_msgs = mean(num_messages, na.rm = TRUE), .groups = "drop") %>%
  arrange(desc(avg_msgs)) %>%
  mutate(gmm_label = paste0("GMM-", row_number(), " (avg ", round(avg_msgs), " msgs)"))

cross_tab_df <- cross_tab_df %>%
  left_join(gmm_profiles %>% select(gmm_cluster, gmm_label), by = "gmm_cluster")

cat("GMM cluster vs baseline k-means (% within GMM cluster):\n")
cross_tab_df %>%
  dplyr::count(gmm_label, baseline_label) %>%
  group_by(gmm_label) %>%
  mutate(pct = round(n / sum(n) * 100, 1)) %>%
  ungroup() %>%
  arrange(gmm_label, baseline_label) %>%
  print()

cat("\nGMM cluster vs Pilot/Scale-up (% within GMM cluster):\n")
cross_tab_df %>%
  dplyr::count(gmm_label, group) %>%
  group_by(gmm_label) %>%
  mutate(pct = round(n / sum(n) * 100, 1)) %>%
  ungroup() %>%
  arrange(gmm_label, group) %>%
  print()

#### Block 4 — Truncated windows ────────────────────────────
cat("\n══════════════════════════════════════════════════════════\n")
cat("BLOCK 4 — TRUNCATED WINDOWS\n")
cat("══════════════════════════════════════════════════════════\n")
cat("Testing how well early-window clusters predict full-history assignment.\n")
cat("Fixed k=2 for all windows; cross-tabbed against full-history k-means labels.\n\n")

# Full-history reference labels (from km_assignments computed above)
full_power_id <- contacts_data %>%
  mutate(.cluster = km_assignments) %>%
  group_by(.cluster) %>%
  summarise(avg_msgs = mean(num_messages, na.rm = TRUE), .groups = "drop") %>%
  arrange(desc(avg_msgs)) %>%
  pull(.cluster) %>%
  first()

full_labels <- tibble(
  contact_id = contacts_data$contact_id,
  full_label = if_else(km_assignments == full_power_id, "Power", "Occasional")
)

# Helper: compute session-type features for a session_data subset
make_session_features <- function(session_data_subset) {
  session_data_subset %>%
    group_by(contact_id) %>%
    summarise(
      n_module_sessions           = sum(session_type == "Module progression",    na.rm = TRUE),
      n_question_sessions         = sum(session_type %in% c("Question asking", "Quick question"), na.rm = TRUE),
      n_lesson_sessions           = sum(session_type == "Lesson/Content request", na.rm = TRUE),
      n_onboarding_sessions       = sum(session_type == "User onboarding",        na.rm = TRUE),
      pct_substantive_sessions    = mean(session_type %in% c("Module progression", "Question asking",
        "Quick question", "Lesson/Content request", "User onboarding"), na.rm = TRUE),
      n_session_types             = n_distinct(session_type),
      ever_completed_quiz         = as.integer(any(completed_quiz, na.rm = TRUE)),
      pct_sessions_with_reminder  = mean(started_with_reminder == TRUE, na.rm = TRUE),
      n_bot_outreach_sessions     = sum(session_type == "Bot outreach (unanswered)", na.rm = TRUE),
      .groups = "drop"
    )
}

windows <- list(
  list(label = "Day 1",    var = "message_day",  threshold = 1),
  list(label = "Week 1",   var = "message_week",  threshold = 1),
  list(label = "Week 2",   var = "message_week",  threshold = 2),
  list(label = "Week 3",   var = "message_week",  threshold = 3),
  list(label = "Week 4",   var = "message_week",  threshold = 4),
  list(label = "Week 5",   var = "message_week",  threshold = 5),
  list(label = "Week 6",   var = "message_week",  threshold = 6),
  list(label = "Week 7",   var = "message_week",  threshold = 7),
  list(label = "Week 8",   var = "message_week",  threshold = 8),
  list(label = "Week 9",   var = "message_week",  threshold = 9),
  list(label = "Week 10",  var = "message_week",  threshold = 10)
)
block4_summary <- tibble()
window_cache   <- list()   # reused in Block 5

for (win in windows) {
  win_name  <- win$label
  filter_var <- win$var
  max_val    <- win$threshold
  cat("── Window:", win_name, "─────────────────────────────────────\n")

  msgs_win <- clean_message_capped %>%
    filter(.data[[filter_var]] <= max_val)
  sess_win <- session_data_long_capped %>%
    filter(.data[[filter_var]] <= max_val)
  contacts_win <- create_contacts_data(msgs_win, sess_win)

  if (exists("session_classification") && session_classification == TRUE) {
    sess_data_win <- session_data_capped %>% filter(.data[[filter_var]] <= max_val)
    contacts_win  <- contacts_win %>%
      left_join(make_session_features(sess_data_win), by = "contact_id")
  }

  n_win <- nrow(contacts_win)
  pct_coverage <- round(n_win / nrow(contacts_data) * 100, 1)
  cat("Users active in window:", n_win, "(", pct_coverage, "% of full dataset)\n")

  win_prepped <- recipe(~ ., data = contacts_win) %>%
    step_rm(any_of(clustering_exclude_vars)) %>%
    step_rm(contains("_start")) %>%
    step_zv(all_numeric_predictors()) %>%
    step_normalize(all_numeric_predictors()) %>%
    prep() %>%
    bake(new_data = NULL)

  win_matrix <- win_prepped %>% select(where(is.numeric)) %>% as.matrix()

  set.seed(clustering_seed)
  win_km <- kmeans(win_matrix, centers = 2, nstart = 25, iter.max = clustering_iter_max)

  win_power_id <- contacts_win %>%
    mutate(.cluster = win_km$cluster) %>%
    group_by(.cluster) %>%
    summarise(avg_msgs = mean(num_messages, na.rm = TRUE), .groups = "drop") %>%
    arrange(desc(avg_msgs)) %>%
    pull(.cluster) %>%
    first()

  win_labels <- tibble(
    contact_id = contacts_win$contact_id,
    win_label  = if_else(win_km$cluster == win_power_id, "Power", "Occasional")
  )

  comparison <- win_labels %>% inner_join(full_labels, by = "contact_id")

  cat("\nCross-tab (rows = window label, cols = full-history label):\n")
  print(table(window = comparison$win_label, full_history = comparison$full_label))

  n_total  <- nrow(comparison)
  p_obs    <- sum(comparison$win_label == comparison$full_label) / n_total
  ct       <- table(comparison$win_label, comparison$full_label)
  p_exp    <- sum(rowSums(ct) * colSums(ct)) / n_total^2
  kappa    <- round((p_obs - p_exp) / (1 - p_exp), 3)
  pct_agree <- round(p_obs * 100, 1)

  cat("Agreement:", pct_agree, "% | Cohen's kappa:", kappa, "\n\n")

  block4_summary <- bind_rows(block4_summary, tibble(
    window       = win_name,
    n_users      = n_win,
    pct_coverage = pct_coverage,
    pct_agree    = pct_agree,
    kappa        = kappa
  ))

  window_cache[[win_name]] <- list(
    contacts_win = contacts_win,
    win_prepped  = win_prepped
  )
}

cat("── Block 4 summary ──────────────────────────────────────\n")
print(block4_summary)
cat("\n")

#### Block 5 — Early predictors ─────────────────────────────
cat("══════════════════════════════════════════════════════════\n")
cat("BLOCK 5 — EARLY PREDICTORS\n")
cat("══════════════════════════════════════════════════════════\n")
cat("Logistic regression: full-history Power label ~ window features.\n")
cat("AUC for each time window; top coefficients shown for Week 1.\n\n")

block5_summary <- tibble()
week1_fit      <- NULL
week1_data     <- NULL

for (win in windows) {
  win_name <- win$label
  cached   <- window_cache[[win_name]]

  model_data <- cached$win_prepped %>%
    select(where(is.numeric)) %>%
    mutate(contact_id = cached$contacts_win$contact_id) %>%
    inner_join(full_labels, by = "contact_id") %>%
    mutate(outcome = as.integer(full_label == "Power"))

  predictor_cols <- setdiff(names(select(cached$win_prepped, where(is.numeric))), "contact_id")
  formula_obj    <- as.formula(paste("outcome ~", paste(predictor_cols, collapse = " + ")))

  fit <- suppressWarnings(
    glm(formula_obj, data = model_data, family = binomial(),
        control = glm.control(maxit = 200))
  )

  pred_df <- tibble(
    truth    = factor(model_data$outcome, levels = c(1, 0)),
    estimate = predict(fit, type = "response")
  )
  auc_val <- yardstick::roc_auc(pred_df, truth, estimate, event_level = "first")$.estimate

  cat(sprintf("%-10s | AUC = %.3f\n", win_name, auc_val))

  block5_summary <- bind_rows(block5_summary, tibble(
    window = win_name,
    auc    = round(auc_val, 3)
  ))

  if (win_name == "Week 1") {
    week1_fit  <- fit
    week1_data <- model_data
  }
}

cat("\n── Block 5 summary ──────────────────────────────────────\n")
print(block5_summary)

cat("\n── Week 1 top predictors (by |coefficient|) ─────────────\n")
broom::tidy(week1_fit) %>%
  filter(term != "(Intercept)") %>%
  mutate(
    coef       = round(estimate, 3),
    odds_ratio = round(exp(estimate), 2),
    p_value    = round(p.value, 3)
  ) %>%
  arrange(desc(abs(estimate))) %>%
  select(term, coef, odds_ratio, p_value) %>%
  head(15) %>%
  print()

cat("\nDone.\n")
