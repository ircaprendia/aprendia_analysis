# briefing_disaggregation.R
# Disaggregations for the onboarding + course-funnel briefing (#04).
# Joins event_schema to the Nigeria contacts_data so every funnel milestone and
# onboarding fact can be cut by cluster, tenure cohort, gender, and volume.
# Read-only. Prints section banners to the console; writes nothing.

suppressMessages(library(tidyverse))

banner <- function(title) cat("\n\n========== ", title, " ==========\n", sep = "")

# ---- load ----
es <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE)
cd <- read_csv("data/nigeria/contacts_data.csv", show_col_types = FALSE)

# course label from the version tag on any course/quiz/module event
course_of <- function(v) case_when(
  str_detect(v %||% "", "classroom") ~ "Classroom mgmt",
  str_detect(v %||% "", "reading")   ~ "Reading",
  str_detect(v %||% "", "math")      ~ "Maths",
  str_detect(v %||% "", "wellbeing") ~ "Wellbeing",
  str_detect(v %||% "", "active")    ~ "Active/inclusive",
  TRUE ~ NA_character_
)

es <- es %>%
  mutate(
    course = course_of(source_version_id),
    event_date = as.Date(event_date),
    month = floor_date(event_date, "month")
  )

# the nine onboarding profile questions
onboarding_types <- c(
  "gender_reported",
  "grade_level_reported",
  "student_ages_reported",
  "main_challenge_reported",
  "class_size_reported",
  "materials_reported",
  "materials_tier_reported",
  "priority_outcome_reported",
  "learner_level_reported"
)

# contact-level attributes we will disaggregate by
contact_attrs <- cd %>%
  select(
    contact_id,
    group,
    female,
    cluster_label,
    num_messages,
    num_sessions,
    start_time,
    start_week
  )

banner("0. JOIN COVERAGE")
cat("event_schema contacts:", n_distinct(es$contact_id), "\n")
cat("contacts_data contacts:", nrow(cd), "\n")
cat("event contacts present in contacts_data:",
    sum(unique(es$contact_id) %in% cd$contact_id), "\n")


# ==========================================================================
# 1. FUNNEL — course-agnostic and per-course
# ==========================================================================
banner("1a. COURSE-AGNOSTIC FUNNEL (distinct contacts at each milestone)")
milestone <- function(t) es %>% filter(event_type == t) %>% distinct(contact_id) %>% nrow()
tibble(
  milestone = c("course_start", "quiz_interaction", "module_complete", "course_complete"),
  contacts = c(milestone("course_start"), milestone("quiz_interaction"),
               milestone("module_complete"), milestone("course_complete"))
) %>%
  mutate(pct_of_starts = round(100 * contacts / contacts[1], 1)) %>%
  print()

banner("1b. PER-COURSE FUNNEL (distinct contacts)")
ev_course <- function(t) es %>% filter(event_type == t, !is.na(course)) %>% distinct(contact_id, course)
started <- ev_course("course_start") %>% count(course, name = "started")
quizzed <- ev_course("quiz_interaction") %>% count(course, name = "quiz")
modc <- ev_course("module_complete") %>% count(course, name = "module_complete")
crsc <- ev_course("course_complete") %>% count(course, name = "course_complete")
started %>%
  full_join(quizzed, by = "course") %>%
  full_join(modc, by = "course") %>%
  full_join(crsc, by = "course") %>%
  arrange(desc(started)) %>%
  mutate(across(everything(), ~replace_na(.x, 0))) %>%
  mutate(
    quiz_rate = round(100 * quiz / started, 1),
    complete_rate = round(100 * course_complete / started, 1)
  ) %>%
  print()

banner("1c. UNTAGGED milestone events (recall floor check)")
es %>%
  filter(event_type %in% c("course_start", "quiz_interaction", "module_complete", "course_complete")) %>%
  group_by(event_type) %>%
  summarise(
    total_events = n(),
    tagged = sum(!is.na(course)),
    untagged = sum(is.na(course)),
    pct_tagged = round(100 * tagged / total_events, 1),
    .groups = "drop"
  ) %>%
  print()


# ==========================================================================
# 2. FUNNEL BY DISAGGREGATION (cluster, tenure cohort, gender)
# ==========================================================================
starters <- es %>% filter(event_type == "course_start") %>% distinct(contact_id)
quizzers <- es %>% filter(event_type == "quiz_interaction") %>% distinct(contact_id)
completers <- es %>% filter(event_type == "course_complete") %>% distinct(contact_id)

