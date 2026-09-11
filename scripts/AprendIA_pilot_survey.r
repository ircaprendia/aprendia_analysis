
rm(list = ls())

#### Load packages ####
library(readxl)
library(tidyverse)
library(janitor)
library(broom)
library(scales)
library(psych)
library(emmeans)

#### Define variable groups ####
# label likerts
likert_agree_labels <- c(
  "0" = "Strongly disagree",
  "1" = "Disagree",
  "2" = "Neutral",
  "3" = "Agree",
  "4" = "Strongly agree"
)

digital_comfort_labels <- c(
  "0" = "Not at all comfortable",
  "1" = "Slightly comfortable",
  "2" = "Moderately comfortable",
  "3" = "Very comfortable",
  "4" = "Extremely comfortable"
)

prof_support_labels <- c(
  "Not at all/ never", "Rarely", "Sometimes", "Often"
)

likert_fourpoint_labels <- c(
  "Not at all", "A little", "Somewhat", "Very Much"
)

bot_use_labels <- c(
  "Never (0 times)", "Rarely (1-2 times)", "A few times (3-4 times)", "Multiple times (5-6 times)",
  "Many times (7+ times)"
)

standard_likert_columns <- c(
  "training_helpfulness",
  "bot_navigate",
  "bot_use_without_addtl_training",
  "goal_setting_reminders",
  "challenges_using",
  "bot_routines",
  "bot_lesson_prep",
  "bot_helped",
  "bot_relevance",
  "bot_satisfaction",
  "bot_recommend",
  "bot_continued_use"
)

prof_support_columns <- c(
  "prof_support_supervisor",
  "prof_support_teachers",
  "prof_support_friends",
  "prof_support_books",
  "prof_support_internet",
  "prof_support_bot"
)

likert_fourpoint_columns <- c(
  "confident_manage_classroom", "confident_students_engaged", "confident_adapt_lessons",
  "confident_use_resources", "confident_planning_lessons", "confident_students_understood", "motivated",
  "excited", "satisfied_help", "confident_improve_learning", "supported", "enjoy"
)

#### Define formulas ####
likert_to_numeric <- function(x) {
  dplyr::recode(
    x,
    "Strongly disagree" = 0,
    "Disagree" = 1,
    "Neutral" = 2,
    "Agree" = 3,
    "Strongly agree" = 4,
    "Not at all/ never" = 0,
    "Rarely" = 1,
    "Sometimes" = 2,
    "Often" = 3,
    "Not at all" = 0,
    "A little" = 1,
    "Somewhat" = 2,
    "Very Much" = 3
  )
}

#### Load data ####
#raw_data <- read_excel("data/Nigeria_AprendIA_baseline_survey (Responses).xlsx")
raw_data <- read_excel("data/Nigeria_AprendIA_endline_survey (Responses) - extended.xlsx")
var_labs <- read_csv("data/mini_codebook.csv")

var_names <- names(raw_data) %>%
  as_tibble() %>%
  left_join(var_labs, by = c("value" = "var_labels")) %>%
  pull(col_names_update)

names(raw_data) <- var_names

row_id <- c(1:nrow(raw_data))
raw_data$id <- row_id

