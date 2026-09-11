# briefing_charts.R
# The five suggested visualisations for the bot-generation briefing
# (analysis/briefing_notes/briefing_note_bot_generation_DRAFT.md).
# Every figure is COMPUTED from the event schema + contacts data, reusing the
# same logic as the sibling check scripts (course_funnel.R,
# briefing_disaggregation.R, onboarding_generation_and_pathways.R) so the charts
# stay in sync with the data rather than transcribing numbers by hand.
# Follows the dashboard / brief-03 idiom: dash_theme(), Inter type, palette guide
# (docs/aprendia_palette_guide.md). Read-only on data; writes PNGs to outputs/figures/.

suppressMessages(library(tidyverse))
source("functions/dash_visualisations.R")   # dash_theme()

# ---- palette (docs/aprendia_palette_guide.md, 400 base stops) ----
violet    <- "#6A5CE8"   # learning depth — the course path
teal      <- "#17B8CC"   # exploratory — ad-hoc help
teal_dark <- "#0D9AAB"   # teal 600 — the Solve-a-Challenge slice of ad-hoc
amber     <- "#F5A623"   # energy — the classroom toolkit
green     <- "#3CC98A"   # brand / positive — completers
slate     <- "#628098"   # neutral reference — non-completers, old onboarding
grey_line <- "grey75"

# ---- load ----
es <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE)
cd <- read_csv("data/nigeria/contacts_data.csv", show_col_types = FALSE)

# course label from the version tag on any course/quiz/module event
course_of <- function(v) case_when(
  str_detect(v %||% "", "classroom") ~ "Classroom mgmt",
  str_detect(v %||% "", "reading")   ~ "Reading",
  str_detect(v %||% "", "math")      ~ "Maths",
  str_detect(v %||% "", "wellbeing") ~ "Wellbeing",
  TRUE ~ NA_character_
)
es <- es %>%
  mutate(
    course = course_of(source_version_id),
    event_date = as.Date(event_date),
    month = floor_date(event_date, "month")
  )

# ==========================================================================
# Shared pathway + exposure definitions (from onboarding_generation_and_pathways.R)
# ==========================================================================
cutover <- as.Date("2026-05-01")   # inferred bot-version cutover — confirm with Bianca/Jo
toolkit_types <- c("energizer_delivered", "wellbeing_moment_delivered", "toolkit_content_delivered")

course_ids    <- es %>% filter(event_type == "course_start") %>% distinct(contact_id) %>% pull()
challenge_ids <- es %>% filter(event_type == "challenge_delivered") %>% distinct(contact_id) %>% pull()
toolkit_ids   <- es %>% filter(event_type %in% toolkit_types) %>% distinct(contact_id) %>% pull()
question_ids  <- cd %>% filter((select_question %||% 0) > 0 | (n_question_sessions %||% 0) > 0) %>% pull(contact_id)
adhoc_ids     <- union(question_ids, challenge_ids)

# bot-era exposure: who was active before / after the cutover
exposure <- es %>%
  filter(!is.na(event_date)) %>%
  group_by(contact_id) %>%
  summarise(active_new = any(event_date >= cutover),
            active_old = any(event_date < cutover), .groups = "drop")
new_exposed <- exposure %>% filter(active_new) %>% pull(contact_id)                     # new-bot only + both eras
old_only    <- exposure %>% filter(active_old & !active_new) %>% pull(contact_id)       # old-bot only


# ==========================================================================
# FIGURE 1 — Two-era pathway uptake (Finding 2)  [the lead chart]
# Grouped by era (facet), pathway on x. Course = Violet, ad-hoc = Teal (split
# into specific-question + Solve-a-Challenge), toolkit = Amber. The toolkit was
# never offered under the old bot, so its bar is ABSENT there, not zero.
# Ad-hoc is decomposed into MUTUALLY EXCLUSIVE slices so the stack sums to the
# exposure-correct merged reach: specific-question, plus Solve-a-Challenge users
# who did not also ask a question.
# ==========================================================================
pct_in <- function(pool, ids) 100 * mean(pool %in% ids)

era_row <- function(pool, era_label) {
  q     <- pct_in(pool, question_ids)                       # specific question
  adhoc <- pct_in(pool, adhoc_ids)                          # merged ad-hoc reach
  tibble(
    era = era_label,
    pathway = c("Course", "Ad-hoc help", "Ad-hoc help", "Classroom toolkit"),
    segment = c("Course", "Specific question", "Solve a Challenge", "Classroom toolkit"),
    pct = c(pct_in(pool, course_ids), q, adhoc - q, pct_in(pool, toolkit_ids))
  )
}

