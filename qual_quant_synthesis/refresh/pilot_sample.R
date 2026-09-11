# Purposive sample for the course-conversation pilot.
#
# NOT a representative sample. Selected for range across four cells so the
# synthesis has contrast classes, not so proportions can be quoted. The four
# post-transition teachers who completed a module are a CENSUS, not a sample —
# there are only four in the whole population.
#
# Reproducible: set.seed(74). Re-running gives the same 14 contacts.

suppressPackageStartupMessages(library(tidyverse))
set.seed(74)

es <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE) %>%
  mutate(event_date = as.Date(event_date))

sd <- read_csv("data/nigeria/session_data.csv",
               col_select = c(contact_id, session_id, in_msgs_per_session, msgs_per_session),
               show_col_types = FALSE)

# message volume per teacher — needed so readers have something to read
vol <- sd %>%
  group_by(contact_id) %>%
  summarise(sessions = n(), msgs = sum(msgs_per_session, na.rm = TRUE), .groups = "drop")

# era of first course start, around the 5 Apr - 18 May 2026 transition
# (cutover_dating.md: there is no single cutover date, so the transition weeks are excluded)
starts <- es %>%
  filter(event_type == "course_start") %>%
  group_by(contact_id) %>%
  summarise(first_start = min(event_date), .groups = "drop") %>%
  mutate(era = case_when(
    first_start < as.Date("2026-04-05") ~ "pre",
    first_start > as.Date("2026-05-18") ~ "post",
    TRUE                                ~ "transition"
  ))

# progression: completed any module. NB module-level detection carries the
# unconfirmed-recall caveat (methodology.md §9) — a false negative is possible.
prog <- es %>%
  filter(event_type %in% c("module_complete", "module_or_deepdive_complete")) %>%
  distinct(contact_id) %>%
  mutate(progressed = TRUE)

pool <- starts %>%
  left_join(prog, by = "contact_id") %>%
  left_join(vol,  by = "contact_id") %>%
  mutate(progressed = replace_na(progressed, FALSE),
         msgs       = replace_na(msgs, 0)) %>%
  filter(era != "transition", msgs >= 6)

cat("Readable pool (>=6 messages), by cell:\n")
pool %>% count(era, progressed) %>% print()

pick <- bind_rows(
  pool %>% filter(era == "post", progressed),                       # census — only 4 exist
  pool %>% filter(era == "post", !progressed) %>% slice_sample(n = 4),
  pool %>% filter(era == "pre",  progressed)  %>% slice_sample(n = 3),
  pool %>% filter(era == "pre",  !progressed) %>% slice_sample(n = 3)
)

cat("\nSelected:\n")
pick %>% count(era, progressed, name = "n") %>% print()
cat("\ntotal:", nrow(pick),
    "| median msgs:", median(pick$msgs),
    "| range:", min(pick$msgs), "-", max(pick$msgs), "\n")

write_csv(pick %>% select(contact_id, era, progressed, sessions, msgs),
          "ai_led_analysis/qual_quant_synthesis/pilot_sample.csv")
cat("\nwritten to pilot_sample.csv\n")
