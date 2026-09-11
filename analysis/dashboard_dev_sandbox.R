
library(tidyverse)

# activation / time to value
# return / re-entry
# key drop-offs
#   * Users
clean_message_data %>%
  ggplot(aes(x = message_day, group = group)) +
  geom_line(
    data = clean_message_data %>% group_by(message_day, group) %>% summarise(users = n_distinct(contact_id), .groups = "drop"),
    aes(y = users)
    ) +
  facet_grid(row = vars(group), scales = "free_y") +
  scale_y_log10() +
  theme_minimal()

#   * Churn and reactivation
session_data_long %>%
#  filter(group == "Pilot") %>%
  group_by(message_day) %>%
  summarise(reactivated = sum(reactivated)) %>%
  full_join(
    session_data_long %>%
#      filter(group == "Pilot") %>%
      group_by(churned_msg_day) %>%
      summarise(churned = n()),
    by = c("message_day" = "churned_msg_day")
  ) %>%
  filter(!is.na(message_day)) %>%
  mutate(
    churned = replace_na(churned, 0),
    churned = churned * -1
  ) %>%
  pivot_longer(
    cols = -message_day,
    names_to = "type",
    values_to = "value"
  ) %>%
  ggplot(aes(x = message_day, y = value, fill = type)) +
  geom_col() +
  theme_minimal()

session_data_long %>%
  mutate(
    churn_day = case_when(
      churned == TRUE ~ dplyr::lag(impl_day + 14),
      TRUE ~ NA_integer_
    )
  ) %>%
  group_by(churn_day) %>%
  summarise(churned = sum(churned)) %>%
  full_join(
    session_data_long %>%
      group_by(impl_day) %>%
      summarise(reactivated = sum(reactivated)),
    by = c("churn_day" = "impl_day")
  ) %>%
  rename(day = churn_day) %>%
  full_join(
    session_data_long %>%
      filter(session_id == 1) %>%
      group_by(impl_day) %>%
      summarise(activated = n()),
    by = c("day" = "impl_day")
  ) %>%
  filter(!is.na(day)) %>%
  mutate(
    churned = replace_na(churned, 0),
    churned = churned * -1,
    activated = replace_na(activated, 0)
  ) %>%
  arrange(day) %>%
  pivot_longer(
    cols = -day,
    names_to = "type",
    values_to = "value"
  ) %>%
  mutate(facet = "flows") %>%
  ggplot(aes(x = day, y = value, fill = type)) +
  geom_col(alpha = .7) +
  geom_area(
    data = clean_message_data %>%
      group_by(impl_day) %>%
      summarise(value = n_distinct(contact_id)) %>%
      rename(day = impl_day) %>%
      mutate(type = "users", facet = "stock"),
    aes(x = day, y = value),
    fill = "#3CC98A",
    alpha = 0.3,
    inherit.aes = FALSE
  ) +
  geom_line(
    data = clean_message_data %>%
      group_by(impl_day) %>%
      summarise(value = n_distinct(contact_id)) %>%
      rename(day = impl_day) %>%
      mutate(type = "users", facet = "stock"),
    aes(x = day, y = value),
    colour = "#3CC98A",
    inherit.aes = FALSE
  ) +
  scale_fill_discrete(palette = c("#3CC98A", "#8B2020", "#2D6B3C")) +
  facet_grid(row = vars(facet), scales = "free_y") +
  theme_minimal()
  



# demand signals
classified_sessions %>%
  filter(session_type %in% c("Lesson/Content request", "Module progression", "Question asking", "Quick question")) %>%
  group_by(session_type, subtype) %>%
  summarise(
    n = n(),
    percent = n() / nrow(classified_sessions)
  )

# meaningful country / program variation



#####
# Variable inventory
#####

# Ready now
# Possible with light work
# Blocked / needs instrumentation or taxonomy
#   * What's reliable vs partial / noisy


# ── 1. Last active day per user (from clean_message_data) ──────────────────
user_activity <- clean_message_data %>%
  group_by(contact_id) %>%
  summarise(
    first_day = min(impl_day),
    last_day  = max(impl_day),
    n_active_days = n_distinct(impl_day),
    n_messages = n(),
    .groups = "drop"
  )

