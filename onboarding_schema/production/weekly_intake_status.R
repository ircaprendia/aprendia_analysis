# weekly_intake_status.R
#
# Read-only. Run after every pipeline refresh, BEFORE generate_extraction_todo.R.
# Prints the "as of" statement for the onboarding schema: how many Nigeria
# contacts are eligible, how many are processed, how many are still maturing,
# and which re-checks are due. Writes nothing.
#
# Rules this script encodes (agreed 2026-10-12/13):
#   - 7-day wait: a contact is eligible for a first read once their first
#     message is at least wait_days before the data end.
#   - Growth re-check: a ledgered zero-match contact is due when their message
#     count has grown by recheck_growth or more since n_msgs_at_extraction
#     (the same rule generate_extraction_todo.R applies, set to 8 on 2026-10-13).
#   - 30-day re-check: a ledgered zero-match contact whose last read is at
#     least recheck_days old and who has at least one new message.
# Done as of a week means: no eligible contact unprocessed, no re-check due.

library(tidyverse)

wait_days <- 7
recheck_days <- 30
recheck_growth <- 8

production_dir <- "onboarding_schema/production"

# --- data window: from the messages themselves, not from today's date --------
messages <- read_csv(
  "data/nigeria/clean_message_data.csv",
  col_select = c(contact_id, time_corrected),
  show_col_types = FALSE
)
stopifnot(sum(is.na(messages$time_corrected)) == 0)

data_end <- messages %>%
  summarise(data_end = max(as.Date(substr(time_corrected, 1, 10)))) %>%
  pull(data_end)

# current message count per contact (both directions, same as the generator)
msg_counts <- messages %>%
  count(contact_id, name = "n_msgs_now")

# --- contacts and their start dates ------------------------------------------
contacts <- read_csv(
  "data/nigeria/contacts_data.csv",
  col_select = c(contact_id, country, start_time),
  show_col_types = FALSE
) %>%
  mutate(start_date = as.Date(substr(start_time, 1, 10)))

n_start_missing <- sum(is.na(contacts$start_date))
cat("contacts with no start date:", n_start_missing, "\n")
stopifnot(n_start_missing == 0)

# --- what has been processed -------------------------------------------------
attempts <- read_csv(
  file.path(production_dir, "onboarding_attempts.csv"),
  col_select = c(contact_id),
  show_col_types = FALSE
) %>%
  distinct(contact_id)

ledger_zero <- read_csv(
  file.path(production_dir, "no_start_found_extractions.csv"),
  show_col_types = FALSE
) %>%
  # audit twin rows share a contact; keep the latest read per contact
  arrange(contact_id, desc(extracted_date)) %>%
  distinct(contact_id, .keep_all = TRUE)

cat("zero-match ledger rows with no n_msgs_at_extraction:",
    sum(is.na(ledger_zero$n_msgs_at_extraction)), "\n")
cat("zero-match ledger rows with no extracted_date:",
    sum(is.na(ledger_zero$extracted_date)), "\n")

# --- classify every contact ---------------------------------------------------
status <- contacts %>%
  mutate(
    eligible = start_date <= data_end - wait_days,
    processed = contact_id %in% attempts$contact_id
  )

# vacuous-check guard: the three groups must partition the contacts
n_total <- nrow(status)
n_eligible_done <- sum(status$eligible & status$processed)
n_eligible_open <- sum(status$eligible & !status$processed)
n_immature <- sum(!status$eligible)
n_immature_processed <- sum(!status$eligible & status$processed)
stopifnot(n_eligible_done + n_eligible_open + n_immature == n_total)

# --- known-episode contacts held by the episode-start wait ---------------------
# The generator holds a known episode until the episode's OWN start is wait_days old
# (generate_extraction_todo.R, WAIT_DAYS). A contact whose first message is old enough
# but whose episodes all started more recently is therefore not due yet, and is not
# counted as an outstanding first read. Added 2026-11-18 after the 3 and 14 Nov batches
# both showed the two scripts disagreeing on exactly these contacts.
episode_starts <- read_csv(
  file.path(production_dir, "episodes_with_end_v1.csv"),
  col_select = c(contact_id, start_time),
  show_col_types = FALSE
) %>%
  mutate(episode_start_date = as.Date(substr(start_time, 1, 10))) %>%
  group_by(contact_id) %>%
  summarise(earliest_episode_start = min(episode_start_date), .groups = "drop")

held_by_episode_wait <- status %>%
  filter(eligible, !processed) %>%
  inner_join(episode_starts, by = "contact_id") %>%
  filter(earliest_episode_start > data_end - wait_days)
n_held_by_episode_wait <- nrow(held_by_episode_wait)
n_eligible_open <- n_eligible_open - n_held_by_episode_wait

# --- re-checks due ------------------------------------------------------------
# Only contacts still in the zero-match population are re-checked, as in
# generate_extraction_todo.R. A contact with a detector episode now has a
# known-episode read, so their older zero-match row is superseded.
episode_contacts <- read_csv(
  file.path(production_dir, "episodes_with_end_v1.csv"),
  col_select = c(contact_id),
  show_col_types = FALSE
) %>%
  distinct(contact_id)

rechecks <- ledger_zero %>%
  filter(!contact_id %in% episode_contacts$contact_id) %>%
  select(contact_id, extracted_date, n_msgs_at_extraction) %>%
  inner_join(msg_counts, by = "contact_id") %>%
  mutate(
    growth = n_msgs_now - n_msgs_at_extraction,
    due_growth = !is.na(growth) & growth >= recheck_growth,
    due_30_day = !is.na(extracted_date) &
      !is.na(growth) &
      extracted_date <= data_end - recheck_days &
      growth >= 1
  )

# --- report -------------------------------------------------------------------
cat("\n========== ONBOARDING SCHEMA, WEEKLY STATUS ==========\n")
cat("Data window ends:", format(data_end), "| wait rule:", wait_days, "days",
    "| eligible if first message on or before", format(data_end - wait_days), "\n\n")
cat("Nigeria contacts:", n_total, "\n")
cat("  eligible and processed:", n_eligible_done, "\n")
cat("  eligible, NOT processed (first reads due):", n_eligible_open, "\n")
cat("  eligible by first message but held until their episode is", wait_days, "days old:", n_held_by_episode_wait, "\n")
cat("  still maturing (under", wait_days, "days):", n_immature,
    "of which already processed:", n_immature_processed, "\n")
cat("Re-checks due (zero-match ledger):\n")
cat("  growth of", recheck_growth, "or more messages:", sum(rechecks$due_growth), "\n")
cat("  30-day rule (read", recheck_days, "or more days ago, any new message):",
    sum(rechecks$due_30_day), "\n")
cat("  due under either:", sum(rechecks$due_growth | rechecks$due_30_day), "\n\n")

open_items <- n_eligible_open + sum(rechecks$due_growth | rechecks$due_30_day)
if (open_items == 0) {
  cat("DONE as of data to ", format(data_end), ": ", n_eligible_done,
      " of ", n_eligible_done, " eligible contacts processed, ",
      n_immature, " maturing, 0 re-checks due.\n", sep = "")
} else {
  cat("NOT DONE as of data to ", format(data_end), ": ", open_items,
      " items outstanding (", n_eligible_open, " first reads, ",
      sum(rechecks$due_growth | rechecks$due_30_day), " re-checks).\n", sep = "")
}
