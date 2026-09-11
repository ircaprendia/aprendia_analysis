# aprendIA Track 4 — representative ~1,000-session sample for LLM-vs-R comparison
# Population-PROPORTIONAL with a floor per type: common types get their real share, rare types
# get at least `floor_per_type` so each has enough cases to estimate per-type accuracy. A
# sampling weight (pop_n / sample_n) is attached so a population-level (weighted) agreement can
# be recovered despite the oversampling — unweighted per-type, weighted for the overall figure.
#
# RUN ORDER: draw this AFTER re-running 03_classify on classifier v2.2 (the tightened Technical
# support regex). Otherwise ~1,340 false-positive Technical support sessions distort the strata.
#
# Outputs (local; data/ is gitignored):
#   data/llm_pilot/pilot1000_input.csv  — classifier inputs (no R label, to avoid leakage)
#   data/llm_pilot/pilot1000_key.csv    — held-back R label + subtype + sampling weight

library(tidyverse)

set.seed(506)
target_n       <- 1000
floor_per_type <- 30

d <- read_csv("data/nigeria/session_data.csv", show_col_types = FALSE) %>%
  filter(!is.na(session_type))

pop <- d %>% count(session_type, name = "pop_n") %>% mutate(p = pop_n / sum(pop_n))
remaining <- target_n - floor_per_type * nrow(pop)

alloc <- pop %>%
  mutate(
    n_alloc = pmin(floor_per_type + round(remaining * p), pop_n)  # never exceed what exists
  )

cat("Allocation per type:\n")
print(alloc %>% select(session_type, pop_n, n_alloc) %>% arrange(desc(pop_n)))
cat("Total sampled:", sum(alloc$n_alloc), "\n")

sample_1000 <- d %>%
  inner_join(alloc %>% select(session_type, n_alloc, pop_n), by = "session_type") %>%
  group_by(session_type) %>%
  group_modify(~ slice_sample(.x, n = .x$n_alloc[1])) %>%  # per-type n (constant within group)
  mutate(weight = pop_n / n()) %>%           # pop_n / sampled_n for this type
  ungroup() %>%
  slice_sample(prop = 1)                     # shuffle so type order gives no cue

pilot_input <- sample_1000 %>%
  select(contact_id, session_id, msgs_per_session, in_msgs_per_session,
         start_direction, first_user_messages, all_messages)

pilot_key <- sample_1000 %>%
  select(contact_id, session_id, r_session_type = session_type, r_subtype = subtype, weight)

dir.create("data/llm_pilot", recursive = TRUE, showWarnings = FALSE)
write_csv(pilot_input, "data/llm_pilot/pilot1000_input.csv")
write_csv(pilot_key,   "data/llm_pilot/pilot1000_key.csv")

cat("\nSaved pilot1000_input.csv (", nrow(pilot_input), " rows — PII, local) + pilot1000_key.csv\n", sep = "")
