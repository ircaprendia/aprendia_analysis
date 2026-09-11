# recluster_validation.R
# Tests whether the "completion is elite" finding survives removing the
# course-progression proxies from the clustering recipe.
# The production recipe (functions/clustering.R) drops contains("_start") but
# KEEPS ever_completed_quiz, the *_modules completion counts, and module/lesson
# session counts — all of which a course-completer scores high on by
# construction. This re-fits k-means with those removed and cross-tabs
# completers against the new, course-blind clusters.
#
# NOTE: validation re-fit, not a production run. It skips the tenure-capping
# pre-step (cap_contacts_to_weeks needs the full message/session files); the
# qualitative question — do completers still separate — is robust to that.
# Read-only; writes nothing to the pipeline.

suppressMessages({
  library(tidyverse)
  source("functions/clustering.R")
})
source("config/nigeria_config.R")

cd <- read_csv("data/nigeria/contacts_data.csv", show_col_types = FALSE)
es <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE)

# course-progression proxies a completer scores high on mechanically
course_progression_vars <- c(
  "ever_completed_quiz",
  "classroom_modules", "maths_modules", "reading_modules",
  "n_module_sessions", "n_lesson_sessions",
  "select_course", "selected_course_week_one",
  "select_question"           # course/question path choice, keep out to be safe
)
expanded_exclude <- unique(c(clustering_exclude_vars, course_progression_vars))

cat("Removed from recipe (on top of production excludes + contains('_start')):\n")
cat(paste(" -", course_progression_vars), sep = "\n"); cat("\n\n")

# ---- re-fit k-means, course-blind ----
reclust <- run_user_clustering(
  data = cd %>% select(-any_of(c("cluster","cluster_group","cluster_label",
                                 "cluster_order","cluster_group_label","cluster_group_order"))),
  exclude_vars = expanded_exclude,
  k_range = clustering_k_range,
  seed = clustering_seed,
  iter_max = clustering_iter_max,
  runs = clustering_runs
)
cd$new_cluster <- reclust$assignments
cat("k selected (course-blind):", n_distinct(cd$new_cluster), "\n")

# label new clusters high->low by mean messages (same rule as production)
new_labels <- cd %>%
  group_by(new_cluster) %>%
  summarise(avg_msgs = mean(num_messages, na.rm = TRUE), n = n(), .groups = "drop") %>%
  arrange(desc(avg_msgs)) %>%
  mutate(new_label = paste0("new_c", row_number(), "_", if_else(row_number() == 1, "high", "low_or_mid")))
cd <- cd %>% left_join(new_labels %>% select(new_cluster, new_label), by = "new_cluster")

cat("\n=== new course-blind cluster sizes + mean messages ===\n")
print(new_labels)

# ---- completers / quiz-reachers from event_schema ----
completer_ids <- es %>% filter(event_type == "course_complete") %>% distinct(contact_id) %>% pull()
quiz_ids <- es %>% filter(event_type == "quiz_interaction") %>% distinct(contact_id) %>% pull()

cat("\n=== agreement: original cluster_label x new course-blind label ===\n")
cd %>% count(cluster_label, new_label) %>% pivot_wider(names_from = new_label, values_from = n, values_fill = 0) %>% print()

cat("\n=== where do the 54 course-completers land in the course-blind clusters? ===\n")
cd %>%
  mutate(is_completer = contact_id %in% completer_ids) %>%
  filter(is_completer) %>%
  count(new_label) %>%
  mutate(pct = round(100 * n / sum(n), 1)) %>%
  print()

cat("\n=== quiz-reachers by course-blind cluster (rate) ===\n")
cd %>%
  mutate(reached_quiz = contact_id %in% quiz_ids) %>%
  group_by(new_label) %>%
  summarise(n = n(), n_reached_quiz = sum(reached_quiz),
            quiz_rate = round(100 * n_reached_quiz / n, 1), .groups = "drop") %>%
  print()

cat("\n=== completion rate within the course-blind HIGH cluster ===\n")
high_label <- new_labels$new_label[1]
high_ids <- cd %>% filter(new_label == high_label) %>% pull(contact_id)
cat("course-blind high-cluster size:", length(high_ids), "\n")
cat("completers in it:", sum(high_ids %in% completer_ids), "\n")
cat("completion rate in course-blind high cluster:",
    round(100 * sum(high_ids %in% completer_ids) / length(high_ids), 2), "%\n")

cat("\n=== done ===\n")
