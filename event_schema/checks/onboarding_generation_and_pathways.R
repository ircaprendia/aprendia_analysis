# onboarding_generation_and_pathways.R
# Two analyses raised in review:
#  (A) Generation-aware onboarding completeness. Two onboarding scripts are live
#      in the data (old 6-question, new 5-question), so a flat "n of 9 answered"
#      confounds engagement with which script a teacher hit. This assigns a
#      generation from diagnostic question-types and computes completeness within it.
#  (B) Pathway choice. The funnel measures only the course path. This maps how
#      many teachers took the question / challenge / toolkit paths instead.
# Read-only; writes nothing.

suppressMessages(library(tidyverse))
banner <- function(t) cat("\n\n========== ", t, " ==========\n", sep = "")

es <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE)
cd <- read_csv("data/nigeria/contacts_data.csv", show_col_types = FALSE)

# ==========================================================================
# A. GENERATION-AWARE ONBOARDING COMPLETENESS
# ==========================================================================

# question sets per onboarding-script generation (from event_schema_design.md)
old_set <- c("gender_reported", "student_ages_reported", "grade_level_reported",
             "main_challenge_reported", "materials_reported", "priority_outcome_reported")   # 6
new_set <- c("gender_reported", "grade_level_reported", "class_size_reported",
             "materials_tier_reported", "learner_level_reported")                            # 5
old_markers <- c("student_ages_reported", "main_challenge_reported",
                 "materials_reported", "priority_outcome_reported")   # only old script asks these
new_markers <- c("class_size_reported", "materials_tier_reported", "learner_level_reported") # only new script asks these
onboarding_types <- union(old_set, new_set)

# per contact: which onboarding question-types were ASKED (any row) and ANSWERED (non-NA)
onb <- es %>%
  filter(event_type %in% onboarding_types) %>%
  group_by(contact_id, event_type) %>%
  summarise(answered = any(!is.na(value)), .groups = "drop")

asked_by <- onb %>% group_by(contact_id) %>%
  summarise(asked = list(event_type),
            answered = list(event_type[answered]), .groups = "drop")

gen <- asked_by %>%
  mutate(
    has_old = map_lgl(asked, ~ any(.x %in% old_markers)),
    has_new = map_lgl(asked, ~ any(.x %in% new_markers)),
    generation = case_when(
      has_old & has_new ~ "both",
      has_old ~ "old (6q)",
      has_new ~ "new (5q)",
      TRUE ~ "ambiguous (gender/grade only)"
    ),
    # completeness = answered within the generation's expected set / set size
    expected = case_when(
      generation == "old (6q)" ~ length(old_set),
      generation == "new (5q)" ~ length(new_set),
      generation == "both" ~ length(onboarding_types),
      TRUE ~ 2L
    ),
    n_answered_in_set = pmap_int(list(answered, generation), function(a, g) {
      set <- switch(g, "old (6q)" = old_set, "new (5q)" = new_set,
                    "both" = onboarding_types, c("gender_reported","grade_level_reported"))
      sum(set %in% a)
    }),
    completeness = round(n_answered_in_set / expected, 3)
  ) %>%
  select(contact_id, generation, expected, n_answered_in_set, completeness)

banner("A1. GENERATION DISTRIBUTION (which onboarding script did contacts hit?)")
gen %>% count(generation, sort = TRUE) %>% mutate(pct = round(100 * n / sum(n), 1)) %>% print()

banner("A2. GENERATION x COHORT (is the split confounded with Pilot/Scale-up?)")
gen %>% left_join(cd %>% select(contact_id, group), by = "contact_id") %>%
  count(group, generation) %>%
  pivot_wider(names_from = generation, values_from = n, values_fill = 0) %>% print()

banner("A3. COMPLETENESS BY CLUSTER, WITHIN GENERATION (the corrected depth measure)")
gen %>% left_join(cd %>% select(contact_id, cluster_label), by = "contact_id") %>%
  filter(generation %in% c("old (6q)", "new (5q)")) %>%
  group_by(generation, cluster_label) %>%
  summarise(contacts = n(),
            mean_completeness = round(mean(completeness), 3),
            median_completeness = round(median(completeness), 3),
            .groups = "drop") %>%
  arrange(generation, desc(mean_completeness)) %>% print()

banner("A4. FLAT (WRONG) MEASURE FOR COMPARISON — mean answered of naive 9, by cluster")
onb %>% filter(answered) %>% count(contact_id, name = "n_answered_naive") %>%
  left_join(cd %>% select(contact_id, cluster_label), by = "contact_id") %>%
  group_by(cluster_label) %>%
  summarise(mean_naive = round(mean(n_answered_naive), 2), .groups = "drop") %>% print()


# ==========================================================================
# B. PATHWAY CHOICE — course vs question vs challenge/toolkit
# ==========================================================================
# The menu evolved: old 2-way (course | specific question) -> new 3-way
# (course | Solve a Challenge | Classroom Toolkit). "Specific question" (old) and
# "Solve a Challenge" (new) are the SAME ad-hoc-help pathway, renamed across
# generations -> merged into "ad-hoc help" (split kept visible). CORRECTION
# 2026-07-22: challenge_delivered is Solve a Challenge (quick-help "I hear you:"
# format), NOT the classroom toolkit -> pulled out of the toolkit bucket.
# Detector sourcing (event_schema_fixed_strings.md):
#   course             : course_start event
#   Solve a Challenge  : challenge_delivered event (quick-help four-slot format)
#   Classroom Toolkit  : energizer/wellbeing/toolkit_content (Title/Steps/Notice)
#   specific question  : select_question > 0 OR n_question_sessions > 0 (no event exists; session proxy)
toolkit_types <- c("energizer_delivered", "wellbeing_moment_delivered", "toolkit_content_delivered")