# ── 2. Churn events (14-day inactivity, backdated to day 15) ───────────────
# For each user, find all gaps > 14 days between consecutive active days
churn_events <- clean_message_data %>%
  arrange(contact_id, impl_day) %>%
  group_by(contact_id) %>%
  mutate(
    prev_day = lag(impl_day),
    gap = impl_day - prev_day
  ) %>%
  filter(gap > 14) %>%
  mutate(churn_day = prev_day + 14) %>%
  select(contact_id, churn_day, reactivation_day = impl_day, gap) %>%
  ungroup()

# ── 3. First churn and first reactivation per user ─────────────────────────
churn_reactivation <- churn_events %>%
  group_by(contact_id) %>%
  summarise(
    n_churns = n(),
    first_churn_day = min(churn_day),
    first_reactivation_day = min(reactivation_day),
    days_to_first_reactivation = first_reactivation_day - first_churn_day,
    .groups = "drop"
  )

# Add users who churned and never returned
# (last active day + 14 < current max day in data)
max_day <- max(clean_message_data$impl_day)

never_reactivated <- user_activity %>%
  anti_join(churn_reactivation, by = "contact_id") %>%
  filter(last_day + 14 < max_day) %>%
  mutate(
    n_churns = 1,
    first_churn_day = last_day + 14,
    first_reactivation_day = NA_integer_,
    days_to_first_reactivation = NA_integer_
  )

all_churned <- bind_rows(churn_reactivation, never_reactivated) %>%
  mutate(
    reactivation_group = case_when(
      is.na(first_reactivation_day) ~ "Never reactivated",
      TRUE ~ "Reactivated"
    )
  )

# ── 4. Active days after first reactivation (from clean_message_data) ──────
stuck_around <- clean_message_data %>%
  right_join(
    all_churned %>%
      filter(reactivation_group == "Reactivated") %>%
      select(contact_id, first_reactivation_day),
    by = "contact_id"
  ) %>%
  filter(impl_day >= first_reactivation_day) %>%
  group_by(contact_id) %>%
  summarise(
    days_active_after = n_distinct(impl_day),
    .groups = "drop"
  ) %>%
  mutate(stuck = days_active_after >= 30)

# ── 5. Funnel numbers ──────────────────────────────────────────────────────
n_churned     <- nrow(all_churned)
n_reactivated <- sum(all_churned$reactivation_group == "Reactivated")
n_stuck       <- sum(stuck_around$stuck)

funnel_data <- tibble(
  stage = factor(
    c("Churned", "Reactivated", "Still active\nafter 30 days"),
    levels = c("Churned", "Reactivated", "Still active\nafter 30 days")
  ),
  n   = c(n_churned, n_reactivated, n_stuck),
  pct = c(100,
          round(n_reactivated / n_churned * 100, 1),
          round(n_stuck       / n_churned * 100, 1))
)

# ── Funnel chart ────────────────────────────────────────────────────────────
funnel_data %>%
  mutate(width = c(0.8, 0.6, 0.4)) %>%
  ggplot(aes(x = stage, y = n, width = width)) +
  geom_col(fill = "#2D6B3C", alpha = 0.75) +
  geom_text(
    aes(label = paste0(n, "\n(", pct, "%)")),
    vjust = -0.5,
    size = 3.5
  ) +
  labs(
    title = "Re-engagement funnel",
    subtitle = paste0(
      round(100 - funnel_data$pct[2], 1),
      "% of churned users never returned"
    ),
    x = NULL,
    y = "Users"
  ) +
  theme_minimal() +
  theme(panel.grid.major.x = element_blank())

# ── Days to reactivation histogram ─────────────────────────────────────────
all_churned %>%
  filter(reactivation_group == "Reactivated") %>%
  ggplot(aes(x = days_to_first_reactivation)) +
  geom_histogram(
    binwidth = 7,
    fill = "#3CC98A",
    alpha = 0.75,
    colour = "white"
  ) +
  labs(
    title = "How long before churned users returned",
    x = "Days between churn and reactivation",
    y = "Users"
  ) +
  theme_minimal()

# ── Never reactivated callout (for subtitle or value box) ──────────────────
never_pct <- round(
  sum(all_churned$reactivation_group == "Never reactivated") / 
    nrow(all_churned) * 100, 
  1
)
# Use never_pct in a value box or annotation as needed

