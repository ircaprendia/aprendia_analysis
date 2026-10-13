# residual_coverage_v0: how often does a detector leave a course unexplained?
#
# For each contact, compares the courses with bot course-activity messages against
# the courses with a detected selection event (course_selected_v0). A contact is:
#   total_miss    - activity for some course, no detected events at all
#                   (a zero-match sweep can catch these)
#   partial_miss  - some detected events, but activity for a course with none
#                   (silent: the contact looks covered, so nothing re-reads it)
#   covered       - every active course has a detected event
#
# Activity is independent of the selection cue on purpose: a bot message that
# names a course AND shows module / strategy / quiz content. It is a rough proxy,
# not truth. The partial-miss rate it gives is a first estimate to be checked by
# agents reading flagged contacts, not a measured error rate.
#
# Reads course_selected_v0_events.rds from engagement_schema_output.

suppressMessages(library(tidyverse))
suppressMessages(library(data.table))

output_dir <- Sys.getenv("engagement_schema_output", unset = "")
if (output_dir == "") stop("Set engagement_schema_output to a directory outside the repo first.")

events_v0 <- readRDS(file.path(output_dir, "course_selected_v0_events.rds")) %>%
  # Drop resends and menu-like messages naming 3+ courses; current era only, to
  # match the era the activity is measured over
  filter(!is_duplicate_send, n_courses_named < 3, !is.na(course), month >= "2026-05") %>%
  select(contact_id, course)

# Union with the structural menu detector when its events exist (v1.1)
menu_path <- file.path(output_dir, "course_selected_menu_v1_1_events.rds")
events_menu <- if (file.exists(menu_path)) {
  readRDS(menu_path) %>% filter(era == "current") %>% select(contact_id, course)
} else {
  tibble(contact_id = character(), course = character())
}
events <- bind_rows(events_v0, events_menu)
cat("detector events used: v0 cues", nrow(events_v0), "| menu v1.1", nrow(events_menu), "\n")

outgoing <- fread(
  "data/nigeria/clean_message_data.csv",
  select = c("contact_id", "direction", "message", "message_num", "date")
) %>%
  as_tibble() %>%
  filter(direction == "Outgoing", !is.na(message)) %>%
  mutate(
    low = str_to_lower(message),
    message_num = as.integer(message_num),
    era = if_else(str_sub(date, 1, 10) >= "2026-05-01", "current", "legacy")
  )

# Course attribution by module / course title keywords: v4 titles plus the legacy
# titles found in the v1 detectors (functions/message_processing.R)
title_patterns <- c(
  classroom_mgmt = "classroom management|healing classroom|sense of control|creating safety and predictability|building belonging|relationships (&|and) peer support|engagement, inclusion",
  reading = "building strong readers|what is reading|how we learn to read|making reading engaging|building blocks of word reading|building the foundation|growing meaning|joyful and healing reading|supporting all learners|texts (&|and) materials for reading",
  maths = "math for every learner|exploring math domains|shifting math mindsets|math process skills|making math hands|inclusive math instruction|assessment for math",
  active_inclusive = "active (&|and) inclusive|three elements of active learning|active learning in action|active learning for every child|planning an active lesson|hands-on learning with low-cost|drama, role play",
  keeping_children_safe = "keeping children safe|recognizing signs of harm|building a safe classroom|reporting and referring",
  wellbeing = "teacher wellbeing|understanding teacher wellbeing|building resilience|wellbeing plan|positive relationships (&|and) setting boundaries"
)

# Which course titles does each bot message mention?
title_hits <- imap(title_patterns, ~ str_detect(outgoing$low, .x)) %>% as_tibble()
outgoing <- outgoing %>%
  bind_cols(title_hits) %>%
  mutate(n_courses_in_msg = rowSums(across(all_of(names(title_patterns)))))

# Course-activity message = names exactly one course AND shows module / strategy / quiz content
activity_signal <- "module [1-7]|strategy [0-9]+ ?/ ?[0-9]+|quiz"
activity <- outgoing %>%
  filter(n_courses_in_msg == 1, str_detect(low, activity_signal)) %>%
  pivot_longer(all_of(names(title_patterns)), names_to = "course", values_to = "hit") %>%
  filter(hit) %>%
  select(contact_id, message_num, era, course)

cat("activity messages:", nrow(activity), "| contacts:", n_distinct(activity$contact_id), "\n")

# Per contact and era: courses with activity vs courses with a detected event
active_courses <- activity %>%
  filter(era == "current") %>%
  distinct(contact_id, course) %>%
  mutate(active = TRUE)
detected_courses <- events %>%
  distinct(contact_id, course) %>%
  mutate(detected = TRUE)

coverage <- active_courses %>%
  full_join(detected_courses, by = c("contact_id", "course")) %>%
  replace_na(list(active = FALSE, detected = FALSE))

per_contact <- coverage %>%
  group_by(contact_id) %>%
  summarise(
    n_active = sum(active),
    n_detected = sum(detected),
    n_active_not_detected = sum(active & !detected),
    .groups = "drop"
  ) %>%
  mutate(
    status = case_when(
      n_active == 0 ~ "detected_only_no_activity",
      n_detected == 0 ~ "total_miss",
      n_active_not_detected > 0 ~ "partial_miss",
      TRUE ~ "covered"
    )
  )

cat("\n=== Current era (from 2026-05-01): contact-level coverage ===\n")
per_contact %>%
  count(status) %>%
  mutate(pct = round(100 * n / sum(n), 1)) %>%
  print()

with_activity <- per_contact %>% filter(n_active > 0)
cat("\nOf", nrow(with_activity), "contacts with current-era course activity:\n")
cat("  with at least one detected event:", sum(with_activity$n_detected > 0), "\n")
cat("  partial misses among those:", sum(with_activity$status == "partial_miss"),
    "(", round(100 * sum(with_activity$status == "partial_miss") / sum(with_activity$n_detected > 0), 1), "% )\n")

cat("\nPartial misses: which course is undetected?\n")
coverage %>%
  semi_join(per_contact %>% filter(status == "partial_miss"), by = "contact_id") %>%
  filter(active, !detected) %>%
  count(course, sort = TRUE) %>%
  print()

# Per-contact table for sampling frames (ids only), written outside the repo
saveRDS(per_contact, file.path(output_dir, "residual_coverage_per_contact.rds"))

# Flagged contacts for agent review: ids only, written outside the repo
flagged <- per_contact %>% filter(status %in% c("partial_miss", "total_miss"))
saveRDS(flagged, file.path(output_dir, "residual_coverage_v0_flagged.rds"))
cat("\nwrote", nrow(flagged), "flagged contacts to", file.path(output_dir, "residual_coverage_v0_flagged.rds"), "\n")
