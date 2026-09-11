
library(tidyverse)

# Assumes your classified dataset is called `sessions_classified`
# and has columns: session_type, which_course, in_msgs_per_session,
# first_message_text, all_messages

# --- 1. COURSE POPULARITY ---
# Which courses are most selected (any engagement, not just completion)

course_popularity <- classified_sessions %>%
  filter(!is.na(which_course)) %>%
  count(which_course, sort = TRUE) %>%
  mutate(pct = round(n / sum(n) * 100, 1))

print(course_popularity)

# --- 2. MODULE PROGRESSION BY COURSE ---
# How often are teachers actually progressing through each course

module_by_course <- classified_sessions %>%
  filter(session_type == "Module progression") %>%
  count(which_course, sort = TRUE) %>%
  mutate(pct = round(n / sum(n) * 100, 1))

print(module_by_course)

# --- 3. DEMAND SIGNAL: QUESTION TOPICS ---
# What are teachers asking about? Uses question subtype if you coded it
# If not, falls back to keyword matching on first_message_text

question_topics <- classified_sessions %>%
  filter(session_type %in% c("Question asking", "Quick question")) %>%
  count(subtype, sort = TRUE) %>%
  mutate(pct = round(n / sum(n) * 100, 1))

print(question_topics)

# --- 4. DEMAND vs SUPPLY GAP ---
# Compare what teachers ask about vs what module content covers

demand <- classified_sessions %>%
  filter(session_type %in% c("Question asking", "Quick question")) %>%
  count(subtype) %>%
  mutate(demand_pct = round(n / sum(n) * 100, 1)) %>%
  rename(topic = subtype)

supply <- classified_sessions %>%
  filter(session_type == "Module progression") %>%
  count(which_course) %>%
  mutate(supply_pct = round(n / sum(n) * 100, 1)) %>%
  rename(topic = which_course)

gap_table <- full_join(demand, supply, by = "topic") %>%
  mutate(
    demand_pct = replace_na(demand_pct, 0),
    supply_pct = replace_na(supply_pct, 0),
    gap = demand_pct - supply_pct
  ) %>%
  arrange(desc(gap))

print(gap_table)

# --- 5. LESSON/CONTENT REQUESTS BY TOPIC ---
# Separate from question asking — teachers explicitly requesting content

lesson_requests <- classified_sessions %>%
  filter(session_type == "Lesson/content request") %>%
  count(subtype, sort = TRUE) %>%
  mutate(pct = round(n / sum(n) * 100, 1))

print(lesson_requests)

# --- 6. MODULE START COUNTS (from clean_message_data) ---
# Unique teachers who started each module

mod_starts <- clean_message_data %>%
  summarise(across(ends_with("_mod1_start") | ends_with("_mod2_start") | 
                     ends_with("_mod3_start") | ends_with("_mod4_start") | 
                     ends_with("_mod5_start"), 
                   ~ sum(. == 1, na.rm = TRUE))) %>%
  pivot_longer(everything(), names_to = "module", values_to = "n_starts")

print(mod_starts)

# --- 7. COURSE-LEVEL FUNNEL ---
# How many teachers started mod1 vs mod2 vs mod3 etc per course

# Raw starts (includes restarts)
funnel_raw <- clean_message_data %>%
  summarise(across(starts_with("reading_mod") | 
                     starts_with("maths_mod") | 
                     starts_with("classroom_mod"),
                   ~ sum(. == 1, na.rm = TRUE))) %>%
  pivot_longer(everything(), names_to = "module", values_to = "n_raw")

# Unique teachers who ever started each module
funnel_unique <- clean_message_data %>%
  group_by(contact_id) %>%
  summarise(across(starts_with("reading_mod") | 
                     starts_with("maths_mod") | 
                     starts_with("classroom_mod"),
                   ~ max(., na.rm = TRUE))) %>%  # 1 if they ever hit it
  ungroup() %>%
  summarise(across(starts_with("reading_mod") | 
                     starts_with("maths_mod") | 
                     starts_with("classroom_mod"),
                   ~ sum(. == 1, na.rm = TRUE))) %>%
  pivot_longer(everything(), names_to = "module", values_to = "n_unique")

# Join and calculate restart rate
funnel_combined <- left_join(funnel_raw, funnel_unique, by = "module") %>%
  mutate(
    course = case_when(
      str_starts(module, "reading")   ~ "Reading",
      str_starts(module, "maths")     ~ "Maths",
      str_starts(module, "classroom") ~ "Classroom"
    ),
    mod_number = str_extract(module, "mod\\d+"),
    restart_rate = round((n_raw - n_unique) / n_unique * 100, 1)
  ) %>%
  select(course, mod_number, n_raw, n_unique, restart_rate) %>%
  arrange(course, mod_number)

print(funnel_combined)