#### Clean data ####
data_labeled <- raw_data %>%
  mutate(
    age_clean = str_remove_all(
      age,
      regex("in teaching|yeard|years|Years|old|yrs|yaer|year's|yeahs|I'm |I am |yr |Am |My is |and my |Forty-five \\(|year|\\)", ignore_case = TRUE)
    ),
    age_clean = case_when(
      age_clean == "01/02/1991" ~ as.character(time_length(interval(dmy("01/02/1991"), as.Date(timestamp)), "year")),
      age_clean == "1/1/1983" ~ as.character(time_length(interval(dmy("1/1/1983"), as.Date(timestamp)), "year")),
      age_clean == "17/8/1989" ~ as.character(time_length(interval(dmy("17/8/1989"), as.Date(timestamp)), "year")),
      age_clean == "2/05/1985" ~ as.character(time_length(interval(dmy("2/05/1985"), as.Date(timestamp)), "year")),
      age_clean == "1980.0" ~ as.character(time_length(interval(dmy("1/1/1980"), as.Date(timestamp)), "year")),
      age_clean == "1982.0" ~ as.character(time_length(interval(dmy("1/1/1982"), as.Date(timestamp)), "year")),
      age_clean == "1984.0" ~ as.character(time_length(interval(dmy("1/1/1984"), as.Date(timestamp)), "year")),
      age_clean == "1985.0" ~ as.character(time_length(interval(dmy("1/1/1985"), as.Date(timestamp)), "year")),
      age_clean == "1986.0" ~ as.character(time_length(interval(dmy("1/1/1986"), as.Date(timestamp)), "year")),
      age_clean == "1974.0" ~ as.character(time_length(interval(dmy("1/1/1974"), as.Date(timestamp)), "year")),
      TRUE ~ age_clean
    ),
    age_clean = as.numeric(age_clean),
    age_clean = case_when(
      age_clean < 18 ~ NA,
      TRUE ~ age_clean
    ),
    student_nums_clean = str_remove_all(
      student_nums,
      regex("\\(|\\)|to above|Students|students|and above|pupils|above|\\+|About|More than|Not less than|Over|an above", ignore_case = TRUE)
    ),
    student_nums_clean = case_when(
      str_detect(student_nums_clean, "hundred and twenty") ~ "120",
      student_nums_clean == "100 to 120" ~ "110",
      student_nums_clean == "150/120" ~ "135",
      student_nums_clean == "40-45" ~ "42",
      student_nums_clean == "40-50" ~ "45",
      student_nums_clean == "45 to 50" ~ "47",
      student_nums_clean == "45-50" ~ "47",
      student_nums_clean == "50 to 70" ~ "60",
      student_nums_clean == "50/57" ~ "53",
      student_nums_clean == "50/60" ~ "55",
      student_nums_clean == "80 =100" ~ "90",
      TRUE ~ student_nums_clean
    ),
    student_nums_clean = as.numeric(student_nums_clean)
  ) %>%
  mutate(
    role = case_when(
      role == "Sectional Head quality assurance" ~ "Head of quality assurance",
      role %in% c("Assistant head Teacher") ~ "Assistant Headteacher",
      role %in% c("Volunteer", "Volunteers") ~ "Volunteer teacher",
      TRUE ~ role
    )
  ) %>%
  separate_wider_delim(teaching_location, delim = " -- ", names = c("teaching_loc_state", "teaching_loc_lga")) %>%
  mutate(
    teaching_loc_lga = case_when(
      teaching_loc_lga == "MMC" ~ "MMC",
      TRUE ~ str_to_title(teaching_loc_lga)
    )
  ) %>%
  mutate(
    across(any_of(standard_likert_columns), ~ factor(., levels = 1:5, labels = likert_agree_labels, ordered = TRUE)),
    across(any_of(prof_support_columns), ~ factor(.x, levels = prof_support_labels, ordered = TRUE)),
    across(any_of(likert_fourpoint_columns), ~ factor(.x, levels = likert_fourpoint_labels, ordered = TRUE)),
    digital_comfort = factor(digital_comfort, levels = 1:5, labels = digital_comfort_labels),
    bot_use = factor(bot_use, levels = bot_use_labels)
  ) %>%
  mutate(
    bot_navigate_num = likert_to_numeric(bot_navigate),
    bot_use_without_addtl_training_num = likert_to_numeric(bot_use_without_addtl_training),
    goal_setting_reminders_num = likert_to_numeric(goal_setting_reminders),
    challenges_using_num = likert_to_numeric(challenges_using),
    challenges_using_rev = 5 - challenges_using_num,
    
    bot_routines_num = likert_to_numeric(bot_routines),
    bot_lesson_prep_num = likert_to_numeric(bot_lesson_prep),
    bot_helped_num = likert_to_numeric(bot_helped),
    bot_relevance_num = likert_to_numeric(bot_relevance),
    
    bot_satisfaction_num = likert_to_numeric(bot_satisfaction),
    bot_recommend_num = likert_to_numeric(bot_recommend),
    bot_continued_use_num = likert_to_numeric(bot_continued_use),
    
    bot_use_num = case_when(
      bot_use == "Never (0 times)" ~ 0,
      bot_use == "Rarely (1-2 times)" ~ 1,
      bot_use == "A few times (3-4 times)" ~ 2,
      bot_use == "Multiple times (5-6 times)" ~ 3,
      bot_use == "Many times (7+ times)" ~ 4,
      TRUE ~ NA_integer_
    ),
    
    digital_comfort_num = case_when(
      digital_comfort == "Not at all comfortable" ~ 0,
      digital_comfort == "Slightly comfortable" ~ 1,
      digital_comfort == "Moderately comfortable" ~ 2,
      digital_comfort == "Very comfortable" ~ 3,
      digital_comfort == "Extremely comfortable" ~ 4,
      TRUE ~ NA_integer_
    ),
    
    prof_support_supervisor_num = likert_to_numeric(prof_support_supervisor),
    prof_support_teachers_num = likert_to_numeric(prof_support_teachers),
    prof_support_friends_num = likert_to_numeric(prof_support_friends),
    prof_support_books_num = likert_to_numeric(prof_support_books),
    prof_support_internet_num = likert_to_numeric(prof_support_internet),
    prof_support_bot_num = likert_to_numeric(prof_support_bot),
    
    confident_manage_classroom_num = likert_to_numeric(confident_manage_classroom),
    confident_students_engaged_num = likert_to_numeric(confident_students_engaged),
    confident_adapt_lessons_num = likert_to_numeric(confident_adapt_lessons),
    confident_use_resources_num = likert_to_numeric(confident_use_resources),
    confident_planning_lessons_num = likert_to_numeric(confident_planning_lessons),
    confident_students_understood_num = likert_to_numeric(confident_students_understood),
    confident_improve_learning_num = likert_to_numeric(confident_improve_learning),
    
    motivated_num = likert_to_numeric(motivated),
    excited_num = likert_to_numeric(excited),
    satisfied_help_num = likert_to_numeric(satisfied_help),
    supported_num = likert_to_numeric(supported),
    enjoy_num = likert_to_numeric(enjoy)
  ) %>%
  # Subscales
  mutate(
    usability = rowMeans(dplyr::select(
      ., bot_navigate_num, bot_use_without_addtl_training_num, goal_setting_reminders_num,
      challenges_using_rev
    ), na.rm = TRUE),
    usefulness = rowMeans(dplyr::select(
      ., bot_routines_num, bot_lesson_prep_num, bot_helped_num, bot_relevance_num
    ), na.rm = TRUE),
    satisfaction_impact = rowMeans(dplyr::select(
      ., bot_satisfaction_num, bot_recommend_num, bot_continued_use_num
    ), na.rm = TRUE),
    confidence = rowMeans(dplyr::select(
      ., confident_manage_classroom_num, confident_students_engaged_num, confident_adapt_lessons_num,
      confident_use_resources_num, confident_planning_lessons_num, confident_students_understood_num,
      confident_improve_learning_num
    ), na.rm = TRUE),
    prof_support_nonbot_num = rowMeans(dplyr::select(
      ., prof_support_supervisor_num,prof_support_teachers_num, prof_support_friends_num,
      prof_support_internet_num, prof_support_books_num
    ), na.rm = TRUE)
  )

