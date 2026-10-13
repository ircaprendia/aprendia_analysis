# draw_holdout_sample: a seeded random draw of contacts for an agent check of the
# course-selection detectors, NOT conditioned on the detector having failed.
#
# Two strata (so that recall and precision can both be read):
#   A  contacts with current-era course activity (the residual-coverage proxy), drawn at
#      random whatever the detector found. Recall is read here.
#   B  contacts with a detected selection event but no course activity. Tests whether
#      such events are real offers / selections or false positives.
#
# Contacts already labelled in an earlier wave are excluded. Contacts over 400 messages
# are excluded to keep reading affordable, so very heavy users are not covered.
#
# Reads from engagement_schema_output; writes the sample and key there (outside the repo).

suppressMessages(library(tidyverse))
suppressMessages(library(data.table))

output_dir <- Sys.getenv("engagement_schema_output", unset = "")
if (output_dir == "") stop("Set engagement_schema_output to a directory outside the repo first.")
wave_label <- Sys.getenv("engagement_schema_wave", unset = "wave2")
seed <- as.integer(Sys.getenv("engagement_schema_seed", unset = "20261007"))
n_a <- as.integer(Sys.getenv("engagement_schema_n_a", unset = "22"))
n_b <- as.integer(Sys.getenv("engagement_schema_n_b", unset = "8"))

per_contact <- readRDS(file.path(output_dir, "residual_coverage_per_contact.rds"))
events_v0 <- readRDS(file.path(output_dir, "course_selected_v0_events.rds")) %>%
  filter(!is_duplicate_send, n_courses_named < 3, !is.na(course), month >= "2026-05") %>%
  transmute(contact_id, course, message_num = as.integer(message_num))
events_menu <- readRDS(file.path(output_dir, "course_selected_menu_v1_1_events.rds")) %>%
  filter(era == "current") %>%
  transmute(contact_id, course, message_num = as.integer(event_message_num))
events <- bind_rows(events_v0, events_menu) %>% distinct()

# Contacts already used in earlier labelled waves
used <- list.files(output_dir, pattern = "^agent_check_sample_.*\\.csv$", full.names = TRUE) %>%
  map_dfr(~ read_csv(.x, col_types = cols(.default = "c"))) %>%
  pull(contact_id) %>%
  unique()

n_msgs <- fread("data/nigeria/clean_message_data.csv", select = "contact_id")[, .N, by = contact_id] %>%
  as_tibble() %>%
  rename(n_msgs = N)

frame <- per_contact %>%
  left_join(n_msgs, by = "contact_id") %>%
  filter(!contact_id %in% used, n_msgs <= 400) %>%
  mutate(stratum = case_when(
    n_active > 0 ~ "A_activity",
    n_active == 0 & n_detected > 0 ~ "B_detected_no_activity",
    TRUE ~ NA_character_
  )) %>%
  filter(!is.na(stratum))
cat("frame sizes:\n"); print(count(frame, stratum))

set.seed(seed)
drawn <- bind_rows(
  frame %>% filter(stratum == "A_activity") %>% slice_sample(n = n_a),
  frame %>% filter(stratum == "B_detected_no_activity") %>% slice_sample(n = n_b)
) %>%
  slice_sample(prop = 1)
n_groups <- ceiling(nrow(drawn) / 10)
drawn <- drawn %>% mutate(agent_group = paste0("H", rep(seq_len(n_groups), each = 10)[seq_len(n())]))

ev_txt <- events %>%
  group_by(contact_id) %>%
  arrange(message_num) %>%
  summarise(detector_events = paste0(course, "@", message_num, collapse = "; "), .groups = "drop")
sample_out <- drawn %>%
  left_join(ev_txt, by = "contact_id") %>%
  replace_na(list(detector_events = "none")) %>%
  select(agent_group, contact_id, n_msgs, detector_events)

write_csv(sample_out, file.path(output_dir, paste0("agent_check_sample_", wave_label, ".csv")))
write_csv(drawn %>% select(agent_group, contact_id, stratum), file.path(output_dir, paste0("agent_check_key_", wave_label, ".csv")))
cat("\ndrawn:\n"); print(count(drawn, agent_group, stratum))
cat("total messages in sample:", sum(sample_out$n_msgs), "| seed:", seed, "\n")