fig1_data <- bind_rows(
  era_row(old_only,    sprintf("Old bot (n = %s)", format(length(old_only), big.mark = ","))),
  era_row(new_exposed, sprintf("New bot exposed (n = %s)", format(length(new_exposed), big.mark = ",")))
) %>%
  # toolkit never offered under the old bot -> drop the cell so the bar is absent
  filter(!(pathway == "Classroom toolkit" & str_starts(era, "Old"))) %>%
  mutate(
    pathway = factor(pathway, levels = c("Course", "Ad-hoc help", "Classroom toolkit")),
    segment = factor(segment, levels = c("Course", "Specific question", "Solve a Challenge", "Classroom toolkit")),
    era = factor(era, levels = c(grep("^Old", unique(era), value = TRUE),
                                 grep("^New", unique(era), value = TRUE)))
  )

# bar-top totals (sum of segments within pathway)
fig1_totals <- fig1_data %>%
  group_by(era, pathway) %>%
  summarise(total = sum(pct), .groups = "drop")

fig1 <- fig1_data %>%
  ggplot(aes(x = pathway, y = pct, fill = segment)) +
  geom_col(width = 0.62) +
  geom_text(
    data = fig1_totals,
    aes(x = pathway, y = total, label = paste0(round(total), "%"), fill = NULL),
    vjust = -0.5, family = "Roboto Mono", size = 4, fontface = "bold", colour = "#1F303F"
  ) +
  facet_wrap(~era, scales = "free_x") +   # old-bot panel drops the never-offered toolkit tick
  scale_fill_manual(values = c(
    "Course" = violet,
    "Specific question" = teal,
    "Solve a Challenge" = teal_dark,
    "Classroom toolkit" = amber
  )) +
  scale_y_continuous(labels = \(x) paste0(x, "%"), limits = c(0, 80), expand = expansion(mult = c(0, 0.02))) +
  labs(
    title = "When the new options appeared, the course lost ground to ad-hoc help",
    subtitle = "Uptake among teachers exposed to each bot generation; toolkit was not offered under the old bot",
    x = NULL, y = "Teachers reached", fill = NULL
  ) +
  dash_theme() +
  theme(
    legend.position = "bottom",
    axis.text.x = element_text(family = "Inter")
  )


# ==========================================================================
# FIGURE 2 — Bot-version timeline (Finding 1)
# Monthly small multiples of the four fingerprint streams, showing the ~May-2026
# ramp. Old-onboarding markers fall as new-onboarding + the new menu options rise.
# Counts are EVENTS (rows), not distinct contacts. Free y — the streams differ by
# an order of magnitude and each ramp matters on its own scale.
# ==========================================================================
old_markers <- c("student_ages_reported", "main_challenge_reported",
                 "materials_reported", "priority_outcome_reported")
new_markers <- c("class_size_reported", "materials_tier_reported", "learner_level_reported")

fig2_data <- es %>%
  filter(!is.na(month)) %>%
  mutate(stream = case_when(
    event_type %in% old_markers      ~ "Old onboarding (6q script)",
    event_type %in% new_markers      ~ "New onboarding (5q script)",
    event_type == "challenge_delivered" ~ "Solve a Challenge",
    event_type %in% toolkit_types    ~ "Classroom toolkit",
    TRUE ~ NA_character_
  )) %>%
  filter(!is.na(stream)) %>%
  count(month, stream, name = "events") %>%
  mutate(stream = factor(stream, levels = c(
    "Old onboarding (6q script)", "New onboarding (5q script)",
    "Solve a Challenge", "Classroom toolkit"
  )))

fig2 <- fig2_data %>%
  ggplot(aes(x = month, y = events, colour = stream)) +
  geom_vline(xintercept = cutover, linetype = "dashed", colour = "grey55", linewidth = 0.4) +
  geom_line(linewidth = 0.9) +
  geom_point(size = 1.8) +
  facet_wrap(~stream, scales = "free_y", ncol = 2) +
  scale_colour_manual(values = c(
    "Old onboarding (6q script)" = slate,
    "New onboarding (5q script)" = violet,
    "Solve a Challenge" = teal,
    "Classroom toolkit" = amber
  ), guide = "none") +
  scale_x_date(date_labels = "%b %y", date_breaks = "2 months") +
  labs(
    title = "The bot changed generation around May 2026",
    subtitle = "Monthly events per fingerprint stream; dashed line = inferred cutover (2026-05-01)",
    x = NULL, y = "Events per month"
  ) +
  dash_theme() +
  theme(axis.text.x = element_text(family = "Roboto Mono", angle = 45, hjust = 1))