# split multi-select for class levels
data_class_dummy <- data_labeled %>%
  mutate(class = case_when(class == "JSS 3," ~ "JSS 3", TRUE ~ class)) %>%
  separate_rows(class, sep = ",\\s*") %>%
  mutate(
    class = str_trim(str_to_title(class)),
    class_clean = case_when(
      class %in% c("6.0", "Primary six", "Primary Six", "Primary. 6") ~ "Primary 6",
      class %in% c("Jss 1", "Jss 2", "Jss 3", "Jss") ~ "JSS",
      class %in% c("Nursery 1", "Nursery 2") ~ "Nursery",
      class %in% c("Assistant Headteacher", "Basic Literacy In An Informal Learning Centre") ~ "Other",
      TRUE ~ class
#    ),
#    class_clean = case_when(
#      class_clean %in% c("Primary 1", "Primary 2", "Primary 3") ~ "Primary lower",
#      class_clean %in% c("Primary 4", "Primary 5", "Primary 6") ~ "Primary upper",
#      TRUE ~ class_clean
    )
  ) %>%
  mutate(value = 1) %>%
  dplyr::select(id, class_clean, value) %>%
  distinct() %>%
  arrange(class_clean) %>%
  pivot_wider(names_from = class_clean, values_from = value, names_prefix = "class_", values_fill = 0) %>%
  clean_names()

data_subjects_dummy <- data_labeled %>%
  mutate(
    subjects = str_replace_all(subjects, regex("Local Languages \\(.*?\\)", ignore_case = TRUE), "Local Languages"),
    subjects = case_when(
      subjects == "Basic Science and Technology," ~ "Basic Science and Technology",
      subjects == "Computer Studies," ~ "Computer Studies",
      subjects == "English, Computer Studies," ~ "English, Computer Studies",
      subjects == "English," ~ "English",
      TRUE ~ subjects
    )
  ) %>%
  separate_rows(subjects, sep = ",\\s*") %>%
  mutate(
    subjects = str_to_title(subjects),
    subjects_clean = case_when(
      subjects %in% c("Agricultural Science", "Agric", "Agriculture Science") ~ "Agriculture",
      subjects == "Science" ~ "Basic Science And Technology",
      subjects %in% c("Phe", "Health Education") ~ "Physical Health Education",
      subjects == "Hausa Language" ~ "Local Languages",
      subjects == "National Values Education" ~ "Civic Education",
      TRUE ~ subjects
    ),
    subjects_clean = case_when(
      subjects_clean %in% c("English", "Mathematics", "Social Studies", "Computer Studies", "Local Languages", "Civic Education", "Religious Studies") ~ subjects_clean,
      subjects_clean == "Basic Science and Technology" ~ "Science",
      subjects_clean == "Cultural and Creative Arts" ~ "Art",
      TRUE ~ "Other"
    )
  ) %>%
  mutate(value = 1) %>%
  dplyr::select(id, subjects_clean, value) %>%
  distinct() %>%
  arrange(subjects_clean) %>%
  pivot_wider(names_from = subjects_clean, values_from = value, names_prefix = "subject_", values_fill = 0) %>%
  clean_names()

data_labeled_dummies <- data_labeled %>%
  left_join(data_class_dummy, by = "id") %>%
  left_join(data_subjects_dummy, by = "id")

# Cronbach's alpha
alpha(dplyr::select(data_labeled, bot_navigate_num, bot_use_without_addtl_training_num,
                    goal_setting_reminders_num, challenges_using_rev))   # Usability
alpha(dplyr::select(data_labeled, bot_routines_num, bot_lesson_prep_num,
                    bot_helped_num, bot_relevance_num))                  # Usefulness
alpha(dplyr::select(data_labeled, bot_satisfaction_num, bot_recommend_num,
                    bot_continued_use_num))                               # Satisfaction & Impact
