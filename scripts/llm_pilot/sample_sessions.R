# aprendIA Track 4 — LLM classification pilot: sample Nigeria sessions
# Draws a BALANCED sample across session_type for a schema shakedown + R-vs-LLM comparison.
# Balanced (not proportional) on purpose: the pilot debugs the type definitions, so every type —
# including rare ones — needs enough cases to see. Agreement rates from this sample are therefore
# NOT population rates; they over-weight rare, hard types. That is the point at this stage.
#
# Outputs (local only — pilot_input carries transcript PII; data/ is gitignored):
#   data/llm_pilot/pilot_input.csv  — the fields the classifier sees (NO R label — avoids leakage)
#   data/llm_pilot/pilot_key.csv    — the held-back R labels, for comparison

library(tidyverse)

set.seed(506)
per_type <- 11   # ~11 types x 11 ≈ 120 sessions

session_data_nigeria <- read_csv("data/nigeria/session_data.csv", show_col_types = FALSE)

sample_sessions <- session_data_nigeria %>%
  filter(!is.na(session_type)) %>%
  group_by(session_type) %>%
  slice_sample(n = per_type) %>%   # caps at the available count for rare types
  ungroup() %>%
  slice_sample(prop = 1)           # shuffle, so type order gives the classifier no cue

cat("Pilot sample:", nrow(sample_sessions), "sessions\n")
print(count(sample_sessions, session_type, name = "n"))

# Classifier input — exclude the R label and anything that would leak it
pilot_input <- sample_sessions %>%
  select(contact_id, session_id, msgs_per_session, in_msgs_per_session,
         start_direction, first_user_messages, all_messages)

# Held-back answer key — kept separate so the classifier never sees it
pilot_key <- sample_sessions %>%
  select(contact_id, session_id, r_session_type = session_type, r_subtype = subtype)

dir.create("data/llm_pilot", recursive = TRUE, showWarnings = FALSE)
write_csv(pilot_input, "data/llm_pilot/pilot_input.csv")
write_csv(pilot_key,   "data/llm_pilot/pilot_key.csv")

cat("\nSaved:\n")
cat("  data/llm_pilot/pilot_input.csv  (", nrow(pilot_input), " rows — PII, keep local)\n", sep = "")
cat("  data/llm_pilot/pilot_key.csv\n")
