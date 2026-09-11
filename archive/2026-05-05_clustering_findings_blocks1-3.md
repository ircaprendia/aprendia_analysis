# Clustering robustness — findings: Blocks 1–3
*2026-05-05 — Nigeria pilot + scale-up dataset (n = 4,851)*

---

## Setup notes

- Features: contact-level aggregates (messages, sessions, timing, interaction ratio, churn count, week-1 session count, session-type proportions, reminder/outreach counts), normalised via z-score.
- Pilot users capped to 16 weeks (= max `message_week` for scale-up users) before all clustering, to equalise history length between cohorts.
- Session classification features (`pct_substantive_sessions`, `pct_sessions_with_reminder`, `n_bot_outreach_sessions`) included from step 2 pipeline onward.

---

## Block 1 — Validate existing solution

### k selection

| k | Total within-cluster SS | Avg silhouette |
|---|------------------------|---------------|
| 2 | 146,689 | **0.38** |
| 3 | 132,797 | 0.15 |
| 4 | 125,702 | 0.14 |

Within-SS elbow is at k=2 (9.5% reduction to k=3, then flattens). Silhouette drops sharply from k=2 to k=3 and does not recover. **k=2 is well-supported by both criteria.**

### Cluster profiles (k=2, mean ± SD)

| Feature | Occasional users (n=4,266) | Power users (n=585) |
|---|---|---|
| num_messages | 38.7 ± 35.9 | 303.8 ± 280.8 |
| num_sessions | 4.4 ± 3.3 | 21.9 ± 15.7 |
| avg_time_btwn_msgs (s) | 211,853 ± 279,531 | 32,104 ± 21,837 |
| interaction_ratio | 0.42 ± 0.08 | 0.44 ± 0.03 |
| churn_count | 1.85 ± 0.72 | 1.49 ± 0.94 |
| week_one_session_count | 2.1 ± 1.4 | 5.7 ± 3.2 |
| pct_substantive_sessions | 0.32 ± 0.28 | 0.41 ± 0.18 |
| pct_sessions_with_reminder | **0.28 ± 0.18** | **0.15 ± 0.11** |
| n_bot_outreach_sessions | 0.89 ± 0.62 | 2.07 ± 1.94 |

**Notable:** Occasional users have a higher share of reminder-started sessions (28% vs 15%) — they are more push-dependent. Power users initiate more engagement autonomously.

**Notable:** High SD on `num_messages` for Power users (CV ≈ 0.93) indicates internal heterogeneity within the cluster — consistent with GMM finding sub-structure in that group (see below).

---

## Block 2 — Pilot vs. scale-up separation

K-means run separately on each group (in `03_cluster.R`); both land on k=2. Cluster proportions differ:

- Pilot Power users: ~13% of pilot contacts
- Scale-up Power users: ~8% of scale-up contacts

**Interpretation caveat:** Pilot users received significant offline facilitation (coordinator support, group messaging, direct outreach) not captured in the bot data. The `pct_sessions_with_reminder` proxy only captures automated bot reminders. Pilot cluster membership therefore reflects a mix of genuine engagement and facilitation effect that cannot be disentangled from the data. Scale-up cluster assignments are more interpretable as organic engagement patterns.

---

## Block 3 — Hierarchical clustering agreement

| Method | k selected | Avg silhouette | ARI vs k-means |
|---|---|---|---|
| K-means | 2 | 0.38 | — |
| Hierarchical (Ward's) | 2 | 0.511 | 0.41 (weak) |
| Hierarchical (Complete) | 2 | 0.886* | 0.003 (disagree) |
| PAM | 2 | 0.13 | 0.12 (disagree) |
| DBSCAN | 2 | — | -0.01 (disagree) |
| GMM | 4 | 0.108 | 0.21 (disagree) |

*Complete linkage silhouette is spurious — it produces 1 outlier vs 4,850, not a meaningful split. Dismissed.

**k consensus: 5 of 6 methods select k=2.** GMM selects k=4 (see below).

**Low ARI reflects data structure, not method failure.** The dataset has a heavy right tail — a large low-engagement mass and a thin high-engagement tail. Methods agree a split exists but draw the boundary at very different points in that tail (Ward's at n=192, k-means at n=585, PAM at n=1,971). This is a property of the data, not evidence against k=2.

### GMM sub-structure (k=4, VEI model)

GMM, with BIC model selection, finds 4 clusters when session features are included:

| GMM group | n | Avg msgs | vs k-means | vs cohort |
|---|---|---|---|---|
| GMM-1 (intensive) | 106 | 683 | 89% Power | 73% Pilot |
| GMM-2 (regular-high) | 432 | 181 | 41% Power / 60% Occasional | 44% Pilot / 56% Scale-up |
| GMM-3 (moderate) | 1,645 | 80 | 98% Occasional | 14% Pilot / 86% Scale-up |
| GMM-4 (low) | 2,668 | 23 | 100% Occasional | 6% Pilot / 94% Scale-up |

GMM-1 is heavily Pilot-skewed (73%) and likely reflects the facilitation effect. GMM-2 straddles the k-means boundary — these are the users k=2 is most uncertain about. GMM-3 and GMM-4 are both Scale-up dominated and both sit firmly in the Occasional cluster.

**Decision:** k=2 retained as the operational pipeline choice. GMM sub-structure noted as a finding; not baked into the pipeline until Scale-up data grows and the GMM-1/GMM-2 split can be evaluated without the pilot facilitation confound.

---

## Outstanding

- **Block 4:** Truncated windows — cluster stability at weeks 1, 1–2, 1–4 vs full history
- **Block 5:** Early predictors (logistic regression / AUC) — conditional on Block 4 results