alpha(dplyr::select(data_labeled, contains("confident_")))
data_labeled %>% dplyr::select(contains("confident_")) %>% dplyr::select(contains("_num")) %>% alpha() %>% summary()

# Impute median age and student_nums for missing values
median_age <- median(data_labeled$age_clean, na.rm = TRUE)
data_labeled_dummies$age_clean[is.na(data_labeled_dummies$age_clean)] <- median_age
median_student_nums <- median(data_labeled$student_nums_clean, na.rm = TRUE)
data_labeled_dummies$student_nums_clean[is.na(data_labeled_dummies$student_nums_clean)] <- median_student_nums

# Demographics plot
data_labeled_dummies %>%
  mutate(
    Gender = gender
  ) %>%
  ggplot(aes(x = age_clean, fill = Gender)) +
  geom_histogram() +
  facet_grid(teaching_loc_state ~ role) +
  scale_color_viridis(discrete = TRUE) +
  scale_fill_viridis(discrete = TRUE) +
  labs(
    title = NULL,
    x = "Age of respondents",
    y = "Count"
  ) +
  theme_minimal(base_size = 13, base_family = "Roboto Mono") +
  theme(
    legend.position = "top",
    panel.grid.minor.y = element_blank(),
    panel.grid.minor.x = element_blank(),
    plot.background = element_rect(fill = "grey97", color = NA),
    plot.title = element_text(
      family = "Fira Sans",
      size = 18,
      hjust = .5,
      margin = margin(b = 20)
    ),
    axis.title.x = element_text(margin = margin(t = 15)),
    axis.title.y = element_text(margin = margin(r = 15))
  )

# Class totals
data_class_dummy %>%
  pivot_longer(-id) %>%
  filter(value == 1) %>%
  group_by(name) %>%
  summarise(n = n()) %>%
  ggplot(aes(x = reorder(name, n), y = n, fill = n)) + 
  geom_bar(stat = "identity") + 
  coord_flip() +
  #  facet_grid(~ partner) +
  scale_fill_viridis() +
  labs(
    x = NULL,
    y = "Number of teachers"
  ) +
  theme_minimal(base_size = 13, base_family = "Open Sans") +
  theme(
    axis.text.x = element_text(family = "Roboto Mono", size = 10),
    axis.title.x = element_text(margin = margin(t = 20)),
    strip.text = element_text(size = 13, margin = margin(b = 20)),
    legend.position = "none",
    panel.grid.major.y = element_blank(),
    panel.grid.minor.y = element_blank(),
    plot.background = element_rect(fill = "grey97", color = NA)
  )

# Subject totals
data_subjects_dummy %>%
  pivot_longer(-id) %>%
  filter(value == 1) %>%
  group_by(name) %>%
  summarise(n = n()) %>%
  ggplot(aes(x = reorder(name, n), y = n, fill = n)) + 
  geom_bar(stat = "identity") + 
  coord_flip() +
  #  facet_grid(~ partner) +
  scale_fill_viridis() +
  labs(
    x = NULL,
    y = "Number of teachers"
  ) +
  theme_minimal(base_size = 13, base_family = "Open Sans") +
  theme(
    axis.text.x = element_text(family = "Roboto Mono", size = 10),
    axis.title.x = element_text(margin = margin(t = 20)),
    strip.text = element_text(size = 13, margin = margin(b = 20)),
    legend.position = "none",
    panel.grid.major.y = element_blank(),
    panel.grid.minor.y = element_blank(),
    plot.background = element_rect(fill = "grey97", color = NA)
  )

# Analysis
vector_controls <- data_labeled_dummies %>% select(contains("class_"), contains("subject_"), -teaching_class_structure, -subject_other, -class_other) %>% names()
vector_predictors <- c("age_clean", "digital_comfort_num", "bot_use_num", "student_nums_clean", "gender", "teaching_loc_state", "teaching_area")
vector_predictors_confid <- c("age_clean", "digital_comfort_num", "student_nums_clean", "gender", "teaching_loc_state", "teaching_area")
vector_predictors_botuse <- c("age_clean", "digital_comfort_num", "confidence", "student_nums_clean", "gender", "teaching_loc_state", "teaching_area")

# Combine controls into a formula string
formula_str_satis <- paste("satisfaction_impact", " ~ ", paste(vector_predictors, collapse = " + "), " + ", paste(vector_controls, collapse = " + "))
formula_str_useful <- paste("usefulness", " ~ ", paste(vector_predictors, collapse = " + "), " + ", paste(vector_controls, collapse = " + "))
formula_str_usab <- paste("usability", " ~ ", paste(vector_predictors, collapse = " + "), " + ", paste(vector_controls, collapse = " + "))
formula_str_confid <- paste("confidence", " ~ ", paste(vector_predictors_confid, collapse = " + "), " + ", paste(vector_controls, collapse = " + "))
formula_str_botuse <- paste("bot_use_num", " ~ ", paste(vector_predictors_botuse, collapse = " + "), " + ", paste(vector_controls, collapse = " + "))

