# aprendIA — Retention by session type
# Extends the existing Kaplan-Meier infrastructure to stratify by session type.
# Requires: session_data_long, classified_sessions, persistence_metrics (already built)
#
# Strategy:
#   - Join session types onto session_data_long via session_id
#   - For user-level survival: assign each user a "dominant type" based on
#     their most frequent substantive session type (excluding micro/continuation)
#   - For session-level return: fit a simpler logistic model

library(tidyverse)
library(survival)
library(broom)

# ---- 1. Join session types onto session_data_long ----
# Exclude the synthetic final_gap_rows (they have no real session_type)
session_data_typed <- session_data_long %>%
  left_join(
    classified_sample %>%
      select(session_id, session_type, subtype, interaction_ratio),
    by = "session_id"
  ) %>%
  # final_gap_rows won't have a session_type — leave them as NA
  # They're only needed for gap_secs / churned calculation, not type analysis
  mutate(is_synthetic = is.na(session_type))

# ---- 2. Assign a dominant session type per user ----
# "Dominant" = the most frequent substantive type, excluding types that don't
# reveal intent (Micro-session, Session continuation, Bot outreach).
# This gives each user a single label for the survival curve stratification.

EXCLUDE_FROM_DOMINANT <- c("Micro-session", "Session continuation",
                           "Bot outreach (unanswered)", NA)

# Collapse to fewer, analytically meaningful groups for legible survival curves.
# Adjust these groupings to suit what you want to communicate.
type_to_group <- c(
  "Module progression"        = "Structured learning",
  "Strategy/Domain work"      = "Structured learning",
  "Quiz/Assessment"           = "Structured learning",
  "User onboarding"           = "Onboarding",
  "Course selection"          = "Onboarding",
  "Question asking"           = "Question / advice",
  "Quick question"            = "Question / advice",
  "Lesson/Content request"    = "Content request",
  "Prayer/Religious request"  = "Other / off-topic",
  "Technical support"         = "Other / off-topic",
  "General engagement"        = "General engagement"
)

user_dominant_type <- session_data_typed %>%
  filter(!is_synthetic, !session_type %in% EXCLUDE_FROM_DOMINANT) %>%
  count(contact_id, session_type) %>%
  group_by(contact_id) %>%
  slice_max(n, n = 1, with_ties = FALSE) %>%
  ungroup() %>%
  mutate(dominant_group = recode(session_type, !!!type_to_group,
                                 .default = "General engagement"))

# ---- 3. Persistence curve by dominant session type ----
# Mirrors your existing persistence_metrics approach but stratified by type.
# Using the same cutoff_date and churn logic as your existing code.

persistence_by_type <- persistence_metrics %>%
  left_join(user_dominant_type %>% select(contact_id, dominant_group),
            by = "contact_id") %>%
  filter(!is.na(dominant_group))

persistence_fit_type <- survfit(
  Surv(active_days, event) ~ dominant_group,
  data = persistence_by_type
)

broom::tidy(persistence_fit_type) %>%
  mutate(
    dominant_group = str_remove(strata, "dominant_group=")
  ) %>%
  ggplot(aes(x = time, y = estimate,
             colour = dominant_group, fill = dominant_group)) +
  geom_ribbon(aes(ymin = conf.low, ymax = conf.high),
              alpha = 0.12, colour = NA) +
  geom_step(linewidth = 1.0) +
  scale_y_continuous(labels = scales::label_percent()) +
  scale_x_continuous(
    breaks = scales::breaks_width(7),
    expand = expansion(mult = c(.02, .02))
  ) +
  labs(
    title    = "Persistence by dominant session type",
    subtitle = "Each user assigned to their most frequent substantive session type",
    x        = "Number of active days",
    y        = "% still engaging"
  ) +
  theme_minimal() +
  theme(
    plot.background    = element_rect(fill = "grey97"),
    axis.title.y       = element_text(family = "Inter", size = 12, margin = margin(r = 15)),
    axis.title.x       = element_text(family = "Inter", size = 12, margin = margin(t = 15)),
    axis.text.y        = element_text(family = "Roboto Mono", size = 8),
    axis.text.x        = element_text(family = "Roboto Mono", size = 8),
    legend.title       = element_blank(),
    legend.text        = element_text(family = "Inter", size = 10),
    legend.position    = "top"
  )

