library(tidyverse)
library(patchwork)

source("functions/dash_visualisations.R")

palette_cluster <- c("Power users" = "#3CC98A", "Occasional users" = "#C46B2A")
palette_cohort  <- c("Pilot" = "#3CC98A", "Scale-up" = "#C46B2A")
palette_gmm     <- c(
  "GMM-1 (Intensive)"    = "#1a6644",
  "GMM-2 (Regular-high)" = "#3CC98A",
  "GMM-3 (Moderate)"     = "#C46B2A",
  "GMM-4 (Low)"          = "#D4A829"
)

# ── Figure 1: Cluster profile comparison ────────────────────────────────────

cluster_profiles <- tibble(
  feature    = c(
    "Messages (total)",
    "Sessions (total)",
    "Hours between messages",
    "Week 1 sessions",
    "% substantive sessions",
    "% sessions bot-initiated",
    "Bot outreach (unanswered)"
  ),
  power_mean = c(303.78, 21.87,  8.92, 5.65, 0.41, 0.15, 2.07),
  occ_mean   = c( 38.69,  4.38, 58.85, 2.14, 0.32, 0.28, 0.89)
)

profile_long <- cluster_profiles |>
  pivot_longer(c(power_mean, occ_mean),
               names_to = "cluster", values_to = "mean_val") |>
  mutate(
    cluster = if_else(cluster == "power_mean", "Power users", "Occasional users"),
    feature = fct_reorder(feature, mean_val, .fun = max)
  ) |>
  group_by(feature) |>
  mutate(normalised = mean_val / max(mean_val) * 100) |>
  ungroup()

fig1 <- ggplot(profile_long, aes(x = normalised, y = feature)) +
  geom_line(aes(group = feature), colour = "grey75", linewidth = 0.8) +
  geom_point(aes(colour = cluster), size = 4) +
  scale_colour_manual(values = palette_cluster) +
  scale_x_continuous(
    breaks = c(0, 25, 50, 75, 100),
    labels = \(x) paste0(x, "%"),
    limits = c(0, 110)
  ) +
  labs(
    title    = "Power and Occasional users differ across all engagement dimensions",
    subtitle = "Each feature normalised to 100 = maximum observed mean",
    x = NULL, y = NULL, colour = NULL
  ) +
  dash_theme() +
  theme(
    legend.position = "bottom",
    axis.text.y = element_text(family = "Inter")
  )

# ── Figure 2: GMM sub-groups by cohort (100% stacked bar) ───────────────────

gmm_vs_cohort <- tibble(
  gmm_label = rep(c("GMM-1 (Intensive)", "GMM-2 (Regular-high)",
                    "GMM-3 (Moderate)", "GMM-4 (Low)"), each = 2),
  group     = rep(c("Pilot", "Scale-up"), times = 4),
  n         = c(77, 29, 190, 242, 224, 1421, 153, 2515),
  pct       = c(72.6, 27.4, 44.0, 56.0, 13.6, 86.4, 5.7, 94.3)
) |>
  mutate(gmm_label = factor(gmm_label, levels = c(
    "GMM-1 (Intensive)", "GMM-2 (Regular-high)",
    "GMM-3 (Moderate)", "GMM-4 (Low)"
  ))) |>
  mutate(gmm_label = fct_relabel(gmm_label, \(x) str_replace(x, " \\(", "\n(")))

fig2 <- ggplot(gmm_vs_cohort,
               aes(x = gmm_label, y = pct, fill = group)) +
  geom_col(position = "stack", width = 0.5) +
  geom_text(
    aes(label = if_else(pct > 7, paste0(round(pct), "%"), "")),
    position = position_stack(vjust = 0.5),
    family = "Roboto Mono", size = 3.5, colour = "white", fontface = "bold"
  ) +
  scale_fill_manual(values = palette_cohort) +
  scale_y_continuous(labels = \(x) paste0(x, "%")) +
  labs(
    title    = "The most intensive users are predominantly Pilot users",
    subtitle = "GMM-1 (Intensive, avg 683 messages) is 73% Pilot — facilitation effect likely",
    x = NULL, y = "% of GMM group", fill = NULL
  ) +
  dash_theme() +
  theme(
    legend.position = "right",
    axis.text.x = element_text(family = "Inter", angle = 15, hjust = 1)
  )

# ── Figure 3: Early identification — kappa + AUC over time ──────────────────

early_id_data <- tibble(
  window     = c("Day 1", paste0("Wk ", 1:10)),
  window_num = c(0.14, 1:10),
  kappa      = c(0.340, 0.524, 0.554, 0.594, 0.665, 0.681, 0.697,
                 0.650, 0.675, 0.679, 0.720),
  auc        = c(0.852, 0.945, 0.961, 0.973, 0.979, 0.983, 0.987,
                 0.990, 0.992, 0.994, 0.995)
) |>
  pivot_longer(c(kappa, auc), names_to = "metric", values_to = "value") |>
  mutate(metric = case_match(
    metric,
    "kappa" ~ "Cohen's kappa (binary accuracy)",
    "auc"   ~ "AUC (ranking ability)"
  ))

fig3 <- ggplot(early_id_data,
               aes(x = window_num, y = value, colour = metric, linetype = metric)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  annotate("segment", x = 4, xend = 4, y = 0.30, yend = 0.665,
           colour = "grey60", linetype = "dashed") +
  annotate("label", x = 4, y = 0.30,
           label = "Week 4\n(practical\nthreshold)",
           family = "Inter", size = 3, colour = "grey40",
           label.size = 0, fill = "white") +
  annotate("point", x = 7, y = 0.650,
           shape = 21, size = 4, colour = "#C46B2A", fill = "white", stroke = 1.5) +
  annotate("label", x = 7.3, y = 0.620,
           label = "Wk 7 dip\n(investigate)",
           family = "Inter", size = 2.8, colour = "#C46B2A",
           label.size = 0, fill = "white") +
  scale_x_continuous(
    breaks = c(0.14, 1:10),
    labels = c("Day 1", paste0("Wk ", 1:10))
  ) +
  scale_y_continuous(limits = c(0.28, 1.0)) +
  scale_colour_manual(values = c(
    "Cohen's kappa (binary accuracy)" = "#C46B2A",
    "AUC (ranking ability)"           = "#3CC98A"
  )) +
  scale_linetype_manual(values = c(
    "Cohen's kappa (binary accuracy)" = "solid",
    "AUC (ranking ability)"           = "dashed"
  )) +
  labs(
    title    = "User type is detectable from Day 1, reliable by Week 4",
    subtitle = "AUC = how well the model ranks users; kappa = how often binary label is correct",
    x = NULL, y = "Score (0–1)", colour = NULL, linetype = NULL
  ) +
  dash_theme() +
  theme(legend.position = "bottom")

# ── Save ─────────────────────────────────────────────────────────────────────

ggsave("outputs/figures/brief03_fig1_cluster_profiles.png",  fig1, width = 8, height = 5, dpi = 150)
ggsave("outputs/figures/brief03_fig2_gmm_cohort.png",        fig2, width = 9, height = 5, dpi = 150)
ggsave("outputs/figures/brief03_fig3_early_id_curve.png",    fig3, width = 9, height = 5, dpi = 150)

message("Saved: brief03_fig1, brief03_fig2, brief03_fig3")