# Convert to formula object
model_formula_satis <- as.formula(formula_str_satis)
model_formula_useful <- as.formula(formula_str_useful)
model_formula_usab <- as.formula(formula_str_usab)
model_formula_confid <- as.formula(formula_str_confid)
model_formula_botuse <- as.formula(formula_str_botuse)

# Run linear regression
mod_satis <- lm(model_formula_satis, data = data_labeled_dummies)
mod_useful <- lm(model_formula_useful, data = data_labeled_dummies)
mod_usab <- lm(model_formula_usab, data = data_labeled_dummies)
mod_confid <- lm(model_formula_confid, data = data_labeled_dummies)
mod_botuse <- lm(model_formula_botuse, data = data_labeled_dummies)

significant_terms <- c(
  tidy(mod_satis) %>% filter(p.value <= .1) %>% pull(term),
  tidy(mod_useful) %>% filter(p.value <= .1) %>% pull(term),
  tidy(mod_usab) %>% filter(p.value <= .1) %>% pull(term)
) %>% unique()

significant_terms2 <- c(
  tidy(mod_confid) %>% filter(p.value <= .1) %>% pull(term),
  tidy(mod_botuse) %>% filter(p.value <= .1) %>% pull(term)
) %>% unique()

mod_tidy <- bind_rows(
  list("Satisfaction" = tidy(mod_satis, exponentiate = TRUE, conf.int = TRUE),
       "Usefulness" = tidy(mod_useful, exponentiate = TRUE, conf.int = TRUE),
       "Usability" = tidy(mod_usab, exponentiate = TRUE, conf.int = TRUE)),
  .id = "id"
) %>%
  filter(term %in% significant_terms) %>%
  mutate(significant = ifelse(p.value <= 0.1, "Significant", "Not Significant"))

mod_tidy2 <- bind_rows(
  list("Confidence" = tidy(mod_confid, exponentiate = TRUE, conf.int = TRUE),
       "Bot use" = tidy(mod_botuse, exponentiate = TRUE, conf.int = TRUE)),
  .id = "id"
) %>%
  filter(term %in% significant_terms2) %>%
  mutate(significant = ifelse(p.value <= 0.1, "Significant", "Not Significant"))

mod_tidy %>%
  filter(term != "(Intercept)") %>%
  ggplot(aes(x = term, y = estimate, colour = significant)) +
  geom_hline(yintercept = 1, linetype = "dashed", color = "gray") +
  geom_point(size = 3) +
  geom_errorbar(aes(ymin = conf.low, ymax = conf.high), width = 0.2) +
  coord_flip() +
  facet_grid(~ id) +
  scale_color_manual(values = c("Significant" = "purple", "Not Significant" = "gray")) +
  labs(
    x = NULL,
    y = "Odds ratio of effect"
  ) +
  theme_minimal(base_size = 13, base_family = "Open Sans") +
  theme(
    axis.text.x = element_text(family = "Roboto Mono", size = 10),
    axis.title.x = element_text(margin = margin(t = 20)),
    strip.text = element_text(size = 13, margin = margin(b = 20)),
    legend.position = "none",
    panel.grid.major.y = element_blank(),
    panel.grid.minor.y = element_blank(),
    plot.background = element_rect(fill = "grey97", color = NA)
  )

mod_tidy2 %>%
  filter(term != "(Intercept)") %>%
  ggplot(aes(x = term, y = estimate, colour = significant)) +
  geom_hline(yintercept = 1, linetype = "dashed", color = "gray") +
  geom_point(size = 3) +
  geom_errorbar(aes(ymin = conf.low, ymax = conf.high), width = 0.2) +
  coord_flip() +
  facet_grid(~ id) +
  scale_color_manual(values = c("Significant" = "purple", "Not Significant" = "gray")) +
  labs(
    x = NULL,
    y = "Odds ratio of effect"
  ) +
  theme_minimal(base_size = 13, base_family = "Open Sans") +
  theme(
    axis.text.x = element_text(family = "Roboto Mono", size = 10),
    axis.title.x = element_text(margin = margin(t = 20)),
    strip.text = element_text(size = 13, margin = margin(b = 20)),
    legend.position = "none",
    panel.grid.major.y = element_blank(),
    panel.grid.minor.y = element_blank(),
    plot.background = element_rect(fill = "grey97", color = NA)
  )

data_labeled_dummies %>%
  dplyr::select(
    prof_support_supervisor_num, prof_support_teachers_num, prof_support_friends_num,
    prof_support_books_num, prof_support_internet_num, prof_support_bot_num
  ) %>%
  pivot_longer(cols = everything()) %>%
  group_by(name) %>%
  summarise(value = mean(value), .groups = "drop") %>%
  ggplot(aes(x = reorder(name, value), y = value, fill = value)) + 
  geom_bar(stat = "identity") + 
  coord_flip() +
  #  facet_grid(~ partner) +
  scale_fill_viridis() +
  labs(
    x = NULL,
    y = "Mean support score"
  ) +
  theme_minimal(base_size = 13, base_family = "Open Sans") +
  theme(
    axis.text.x = element_text(family = "Roboto Mono", size = 10),
    axis.title.x = element_text(margin = margin(t = 20)),
    strip.text = element_text(size = 13, margin = margin(b = 20)),
    legend.position = "none",
    panel.grid.major.y = element_blank(),
    panel.grid.minor.y = element_blank(),
    plot.background = element_rect(fill = "grey97", color = NA)
  )





