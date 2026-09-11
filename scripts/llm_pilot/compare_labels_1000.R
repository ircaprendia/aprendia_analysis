# aprendIA Track 4 — compare LLM vs rule labels on the representative 1,000 sample
# Reads pilot1000_key.csv (held-back R labels + sampling weight) and the LLM label batches
# (data/llm_pilot/labels1000/pilot1000_llm_labels*.json).
#
# Reports BOTH:
#   - unweighted per-type agreement (each type judged on its own sample, rare types included)
#   - population-WEIGHTED overall agreement (using pop_n/sample_n weights), so the headline
#     reflects the real session mix rather than the oversampled rare types.
# Still agreement, not accuracy — disagreements feed the adjudication queue.

library(tidyverse)
library(jsonlite)

key <- read_csv("data/llm_pilot/pilot1000_key.csv", show_col_types = FALSE)

label_files <- list.files("data/llm_pilot/labels1000",
                          pattern = "\\.json$", full.names = TRUE)
stopifnot("No label JSON found in data/llm_pilot/labels1000/" = length(label_files) > 0)
llm <- map_dfr(label_files, ~ as_tibble(fromJSON(.x, simplifyDataFrame = TRUE)))
cat("Label files:", length(label_files), " | LLM rows:", nrow(llm), "\n")

joined <- key %>%
  inner_join(llm, by = c("contact_id", "session_id")) %>%
  mutate(agree = r_session_type == session_type)

cat("Sessions compared:", nrow(joined), "of", nrow(key), "sampled\n\n")

# Unweighted overall (this sample, oversampled rare types) vs population-weighted overall
cat("Overall agreement — unweighted (balanced-ish sample):",
    round(100 * mean(joined$agree), 1), "%\n")
cat("Overall agreement — population-weighted:           ",
    round(100 * weighted.mean(joined$agree, joined$weight), 1), "%\n\n")

cat("Agreement by R type (unweighted, worst first):\n")
print(
  joined %>%
    group_by(r_session_type) %>%
    summarise(n = n(), n_agree = sum(agree), pct = round(100 * mean(agree), 1), .groups = "drop") %>%
    arrange(pct),
  n = Inf
)

cat("\nConfusion (rows = R, cols = LLM):\n")
print(
  joined %>% count(r_session_type, session_type) %>%
    pivot_wider(names_from = session_type, values_from = n, values_fill = 0),
  width = Inf
)

others <- llm %>% filter(session_type == "other")
if (nrow(others) > 0) {
  cat("\nEscape-hatch proposals (need sign-off before adoption):\n")
  print(count(others, proposed_label, sort = TRUE), n = Inf)
}

cat("\nMean confidence — agree:", round(mean(joined$confidence[joined$agree], na.rm = TRUE), 2),
    "| disagree:", round(mean(joined$confidence[!joined$agree], na.rm = TRUE), 2), "\n")

disagreements <- joined %>%
  filter(!agree) %>%
  transmute(contact_id, session_id, r_session_type,
            llm_session_type = session_type, confidence, weight, rationale) %>%
  arrange(desc(confidence))

write_csv(disagreements, "data/llm_pilot/pilot1000_disagreements.csv")
cat("\nDisagreements:", nrow(disagreements),
    "→ data/llm_pilot/pilot1000_disagreements.csv (adjudication queue)\n")
