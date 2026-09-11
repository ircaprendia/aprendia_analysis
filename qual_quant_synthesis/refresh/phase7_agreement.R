# Phase 7 — inter-rater agreement across the three independent verdict passes.
# Raw agreement, Fleiss' kappa, and the disagreement inventory.

suppressPackageStartupMessages(library(tidyverse))

base <- "ai_led_analysis/qual_quant_synthesis"
r <- bind_rows(
  read_csv(file.path(base, "phase7_rater1.csv"), show_col_types = FALSE) %>% mutate(rater = "R1"),
  read_csv(file.path(base, "phase7_rater2.csv"), show_col_types = FALSE) %>% mutate(rater = "R2"),
  read_csv(file.path(base, "phase7_rater3.csv"), show_col_types = FALSE) %>% mutate(rater = "R3")
) %>%
  select(claim_id, rater, verdict) %>%
  mutate(verdict = str_trim(tolower(verdict)))

cat("rows:", nrow(r), "| claims:", n_distinct(r$claim_id), "| raters:", n_distinct(r$rater), "\n\n")

cat("=== verdict distribution by rater ===\n")
r %>% count(rater, verdict) %>% pivot_wider(names_from = rater, values_from = n, values_fill = 0) %>% print()

# per-claim agreement pattern
pat <- r %>%
  group_by(claim_id) %>%
  summarise(
    n_distinct_verdicts = n_distinct(verdict),
    verdicts = paste(sort(verdict), collapse = "|"),
    modal = names(sort(table(verdict), decreasing = TRUE))[1],
    modal_n = max(table(verdict)),
    .groups = "drop"
  )

cat("\n=== agreement pattern ===\n")
pat %>% count(pattern = case_when(
  n_distinct_verdicts == 1 ~ "unanimous (3/3)",
  n_distinct_verdicts == 2 ~ "majority (2/1)",
  TRUE ~ "three-way split"
)) %>% mutate(pct = round(100 * n / sum(n), 1)) %>% print()

# raw pairwise agreement
prs <- list(c("R1","R2"), c("R1","R3"), c("R2","R3"))
cat("\n=== pairwise raw agreement ===\n")
for (p in prs) {
  w <- r %>% filter(rater %in% p) %>% pivot_wider(names_from = rater, values_from = verdict)
  a <- mean(w[[p[1]]] == w[[p[2]]])
  cat(sprintf("  %s vs %s: %.1f%%\n", p[1], p[2], 100 * a))
}

# Fleiss' kappa
cats <- sort(unique(r$verdict))
m <- r %>% count(claim_id, verdict) %>%
  pivot_wider(names_from = verdict, values_from = n, values_fill = 0) %>%
  column_to_rownames("claim_id") %>% as.matrix()
m <- m[, intersect(cats, colnames(m)), drop = FALSE]
N <- nrow(m); n_r <- 3
Pi <- (rowSums(m^2) - n_r) / (n_r * (n_r - 1))
Pbar <- mean(Pi)
pj <- colSums(m) / (N * n_r)
Pe <- sum(pj^2)
kappa <- (Pbar - Pe) / (1 - Pe)
cat(sprintf("\n=== Fleiss' kappa ===\n  kappa = %.3f   (observed %.3f, expected %.3f)\n", kappa, Pbar, Pe))
cat("  Landis & Koch: <0 poor, 0-.20 slight, .21-.40 fair, .41-.60 moderate, .61-.80 substantial, .81-1 almost perfect\n")

cat("\n=== three-way splits (escalate) ===\n")
sp <- pat %>% filter(n_distinct_verdicts == 3)
if (nrow(sp) == 0) cat("  none\n") else print(sp %>% select(claim_id, verdicts))

cat("\n=== 2/1 disagreements ===\n")
maj <- pat %>% filter(n_distinct_verdicts == 2) %>% arrange(claim_id)
r %>% filter(claim_id %in% maj$claim_id) %>%
  pivot_wider(names_from = rater, values_from = verdict) %>%
  left_join(maj %>% select(claim_id, modal), by = "claim_id") %>%
  print(n = 40)

cat("\n=== unanimous positive verdicts (the load-bearing ones) ===\n")
pat %>% filter(n_distinct_verdicts == 1, modal %in% c("supported","refuted","both_true")) %>%
  select(claim_id, modal) %>% print(n = 20)