# count cleaned class & subject levels
class_distribution <- class_separated %>%
  count(class, sort = TRUE)
print(class_distribution)

subject_distribution <- subject_separated %>%
  count(subjects, sort = TRUE)
print(subject_distribution)

data_subjects_dummy %>%
  pivot_longer(-id) %>%
  filter(value == 1) %>%
  group_by(name) %>%
  summarise(n = n()) %>%
  arrange(desc(n))



mod <- lm(
  satisfaction_impact ~ bot_use + gender + teaching_loc_lga + teaching_area + teaching_class_structure ,
  data = data_labeled_dummies
)


# prepare plots
vars_to_plot <- c(
  "class", "state", "gender", "subjects", "age", "role",
  "digital_comfort", "bot_use", "bot_use_intended", "training_helpfulness",
  "bot_navigate", "bot_use_without_addtl_training", "goal_setting_reminders",
  "challenges_using", "bot_routines", "bot_lesson_prep", "bot_helped",
  "bot_relevance", "bot_satisfaction", "bot_recommend", "bot_continued_use"
)

vars_to_plot <- intersect(vars_to_plot, names(data_labeled))
unique_counts <- sapply(data_labeled[, vars_to_plot, drop = FALSE], function(x) dplyr::n_distinct(x, na.rm = TRUE))
likert_vars <- intersect(c(standard_likert_columns, "digital_comfort"), names(data_labeled))

# Align labels to columns
aligned_labels <- setNames(as.character(var_labels), col_names)

# plot by gender
for (var in vars_to_plot) {
  title_text <- if (!is.null(aligned_labels[[var]]) && !is.na(aligned_labels[[var]])) aligned_labels[[var]] else var
  
  if (var %in% likert_vars) {
    group_totals <- data_labeled %>%
      group_by(.data[[var]]) %>%
      summarise(total = n(), .groups = "drop")
    
    p <- ggplot(data_labeled, aes(x = .data[[var]], fill = gender)) +
      geom_bar(stat = "count", position = position_dodge(width = 0.9), color = "black") +
      geom_text(stat = "count", aes(label = paste0("(", ..count.., ")")),
                position = position_dodge(width = 0.9), vjust = -0.5, size = 3) +
      annotate("text",
               x = seq_along(unique(data_labeled[[var]])),
               y = -2,
               label = paste0("(", group_totals$total, ")"),
               fontface = "bold", size = 4) +
      labs(title = paste0(title_text, " (by Gender)"), x = NULL, y = "Count", fill = "Gender") +
      scale_y_continuous(labels = comma, limits = c(-4, NA)) +
      theme_minimal() +
      theme(axis.text.x = element_text(face = "bold"),
            plot.title = element_text(face = "bold", hjust = 0.5))
    
    print(p)
    
  } else if (unique_counts[[var]] > 7) {
    pie_data <- data_labeled %>%
      filter(!is.na(.data[[var]])) %>%
      count(.data[[var]]) %>%
      mutate(prop = n / sum(n))
    
    p <- ggplot(pie_data, aes(x = "", y = prop, fill = .data[[var]])) +
      geom_col(width = 1, color = "white") +
      coord_polar(theta = "y") +
      geom_text(aes(label = paste0(scales::percent(prop, accuracy = 1), "\n(", n, ")")),
                position = position_stack(vjust = 0.5), color = "white", size = 3) +
      labs(title = paste0(title_text, " (Total)"), x = NULL, y = NULL, fill = var) +
      theme_void() +
      theme(plot.title = element_text(face = "bold", hjust = 0.5))
    
    print(p)
    
  } else {
    totals <- data_labeled %>%
      group_by(.data[[var]]) %>%
      summarise(n_total = n(), .groups = "drop")
    
    p <- ggplot(data_labeled, aes(x = .data[[var]], fill = gender)) +
      geom_bar(position = "fill", color = "black") +
      geom_text(aes(label = ..count..),
                stat = "count", position = position_fill(vjust = 0.5),
                color = "white", size = 3) +
      annotate("text",
               x = seq_along(unique(data_labeled[[var]])),
               y = -0.07,
               label = paste0("(", totals$n_total, ")"),
               fontface = "bold", size = 4) +
      labs(title = paste0(title_text, " (by Gender)"), x = NULL, y = "Proportion", fill = "Gender") +
      scale_y_continuous(labels = percent_format(), limits = c(-0.15, 1)) +
      coord_cartesian(clip = "off") +
      theme_minimal() +
      theme(axis.text.x = element_text(face = "bold", angle = 45, hjust = 1),
            plot.title = element_text(face = "bold", hjust = 0.5))
    
    print(p)
  }
}

