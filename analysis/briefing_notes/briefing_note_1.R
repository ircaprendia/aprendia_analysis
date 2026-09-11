
library(tidyverse)
library(janitor)
library(showtext)

font_add_google("Overpass",    "Overpass")
font_add_google("Inter",       "Inter")
font_add_google("Roboto Mono", "Roboto Mono")
showtext_auto()
showtext_opts(dpi = 96)


# ── Palette ───────────────────────────────────────────────────
palette_default <- "#3CC98A"

palette_group <- c(
  "Pilot"    = "#3CC98A",
  "Scale-up" = "#C46B2A"
)

palette_cluster <- c(
  "Power users"      = "#3CC98A",
  "Occasional users" = "#7DB87A"
)

palette_strata <- c(
  "Pilot · Power users"         = "#3CC98A",
  "Pilot · Occasional users"    = "#7DB87A",
  "Scale-up · Power users"      = "#C46B2A",
  "Scale-up · Occasional users" = "#D4A829"
)

build_strata_pal <- function(strata_labels) {
  s <- sort(unique(strata_labels))
  if (length(s) == 1 && !any(str_detect(s, "·"))) {
    if (s %in% names(palette_group))   return(setNames(palette_group[s],   s))
    if (s %in% names(palette_cluster)) return(setNames(palette_cluster[s], s))
    return(setNames(palette_default, s))
  }
  if (all(s %in% names(palette_strata))) return(palette_strata[s])
  if (!any(str_detect(s, "·"))) {
    if (all(s %in% names(palette_group)))   return(palette_group[s])
    if (all(s %in% names(palette_cluster))) return(palette_cluster[s])
  }
  fallback <- colorRampPalette(c("#0D2B1C", "#3CC98A", "#C46B2A", "#D4A829"))
  setNames(fallback(length(s)), s)
}


# ── Shared theme ──────────────────────────────────────────────
dash_theme <- function(base_size = 18) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.background  = element_rect(fill = "grey97", colour = NA),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(colour = "grey90", linewidth = 0.4),
      axis.title.y     = element_text(family = "Inter",       size = base_size,     margin = margin(r = 12)),
      axis.title.x     = element_text(family = "Inter",       size = base_size,     margin = margin(t = 12)),
      axis.text.y      = element_text(family = "Roboto Mono", size = base_size - 2),
      axis.text.x      = element_text(family = "Roboto Mono", size = base_size - 2),
      strip.text       = element_text(family = "Inter",       size = base_size,     face = "bold"),
      legend.title     = element_blank(),
      legend.text      = element_text(family = "Inter",       size = base_size - 2),
      legend.position  = "right",
      legend.key.size  = unit(0.75, "lines")
    )
}


# ── Wrangle data ──────────────────────────────────────────────
df <- clean_message_data %>%
  group_by(group, cluster, contact_id) %>%
  summarise(
    max_msg = max(message_day),
    max_msg_wk = max(message_week),
    start_date = min(time_corrected),
    female = max(female),
    male = max(male)
  ) %>%
  left_join(
    contacts_data %>% select(contact_id, day_one_session_count),
    by = "contact_id"
  ) %>%
  mutate(
    cluster_label = case_when(
      cluster == 1 ~ "Power users",
      cluster == 2 ~ "Occasional users"
    ),
    strata_label = paste0(group, " · ", cluster_label),
    error = female + male,
    day_2 = if_else(max_msg > 1, 1, 0),
    wk_2 = if_else(max_msg_wk > 1, 1, 0),
    start_date_only = as.Date(start_date),
    start_hour = lubridate::hour(start_date),
    time_of_day = case_when(
      start_hour >= 5 & start_hour < 12 ~ "morning",
      start_hour >= 12 & start_hour < 17 ~ "afternoon",
      start_hour >= 17 & start_hour < 21 ~ "evening",
      TRUE ~ "night"
    )
  )

# Build palette from present strata
present  <- sort(unique(df$strata_label))
pal_use  <- build_strata_pal(present)


# ── Plot histogram ──────────────────────────────────────────────
df %>%
  ggplot(aes(x = max_msg_wk)) +
  geom_histogram(aes(fill = strata_label), binwidth = 1) +
  facet_grid(
    cols = vars(cluster_label),
    rows = vars(group),
    scales = "free"
  ) +
  labs(
    x = NULL,
    y = "Number of users"
  ) +
  scale_fill_manual(values = pal_use, name = NULL) +
  theme_minimal() +
  dash_theme(base_size = 11) +
  theme(legend.position = "none")


# ── Plot column chart ──────────────────────────────────────────────
df %>%
  group_by(group, cluster_label) %>%
  summarise(
    n = n(),
    day_1_churn = mean(max_msg == 1),
    .groups = "drop"
  ) %>%
  mutate(
    strata_label = paste0(group, " · ", cluster_label),
    day_1_pct = str_c(round(day_1_churn * 100, 1),"%")
  ) %>%
  ggplot(aes(x = strata_label, y = day_1_churn, fill = strata_label)) +
  geom_col(position = "dodge") +
  geom_text(
    aes(y = day_1_churn + .015, label = day_1_pct),
    family = "Roboto Mono", colour = "grey40", size = 3, hjust = 0
  ) +
  scale_y_continuous(limits = c(0, .5), labels = scales::percent_format()) +
  scale_fill_manual(values = pal_use, name = NULL) +
  labs(
    x = NULL,
    y = "Day 1 churn rate"
  ) +
  coord_flip() +
  theme_minimal() +
  dash_theme(base_size = 11) +
  theme(
    legend.position = "none",
    axis.text.y = element_text(family = "Inter", size = 11)
  )

# ── Fit logistic regression model ──────────────────────────────────────────────
mod <- glm(
  wk_2 ~ female + group + day_one_session_count + start_date_only + time_of_day,
  data = df,
  family = binomial(link = "logit")
)

broom::tidy(mod, exponentiate = TRUE)

