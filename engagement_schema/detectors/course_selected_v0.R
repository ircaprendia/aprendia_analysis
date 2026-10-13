# course_selected_v0: propose course-selection events from outgoing bot messages.
#
# Recall-first. Agents confirm the events, so the patterns are deliberately broad
# and false positives are accepted. Every event keeps the cue family that fired,
# so a later precision check can see which cue produces the noise.
#
# Current-era wording only (from 2026-05-01). Earlier-era wording is not covered.
#
# Output: course_selected_v0_events.rds in the directory named by the environment
# variable engagement_schema_output. The script stops if it is unset, because the
# output holds contact ids and must not land in a tracked path.

suppressMessages(library(tidyverse))
suppressMessages(library(data.table))

output_dir <- Sys.getenv("engagement_schema_output", unset = "")
if (output_dir == "") stop("Set engagement_schema_output to a directory outside the repo first.")

message_path <- "data/nigeria/clean_message_data.csv"

# Outgoing (bot) messages only; read just the columns needed
outgoing <- fread(
  message_path,
  select = c("contact_id", "direction", "message", "message_num", "date")
) %>%
  as_tibble() %>%
  filter(direction == "Outgoing", !is.na(message)) %>%
  mutate(
    low = str_to_lower(message),
    message_num = as.integer(message_num),
    month = str_sub(date, 1, 7)
  )

# One canonical key per course; first course name after the cue wins
course_patterns <- c(
  classroom_mgmt = "classroom management|healing classroom",
  reading = "building strong readers",
  maths = "math for every learner",
  active_inclusive = "active (&|and) inclusive",
  keeping_children_safe = "keeping children safe",
  wellbeing = "teacher wellbeing|course on (teacher )?wellbeing"
)
any_course <- paste(course_patterns, collapse = "|")

# Cue families, each followed within 80 characters by a course name
cue_patterns <- c(
  selected_or_chosen = "you.?ve (selected|chosen|picked)",
  great_choice = "great choice",
  lets_begin_course = "let'?s (begin|start|get started with) (the )?",
  starting_course = "(starting|beginning) (the )?",
  welcome_to_course = "welcome to (the )?"
)

# Test every cue on every message; keep messages where at least one cue fires
cue_hits <- imap(
  cue_patterns,
  ~ str_detect(outgoing$low, paste0(.x, ".{0,80}?(", any_course, ")"))
) %>%
  as_tibble()

outgoing <- outgoing %>%
  bind_cols(cue_hits) %>%
  mutate(n_cues = rowSums(across(all_of(names(cue_patterns)))))

events <- outgoing %>%
  filter(n_cues > 0) %>%
  mutate(
    # Course = whichever course name appears earliest after the first cue that fired
    course = map_chr(low, function(text) {
      starts <- imap_int(course_patterns, ~ if (str_detect(text, .x)) str_locate(text, .x)[1, 1] else NA_integer_)
      if (all(is.na(starts))) NA_character_ else names(which.min(starts))
    }),
    # Menus listing several courses are not selections of any one
    n_courses_named = map_int(low, ~ sum(map_lgl(course_patterns, function(p) str_detect(.x, p))))
  ) %>%
  arrange(contact_id, message_num) %>%
  group_by(contact_id, course) %>%
  mutate(
    # Messages since this contact's previous event for the SAME course
    gap_same_course = message_num - lag(message_num),
    event_seq_same_course = row_number()
  ) %>%
  ungroup() %>%
  # A resend within 3 messages is a duplicate send, not a new selection
  mutate(is_duplicate_send = !is.na(gap_same_course) & gap_same_course <= 3) %>%
  select(
    contact_id, message_num, date, month, course, n_courses_named,
    all_of(names(cue_patterns)), gap_same_course, event_seq_same_course, is_duplicate_send
  )

cat("events:", nrow(events), "| contacts:", n_distinct(events$contact_id), "\n")
cat("duplicate sends:", sum(events$is_duplicate_send), "\n")
cat("events naming 3+ courses (likely menus, review before use):", sum(events$n_courses_named >= 3), "\n")
cat("\nEvents by cue family (an event can fire several):\n")
events %>%
  summarise(across(all_of(names(cue_patterns)), sum)) %>%
  pivot_longer(everything(), names_to = "cue", values_to = "n_events") %>%
  print()

saveRDS(events, file.path(output_dir, "course_selected_v0_events.rds"))
cat("\nwrote", file.path(output_dir, "course_selected_v0_events.rds"), "\n")