funnel_by <- function(attr) {
  base <- starters %>% left_join(contact_attrs, by = "contact_id")
  base %>%
    mutate(grp = .data[[attr]]) %>%
    group_by(grp) %>%
    summarise(
      starters = n(),
      reached_quiz = sum(contact_id %in% quizzers$contact_id),
      completed = sum(contact_id %in% completers$contact_id),
      .groups = "drop"
    ) %>%
    mutate(
      quiz_rate = round(100 * reached_quiz / starters, 1),
      complete_rate = round(100 * completed / starters, 1)
    )
}

banner("2a. FUNNEL BY CLUSTER (among starters)")
funnel_by("cluster_label") %>% print()

banner("2b. FUNNEL BY TENURE COHORT (Pilot vs Scale-up)")
funnel_by("group") %>% print()

banner("2c. FUNNEL BY GENDER (female flag from contacts_data)")
funnel_by("female") %>% print()


# ==========================================================================
# 3. TEMPORAL — course starts and toolkit content over calendar time
# ==========================================================================
banner("3a. COURSE STARTS BY MONTH x COURSE")
es %>%
  filter(event_type == "course_start", !is.na(course), !is.na(month)) %>%
  count(month, course) %>%
  pivot_wider(names_from = course, values_from = n, values_fill = 0) %>%
  arrange(month) %>%
  print(n = 30)

banner("3b. TOOLKIT/CHALLENGE CONTENT vs COURSE STARTS BY MONTH")
es %>%
  mutate(
    stream = case_when(
      event_type == "course_start" ~ "course_start",
      event_type %in% c("challenge_delivered", "energizer_delivered",
                        "wellbeing_moment_delivered", "toolkit_content_delivered") ~ "toolkit_content",
      TRUE ~ NA_character_
    )
  ) %>%
  filter(!is.na(stream), !is.na(month)) %>%
  count(month, stream) %>%
  pivot_wider(names_from = stream, values_from = n, values_fill = 0) %>%
  arrange(month) %>%
  print(n = 30)

banner("3c. ONBOARDING EVENTS BY MONTH (all nine question-types combined)")
es %>%
  filter(event_type %in% onboarding_types, !is.na(month)) %>%
  count(month, name = "onboarding_events") %>%
  arrange(month) %>%
  print(n = 30)


# ==========================================================================
# 4. TOOLKIT / CHALLENGE PATHWAY — volume and who
# ==========================================================================
banner("4a. TOOLKIT EVENT VOLUMES + DISTINCT CONTACTS")
es %>%
  filter(event_type %in% c("challenge_delivered", "energizer_delivered",
                           "wellbeing_moment_delivered", "toolkit_content_delivered")) %>%
  group_by(event_type) %>%
  summarise(events = n(), contacts = n_distinct(contact_id), .groups = "drop") %>%
  arrange(desc(events)) %>%
  print()

banner("4b. ANY TOOLKIT CONTACT — cluster split")
toolkit_contacts <- es %>%
  filter(event_type %in% c("challenge_delivered", "energizer_delivered",
                           "wellbeing_moment_delivered", "toolkit_content_delivered")) %>%
  distinct(contact_id)
toolkit_contacts %>%
  left_join(contact_attrs, by = "contact_id") %>%
  count(cluster_label, name = "toolkit_contacts") %>%
  print()
cat("total distinct toolkit contacts:", nrow(toolkit_contacts), "\n")


# ==========================================================================
# 5. GENDER RELIABILITY — repeated reports and cross-check vs contacts_data
# ==========================================================================
banner("5a. CONTACTS WITH MULTIPLE gender_reported EVENTS")
gender_events <- es %>%
  filter(event_type == "gender_reported", !is.na(value)) %>%
  distinct(contact_id, value)
gender_multi <- gender_events %>%
  group_by(contact_id) %>%
  summarise(n_distinct_values = n_distinct(value), .groups = "drop")
cat("contacts with >=1 gender value:", nrow(gender_multi), "\n")
cat("contacts with >1 DISTINCT gender value (conflict):",
    sum(gender_multi$n_distinct_values > 1), "\n")

banner("5b. EVENT gender vs contacts_data female flag")
# collapse event gender to a single modal value per contact for the cross-check
gender_mode <- gender_events %>%
  count(contact_id, value) %>%
  group_by(contact_id) %>%
  slice_max(n, n = 1, with_ties = FALSE) %>%
  ungroup() %>%
  select(contact_id, event_gender = value)
gender_mode %>%
  left_join(cd %>% select(contact_id, female), by = "contact_id") %>%
  mutate(female_flag = case_when(female == 1 ~ "female", female == 0 ~ "male/other", TRUE ~ "NA")) %>%
  count(event_gender, female_flag) %>%
  print(n = 30)


