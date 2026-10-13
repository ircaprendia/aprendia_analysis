# score_against_agent_labels: recall and precision of course-selection detectors
# against episodes labelled by agents reading full conversations.
#
# Labels: course_check_E*.csv from engagement_schema_labels (outside the repo).
# Detector events: *_events.rds from engagement_schema_output.
#
# An episode counts as detected if a detector event for the SAME course lies within
# `tolerance` messages of the episode's anchor (its selection message, or its first
# content message if no selection message was recorded).
#
# Read the result with care. A labelled sample drawn from contacts where an earlier
# detector looked wrong over-represents hard cases, so recall here is a floor for the
# population, not an estimate of it.

suppressMessages(library(tidyverse))

output_dir <- Sys.getenv("engagement_schema_output", unset = "")
labels_dir <- Sys.getenv("engagement_schema_labels", unset = "")
if (output_dir == "" || labels_dir == "") stop("Set engagement_schema_output and engagement_schema_labels first.")
tolerance <- 5

# Agent-labelled episodes (course "none" rows are contacts with no course activity)
label_prefix <- Sys.getenv("engagement_schema_label_prefix", unset = "E")
label_files <- list.files(labels_dir, pattern = paste0("^course_check_", label_prefix, "[0-9]+\\.csv$"), full.names = TRUE)
raw_labels <- map_dfr(label_files, ~ read_csv(.x, col_types = cols(.default = "c")))
cat("label files:", length(label_files), "| rows:", nrow(raw_labels), "\n")
# Rows an agent marked as spurious detector events are not episodes
cat("spurious detector rows reported by agents:", sum(raw_labels$matches_detector_event %in% "spurious"), "\n")
episodes <- raw_labels %>%
  filter(course != "none", !matches_detector_event %in% "spurious") %>%
  mutate(
    anchor = coalesce(as.integer(selection_message_num), as.integer(first_content_message_num)),
    reached_content = outcome %in% c("started_only", "progressed", "completed", "abandoned")
  )
cat("labelled episodes:", nrow(episodes), "| contacts:", n_distinct(episodes$contact_id), "\n")

# Detector events, standardised to (contact_id, course, event_message_num)
v0 <- readRDS(file.path(output_dir, "course_selected_v0_events.rds")) %>%
  filter(!is_duplicate_send, n_courses_named < 3, !is.na(course)) %>%
  transmute(contact_id, course, event_message_num = as.integer(message_num), detector = "v0_cues")
menu <- readRDS(file.path(output_dir, "course_selected_menu_v1_events.rds")) %>%
  transmute(contact_id, course, event_message_num = as.integer(event_message_num), detector = "menu_structural")
menu_1_1_path <- file.path(output_dir, "course_selected_menu_v1_1_events.rds")
menu_1_1 <- if (file.exists(menu_1_1_path)) {
  readRDS(menu_1_1_path) %>%
    transmute(contact_id, course, event_message_num = as.integer(event_message_num), detector = "menu_v1_1")
} else {
  tibble(contact_id = character(), course = character(), event_message_num = integer(), detector = character())
}
detectors <- bind_rows(v0, menu, menu_1_1)

# Does a given detector (or the union) have an event near each episode?
hit <- function(det_names) {
  ev <- detectors %>% filter(detector %in% det_names)
  episodes %>%
    left_join(ev, by = c("contact_id", "course"), relationship = "many-to-many") %>%
    mutate(near = !is.na(event_message_num) & abs(event_message_num - anchor) <= tolerance) %>%
    group_by(contact_id, episode_seq, course) %>%
    summarise(detected = any(near), .groups = "drop")
}
scored <- episodes %>%
  left_join(hit("v0_cues") %>% rename(det_v0 = detected), by = c("contact_id", "episode_seq", "course")) %>%
  left_join(hit("menu_structural") %>% rename(det_menu = detected), by = c("contact_id", "episode_seq", "course")) %>%
  left_join(hit("menu_v1_1") %>% rename(det_menu_1_1 = detected), by = c("contact_id", "episode_seq", "course")) %>%
  mutate(
    det_menu_1_1 = coalesce(det_menu_1_1, FALSE),
    det_union = det_v0 | det_menu_1_1
  )

cat("\n=== Recall on labelled episodes (tolerance", tolerance, "messages) ===\n")
scored %>%
  summarise(
    n = n(),
    v0_cues = sum(det_v0),
    menu_structural = sum(det_menu),
    menu_v1_1 = sum(det_menu_1_1),
    union_v0_and_v1_1 = sum(det_union)
  ) %>%
  print()

cat("\n... restricted to episodes that reached real content (started / progressed / completed / abandoned):\n")
scored %>%
  filter(reached_content) %>%
  summarise(n = n(), v0_cues = sum(det_v0), menu_structural = sum(det_menu), menu_v1_1 = sum(det_menu_1_1), union_v0_and_v1_1 = sum(det_union)) %>%
  print()

cat("\n... by how the contact started:\n")
scored %>%
  group_by(start_how) %>%
  summarise(n = n(), v0_cues = sum(det_v0), menu_v1 = sum(det_menu), menu_v1_1 = sum(det_menu_1_1), union_v0_and_v1_1 = sum(det_union), .groups = "drop") %>%
  print()

cat("\n=== Precision proxy: detector events in these contacts that match NO labelled episode ===\n")
sample_contacts <- unique(episodes$contact_id)
precision <- detectors %>%
  filter(contact_id %in% sample_contacts) %>%
  rowwise() %>%
  mutate(
    matched = any(
      episodes$contact_id == contact_id & episodes$course == course &
        abs(episodes$anchor - event_message_num) <= tolerance,
      na.rm = TRUE
    )
  ) %>%
  ungroup()
precision %>%
  group_by(detector) %>%
  summarise(events = n(), matched_an_episode = sum(matched), unmatched = sum(!matched), .groups = "drop") %>%
  print()
cat("(An unmatched event is a false positive only if the labelled episode list is complete for that contact.)\n")
cat("\nUnmatched events by course, per detector:\n")
precision %>% filter(!matched) %>% count(detector, course) %>% print()
