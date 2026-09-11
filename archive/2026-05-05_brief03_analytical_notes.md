# aprendIA Nigeria — Data Brief 03: Analytical notes
*2026-05-05 | Source: cluster_diagnostics.R run on n=4,851 contacts*
*These are detailed working notes. A writer can use any style, structure, or level of detail.*

---

## A. Context and setup

### The question this analysis answers
The Nigeria deployment has two cohorts: a Pilot group (received intensive human facilitation alongside the bot) and a Scale-up group (bot only, no coordinated facilitation). Both have been using the aprendIA WhatsApp chatbot. We wanted to know: are there meaningfully distinct user types? How stable is that distinction? And can we detect user type early enough to inform how we interact with users?

### What data was used
- 4,851 unique users (contacts) with at least one message
- Full message history merged from 3 archive CSV sources
- Pilot users capped at 16 weeks of history to match the maximum available for Scale-up users (otherwise Pilot users' features are inflated by the extra time they've been active)
- Session classification applied: every session labelled with one of 10 types (Module progression, Question asking, Quick question, Lesson/Content request, User onboarding, Bot outreach (unanswered), Session continuation, Micro-session, Prayer/Religious request, General engagement)

### What features went into clustering
35 variables, all z-score normalised before clustering. Key ones:

| Feature | What it measures |
|---|---|
| num_messages | Total messages sent/received across full history |
| num_sessions | Total number of sessions |
| avg_time_btwn_msgs | Average seconds between consecutive messages |
| interaction_ratio | Share of messages that were user-initiated (incoming) |
| churn_count | Number of times user churned (14-day gap) and returned |
| week_one_session_count | Sessions in the user's first week |
| week_one_days_active | Distinct days active in first week |
| pct_substantive_sessions | Share of sessions classified as substantive (module, question, lesson, onboarding) |
| n_module_sessions | Count of Module progression sessions |
| n_question_sessions | Count of Question asking + Quick question sessions |
| n_lesson_sessions | Count of Lesson/Content request sessions |
| n_onboarding_sessions | Count of User onboarding sessions |
| pct_sessions_with_reminder | Share of sessions that were bot-initiated (started with a reminder) |
| n_bot_outreach_sessions | Count of Bot outreach (unanswered) sessions |
| ever_completed_quiz | Binary: did user ever complete a quiz? |

---

## B. Finding 1 — Two user types, robustly identified

### The k=2 result
K-means clustering, run 10 times with random restarts across k=2 to k=7, consistently selects k=2 as the optimal number of groups. This was tested on the full population and separately within Pilot and Scale-up cohorts — all three runs returned k=2.

### Validation across six methods
To confirm this is not an artefact of the k-means algorithm, five additional clustering methods were run on the same data:

| Method | k selected | Avg silhouette | Notes |
|---|---|---|---|
| K-means | 2 | 0.380 | Operational method |
| Hierarchical (Ward's) | 2 | 0.511 | Good agreement with k-means (ARI=0.41) |
| Hierarchical (Complete linkage) | 2 | 0.886* | *Pathological: 1 user vs 4,850 — discard |
| PAM (k-medoids) | 2 | 0.130 | Draws boundary at different point in the tail |
| DBSCAN | 2 | n/a | 103 noise points (2.1%); density-based |
| GMM (Gaussian mixture) | 4 | 0.108 | Finds sub-structure; see Finding 3 |

**5 of 6 methods independently select k=2.** Complete linkage and DBSCAN are pathological on this data (one outlier vs everyone else) and should be discounted.

**ARI (Adjusted Rand Index) between methods:**
ARI = 1 means perfect agreement; 0 means random chance.

|  | K-means | Ward | Complete | PAM | DBSCAN* | GMM |
|---|---|---|---|---|---|---|
| K-means | 1.000 | 0.410 | 0.003 | 0.122 | -0.010 | 0.211 |
| Ward | 0.410 | 1.000 | 0.000 | 0.025 | -0.010 | 0.099 |
| Complete | 0.003 | 0.000 | 1.000 | 0.000 | 0.000 | 0.001 |
| PAM | 0.122 | 0.025 | 0.000 | 1.000 | -0.004 | 0.205 |
| DBSCAN* | -0.010 | -0.010 | 0.000 | -0.004 | 1.000 | 0.016 |
| GMM | 0.211 | 0.099 | 0.001 | 0.205 | 0.016 | 1.000 |

*DBSCAN ARI computed on non-noise users only (n=4,748)

The moderate ARI between k-means and Ward (0.41) reflects a real property of the data, not a failure: the dataset has a heavy right tail. Methods agree a split exists but draw the boundary at different points in that tail — Ward at n=192, k-means at n=585, PAM at n=1,971. The underlying engagement continuum is real; where you cut it is a judgement call.

### Silhouette scores by k — the k=2 case

| k | Total within-cluster SS | Avg silhouette |
|---|---|---|
| 2 | 146,689 | 0.380 |
| 3 | 132,797 | 0.150 |
| 4 | 125,702 | 0.144 |

Moving from k=2 to k=3 reduces within-cluster SS by 9.5% but silhouette drops from 0.38 to 0.15 — a 60% fall. This means the additional group at k=3 is not meaningfully more coherent. Moving from k=3 to k=4 reduces SS by only 5.3% and silhouette barely changes (0.15 → 0.14). The elbow is clearly at k=2.

Ward's silhouette by k (for comparison): k=2 → 0.511, k=3 → 0.102, k=4 → 0.109, k=5 → 0.102, k=6 → 0.101, k=7 → 0.105. Same story — sharp drop after k=2, then flat.

---

## C. Finding 2 — Who are the two user types?

### Power users — 585 users (12.1% of total) 📚 🔁 🙋 ⏱️ 🎯
*Learning depth · Returns frequently · Asks questions · Short gaps between messages · Goal-directed*

**Headline numbers:**
- Average messages: 304.0 (SD: 280.8)
- Average sessions: 21.9 (SD: 15.7)
- Average time between messages: 32,104 seconds ≈ 8.9 hours (SD: 21,837s)
- Week 1 sessions: 5.65 (SD: 3.16)
- Week 1 days active: higher than Occasional (exact figure in contacts_data)
- % sessions reminder-started: 15% (SD: 11%)
- % substantive sessions: 41% (SD: 18%)
- n bot outreach sessions: 2.07 (SD: 1.94)
- Churn count: 1.49 (SD: 0.94)
- Interaction ratio: 0.44 (SD: 0.03)

**Narrative for writers:**
Power users return without being asked. They average nearly 9 sessions per month across their full history and are active across the full range of content types — asking questions, progressing through modules, requesting lessons. In their very first week they log nearly 6 sessions across multiple days, signalling from the outset that they intend to use the product regularly. Only 15% of their sessions are bot-initiated; they drive most of their own engagement. Their messages come in clusters — roughly every 9 hours on average — suggesting they return during specific windows of their day.

Despite lower churn count than Occasional users, Power users do eventually tail off. They are not permanently active; they have a longer sustained engagement arc rather than indefinite engagement.

### Occasional users — 4,266 users (87.9% of total) 👋 💬 ⏸️ 🔔 🌱
*Dips in and out · Light engagement · Long gaps · Reminder-dependent · Potential not yet realised*

**Headline numbers:**
- Average messages: 38.7 (SD: 35.9)
- Average sessions: 4.4 (SD: 3.3)
- Average time between messages: 211,853 seconds ≈ 2.5 days (SD: 279,531s)
- Week 1 sessions: 2.14 (SD: 1.35)
- % sessions reminder-started: 28% (SD: 18%)
- % substantive sessions: 32% (SD: 28%)
- n bot outreach sessions: 0.89 (SD: 0.62)
- Churn count: 1.85 (SD: 0.72)
- Interaction ratio: 0.42 (SD: 0.08)

**Narrative for writers:**
Occasional users engage intermittently, often in response to a reminder. Nearly a third of their sessions (28%) were started by a bot reminder — almost twice the rate of Power users — and they accumulate more unanswered outreach events (the bot tried to re-engage them and got no response). Their messages are spread across much longer intervals, averaging 2.5 days between contacts.

This group is not monolithic. Some occasional users engaged meaningfully for a few weeks and then stopped — possibly having gotten what they needed. Others engaged very lightly from the start and never deepened their usage. The k=2 label covers both patterns (see GMM sub-structure in Finding 3).

### Full feature comparison table (for V1 chart)

```r
# Data for cluster profile chart
cluster_profiles <- tibble(
  feature = c(
    "num_messages", "num_sessions", "avg_time_btwn_msgs_hrs",
    "interaction_ratio", "churn_count", "week_one_session_count",
    "pct_substantive_sessions", "pct_sessions_with_reminder",
    "n_bot_outreach_sessions"
  ),
  power_mean = c(303.78, 21.87, 8.92, 0.44, 1.49, 5.65, 0.41, 0.15, 2.07),
  power_sd   = c(280.81, 15.70, 6.07, 0.03, 0.94, 3.16, 0.18, 0.11, 1.94),
  occ_mean   = c( 38.69,  4.38, 58.85, 0.42, 1.85, 2.14, 0.32, 0.28, 0.89),
  occ_sd     = c( 35.86,  3.31, 77.65, 0.08, 0.72, 1.35, 0.28, 0.18, 0.62)
)
# Note: avg_time_btwn_msgs converted from seconds to hours for readability
# 32104s / 3600 = 8.92 hrs; 211853s / 3600 = 58.85 hrs
```

---

## D. Finding 3 — Sub-structure: what lies beneath k=2

### The GMM result
When a Gaussian Mixture Model (GMM) is applied — which allows clusters of different shapes and densities, selected by Bayesian Information Criterion — it identifies four groups, not two. This does not contradict k=2; it refines it by splitting both the Power and Occasional clusters further.

### Four GMM groups

| GMM group | n | % of total | Avg messages | Avg sessions |
|---|---|---|---|---|
| GMM-1 (Intensive) | 106 | 2.2% | 683 | 34.0 |
| GMM-2 (Regular-high) | 432 | 8.9% | 181 | 15.0 |
| GMM-3 (Moderate) | 1,645 | 33.9% | 80 | 7.8 |
| GMM-4 (Low) | 2,668 | 55.0% | 23 | 3.2 |

### How GMM groups map onto k=2 labels

```r
# Data for V2 — GMM vs k-means cross-tab
gmm_vs_kmeans <- tibble(
  gmm_label      = c("GMM-1 (avg 683)", "GMM-1 (avg 683)",
                     "GMM-2 (avg 181)", "GMM-2 (avg 181)",
                     "GMM-3 (avg 80)",  "GMM-3 (avg 80)",
                     "GMM-4 (avg 23)"),
  baseline_label = c("Power", "Occasional",
                     "Power", "Occasional",
                     "Power", "Occasional",
                     "Occasional"),
  n   = c(94, 12, 175, 257, 33, 1612, 2668),
  pct = c(88.7, 11.3, 40.5, 59.5, 2.0, 98.0, 100.0)
)
```

**Interpretation:**
- GMM-1 is 88.7% k-means Power — these are clearly in the high-engagement tail
- GMM-2 straddles the k=2 boundary almost 50/50 — these are the users k-means is least certain about
- GMM-3 and GMM-4 are both overwhelmingly Occasional users

### How GMM groups map onto cohorts

```r
# Data for V3 — GMM vs cohort
gmm_vs_cohort <- tibble(
  gmm_label = c("GMM-1 (avg 683)", "GMM-1 (avg 683)",
                "GMM-2 (avg 181)", "GMM-2 (avg 181)",
                "GMM-3 (avg 80)",  "GMM-3 (avg 80)",
                "GMM-4 (avg 23)",  "GMM-4 (avg 23)"),
  group = c("Pilot", "Scale-up", "Pilot", "Scale-up",
            "Pilot", "Scale-up", "Pilot", "Scale-up"),
  n   = c(77, 29, 190, 242, 224, 1421, 153, 2515),
  pct = c(72.6, 27.4, 44.0, 56.0, 13.6, 86.4, 5.7, 94.3)
)
```

**Interpretation:**
GMM-1 is 72.6% Pilot users. This is important context: Pilot users received significant offline facilitation (coordinator support, direct outreach, group encouragement) that does not appear in the bot data. The very high engagement of GMM-1 almost certainly reflects facilitation alongside product engagement. These two effects cannot be disentangled from available data. GMM-2 through GMM-4 are progressively more Scale-up dominated and more interpretable as organic engagement patterns.

**Writer's note:** This finding raises a question worth flagging — not answering — in the brief: if facilitation inflates the top cluster in the Pilot cohort, how much of the observed engagement difference between Pilot and Scale-up is product effect vs facilitation effect?

---

## E. Finding 4 — Early identification

### The core question
Can we tell by week 1 (or week 4) who will eventually become a Power or Occasional user? This matters if you want to adjust how you interact with users based on their profile — for example, sending different reminder content or adjusting reminder frequency.

### Method 1: Truncated k-means (kappa)
K-means was re-run on data truncated to each time window. The resulting two-cluster labels were compared to full-history labels. Cohen's kappa measures agreement beyond chance (0 = random, 1 = perfect).

```r
# Data for V4 — kappa over time
block4_results <- tibble(
  window      = c("Day 1", "Week 1", "Week 2", "Week 3", "Week 4",
                  "Week 5", "Week 6", "Week 7", "Week 8", "Week 9", "Week 10"),
  window_num  = c(0.14, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10),  # Day 1 ≈ 1/7 week
  n_users     = rep(4851, 11),
  pct_coverage = rep(100, 11),
  pct_agree   = c(78.9, 86.1, 87.1, 88.5, 91.1, 91.6, 92.0, 90.1, 91.1, 91.2, 92.6),
  kappa       = c(0.340, 0.524, 0.554, 0.594, 0.665, 0.681, 0.697, 0.650, 0.675, 0.679, 0.720)
)
```

**Notable:** Week 7 shows a dip (kappa 0.650, below week 4's 0.665). This reflects a temporary inflection — at week 7, 461 users are labelled Power who end up as Occasional in full history, compared to 354 at week 6. Something at week 7 temporarily boosted engagement for users who didn't sustain it. Worth checking the Nigeria operational log for a campaign or module push around that date.

**No plateau by week 10.** Kappa is still rising (0.720 at week 10). Future runs should extend to week 16.

### Method 2: Logistic regression (AUC)
A logistic regression predicting full-history Power label from window features was run for each time window. AUC (area under the ROC curve) measures how well the model ranks Power users above Occasional users (0.5 = random, 1.0 = perfect).

```r
# Data for V4 — AUC over time (combine with kappa table)
block5_results <- tibble(
  window     = c("Day 1", "Week 1", "Week 2", "Week 3", "Week 4",
                 "Week 5", "Week 6", "Week 7", "Week 8", "Week 9", "Week 10"),
  window_num = c(0.14, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10),
  auc        = c(0.852, 0.945, 0.961, 0.973, 0.979, 0.983, 0.987, 0.990, 0.992, 0.994, 0.995)
)
```

**Key contrast with kappa:** AUC is monotonically increasing (no week 7 dip). AUC measures ranking ability; kappa measures binary boundary accuracy. The logistic regression can rank users correctly even when k-means draws the boundary in the wrong place. At week 1, the model is an excellent discriminator (AUC=0.945) even though the k-means binary label is only moderate (kappa=0.524).

**Day 1 AUC = 0.852.** First-day behaviour already discriminates well. This is a strong finding: the signal is present almost immediately.

### The asymmetry: better at predicting Occasional than Power

Cross-tab at week 4:

```r
# Data for V5 — confusion matrices at week 1 and week 4
confusion_week1 <- tibble(
  window_label = c("Occasional", "Occasional", "Power", "Power"),
  full_history = c("Occasional", "Power", "Occasional", "Power"),
  n            = c(3673, 81, 593, 504),
  pct_of_window = c(97.8, 2.2, 54.1, 45.9)  # % within each window label row
)

confusion_week4 <- tibble(
  window_label = c("Occasional", "Occasional", "Power", "Power"),
  full_history = c("Occasional", "Power", "Occasional", "Power"),
  n            = c(3876, 43, 390, 542),
  pct_of_window = c(98.9, 1.1, 41.9, 58.1)
)
```

**Reading these:** At week 4, when the model says "Occasional" it is correct 98.9% of the time. When it says "Power" it is only correct 58.1% of the time — 390 users it labels Power will end up as Occasional in full history.

**Practical implication:** The classification is a reliable *negative screen* (confident in who won't be a Power user) but an imprecise *positive identifier* (many false positives in the Power label). For operational use, defaulting to Occasional-user treatment and only upgrading to Power-user treatment at week 4+ when confident is the lower-risk approach.

### What predicts Power user status at week 1?

Full logistic regression coefficients (top 15 by |coefficient|), week 1 model:

```r
# Data for V6 — week 1 coefficient plot
week1_coefs <- tibble(
  term = c(
    "num_messages", "num_sessions", "interaction_ratio",
    "asked_question_week_one", "pct_substantive_sessions",
    "n_onboarding_sessions", "n_question_sessions", "n_module_sessions",
    "week_one_days_active", "select_course", "classroom_modules",
    "n_lesson_sessions", "avg_rcvd_msg_length", "ever_completed_quiz",
    "pct_sessions_with_reminder"
  ),
  coef       = c(1.310, 0.591, -0.511, 0.465, -0.420, 0.413, 0.401,
                 0.375, 0.356, 0.354, 0.335, 0.306, -0.300, -0.240, 0.189),
  odds_ratio = c(3.69, 1.81, 0.60, 1.59, 0.66, 1.51, 1.49,
                 1.45, 1.43, 1.43, 1.40, 1.36, 0.74, 0.79, 1.21),
  p_value    = c(0.000, 0.003, 0.000, 0.010, 0.037, 0.000, 0.000,
                 0.004, 0.014, 0.071, 0.016, 0.001, 0.152, 0.037, 0.003),
  direction  = c("positive", "positive", "negative", "positive", "negative",
                 "positive", "positive", "positive", "positive", "positive",
                 "positive", "positive", "negative", "negative", "positive")
)
```

**Key interpretations for writers:**

- **num_messages (OR=3.69):** Raw message volume in week 1 is the single strongest predictor. Each standard deviation increase in week 1 messages multiplies the odds of becoming a Power user by 3.69.
- **interaction_ratio (OR=0.60, negative):** Users with higher ratios of incoming-to-total messages are *less* likely to be Power users. Power users drive conversations; they don't just respond to the bot.
- **asked_question_week_one (OR=1.59):** Asking a question in week 1 is a strong positive signal. It suggests curiosity and investment in the content.
- **pct_substantive_sessions (OR=0.66, negative):** Counterintuitive — once you control for message volume, having a higher *proportion* of substantive sessions in week 1 is slightly negative. Likely reflects that Power users have many sessions of varied types; a very high substantive proportion may indicate a narrow, focused engagement pattern rather than broad exploration.
- **pct_sessions_with_reminder (OR=1.21, positive in week 1):** In week 1, reminder-responsiveness is a *positive* signal for eventual Power user status. This reverses over time (Power users ultimately have *lower* reminder dependency). In week 1, reminders may be bringing future Power users back for additional sessions; over time, Power users become self-directed while Occasional users remain reminder-dependent.
- **ever_completed_quiz (OR=0.79, negative):** Completing a quiz in week 1 is a slight negative predictor of eventual Power status, once other variables are controlled. May reflect that quiz-completers had a specific goal-directed first session that does not predict sustained broad engagement.

---

## F. Follow-on questions

### F1 — Reminder timing (separate brief planned)
*File: `2026-05-05_reminder_timing_brief.md`*

**Why this matters:** Occasional users are more reminder-dependent (28% of sessions reminder-started vs 15% for Power users). Reminder frequency and timing are one of the few operational levers available within Meta's WhatsApp constraints.

**Question 1 — Time of day / day of week:** When do users actually engage? What hours and days see the most user-initiated messages, by cluster and cohort? Data available in `time_corrected` on all messages. Answerable now without further experiments.

**Question 2 — Reminder cadence (n_days between reminders):** Does spacing between reminders affect response rates? This is a causal question. Requires either natural variation in reminder intervals in existing data (check if reminders were sent at consistent or varying intervals) or a prospective experiment. Probably harder to answer cleanly.

### F2 — Targeting strategy
Before designing any reminder-based intervention, a deliberate decision is needed: target Power users (enriched content, deeper features) or target Occasional users (convert intermittent users into more sustained ones)? These are different strategies:

- Power user investment: assumes value is best deepened in already-committed users
- Occasional user conversion: assumes some Occasional users *could* become Power users with the right nudge, and that reminder timing/content is the lever

The current data supports describing the two groups; it does not yet tell us which intervention would be more effective.

**False positive risk:** Sending a "Power user" intervention (e.g., "keep going, here's your next module") to someone who turns out to be an Occasional user may feel out of step with their actual engagement level. Defaulting to Occasional user treatment and upgrading at week 4+ is lower risk.

### F3 — Survival and curriculum completion
Do Power users tail off after completing more of the curriculum, or do both groups ultimately disengage for similar reasons? The existing survival curves (in the dashboard) show persistence by cluster but do not distinguish between "completed and exited" and "dropped out." Linking cluster membership to module/quiz completion markers would answer this.

### F4 — Cluster stability over longer windows
Block 4 shows kappa still rising at week 10 (0.720) with no clear plateau. Extension to week 16 needed. Also: what drives the week 7 dip? Checking operational records for events around implementation week 7 would help.

---

## G. Visualisation specifications

All charts should use the existing project palette and `dash_theme()` from `briefing_note_1.R`.

```r
palette_cluster <- c("Power users" = "#3CC98A", "Occasional users" = "#7DB87A")
palette_group   <- c("Pilot" = "#3CC98A", "Scale-up" = "#C46B2A")
palette_gmm     <- c(
  "GMM-1 (Intensive)"   = "#1a6644",
  "GMM-2 (Regular-high)"= "#3CC98A",
  "GMM-3 (Moderate)"    = "#C46B2A",
  "GMM-4 (Low)"         = "#D4A829"
)
```

---

### V1 — Cluster profile comparison (horizontal bar chart)

**Purpose:** Show how Power and Occasional users differ across key features in a single glanceable chart.

**Data:** `cluster_profiles` tibble from Section C. Normalise each feature to 0–100 scale (percentage of the maximum observed mean) for comparability across features with different units.

```r
# Suggested data prep
profile_chart_data <- cluster_profiles %>%
  select(feature, power_mean, occ_mean) %>%
  pivot_longer(c(power_mean, occ_mean),
               names_to = "cluster", values_to = "mean_val") %>%
  mutate(cluster = if_else(cluster == "power_mean", "Power users", "Occasional users")) %>%
  group_by(feature) %>%
  mutate(normalised = mean_val / max(mean_val) * 100) %>%
  ungroup() %>%
  mutate(feature = fct_reorder(feature, normalised, .fun = max))

# Suggested ggplot
ggplot(profile_chart_data, aes(x = normalised, y = feature, fill = cluster)) +
  geom_col(position = "dodge") +
  scale_fill_manual(values = palette_cluster) +
  scale_x_continuous(labels = scales::percent_format(scale = 1),
                     limits = c(0, 105)) +
  labs(x = "% of maximum (normalised)", y = NULL,
       title = "User cluster profiles",
       subtitle = "Each feature normalised to maximum observed value") +
  dash_theme()
```

**Alternative:** Dumbbell / connected dot plot showing the two cluster means for each feature, with a connecting line to show the gap. More elegant for comparing two groups.

---

### V2 — GMM sub-structure within k=2 (stacked bar)

**Purpose:** Show that the k=2 Power cluster contains two meaningful sub-groups, and that Occasional splits into moderate and low engagers.

**Data:** `gmm_vs_kmeans` tibble from Section D.

```r
# Suggested data prep
gmm_chart_data <- gmm_vs_kmeans %>%
  mutate(
    km_label = if_else(baseline_label == "Power", "Power users", "Occasional users"),
    gmm_label = factor(gmm_label,
                       levels = c("GMM-1 (avg 683)", "GMM-2 (avg 181)",
                                  "GMM-3 (avg 80)", "GMM-4 (avg 23)"))
  )

ggplot(gmm_chart_data, aes(x = km_label, y = n, fill = gmm_label)) +
  geom_col(position = "stack") +
  geom_text(aes(label = paste0(round(pct), "%")),
            position = position_stack(vjust = 0.5),
            family = "Roboto Mono", size = 3.5, colour = "white") +
  scale_fill_manual(values = palette_gmm) +
  labs(x = NULL, y = "Number of users",
       title = "GMM sub-groups within k=2 clusters") +
  dash_theme()
```

---

### V3 — GMM groups by cohort (100% stacked bar)

**Purpose:** Illustrate the Pilot facilitation effect — GMM-1 (Intensive) is predominantly Pilot users.

**Data:** `gmm_vs_cohort` tibble from Section D.

```r
ggplot(gmm_vs_cohort,
       aes(x = group, y = pct, fill = gmm_label)) +
  geom_col(position = "stack") +
  geom_text(aes(label = if_else(pct > 5, paste0(round(pct), "%"), "")),
            position = position_stack(vjust = 0.5),
            family = "Roboto Mono", size = 3.5, colour = "white") +
  scale_fill_manual(values = palette_gmm) +
  scale_y_continuous(labels = scales::percent_format(scale = 1)) +
  labs(x = NULL, y = "% of cohort",
       title = "GMM sub-groups by cohort",
       subtitle = "GMM-1 (Intensive) is 73% Pilot — reflects facilitation effect") +
  dash_theme()
```

---

### V4 — Early identification curve (kappa + AUC over time)

**Purpose:** Show that both discrimination ability (AUC) and boundary accuracy (kappa) improve over the first 10 weeks, with the week 7 dip visible in kappa but not AUC.

**Data:** Join `block4_results` and `block5_results` from Section E.

```r
# Combine and pivot
early_id_data <- block4_results %>%
  select(window, window_num, kappa) %>%
  left_join(block5_results %>% select(window, auc), by = "window") %>%
  pivot_longer(c(kappa, auc), names_to = "metric", values_to = "value") %>%
  mutate(metric = if_else(metric == "kappa", "Cohen's kappa (k-means)", "AUC (logistic regression)"))

# Dual-axis version (two separate y-axes) or normalised to same scale
# Simplest: plot both on 0-1 scale (both metrics are already 0-1)
ggplot(early_id_data, aes(x = window_num, y = value,
                           colour = metric, linetype = metric)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  annotate("text", x = 4, y = 0.62, label = "Week 4\n(practical threshold)",
           family = "Inter", size = 3.5, colour = "grey40") +
  annotate("segment", x = 4, xend = 4, y = 0.58, yend = 0.665,
           colour = "grey60", linetype = "dashed") +
  scale_x_continuous(breaks = c(0.14, 1:10),
                     labels = c("Day 1", paste0("Wk ", 1:10))) +
  scale_y_continuous(limits = c(0.3, 1.0)) +
  scale_colour_manual(values = c("Cohen's kappa (k-means)" = "#C46B2A",
                                 "AUC (logistic regression)" = "#3CC98A")) +
  labs(x = NULL, y = "Score (0–1)",
       title = "How early can we identify user type?",
       subtitle = "AUC = ranking ability; kappa = binary label accuracy") +
  dash_theme() +
  theme(legend.position = "bottom")
```

**Note for writer:** The gap between the two lines tells the most important story — the model can rank users correctly (high AUC) even when the binary label is uncertain (lower kappa). At week 1, AUC=0.945 but kappa=0.524. By week 4, kappa=0.665.

---

### V5 — Confusion matrix heatmaps (week 1 and week 4, side by side)

**Purpose:** Visualise the asymmetry — the model is much more accurate at predicting Occasional users than Power users.

**Data:** `confusion_week1` and `confusion_week4` from Section E.

```r
confusion_data <- bind_rows(
  confusion_week1 %>% mutate(week = "Week 1"),
  confusion_week4 %>% mutate(week = "Week 4")
) %>%
  mutate(
    window_label = factor(window_label, levels = c("Power", "Occasional")),
    full_history = factor(full_history, levels = c("Power", "Occasional")),
    label = paste0(n, "\n(", round(pct_of_window), "%)")
  )

ggplot(confusion_data,
       aes(x = full_history, y = window_label, fill = pct_of_window)) +
  geom_tile(colour = "white", linewidth = 1.5) +
  geom_text(aes(label = label), family = "Roboto Mono", size = 3.5) +
  facet_wrap(~week) +
  scale_fill_gradient(low = "#f7f7f7", high = "#3CC98A",
                      limits = c(0, 100), name = "% correct") +
  labs(x = "Full-history label", y = "Window label",
       title = "Classification accuracy at week 1 vs week 4",
       subtitle = "Rows show what the window model predicted; columns show the true full-history label") +
  dash_theme() +
  theme(legend.position = "right")
```

---

### V6 — Week 1 coefficient forest plot

**Purpose:** Show which week 1 features are the strongest predictors of eventual Power user status, and in which direction.

**Data:** `week1_coefs` from Section E.

```r
coef_chart_data <- week1_coefs %>%
  filter(p_value < 0.1) %>%   # only show significant/near-significant
  mutate(
    term_clean = case_when(
      term == "num_messages"               ~ "Messages (week 1)",
      term == "num_sessions"               ~ "Sessions (week 1)",
      term == "interaction_ratio"          ~ "Interaction ratio",
      term == "asked_question_week_one"    ~ "Asked a question (week 1)",
      term == "pct_substantive_sessions"   ~ "% substantive sessions",
      term == "n_onboarding_sessions"      ~ "Onboarding sessions",
      term == "n_question_sessions"        ~ "Question sessions",
      term == "n_module_sessions"          ~ "Module sessions",
      term == "week_one_days_active"       ~ "Days active (week 1)",
      term == "classroom_modules"          ~ "Classroom modules",
      term == "n_lesson_sessions"          ~ "Lesson sessions",
      term == "ever_completed_quiz"        ~ "Completed quiz",
      term == "pct_sessions_with_reminder" ~ "% sessions with reminder",
      TRUE ~ term
    ),
    term_clean = fct_reorder(term_clean, coef)
  )

ggplot(coef_chart_data, aes(x = coef, y = term_clean, colour = direction)) +
  geom_vline(xintercept = 0, colour = "grey60", linetype = "dashed") +
  geom_point(size = 3) +
  geom_segment(aes(x = 0, xend = coef, yend = term_clean), linewidth = 0.8) +
  scale_colour_manual(values = c("positive" = "#3CC98A", "negative" = "#C46B2A"),
                      guide = "none") +
  labs(x = "Logistic regression coefficient", y = NULL,
       title = "What predicts Power user status at week 1?",
       subtitle = "Green = increases Power user probability; orange = decreases it") +
  dash_theme()
```

---

### V7 — Silhouette sweep (k=2 to k=4)

**Purpose:** Simple visual confirmation that k=2 is optimal.

**Data:** From Section B.

```r
silhouette_data <- tibble(
  k             = c(2, 3, 4),
  avg_silhouette = c(0.380, 0.150, 0.144),
  tot_withinss  = c(146689, 132797, 125702)
)

# Two panels: silhouette and within-SS
p1 <- ggplot(silhouette_data, aes(x = k, y = avg_silhouette)) +
  geom_line(colour = "#3CC98A", linewidth = 1) +
  geom_point(size = 3, colour = "#3CC98A") +
  scale_x_continuous(breaks = 2:4) +
  labs(x = "Number of clusters (k)", y = "Average silhouette",
       title = "Silhouette score by k") +
  dash_theme()

p2 <- ggplot(silhouette_data, aes(x = k, y = tot_withinss)) +
  geom_line(colour = "#C46B2A", linewidth = 1) +
  geom_point(size = 3, colour = "#C46B2A") +
  scale_x_continuous(breaks = 2:4) +
  scale_y_continuous(labels = scales::comma) +
  labs(x = "Number of clusters (k)", y = "Total within-cluster SS",
       title = "Elbow plot") +
  dash_theme()

# Combine with patchwork: p1 + p2
```

---

*End of analytical notes. Source scripts: `scripts/nigeria/cluster_diagnostics.R`. Data: n=4,851 Nigeria contacts, capped to 16 weeks.*