course_ids    <- es %>% filter(event_type == "course_start") %>% distinct(contact_id) %>% pull()
challenge_ids <- es %>% filter(event_type == "challenge_delivered") %>% distinct(contact_id) %>% pull()  # Solve a Challenge
toolkit_ids   <- es %>% filter(event_type %in% toolkit_types) %>% distinct(contact_id) %>% pull()        # Classroom Toolkit only
question_ids  <- cd %>% filter((select_question %||% 0) > 0 | (n_question_sessions %||% 0) > 0) %>% pull(contact_id)
adhoc_ids     <- union(question_ids, challenge_ids)                                                       # merged ad-hoc help

banner("B1. PATHWAY REACH (distinct contacts; overlaps allowed)")
tibble(
  path = c("course", "ad-hoc help (merged)", "  ..specific question", "  ..Solve a Challenge", "classroom toolkit"),
  contacts = c(length(course_ids), length(adhoc_ids), length(question_ids), length(challenge_ids), length(toolkit_ids))
) %>% print()

banner("B2. PATHWAY COMBINATIONS — course vs ad-hoc help vs toolkit")
all_path_ids <- union(union(course_ids, adhoc_ids), toolkit_ids)
tibble(contact_id = all_path_ids) %>%
  mutate(course = contact_id %in% course_ids,
         adhoc = contact_id %in% adhoc_ids,
         toolkit = contact_id %in% toolkit_ids) %>%
  count(course, adhoc, toolkit, sort = TRUE) %>% print()

banner("B3. PATHWAY REACH BY COHORT")
tibble(contact_id = all_path_ids) %>%
  left_join(cd %>% select(contact_id, group), by = "contact_id") %>%
  mutate(course = contact_id %in% course_ids,
         adhoc = contact_id %in% adhoc_ids,
         toolkit = contact_id %in% toolkit_ids) %>%
  group_by(group) %>%
  summarise(any_path = n(),
            course = sum(course), adhoc = sum(adhoc), toolkit = sum(toolkit),
            .groups = "drop") %>% print()

banner("B4. AD-HOC QUESTION-SESSION VOLUME (n_question_sessions)")
cd %>%
  summarise(contacts_with_any_question_session = sum(n_question_sessions > 0, na.rm = TRUE),
            total_question_sessions = sum(n_question_sessions, na.rm = TRUE),
            median_among_users = median(n_question_sessions[n_question_sessions > 0], na.rm = TRUE)) %>%
  print()

# ==========================================================================
# C. BOT-VERSION EXPOSURE — correct denominators for option uptake
# ==========================================================================
# The bot changed generation ~2026-05: new onboarding + toolkit switch on as
# old onboarding switches off (inferred from event fingerprints; confirm the
# deployment date with Bianca). Users active only before the cutover were NEVER
# offered the toolkit / "solve a challenge" — so toolkit uptake must be measured
# only among users exposed to it, not against the whole population.
cutover <- as.Date("2026-05-01")

exposure <- es %>%
  mutate(d = as.Date(event_date)) %>%
  filter(!is.na(d)) %>%
  group_by(contact_id) %>%
  summarise(active_new_bot = any(d >= cutover),
            active_old_bot = any(d < cutover), .groups = "drop")

banner("C1. POPULATION BY BOT-ERA EXPOSURE")
exposure %>%
  mutate(era = case_when(active_new_bot & active_old_bot ~ "both eras",
                         active_new_bot ~ "new-bot only",
                         TRUE ~ "old-bot only")) %>%
  count(era) %>% print()

banner("C2. EXPOSURE-CORRECT PATHWAY UPTAKE (Solve-a-Challenge/toolkit only among the exposed)")
new_exposed <- exposure %>% filter(active_new_bot) %>% pull(contact_id)
old_only    <- exposure %>% filter(active_old_bot & !active_new_bot) %>% pull(contact_id)

uptake <- function(ids, label) {
  tibble(era = label, n = length(ids),
         course        = round(100 * mean(ids %in% course_ids)),
         adhoc_help    = round(100 * mean(ids %in% adhoc_ids)),
         `..question`  = round(100 * mean(ids %in% question_ids)),
         `..solve_chg` = round(100 * mean(ids %in% challenge_ids)),
         toolkit       = round(100 * mean(ids %in% toolkit_ids)))
}
bind_rows(
  uptake(old_only,    "old-bot only"),
  uptake(new_exposed, "new-bot exposed")
) %>% print(width = 200)

cat("\nsanity — Solve-a-Challenge users active only pre-cutover (testing tail):",
    sum(!challenge_ids %in% new_exposed), "of", length(challenge_ids),
    "| classroom-toolkit users pre-cutover:", sum(!toolkit_ids %in% new_exposed), "of", length(toolkit_ids), "\n")

cat("\n\n=== done ===\n")