session_colours <- c(
  "Module progression"        = "#2D6B3C",
  "User onboarding"           = "#3CC98A",
  "Lesson/Content request"    = "#357DE8",
  "Bot outreach (unanswered)" = "#1A1A1A",
  "General engagement"        = "#AAAAAA",
  "Micro-session"             = "#BBBBBB",
  "Quick question"            = "#CCCCCC",
  "Question asking"           = "#CCCCCC",
  "Session continuation"      = "#DDDDDD",
  "Technical support"         = "#EEEEEE",
  "Prayer/Religious request"  = "#EEEEEE"
)

classified_sessions %>%
  group_by(group, week = message_week) %>%
  mutate(n_users = n_distinct(contact_id)) %>%
  count(group, week, session_type, n_users) %>%
  mutate(n_per_user = n / n_users) %>%
  ggplot(aes(x = week, y = fct_rev(session_type), 
             size = n_per_user, colour = session_type)) +
  geom_point(alpha = .8) +
  facet_grid(rows = vars(group)) +
  scale_size_continuous(range = c(1, 8), name = "sessions per user") +
  scale_x_continuous(breaks = c(0, 5, 10, 15, 20, 25, 30)) +
  scale_colour_manual(values = session_colours) +
  labs(x = NULL, y = NULL) +
  theme_minimal() +
  theme(
    legend.position = "none",
    axis.text.x = element_text(family = "Roboto Mono", size = 10),
    strip.text = element_text(family = "Inter", size = 10, face = "bold")
  )

module_table <- tibble(
  week = paste0("Week ", 1:5),
  Pilot = c(20.8, 25.5, 21.7, 20.6, 21.1),
  `Scale-up` = c(11.2, 9.6, 6.5, 4.7, 3.2)
) %>%
  pivot_longer(-week, names_to = "group", values_to = "pct") %>%
  mutate(
    week = fct_rev(factor(week)),
    label = str_c(pct, "%")
  )

module_table %>%
  ggplot(aes(x = week, y = pct, fill = group)) +
  geom_col(position = "dodge", alpha = 0.85) +
  geom_text(
    aes(y = pct, label = label),
    hjust = -0.25, size = 3.5,
    family = "Roboto Mono", colour = "grey40"
  ) +
  coord_flip() +
  facet_grid(cols = vars(group)) +
  scale_fill_manual(values = c("Scale-up" = "#2D6B3C", "Pilot" = "#3CC98A")) +
  scale_y_continuous(
    labels = scales::label_percent(scale = 1),
    limits = c(0, 30)
  ) +
  labs(
    x = NULL, y = NULL, fill = NULL
  ) +
  theme_minimal() +
  theme(
    legend.position = "none",
    axis.text.x = element_text(family = "Roboto Mono"),
    axis.text.y = element_text(family = "Inter"),
    panel.grid.minor = element_blank(),
    panel.grid.major.y = element_blank(),
    strip.text = element_text(family = "Inter", size = 12, face = "bold"),
  )

lesson_table <- tibble(
  week = paste0("Week ", 1:8),
  Pilot = c(3.3, 5.5, 4.7, 6.8, 5.7, 5.9, 7.6, 5.3),
  `Scale-up` = c(10.8, 12.9, 13.4, 9.1, 7.5, 5.0, 2.1, 1.2)
) %>%
  pivot_longer(-week, names_to = "group", values_to = "pct") %>%
  mutate(
    week = fct_rev(factor(week, levels = paste0("Week ", 1:8))),
    label = paste0(pct, "%")
  )

ggplot(lesson_table, aes(x = week, y = pct, fill = group)) +
  geom_col(position = "dodge", alpha = 0.85) +
  geom_text(
    aes(y = pct, label = label),
    hjust = -0.25, size = 3.5,
    family = "Roboto Mono", colour = "grey40"
  ) +
  coord_flip() +
  facet_grid(cols = vars(group)) +
  scale_fill_manual(values = c("Pilot" = "#357DE8", "Scale-up" = "#964AC0")) +
  scale_y_continuous(
    labels = scales::label_percent(scale = 1),
    limits = c(0, 18)
  ) +
  labs(
    x = NULL, y = NULL, fill = NULL
  ) +
  theme_minimal() +
  theme(
    legend.position = "none",
    axis.text.x = element_text(family = "Roboto Mono"),
    axis.text.y = element_text(family = "Inter"),
    panel.grid.minor = element_blank(),
    panel.grid.major.y = element_blank(),
    strip.text = element_text(family = "Inter", size = 12, face = "bold")
  )