# ==========================================================================
# FIGURE 3 — Course funnel, faceted by cohort (Finding 3)
# Four milestones among course-starters, one panel per tenure cohort. Violet
# bars. Pilot tapers; Scale-up cliffs before the first quiz. Quiz rate annotated.
# ==========================================================================
starters   <- es %>% filter(event_type == "course_start") %>% distinct(contact_id)
quiz_ids2  <- es %>% filter(event_type == "quiz_interaction") %>% distinct(contact_id) %>% pull()
modc_ids   <- es %>% filter(event_type == "module_complete") %>% distinct(contact_id) %>% pull()
compl_ids  <- es %>% filter(event_type == "course_complete") %>% distinct(contact_id) %>% pull()

fig3_data <- starters %>%
  left_join(cd %>% select(contact_id, group), by = "contact_id") %>%
  filter(group %in% c("Pilot", "Scale-up")) %>%
  group_by(group) %>%
  summarise(
    `Started`          = n(),
    `Reached quiz`     = sum(contact_id %in% quiz_ids2),
    `Completed module` = sum(contact_id %in% modc_ids),
    `Completed course` = sum(contact_id %in% compl_ids),
    .groups = "drop"
  ) %>%
  pivot_longer(-group, names_to = "stage", values_to = "contacts") %>%
  mutate(stage = factor(stage, levels = c(
    "Started", "Reached quiz", "Completed module", "Completed course"
  )))

# quiz-rate annotation per cohort (reached quiz / started)
fig3_rates <- fig3_data %>%
  group_by(group) %>%
  summarise(
    started = contacts[stage == "Started"],
    quiz_rate = 100 * contacts[stage == "Reached quiz"] / contacts[stage == "Started"],
    .groups = "drop"
  ) %>%
  mutate(label = paste0("Quiz rate ", round(quiz_rate, 1), "%"))

fig3 <- fig3_data %>%
  ggplot(aes(x = stage, y = contacts)) +
  geom_col(fill = violet, width = 0.68) +
  geom_text(aes(label = scales::comma(contacts)),
            vjust = -0.5, family = "Roboto Mono", size = 3.6, colour = "#1F303F") +
  geom_text(data = fig3_rates, aes(x = 2, y = Inf, label = label),
            vjust = 1.6, family = "Inter", fontface = "bold", size = 4, colour = "#2A2282") +
  facet_wrap(~group, scales = "free_y") +
  scale_y_continuous(labels = scales::comma, expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = "The funnel breaks before the first quiz, and the collapse is a Scale-up story",
    subtitle = "Distinct course-starters reaching each milestone, by tenure cohort",
    x = NULL, y = "Teachers"
  ) +
  dash_theme() +
  theme(axis.text.x = element_text(family = "Inter", angle = 15, hjust = 1))


# ==========================================================================
# FIGURE 4 — Per-course: starts vs quiz rate (Finding 3)
# Dumbbell/lollipop in the brief-03 fig-1 idiom. Two normalised points per
# course — starts (Amber) and quiz rate (Violet) — joined by a grey rule.
# Classroom mgmt: high on starts, low on conversion; Maths the reverse.
# ==========================================================================
per_course <- es %>%
  filter(event_type == "course_start", !is.na(course)) %>%
  distinct(contact_id, course) %>%
  count(course, name = "started") %>%
  left_join(
    es %>% filter(event_type == "quiz_interaction", !is.na(course)) %>%
      distinct(contact_id, course) %>% count(course, name = "quiz"),
    by = "course"
  ) %>%
  mutate(
    quiz = replace_na(quiz, 0),
    quiz_rate = 100 * quiz / started
  )

fig4_long <- per_course %>%
  mutate(
    starts_norm = 100 * started / max(started),
    rate_norm   = 100 * quiz_rate / max(quiz_rate),
    course = fct_reorder(course, started)
  ) %>%
  select(course, started, quiz_rate, starts_norm, rate_norm) %>%
  pivot_longer(c(starts_norm, rate_norm), names_to = "metric", values_to = "norm") %>%
  mutate(
    metric = if_else(metric == "starts_norm", "Course starts", "Quiz rate"),
    raw_label = if_else(metric == "Course starts",
                        scales::comma(started),
                        paste0(round(quiz_rate, 1), "%"))
  )