# plot by state
for (var in vars_to_plot) {
  title_text <- if (!is.null(aligned_labels[[var]]) && !is.na(aligned_labels[[var]])) aligned_labels[[var]] else var
  
  if (var %in% likert_vars) {
    group_totals <- data_labeled %>%
      group_by(.data[[var]]) %>%
      summarise(total = n(), .groups = "drop")
    
    p <- ggplot(data_labeled, aes(x = .data[[var]], fill = state)) +
      geom_bar(stat = "count", position = position_dodge(width = 0.9), color = "black") +
      geom_text(stat = "count", aes(label = paste0("(", ..count.., ")")),
                position = position_dodge(width = 0.9), vjust = -0.5, size = 3) +
      annotate("text",
               x = seq_along(unique(data_labeled[[var]])),
               y = -2,
               label = paste0("(", group_totals$total, ")"),
               fontface = "bold", size = 4) +
      labs(title = paste0(title_text, " (by State)"), x = NULL, y = "Count", fill = "State") +
      scale_y_continuous(labels = comma, limits = c(-4, NA)) +
      theme_minimal() +
      theme(axis.text.x = element_text(face = "bold"),
            plot.title = element_text(face = "bold", hjust = 0.5))
    
    print(p)
    
  } else if (unique_counts[[var]] > 7) {
    pie_data <- data_labeled %>%
      filter(!is.na(.data[[var]])) %>%
      count(.data[[var]]) %>%
      mutate(prop = n / sum(n))
    
    p <- ggplot(pie_data, aes(x = "", y = prop, fill = .data[[var]])) +
      geom_col(width = 1, color = "white") +
      coord_polar(theta = "y") +
      geom_text(aes(label = paste0(scales::percent(prop, accuracy = 1), "\n(", n, ")")),
                position = position_stack(vjust = 0.5), color = "white", size = 3) +
      labs(title = paste0(title_text, " (Total)"), x = NULL, y = NULL, fill = var) +
      theme_void() +
      theme(plot.title = element_text(face = "bold", hjust = 0.5))
    
    print(p)
    
  } else {
    totals <- data_labeled %>%
      group_by(.data[[var]]) %>%
      summarise(n_total = n(), .groups = "drop")
    
    p <- ggplot(data_labeled, aes(x = .data[[var]], fill = state)) +
      geom_bar(position = "fill", color = "black") +
      geom_text(aes(label = ..count..),
                stat = "count", position = position_fill(vjust = 0.5),
                color = "white", size = 3) +
      annotate("text",
               x = seq_along(unique(data_labeled[[var]])),
               y = -0.07,
               label = paste0("(", totals$n_total, ")"),
               fontface = "bold", size = 4) +
      labs(title = paste0(title_text, " (by State)"), x = NULL, y = "Proportion", fill = "State") +
      scale_y_continuous(labels = percent_format(), limits = c(-0.15, 1)) +
      coord_cartesian(clip = "off") +
      theme_minimal() +
      theme(axis.text.x = element_text(face = "bold", angle = 45, hjust = 1),
            plot.title = element_text(face = "bold", hjust = 0.5))
    
    print(p)
  }
}

