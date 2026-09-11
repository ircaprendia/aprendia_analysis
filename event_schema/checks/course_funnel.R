suppressMessages(library(tidyverse))
df <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE)
course_of <- function(v) case_when(
  str_detect(v %||% "", "classroom") ~ "Classroom mgmt",
  str_detect(v %||% "", "reading")   ~ "Reading",
  str_detect(v %||% "", "math")      ~ "Maths",
  str_detect(v %||% "", "wellbeing") ~ "Wellbeing",
  TRUE ~ NA_character_)
df <- df %>% mutate(course = course_of(source_version_id))

# session-level course map (single course per session, from any tagged event)
sess_course <- df %>% filter(!is.na(course)) %>% distinct(contact_id, session_id, course) %>%
  group_by(contact_id, session_id) %>% filter(n()==1) %>% ungroup()

# pass/fail per contact-course from quiz_question_feedback joined to session course
fb <- df %>% filter(event_type=="quiz_question_feedback") %>% select(-course) %>%
  left_join(sess_course, by=c("contact_id","session_id")) %>% filter(!is.na(course)) %>%
  mutate(correct = value=="correct")
passfail <- fb %>% group_by(contact_id, course) %>%
  summarise(any_correct=any(correct), any_wrong=any(!correct), .groups="drop")

ev <- function(t) df %>% filter(event_type==t) %>% distinct(contact_id, course)
started <- ev("course_start") %>% count(course, name="started")
quizzed <- df %>% filter(event_type=="quiz_interaction") %>% distinct(contact_id,course) %>% count(course,name="did_quiz")
got_q_right <- passfail %>% filter(any_correct) %>% count(course, name="answered_a_q_correctly")
got_q_wrong <- passfail %>% filter(any_wrong) %>% count(course, name="missed_a_q")
modc <- ev("module_complete") %>% count(course, name="module_complete")
crsc <- ev("course_complete") %>% count(course, name="course_complete")

started %>%
  full_join(quizzed,by="course") %>%
  full_join(got_q_right,by="course") %>%
  full_join(got_q_wrong,by="course") %>%
  full_join(modc,by="course") %>%
  full_join(crsc,by="course") %>%
  filter(!is.na(course)) %>% arrange(desc(started)) %>% print(width=200)