fig4 <- fig4_long %>%
  ggplot(aes(x = norm, y = course)) +
  geom_line(aes(group = course), colour = grey_line, linewidth = 0.9) +
  geom_point(aes(colour = metric), size = 4.5) +
  geom_text(aes(label = raw_label, colour = metric),
            vjust = -1.1, family = "Roboto Mono", size = 3.2, show.legend = FALSE) +
  scale_colour_manual(values = c("Course starts" = amber, "Quiz rate" = violet)) +
  scale_x_continuous(breaks = c(0, 25, 50, 75, 100), labels = \(x) paste0(x, "%"),
                     limits = c(-5, 112)) +
  labs(
    title = "Classroom management draws the crowd; Maths is explored most thoroughly",
    subtitle = "Each metric scaled to 100 = the largest course. Starts and quiz rate move in opposite directions.",
    x = "Share of the leading course", y = NULL, colour = NULL
  ) +
  dash_theme() +
  theme(
    legend.position = "bottom",
    axis.text.y = element_text(family = "Inter")
  )


# ==========================================================================
# FIGURE 5 — Completer profile (Finding 4)
# Paired bars, completers vs non-completers on four dimensions, each normalised
# to the larger arm = 100. Completers in Green — makes "completion is elite"
# legible. Raw values labelled. Logic mirrors briefing_disaggregation.R section 8c.
# ==========================================================================
fig5_raw <- cd %>%
  mutate(is_completer = if_else(contact_id %in% compl_ids, "Completers", "Non-completers")) %>%
  group_by(is_completer) %>%
  summarise(
    `% women`          = 100 * mean(female == 1, na.rm = TRUE),
    `% power users`    = 100 * mean(cluster_label == "Power users", na.rm = TRUE),
    `% from Scale-up`  = 100 * mean(group == "Scale-up", na.rm = TRUE),
    `Median messages`  = median(num_messages, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  pivot_longer(-is_completer, names_to = "dimension", values_to = "value")

fig5_data <- fig5_raw %>%
  group_by(dimension) %>%
  mutate(
    norm = 100 * value / max(value),
    raw_label = if_else(str_starts(dimension, "%"),
                        paste0(round(value), "%"),
                        scales::comma(round(value)))
  ) %>%
  ungroup() %>%
  mutate(
    dimension = factor(dimension, levels = c("% women", "% power users", "% from Scale-up", "Median messages")),
    is_completer = factor(is_completer, levels = c("Completers", "Non-completers"))
  )

fig5 <- fig5_data %>%
  ggplot(aes(x = dimension, y = norm, fill = is_completer)) +
  geom_col(position = position_dodge(width = 0.7), width = 0.62) +
  geom_text(aes(label = raw_label),
            position = position_dodge(width = 0.7),
            vjust = -0.5, family = "Roboto Mono", size = 3.4, colour = "#1F303F") +
  scale_fill_manual(values = c("Completers" = green, "Non-completers" = slate)) +
  scale_y_continuous(labels = \(x) paste0(x, "%"), limits = c(0, 112),
                     expand = expansion(mult = c(0, 0.02))) +
  labs(
    title = "The 54 course-completers are an unrepresentative, intensive minority",
    subtitle = "Each dimension scaled to 100 = the higher group; raw values labelled",
    x = NULL, y = "Relative to higher group", fill = NULL
  ) +
  dash_theme() +
  theme(
    legend.position = "bottom",
    axis.text.x = element_text(family = "Inter")
  )


# ==========================================================================
# Save
# ==========================================================================
if (!dir.exists("outputs/figures")) dir.create("outputs/figures", recursive = TRUE)
ggsave("outputs/figures/brief04_fig1_pathway_uptake.png", fig1, width = 9,  height = 5.5, dpi = 150)
ggsave("outputs/figures/brief04_fig2_bot_timeline.png",   fig2, width = 9,  height = 6,   dpi = 150)
ggsave("outputs/figures/brief04_fig3_funnel_by_cohort.png", fig3, width = 9, height = 5,  dpi = 150)
ggsave("outputs/figures/brief04_fig4_course_slope.png",   fig4, width = 9,  height = 5,   dpi = 150)
ggsave("outputs/figures/brief04_fig5_completer_profile.png", fig5, width = 9, height = 5, dpi = 150)

message("Saved: brief04_fig1..fig5 to outputs/figures/")

# quick console echo of the computed headline numbers for cross-checking the briefing
cat("\n--- computed headline numbers (cross-check vs briefing) ---\n")
cat("Fig1 old-bot only n =", length(old_only), "| new-bot exposed n =", length(new_exposed), "\n")
fig1_totals %>% arrange(era, pathway) %>% print()
cat("\nFig3 funnel by cohort:\n"); print(fig3_data %>% pivot_wider(names_from = stage, values_from = contacts))
print(fig3_rates)
cat("\nFig4 per-course:\n"); print(per_course %>% arrange(desc(started)))
cat("\nFig5 completer profile:\n"); print(fig5_raw %>% pivot_wider(names_from = is_completer, values_from = value))