# horizontal bar plot of class
ggplot(class_distribution, aes(x = reorder(class, n), y = n, fill = class)) +
  geom_bar(stat = "identity") +
  coord_flip() +
  labs(
    title = "Distribution of Class Selections",
    x = "Class",
    y = "Number of Respondents"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

# analytics
likert_to_numeric <- function(x) {
  dplyr::recode(x,
                "Strongly disagree" = 1,
                "Disagree" = 2,
                "Neutral" = 3,
                "Agree" = 4,
                "Strongly agree" = 5)
}

data_labeled <- data_labeled %>%
  mutate(
    bot_navigate_num = likert_to_numeric(bot_navigate),
    bot_use_without_addtl_training_num = likert_to_numeric(bot_use_without_addtl_training),
    goal_setting_reminders_num = likert_to_numeric(goal_setting_reminders),
    challenges_using_num = likert_to_numeric(challenges_using),
    challenges_using_rev = 6 - challenges_using_num,
    
    bot_routines_num = likert_to_numeric(bot_routines),
    bot_lesson_prep_num = likert_to_numeric(bot_lesson_prep),
    bot_helped_num = likert_to_numeric(bot_helped),
    bot_relevance_num = likert_to_numeric(bot_relevance),
    
    bot_satisfaction_num = likert_to_numeric(bot_satisfaction),
    bot_recommend_num = likert_to_numeric(bot_recommend),
    bot_continued_use_num = likert_to_numeric(bot_continued_use)
  )

# Subscales
data_labeled <- data_labeled %>%
  mutate(
    usability = rowMeans(dplyr::select(., bot_navigate_num, bot_use_without_addtl_training_num,
                                       goal_setting_reminders_num, challenges_using_rev), na.rm = TRUE),
    usefulness = rowMeans(dplyr::select(., bot_routines_num, bot_lesson_prep_num,
                                        bot_helped_num, bot_relevance_num), na.rm = TRUE),
    satisfaction_impact = rowMeans(dplyr::select(., bot_satisfaction_num, bot_recommend_num,
                                                 bot_continued_use_num), na.rm = TRUE)
  )

# Cronbach's alpha
alpha(dplyr::select(data_labeled, bot_navigate_num, bot_use_without_addtl_training_num,
                    goal_setting_reminders_num, challenges_using_rev))   # Usability
alpha(dplyr::select(data_labeled, bot_routines_num, bot_lesson_prep_num,
                    bot_helped_num, bot_relevance_num))                  # Usefulness
alpha(dplyr::select(data_labeled, bot_satisfaction_num, bot_recommend_num,
                    bot_continued_use_num))                               # Satisfaction & Impact

# Categorical predictors and numeric covariate
data_labeled <- data_labeled %>%
  mutate(
    gender = factor(gender),
    age_group = factor(age_group, ordered = TRUE),
    state = factor(state),
    digital_comfort_num = dplyr::recode(digital_comfort,
                                        "Not at all comfortable" = 1,
                                        "Slightly comfortable" = 2,
                                        "Moderately comfortable" = 3,
                                        "Very comfortable" = 4,
                                        "Extremely comfortable" = 5),
    bot_use = factor(bot_use,
                     levels = c("Never (0 times)",
                                "Rarely (1-2 times)",
                                "A few times (3-4 times)",
                                "Often (5-6 times)",
                                "Very often (7+ times)"),
                     ordered = TRUE)
  )

# Models
model_satisfaction_simple <- lm(
  satisfaction_impact ~ gender + age_group + state + digital_comfort_num + bot_use,
  data = data_labeled
)
summary(model_satisfaction_simple)

# EMM for bot_use
emm_bot_use <- emmeans(model_satisfaction_simple, ~ bot_use)

plot1_line <- ggplot(as.data.frame(emm_bot_use), aes(x = bot_use, y = emmean, group = 1)) +
  geom_line(color = "seagreen", linewidth = 1.2) +
  geom_point(size = 3, color = "seagreen") +
  geom_errorbar(aes(ymin = lower.CL, ymax = upper.CL), width = 0.15, color = "gray30") +
  labs(title = "Predicted Satisfaction by Bot Use Frequency",
       x = "Bot Use Frequency", y = "Predicted Satisfaction Score") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
print(plot1_line)

# Prediction across digital comfort
newdata <- data.frame(
  gender = "Female",
  age_group = "25-34",
  state = "Adamawa",
  bot_use = "Never (0 times)",
  digital_comfort_num = seq(1, 5, by = 0.1)
)
newdata$pred <- predict(model_satisfaction_simple, newdata = newdata)

plot2 <- ggplot(newdata, aes(x = digital_comfort_num, y = pred)) +
  geom_line(color = "darkgreen", linewidth = 1.2) +
  geom_point(color = "darkgreen", size = 2) +
  labs(title = "Predicted Satisfaction by Digital Comfort",
       x = "Digital Comfort (1 = Not at all, 5 = Extremely)", y = "Predicted Satisfaction Score") +
  theme_minimal()
print(plot2)

# Usefulness model
model_usefulness_simple <- lm(
  usefulness ~ gender + age_group + state + digital_comfort_num + bot_use,
  data = data_labeled
)
summary(model_usefulness_simple)

emm_bot_use_usefulness <- emmeans(model_usefulness_simple, ~ bot_use)

plot_usefulness_line <- ggplot(as.data.frame(emm_bot_use_usefulness),
                               aes(x = bot_use, y = emmean, group = 1)) +
  geom_line(color = "seagreen", linewidth = 1.2) +
  geom_point(size = 3, color = "seagreen") +
  geom_errorbar(aes(ymin = lower.CL, ymax = upper.CL), width = 0.15, color = "gray30") +
  labs(title = "Predicted Usefulness by Bot Use Frequency",
       x = "Bot Use Frequency", y = "Predicted Usefulness Score") +
  theme_minimal() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
print(plot_usefulness_line)

# Predicted Usefulness vs Digital Comfort
pred_df_usefulness <- data.frame(
  gender = "Female",
  age_group = "25-34",
  state = "Adamawa",
  bot_use = "Never (0 times)",
  digital_comfort_num = seq(1, 5, by = 0.1)
)
pred_df_usefulness$predicted <- predict(model_usefulness_simple, newdata = pred_df_usefulness, interval = "confidence")

plot_usefulness_comfort <- ggplot(pred_df_usefulness, aes(x = digital_comfort_num, y = predicted[, "fit"])) +
  geom_line(color = "darkblue", linewidth = 1.2) +
  geom_ribbon(aes(ymin = predicted[, "lwr"], ymax = predicted[, "upr"]), alpha = 0.2) +
  labs(title = "Predicted Usefulness by Digital Comfort",
       x = "Digital Comfort (1 = Not at all, 5 = Extremely)",
       y = "Predicted Usefulness Score") +
  theme_minimal()
print(plot_usefulness_comfort)

# Summary counts
mean(data_labeled$gender == "Female", na.rm = TRUE) * 100
table(data_labeled$gender)
prop.table(table(data_labeled$gender)) * 100
