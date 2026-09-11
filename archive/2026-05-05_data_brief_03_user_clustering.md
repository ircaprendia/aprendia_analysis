# aprendIA Nigeria — Data Brief 03: User Clustering
*2026-05-05 | n = 4,851 users | Pilot + Scale-up cohorts*

---

## Overview

This brief describes the user clustering analysis for the Nigeria aprendIA deployment. It covers: how users were grouped, who those groups are, how reliably the groups hold up under different analytical approaches, and how early in a user's journey we can identify which group they belong to. It closes with follow-on questions for future briefs.

---

## 1. Methodology

### What is clustering?
Clustering is an unsupervised technique that groups users by similarity across multiple behavioural features simultaneously — message volume, session frequency, time between messages, session type composition, and reminder dependency, among others. Unlike a simple threshold ("users with more than X messages"), clustering finds natural groupings in the data without pre-specifying what those groupings look like.

### Features used
Each user was described by 35 variables derived from their full interaction history:
- **Volume:** total messages, total sessions
- **Rhythm:** average time between messages, sessions per week
- **Engagement quality:** interaction ratio (share of user-initiated messages), proportion of substantive sessions (module progression, question asking, lesson requests, onboarding)
- **Session types:** counts of each session type (module, question, lesson, onboarding, bot outreach)
- **Facilitation dependency:** proportion of sessions started by a bot reminder, number of unanswered bot outreach sessions
- **Early activity:** sessions in week 1, days active in week 1

All features were standardised (z-scored) before clustering so that high-variance features like message count do not dominate.

### Temporal adjustment
Pilot users have been active longer than Scale-up users. To avoid inflating Pilot user features by the extra weeks, all clustering and validation analysis caps Pilot users at 16 weeks — the maximum history available for Scale-up users. This puts both cohorts on equal footing.

### Algorithm
K-means clustering, run 10 times with random restarts (`kmeansruns`, krange 2–7). The best solution is selected by the Calinski-Harabasz criterion. Clustering was run on the full population and separately within each cohort (Pilot and Scale-up).

### Validation
Six clustering methods were compared to test whether the k=2 solution is robust:

| Method | k selected | Avg silhouette |
|---|---|---|
| K-means | 2 | 0.38 |
| Hierarchical (Ward's) | 2 | 0.51 |
| PAM (k-medoids) | 2 | 0.13 |
| DBSCAN | 2 | — |
| GMM (Gaussian mixture) | 4 | 0.11 |

Five of six methods independently select k=2. The silhouette score drops sharply from k=2 (0.38) to k=3 (0.15), confirming two groups is the right structure for operational use. GMM finds sub-structure within the groups (see Section 4), but this does not contradict the k=2 solution — it refines it.

---

## 2. User profiles at k=2

### Power users — 585 users (12%)

Power users are committed, self-directed learners. They engage frequently and return without needing prompting. In the first week alone they average 5.7 sessions. Over their full history they average 304 messages across 22 sessions — roughly 8× the volume of Occasional users.

Only 15% of their sessions are started by a bot reminder; they initiate most of their own engagement. They engage across the full range of session types — module progression, question asking, lesson requests — and have a higher proportion of substantive sessions (41%) than Occasional users.

Their time between messages averages around 9 hours, suggesting they return within the same day or on consecutive days. They churn less often than Occasional users, though they do eventually tail off — likely after completing more of the curriculum.

**In plain language:** these are users who have made the product a regular part of their routine. They came, found value quickly, and kept coming back on their own terms.

### Occasional users — 4,266 users (88%)

Occasional users engage intermittently, often in response to a reminder. Twenty-eight percent of their sessions are reminder-started — nearly twice the rate of Power users. Their average time between messages is around 2.5 days, and many have long gaps with no activity.

They average 39 messages across 4.4 sessions. Their sessions are less often substantive (32% vs 41%), and they are more likely to have unanswered bot outreach — the system tried to re-engage them and received no response.

This does not mean they received no value. Some Occasional users engage briefly but meaningfully; others arrive, interact once or twice, and leave. The cluster captures a wide range of low-engagement patterns.

**In plain language:** these are users who dipped in but did not make the product a habit. Some may have gotten what they needed quickly; others may not have found sufficient reason to return.

---

## 3. Cluster profiles — key comparisons

| Feature | Power users | Occasional users |
|---|---|---|
| Users (n) | 585 (12%) | 4,266 (88%) |
| Avg messages | 304 ± 281 | 39 ± 36 |
| Avg sessions | 21.9 ± 15.7 | 4.4 ± 3.3 |
| Avg time between msgs | ~9 hrs | ~2.5 days |
| Week 1 sessions | 5.7 ± 3.2 | 2.1 ± 1.4 |
| % substantive sessions | 41% ± 18% | 32% ± 28% |
| % sessions reminder-started | 15% ± 11% | 28% ± 18% |

---

## 4. Sub-structure at k=3 / k=4 (GMM)

When a Gaussian Mixture Model is applied — a more flexible algorithm that allows unequal cluster shapes — it finds four groups rather than two. These map onto the k=2 solution as follows:

| GMM group | n | Avg msgs | k=2 equivalent | Cohort composition |
|---|---|---|---|---|
| Intensive (GMM-1) | 106 | 683 | 89% Power | 73% Pilot |
| Regular-high (GMM-2) | 432 | 181 | 41% Power / 59% Occasional | 44% Pilot / 56% Scale-up |
| Moderate (GMM-3) | 1,645 | 80 | 98% Occasional | 14% Pilot / 86% Scale-up |
| Low (GMM-4) | 2,668 | 23 | 100% Occasional | 6% Pilot / 94% Scale-up |

**What this tells us:**

The k=2 Power user cluster contains two meaningfully different groups: a small intensive cohort (avg 683 messages, heavily Pilot) and a larger regular-high cohort (avg 181 messages, more evenly split across cohorts). The Occasional cluster similarly splits into moderate and low-engagement groups, both dominated by Scale-up users.

**Important caveat on GMM-1:** The intensive group is 73% Pilot users. Pilot users received significant offline facilitation — coordinator support, direct outreach, group encouragement — that is not captured in the bot data. The very high engagement of this group almost certainly reflects facilitation effects alongside genuine product engagement. These two factors cannot be disentangled from the available data. GMM-1 should be interpreted cautiously; Scale-up cluster assignments are more reliable as indicators of organic engagement.

**Decision:** k=2 is retained as the operational standard. The k=4 sub-structure is reported here as a finding and will be revisited as Scale-up data grows and the pilot facilitation effect diminishes.

---

## 5. Early identification — when can we tell who's who?

A key practical question is how early in a user's journey we can reliably identify their eventual cluster. Two approaches were tested.

### Approach 1 — Truncated k-means (kappa)
K-means was re-run on data truncated to each time window and the resulting labels compared to full-history labels.

| Window | Agreement | Cohen's kappa |
|---|---|---|
| Day 1 | 78.9% | 0.34 |
| Week 1 | 86.1% | 0.52 |
| Week 2 | 87.1% | 0.55 |
| Week 3 | 88.5% | 0.59 |
| Week 4 | 91.1% | 0.67 |
| Week 5 | 91.6% | 0.68 |
| Week 6 | 92.0% | 0.70 |
| Week 10 | 92.6% | 0.72 |

Kappa climbs steadily through week 6, with diminishing returns thereafter. No clear plateau is reached by week 10 — future runs should extend to week 16.

**Notable:** week 7 shows a dip (kappa 0.65), likely reflecting a campaign or reactivation event that temporarily inflated engagement for users who did not sustain it. This is worth investigating in the Nigeria operational log.

### Approach 2 — Logistic regression (AUC)
A logistic regression model predicting full-history cluster label from window features performs substantially better:

| Window | AUC |
|---|---|
| Day 1 | 0.852 |
| Week 1 | 0.945 |
| Week 2 | 0.961 |
| Week 4 | 0.979 |
| Week 6 | 0.987 |
| Week 10 | 0.995 |

The gap between kappa and AUC is important: the model can *rank* users by Power user probability very accurately even at week 1, but the binary boundary (who gets the Power vs Occasional label) is less certain. By week 4 the model discriminates almost perfectly.

### Strongest week 1 predictors (logistic regression)

| Feature | Odds ratio | Direction |
|---|---|---|
| num_messages | 3.69 | ↑ more messages → Power |
| num_sessions | 1.81 | ↑ more sessions → Power |
| interaction_ratio | 0.60 | ↓ higher ratio → Occasional |
| asked_question_week_one | 1.59 | ↑ asked a question → Power |
| n_onboarding_sessions | 1.51 | ↑ onboarding sessions → Power |
| week_one_days_active | 1.43 | ↑ more days active → Power |
| pct_sessions_with_reminder | 1.21 | ↑ more reminders → Power (week 1 only) |

Raw message volume in week 1 is the dominant predictor. Asking a question in week 1 is also a strong positive signal. The negative coefficient on `interaction_ratio` reflects that Power users drive conversations rather than just responding to the bot.

### Asymmetry: better at predicting Occasional than Power
The model is a reliable *negative screen* — users classified as Occasional by week 4 are correct 99% of the time. The *positive identification* of Power users is less precise: at week 4, approximately 40% of users flagged as Power users are false positives who do not sustain that level of engagement. This matters for operational decisions (see Section 7).

---

## 6. Suggested visualisations

### For the cluster profiles (Sections 2–4)

**V1 — Cluster profile bar chart**
Side-by-side horizontal bars for Power vs Occasional users across 6–8 key features (messages, sessions, time between messages, reminder %, substantive session %, week 1 sessions). Normalise to percentage of maximum for comparability. Use the existing `palette_cluster` colours.

**V2 — GMM nested breakdown**
Stacked bar chart showing how the four GMM groups sit within the k=2 clusters. X-axis: k=2 label. Fill: GMM group. Annotate with n and avg messages per group. Helps communicate the sub-structure without replacing k=2 as the headline.

**V3 — Cohort × cluster composition**
100% stacked bar: for Pilot and Scale-up separately, show the share of each GMM group. Illustrates the facilitation effect in GMM-1 without requiring much explanation.

### For early identification (Section 5)

**V4 — Dual-axis temporal curve**
Line chart with windows (Day 1, Weeks 1–10) on x-axis. Two lines: kappa (left axis) and AUC (right axis). Annotate the week 4 and week 6 points as practical decision thresholds. The gap between the two lines tells the story of "good discriminator, uncertain boundary."

**V5 — Confusion matrix heatmaps**
Side-by-side 2×2 heatmaps for week 1 and week 4. Colour intensity = cell count. Labels: % correct in each cell. Immediately shows the asymmetry (Occasional classified correctly at 99%, Power at 58–70%).

**V6 — Week 1 coefficient plot**
Forest plot (dot + 95% CI) of the top 10 logistic regression coefficients from the week 1 model. Colour by direction (positive = green, negative = orange). Clean way to communicate which early behaviours matter most.

### For the methods section (Section 1)

**V7 — Silhouette sweep**
Simple line chart: k (2, 3, 4) on x-axis, avg silhouette on y-axis. Annotate the drop from k=2 to k=3. Keeps the methods explanation concrete without needing statistical detail.

---

## 7. Follow-on questions

### 7a — Reminder timing (separate brief)

The clustering work establishes that Occasional users are more reminder-dependent (28% of sessions vs 15% for Power users) and that reminder frequency and timing are one of the few operational levers available within Meta's WhatsApp constraints. Two questions follow:

**Time of day / day of week:** When do users actually engage? What hours and days see the most user-initiated messages, by cluster and cohort? This is a descriptive question answerable from existing data and is the more tractable starting point.

**Reminder cadence:** Does the interval between reminders affect response rates? This is a causal question that requires either natural variation in reminder intervals in the existing data or a prospective experiment to answer cleanly.

### 7b — Targeting strategy

The early identification finding raises a strategic question: should interventions target Power users (enriching content for committed learners) or Occasional users (better-timed reminders to drive conversion)? These are different logics with different evidence requirements. The clustering work supports the first; the reminder timing brief addresses the second. A deliberate decision on targeting strategy is needed before either intervention is designed.

**On false positive risk:** A "Power user" intervention sent to a false positive (someone who looked like a Power user in week 1 but didn't sustain it) carries some risk of feeling out of place or off-putting. Defaulting to the Occasional user treatment and upgrading only when classification is confident (week 4+) is the safer operational approach.

### 7c — Survival and curriculum completion

Do Power users tail off after completing more of the curriculum, or do both groups ultimately disengage for similar reasons? The existing survival curves in the dashboard show persistence by cluster but do not distinguish between "completed and left" and "dropped out." Linking cluster membership to curriculum progress markers (quiz completions, module completions) would sharpen this.

---

*Analysis conducted in R. Data: Nigeria pilot + scale-up message data, capped at 16 weeks for comparability. Scripts: `scripts/nigeria/cluster_diagnostics.R`. Full findings for Blocks 1–3: `2026-05-05_clustering_findings_blocks1-3.md`.*