# ---- 4. Reactivation: what type follows a churn event? ----
# Uses the reactivated flag already on session_data_long.

reactivation_sessions <- session_data_typed %>%
  filter(reactivated, !is_synthetic, !is.na(session_type))

reactivation_type_dist <- reactivation_sessions %>%
  count(group, session_type) %>%
  group_by(group) %>%
  mutate(pct = n / sum(n)) %>%
  ungroup() %>%
  filter(!session_type %in% c("Bot outreach (unanswered)")) %>%
  mutate(session_type = fct_reorder(session_type, pct, .fun = mean))

ggplot(reactivation_type_dist,
       aes(x = pct, y = session_type, fill = group)) +
  geom_col(position = "dodge", alpha = 0.85) +
  scale_x_continuous(labels = scales::label_percent(),
                     expand = expansion(mult = c(0, .1))) +
  scale_fill_manual(values = c("Pilot" = "steelblue", "Scale-up" = "coral")) +
  labs(
    title    = "What do users do when they return after churning?",
    subtitle = "Session type distribution for reactivation sessions",
    x        = "% of reactivation sessions",
    y        = NULL,
    fill     = NULL
  ) +
  theme_minimal() +
  theme(
    plot.background    = element_rect(fill = "grey97"),
    axis.title.x       = element_text(family = "Inter", size = 12, margin = margin(t = 15)),
    axis.text          = element_text(family = "Roboto Mono", size = 8),
    legend.text        = element_text(family = "Inter", size = 10),
    legend.position    = "top",
    panel.grid.major.y = element_blank()
  )

# ---- 5. Does the reactivation session type predict re-churn? ----
# For each reactivation event, did the user churn again within the next
# N sessions? A rough but useful signal.

reactivation_outcomes <- session_data_typed %>%
  filter(!is_synthetic) %>%
  arrange(contact_id, session_start) %>%
  group_by(contact_id) %>%
  mutate(
    next_churned = lead(churned, default = NA)
  ) %>%
  ungroup() %>%
  filter(reactivated, !is.na(session_type), !is.na(next_churned))

re_churn_by_type <- reactivation_outcomes %>%
  group_by(session_type) %>%
  summarise(
    n            = n(),
    re_churn_pct = mean(next_churned, na.rm = TRUE),
    .groups      = "drop"
  ) %>%
  filter(n >= 10) %>%
  arrange(re_churn_pct)

cat("Re-churn rate by reactivation session type:\n")
print(re_churn_by_type %>%
        mutate(re_churn_pct = scales::percent(re_churn_pct, accuracy = 0.1)))

re_churn_by_type %>%
  mutate(session_type = fct_reorder(session_type, re_churn_pct)) %>%
  ggplot(aes(x = re_churn_pct, y = session_type)) +
  geom_col(fill = "steelblue", alpha = 0.85) +
  geom_text(aes(label = scales::percent(re_churn_pct, accuracy = 1)),
            hjust = -0.1, size = 3) +
  scale_x_continuous(labels = scales::label_percent(),
                     expand = expansion(mult = c(0, .15))) +
  labs(
    title    = "Re-churn rate by reactivation session type",
    subtitle = "% of reactivation sessions followed immediately by another churn event",
    x        = "Re-churn rate",
    y        = NULL
  ) +
  theme_minimal() +
  theme(
    plot.background    = element_rect(fill = "grey97"),
    axis.title.x       = element_text(family = "Inter", size = 12, margin = margin(t = 15)),
    axis.text          = element_text(family = "Roboto Mono", size = 8),
    panel.grid.major.y = element_blank()
  )