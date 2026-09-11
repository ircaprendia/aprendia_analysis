# aprendIA Track 4 — LLM classification pilot: compare LLM labels to the rule classifier
# Run after the LLM labels are saved as one or more JSON files in data/llm_pilot/ named
# pilot_llm_labels*.json (the agent's output, batched).
#
# Produces: overall + per-type agreement, an R-vs-LLM confusion matrix, the escape-hatch
# proposals, and the disagreement list — the priority queue for human adjudication (D3).
#
# Reminder: this is AGREEMENT, not accuracy. Where R and the LLM differ, neither is known to be
# right yet — that is what the adjudication queue is for.

library(tidyverse)
library(jsonlite)

key <- read_csv("data/llm_pilot/pilot_key.csv", show_col_types = FALSE)

# Read every label batch (one array per file) and stack them
label_files <- list.files("data/llm_pilot", pattern = "^pilot_llm_labels.*\\.json$",
                          full.names = TRUE)
stopifnot("No pilot_llm_labels*.json found" = length(label_files) > 0)
llm <- map_dfr(label_files, ~ as_tibble(fromJSON(.x, simplifyDataFrame = TRUE)))

cat("Label files read:", length(label_files), " | LLM rows:", nrow(llm), "\n")

joined <- key %>%
  inner_join(llm, by = c("contact_id", "session_id")) %>%
  mutate(agree = r_session_type == session_type)

cat("Sessions compared:", nrow(joined), "\n")
cat("Overall agreement:", round(mean(joined$agree) * 100, 1), "%\n\n")

cat("Agreement by R type (worst first — where definitions need work):\n")
print(
  joined %>%
    group_by(r_session_type) %>%
    summarise(n = n(), n_agree = sum(agree), pct = round(100 * mean(agree), 1), .groups = "drop") %>%
    arrange(pct)
)

cat("\nConfusion (rows = R label, cols = LLM label):\n")
print(
  joined %>%
    count(r_session_type, session_type) %>%
    pivot_wider(names_from = session_type, values_from = n, values_fill = 0),
  width = Inf
)

# Escape-hatch proposals — candidate new types, for sign-off (never auto-adopted)
others <- llm %>% filter(session_type == "other")
if (nrow(others) > 0) {
  cat("\nEscape-hatch proposals (need sign-off before adoption):\n")
  print(count(others, proposed_label, sort = TRUE))
}

# Mean confidence on agreements vs disagreements — a quick calibration check
cat("\nMean confidence — agree:", round(mean(joined$confidence[joined$agree], na.rm = TRUE), 2),
    "| disagree:", round(mean(joined$confidence[!joined$agree], na.rm = TRUE), 2), "\n")

# Disagreement list — the adjudication queue, high-confidence disagreements first
disagreements <- joined %>%
  filter(!agree) %>%
  transmute(contact_id, session_id, r_session_type,
            llm_session_type = session_type, confidence, rationale) %>%
  arrange(desc(confidence))

write_csv(disagreements, "data/llm_pilot/pilot_disagreements.csv")
cat("\nDisagreements:", nrow(disagreements),
    "→ data/llm_pilot/pilot_disagreements.csv (adjudication queue)\n")