# ==========================================================================
# 6. ONBOARDING ANSWER DISTRIBUTIONS (what the answers show)
# ==========================================================================
for (t in onboarding_types) {
  banner(paste("6. ONBOARDING ANSWERS —", t))
  es %>%
    filter(event_type == t) %>%
    count(value, sort = TRUE) %>%
    mutate(pct = round(100 * n / sum(n), 1)) %>%
    head(12) %>%
    print()
}


# ==========================================================================
# 7. ONBOARDING COMPLETENESS + DEPTH vs ENGAGEMENT
# ==========================================================================
banner("7a. ONBOARDING DEPTH DISTRIBUTION (n distinct question-types answered, of 9)")
onb_depth <- es %>%
  filter(event_type %in% onboarding_types) %>%
  distinct(contact_id, event_type) %>%
  count(contact_id, name = "n_questions")
onb_depth %>% count(n_questions) %>% arrange(n_questions) %>% print(n = 12)
cat("contacts answering >=1 onboarding question:", nrow(onb_depth), "\n")

banner("7b. ONBOARDING DEPTH BY CLUSTER")
onb_depth %>%
  left_join(contact_attrs, by = "contact_id") %>%
  group_by(cluster_label) %>%
  summarise(
    contacts = n(),
    mean_questions = round(mean(n_questions), 2),
    median_questions = median(n_questions),
    .groups = "drop"
  ) %>%
  print()

banner("7c. STARTED A COURSE WITHOUT ANSWERING ANY ONBOARDING (is onboarding actually enforced?)")
starter_ids <- starters$contact_id
onb_ids <- onb_depth$contact_id
tibble(
  starters = length(starter_ids),
  starters_with_onboarding = sum(starter_ids %in% onb_ids),
  starters_without_onboarding = sum(!starter_ids %in% onb_ids)
) %>%
  mutate(pct_without = round(100 * starters_without_onboarding / starters, 1)) %>%
  print()

banner("7d. ONBOARDING DEPTH vs VOLUME (correlation with num_messages)")
depth_vol <- onb_depth %>% left_join(contact_attrs, by = "contact_id")
cat("cor(n_questions, num_messages):",
    round(cor(depth_vol$n_questions, depth_vol$num_messages, use = "complete.obs"), 3), "\n")
cat("cor(n_questions, num_sessions):",
    round(cor(depth_vol$n_questions, depth_vol$num_sessions, use = "complete.obs"), 3), "\n")


# ==========================================================================
# 8. COMPLETER CHARACTERISATION — who finishes, and do Reading/Maths overlap
# ==========================================================================
banner("8a. COURSE COMPLETERS PER COURSE (distinct contacts)")
completer_course <- es %>%
  filter(event_type == "course_complete", !is.na(course)) %>%
  distinct(contact_id, course)
completer_course %>% count(course, name = "completers") %>% arrange(desc(completers)) %>% print()

banner("8b. OVERLAP — do the same people finish Reading AND Maths?")
by_course_ids <- completer_course %>%
  group_by(course) %>%
  summarise(ids = list(contact_id), .groups = "drop") %>%
  deframe()
reading_ids <- by_course_ids[["Reading"]]
maths_ids <- by_course_ids[["Maths"]]
cat("Reading completers:", length(reading_ids), "\n")
cat("Maths completers:", length(maths_ids), "\n")
cat("finished BOTH Reading and Maths:", length(intersect(reading_ids, maths_ids)), "\n")
multi_course <- completer_course %>% count(contact_id, name = "n_courses_completed")
cat("completers finishing >1 distinct course:", sum(multi_course$n_courses_completed > 1), "\n")

banner("8c. WHO ARE THE COMPLETERS (profile of any course_complete contact)")
completer_ids <- completers$contact_id
cd %>%
  mutate(is_completer = contact_id %in% completer_ids) %>%
  group_by(is_completer) %>%
  summarise(
    n = n(),
    pct_power_user = round(100 * mean(cluster_label == "Power users", na.rm = TRUE), 1),
    pct_scaleup = round(100 * mean(group == "Scale-up", na.rm = TRUE), 1),
    pct_female = round(100 * mean(female == 1, na.rm = TRUE), 1),
    median_messages = median(num_messages, na.rm = TRUE),
    median_sessions = median(num_sessions, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  print()

banner("8d. COMPLETERS AS A SHARE OF POWER USERS")
power_ids <- cd %>% filter(cluster_label == "Power users") %>% pull(contact_id)
cat("power users:", length(power_ids), "\n")
cat("power users who completed any course:", sum(power_ids %in% completer_ids), "\n")
cat("pct of power users completing any course:",
    round(100 * sum(power_ids %in% completer_ids) / length(power_ids), 1), "\n")

cat("\n\n=== done ===\n")
