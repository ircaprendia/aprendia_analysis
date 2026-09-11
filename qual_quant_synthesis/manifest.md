# Phase 1 — execution manifest

*2026-09-03. The frozen list phase 2 executes against: which registry questions survive the §6a screen, which existing analyses get refreshed, and which questions were excluded and why. Companion to `methodology.md` §6a and §18, and to `source_currency.md`.*

**Selection was made blind to the claim set.** No qualitative source was opened while this manifest was built. `research/aprendia_qualitative_findings_2026-08.md`, `research/apprendIA Qualitative Learnings.pdf`, `analysis/personas/`, `analysis/aprendia_learning_agenda_synthesis_2026-08.md` and `analysis/briefing_notes/briefing_note_5_qual_quant_synthesis_DRAFT.md` were not read, grepped or referenced. Questions were screened on method routing, dependency and data availability only. This is the guard §6a exists to provide: phase 2 becomes an execution task rather than a selection task, so knowledge of the claims cannot steer which findings get produced.

**What was actually checked.** Every criterion-4 judgement rests on reading column headers from `data/` and `data/nigeria/`, plus event-type frequency counts from `event_schema.csv`. No message content was read. The event-schema build used is the 2026-09-03 pass: 28,460 events, 4,445 contacts, detector v2.

---

## Section A — registry questions IN

Twenty-three questions survive the screen. Ordered by registry priority (Now, then Soon, then Later), and within each band by Q-number. None carries ★, which is expected: ★ marks questions needing the team, and criterion 1 excludes those by construction.

### Priority: Now

| Q-ID | Question | Routing | What answers it |
|---|---|---|---|
| Q-001 | Did pilot teachers complete content before leaving, or drop early? | Data | `data/nigeria/contacts_data.csv` module-start flags (`classroom_mod1_start`…`reading_mod5_start`, `classroom_modules`, `maths_modules`, `reading_modules`) filtered to `group == "Pilot"` (n=645). Per-user last-module-reached tabulation. |
| Q-006 | Full distribution of session types, cross-tabbed by user type / week / subject | Data | `data/nigeria/session_data.csv`: `session_type`, `subtype`, `message_week`, `cluster_label`, `group`. Classification is now persisted — the original dependency is discharged. 12 session types present in `session_classification_cache.csv`. |
| Q-007 | What do teachers ask about most, and in which subjects? | Data | Same file; `session_type` × `subtype` (17 non-NA subtypes) × `which_course`. |
| Q-010 | Is the Classroom 41–44% restart rate friction or genuine re-engagement? | Data | `session_data.csv`: `which_course`, `module_number`, `session_start`, `time_since_prev_session`. Restart-sequence analysis — gap length preceding a repeat module start. |
| Q-020 | Can Day-1 / Week-1 behaviour predict a power user? | Data | `contacts_data.csv` week-one block (`day_one_message_count`, `week_one_session_count`, `week_one_days_active`, `first_session_length`, `asked_question_week_one`, `selected_course_week_one`, `avg_interaction_ratio_week_one`) against `cluster_label`. Includes the unexplained Week-7 kappa dip. |
| Q-021 | Does clustering on the first 2–4 weeks reproduce the full-history typology? | Data | Same features; `ai_led_analysis/event_schema/checks/recluster_validation.R` survives as a starting point. |
| Q-022 | Optimal inactivity gap before a reminder | Data | `session_data.csv`: `started_with_reminder`, `time_since_prev_session`, `session_start`; `session_data_long.csv`: `gap_secs`, `churned`, `reactivated`. |
| Q-023 | Does reminder effectiveness differ by user type? | Data | `started_with_reminder` × `cluster_label`, with `msgs_per_session` and `session_length` as response depth. |
| Q-024 | What time of day / week works best for reminders? | Data | `data/nigeria/clean_message_data.csv`: `hour_num`, `weekday`, `time_corrected`, `direction`. Must run directly on message data — the registry records a prior draft pulled because dashboard-derived figures did not verify. |
| Q-041 | Do teachers ask a question then start a course, or start with a course? | Data | `session_data.csv` sequenced by `contact_id` × `session_start`: does a question session immediately precede the first `Module progression` session. |
| Q-044 | How does usage track the school calendar (term, exams, holidays)? | Data | Weekly session and message counts by `message_week` / `impl_week`. Nigerian term dates are an external reference annotation, not a dataset — see the close-call note in Section D. |
| Q-062 | Do reach, engagement, retention and outcomes differ by gender? | Data | `event_schema.csv` `gender_reported` events (n=3,679: 1,851 female, 1,537 male, 50 other, 6 prefer-not-to-say, 235 NA), the routing briefing #4 specifies, cross-checked against the `female` flag in `contacts_data.csv` (1,945 of 6,206 = 31.3%). Disaggregate the funnel, retention and engagement by both. |

### Priority: Soon

| Q-ID | Question | Routing | What answers it |
|---|---|---|---|
| Q-012 | Was the Week 16–17 decline structural or seasonal? | Data | Weekly active users by `cluster_label` and `group`, with a calendar overlay. Same external-reference caveat as Q-044. |
| Q-013 | Does engagement intensity decline even among active users? | Data | Sessions per active user per week by `cluster_label` and `group`, from `session_data.csv`. |
| Q-025 | Do particular session-type sequences predict sustained engagement? | Data | `session_data.csv` ordered by `contact_id` × `session_start`; sequence features against `cluster_label` and total tenure. |
| Q-037 | Are quizzes the right length and difficulty? | Data | `event_schema.csv`: `quiz_interaction` (n=2,651), `quiz_question_feedback` (n=1,105), `quiz_content_generated` (n=592). The registry records this as blocked on quiz-level data "not currently in hand" — the event schema now supplies it. Carries the QI-2 construct-invalidity flag (§9). |
| Q-048 | What distinguishes intensive users who came from Scale-up? | Data | `contacts_data.csv` profile comparison within `group == "Scale-up"`. The GMM-1 label from Brief 03 is not persisted on disk and must be re-derived; `recluster_validation.R` is the vehicle. |
| Q-054 | Do lighter options retain teachers better than course-starting? | Event schema + Data | `event_schema.csv` pathway events — `course_start` (n=3,490) against `toolkit_content_delivered` (25), `challenge_delivered` (321), `energizer_delivered` (286), `wellbeing_moment_delivered` (129). 372 distinct contacts carry a lighter-pathway event. Retention from `contacts_data.csv` `num_sessions` / `churn_count`. |
| Q-068 | How much of "engagement" is teacher demand vs the bot's reminder cadence? | Data | `session_data.csv` `start_direction` and `started_with_reminder`; `Bot outreach (unanswered)` is 42,095 of 185,882 classified sessions. Recompute headline engagement metrics with and without bot-initiated activity. |

### Priority: Later

| Q-ID | Question | Routing | What answers it |
|---|---|---|---|
| Q-029 | Do teachers who re-engage after a gap behave differently the second time? | Data | `session_data_long.csv`: `churned`, `reactivated`, `gap_secs`; joined to `session_data.csv` session features either side of the gap. |
| Q-030 | Does session type in Week 1 predict long-term cluster membership? | Data | Week-1 `session_type` mix per contact against `cluster_label`. Full-history cluster labels are already on disk, so this does not wait on Q-021. |
| Q-033 | Are teachers using the bot differently across pedagogical topic areas? | Data | `session_type` × `subtype` × `which_course` cross-tab, split by `cluster_label` and `group`. |
| Q-035 | Are there sessions where the bot talks too much relative to the user? | Data | `session_data.csv` `interaction_ratio`, `in_msgs_per_session`, `out_msgs_per_session`. Characterise the low-ratio tail against the reported 0.48 median. |

---

## Section B — registry questions OUT

Forty-seven excluded. The criteria, restated:

1. Routes to Data or Event schema alone — no Outreach, Research, Product or Ad hoc component.
2. Not gated on a product or definitional decision.
3. Not blocked on another unresolved question.
4. Answerable from data currently on disk.

Where more than one criterion fails, the first failing criterion is cited and the others noted.

### Failed criterion 1 — routing includes a non-data method (30)

| Q-ID | Routing as registered | Reason |
|---|---|---|
| Q-003 | Product | Strategic call on whether aprendIA is finite PD or ongoing mentor. Not a data question. |
| Q-008 | Data + Outreach | The ~90% mod1→mod2 collapse is measured; the "why" needs 5–8 interviews. Data half is already covered by the Briefing #4 funnel refresh in Section C. |
| Q-009 | Ad hoc | Manual structured sample review of the "general question" catch-all. Ad hoc is not Data or Event schema. |
| Q-011 | Data + Outreach | Whether power and occasional users differ in need or only in volume needs teachers asked. |
| Q-019 | Ad hoc / Classification | Requires a fallback/failure code that does not exist in the classifier. |
| Q-027 | Product / pipeline | A Claude-API bot-quality evaluation pipeline, not an analysis of existing data. |
| Q-038 | Data + Outreach | Partial data signal possible, but registered as needing 5–8 user calls. |
| Q-040 | Data + Outreach | In-bot vs outside-bot retention mechanism cannot be attributed without FGDs/KIIs. |
| Q-042 | Research | Longitudinal user research on changing perception. |
| Q-043 | Outreach | Onboarding challenge attribution needs FGDs with SSOs and facilitators. Also fails 3 (waits on Q-014). |
| Q-050 | Data + Outreach | Registered as needing Round 2 FGDs/KIIs for the full answer. Also fails 3 (Q-014 for the data side). |
| Q-051 | Event schema + Outreach | Funnel half is built and refreshed in Section C; the "why" is Q-053. See Section D — closest call in this block. |
| Q-052 | Event schema + Outreach | Same shape as Q-051: mechanism needs outreach. Data half covered by the Briefing #4 refresh. |
| Q-053 | Outreach | 1-on-1 calls with course starters who stopped. The agreed priority, but not a data question. ★ |
| Q-055 | Product | Whether completion is still the right headline metric. Team decision. ★ Also fails 3 (Q-003). |
| Q-056 | Outreach | SSO focus groups. ★ |
| Q-057 | Product + Research | Depends on Q-056; also fails 3. ★ |
| Q-058 | Outreach + Data | Whether the bot displaces SSOs, and whether that is good, is a meaning question. |
| Q-059 | Product + Event schema | Credentialing requirements are a programme-model decision. |
| Q-061 | Research + Outreach | Needs classroom observation or pre/post assessment linkage. ★ |
| Q-063 | Event schema / Classification + Product | Needs a safeguarding-disclosure detector that does not exist, and coordination with safeguarding leads. Also fails 4. |
| Q-065 | Classification + Outreach | Comprehension needs teacher input. Also fails 4 — no language field exists anywhere in the pipeline data. |
| Q-066 | Product | Cost per active user is programme/finance-owned. |
| Q-067 | Data + Research | Survivorship bias is a standing caveat requiring a research design to bound, not a data pull. |
| Q-069 | Classification + Outreach | Satisfied exit vs lost user needs confirming by asking. |
| Q-070 | Research | Needs a randomised reminder holdout. |
| Q-071 | Product + Data | Needs bot design/rollout history from the product side. |
| Q-072 | Data + Product | Fairness audit gated on a differentiated-treatment decision. Also fails 3 (Q-020). |
| Q-034 | Data, downstream of Q-027 | Bot response quality by session type needs the Q-027 pipeline. Also fails 3. |
| Q-031 | Data | Facilitator quality moderation needs facilitator-level data and likely field collection. Also fails 4. |

### Failed criterion 2 — gated on a product or definitional decision (1)

| Q-ID | Reason |
|---|---|
| Q-002 | The disengagement metric is unsettled. A 14-day churn threshold is in use but not finalised, and the metric choice determines the answer. Named explicitly in methodology §6a. |

### Failed criterion 3 — blocked on another unresolved question (5)

| Q-ID | Blocked on | Reason |
|---|---|---|
| Q-004 | Q-001 | Whether to re-engage pilot users depends on whether they completed or dropped. Named explicitly in §6a. |
| Q-005 | Q-021 | Intervention triggers are the predictor variables from early clustering. Q-021 is IN, so this unblocks if Q-021 resolves in phase 2 — see Section D. |
| Q-015 | Q-014 | Causal identification needs the orientation flag. Also fails 4. |
| Q-016 | Q-014 | Oriented vs non-oriented first-week comparison needs the orientation flag. Also fails 4. |
| Q-026 | Q-002 | Early-warning model needs the disengagement metric settled. |

### Failed criterion 4 — not answerable from data currently on disk (11)

| Q-ID | Reason |
|---|---|
| Q-014 | The CommCare registration export exists (`data/Archive data/2025.09.30_registration_data.csv`, 708 rows; `data/CommCare data/…/Forms.csv`) and carries state, LGA, ward, school, gender, language and years teaching. But the join key is a phone number, and phone→`contact_id` lives only in the raw Telerivet repository, which is sandbox-blocked. Without the key the linkage cannot be made. The export is also Sep 2025, so it covers the Pilot cohort only. |
| Q-017 | WhatsApp group membership data is not held. |
| Q-018 | Individual-level survey–usage linkage needs the same absent key. Methodology §17 also defers opening raw survey files this pass. |
| Q-028 | Ecuador. Excluded by scope (§3, Nigeria only) rather than by data absence — Ecuador data does exist at `data/ecuador/`. |
| Q-032 | Module completion against confidence gains needs the survey–usage linkage. |
| Q-036 | Cross-context typology. Same §3 scope exclusion; also blocked on Q-028. |
| Q-039 | Non-modular navigation patterns need post-redesign bot data. Current data pre-dates the redesign. |
| Q-049 | Response-latency onset. `time_sent` and `last_updated` are populated on outgoing messages, so latency is computable — but the registry registers an engineering-supplied onset date as the dependency, and no such date is on disk. See Section D: this is the closest criterion-4 call. |
| Q-060 | Needs Jo's Niger phone list, which is not on disk (`scripts/niger_phone_crosscheck.R` carries a `PATH/TO/` placeholder), and reads the sandbox-blocked raw repository. |
| Q-064 | Niger. Routes to Data + Event schema, but no event schema exists for Niger — only `data/nigeria/event_schema.csv`. Also excluded by §3 scope. |
| Q-073 | School and WhatsApp group identifiers are not held. |

---

## Section C — analyses to refresh

One hundred and one distinct analyses across eight data notes, four briefing notes and three distilled drops, plus four calibration figures from the implementation research report. Script status is recorded per analysis because it determines the cost of refreshing it — reproducing a number from a surviving script is minutes, reconstructing one from prose is a rebuild.

Four status values are used. **Script** — a surviving script computes the number. **Partial** — a script exists but diverged from what was published, so part must be rebuilt. **Chart only** — chart code survives but the numbers are hardcoded literals and the computing script does not. **Prose** — no code survives; reconstruct from the written method.

The staleness column is the date of the figure as reported, not the date of the document. The behavioural data was last refreshed 31 August 2026 and the event schema rebuilt 3 September 2026, so the gap runs from roughly 2 months (BN04) to 11 months (data note 1).

### Data notes (Oct 2025 – Feb 2026)

No generation scripts survive for any of the eight data notes — they pre-date the repo's script archive. All are marked Prose. Several are straightforward recomputations from `contacts_data.csv` and `session_data.csv`; several others are superseded by a later note in the same series, and phase 2 should refresh the latest statement of a series rather than every instalment (see Section D).

| # | Analysis | Source | Figure date | Script |
|---|---|---|---|---|
| C-01 | Weekly unique users; 182 in partial Week 8, ~45/day | data_note_2025-10-10 | Weeks 1–8, Oct 2025 | Prose |
| C-02 | Weekly message volume by direction; peak ~13,500 Week 3 | data_note_2025-10-10 | Weeks 1–8 | Prose |
| C-03 | Cumulative unique users vs weekly active; 527 total, ~half active weekly | data_note_2025-10-10 | Weeks 1–8 | Prose |
| C-04 | User journey message accumulation (LOESS); median 71 messages | data_note_2025-10-10 | Weeks 1–8 | Prose |
| C-05 | Weekly unique users, new vs returning; ~25–30 new/week | data_note_2025-10-20 | Weeks 1–9 | Prose |
| C-06 | Average sessions per active user by week (10-min session gap) | data_note_2025-10-20 | Weeks 1–9 | Prose |
| C-07 | Session characteristics; Week 1 22.4 msgs / 24.1 min / 40.9% ratio → Week 9 10.5 / 7.9 / 43.6% | data_note_2025-10-20 | Weeks 1–9 | Prose |
| C-08 | Time-of-day density; peaks 10–11am and 7–8pm Lagos | data_note_2025-10-20 | Weeks 4–9 | Prose |
| C-09 | Churn counts (14-day); 192 never churned, 308 once, 67 more; 186 reactivated | data_note_2025-10-20 | Weeks 1–9 | Prose |
| C-10 | Kaplan–Meier retention curve; steep drop at 14 days | data_note_2025-10-20 | Weeks 1–9 | Prose |
| C-11 | User journey LOESS above median 82 messages | data_note_2025-10-20 | Weeks 1–9 | Prose |
| C-12 | Weekly unique users with new shaded; 17 new in Week 10 | data_note_2025-10-27 | Weeks 1–10 | Prose |
| C-13 | k-means k=2 segmentation; power n=121 (389 msgs, 28.6 sessions), occasional n=447 (72, 6.6) | data_note_2025-10-27 | Weeks 1–10 | Prose |
| C-14 | Sessions per active user by cluster; power ~4/week, occasional ~2/week | data_note_2025-10-27 | Weeks 1–10 | Prose |
| C-15 | CommCare registration match; 157 of 203 matched, 30% vs 18% power-user rate | data_note_2025-10-27 | Weeks 1–10 | Prose — **not refreshable**, needs the blocked phone key (see Q-014) |
| C-16 | Module-start funnel by cluster; cluster 1 444/145/89/39/15, cluster 2 431/50/16/9/3 | data_note_2025-10-27 | Weeks 1–10 | Prose |
| C-17 | Cumulative totals; 102,684 messages, 8,514 sessions, 632 users | data_note_2025-11-20 | Weeks 1–13 | Prose |
| C-18 | Weekly message volume by direction; Week 13 highest inbound | data_note_2025-11-20 | Weeks 1–13 | Prose |
| C-19 | Weekly unique users by cluster; proportions stable across the Week 13 spike | data_note_2025-11-20 | Weeks 1–13 | Prose |
| C-20 | Sessions per active user by cluster; Week 13 rise in both | data_note_2025-11-20 | Weeks 1–13 | Prose |
| C-21 | Session initiation; 89% user-initiated overall, 96–99% Weeks 1–8, 75–80% from Week 9; 977 of 8,524 bot-started | data_note_2025-11-20 | Weeks 1–13 | Prose |
| C-22 | Dud vs lively sessions by initiator | data_note_2025-11-20 | Weeks 1–13 | Prose |
| C-23 | Reminder message performance; "Hi again!" 645 sends / 7.8%, technical 104 / 42%, missed-message 47 / 8%, 👀 22 / 100% | data_note_2025-11-20 | Weeks 1–13 | Prose |
| C-24 | Cumulative totals; 122,384 messages, 9,877 sessions, 640 users | data_note_2025-12-04 | Weeks 1–15 | Prose |
| C-25 | Weekly unique users by cluster; Week 15 drop after the 13–14 spike | data_note_2025-12-04 | Weeks 1–15 | Prose |
| C-26 | Cohort × cluster cross-tab; Cohort 1 = 392 of 640 (61%), 94% of power users | data_note_2025-12-04 | Weeks 1–15 | Prose — already corrected 2026-08-31 in the registry (A-014); refresh confirms |
| C-27 | Module starts by module number and course; mod2 ~25% of mod1 | data_note_2025-12-04 | Weeks 1–15 | Prose |
| C-28 | Weekly message volume; Weeks 13–14 spike | data_note_2025-12-04 | Weeks 1–15 | Prose |
| C-29 | Survival curve; ~25% still active at ~10 weeks | data_note_2025-12-04 | Weeks 1–15 | Prose |
| C-30 | Cumulative totals; 124,450 messages, 10,239 sessions, 642 users | data_note_2025-12-17 | Weeks 1–17 | Prose — this is the Commissioner report's reference point (see C-100) |
| C-31 | Weekly unique users by cluster; Week 17 first below 100, both clusters proportional | data_note_2025-12-17 | Weeks 1–17 | Prose |
| C-32 | Question-type classification; power users ~22% of users, disproportionate question share | data_note_2025-12-17 | Weeks 1–17 | Prose — superseded taxonomy; current classifier uses different categories |
| C-33 | Survival by cluster on active days; ~30% of occasional stop within one active day | data_note_2025-12-17 | Weeks 1–17 | Prose |
| C-34 | Holiday dip and rebound; pilot low of 46 in Week 20, rebound Weeks 22–24 | data_note_2026-01-29 | Weeks 1–24, Jan 2026 | Prose |
| C-35 | Power user trajectory across holidays; 150–175/week pre, 30–50 during, 82/129/105 after | data_note_2026-01-29 | Weeks 1–24 | Prose |
| C-36 | Weekly message volume; Week 22 ~10,000 outbound, Week 23 ~40,000 sent | data_note_2026-01-29 | Weeks 1–24 | Prose |
| C-37 | Pilot vs Scale-up comparison; pilot n=645, 60.6 Week-1 msgs, 42.0% female; scale-up n=3,020, 33.0, 22.4% | data_note_2026-01-29 | Weeks 1–24 | Prose |
| C-38 | Users reaching 200+ messages; pilot 207 (32%) vs scale-up 35 (1.2%) | data_note_2026-01-29 | Weeks 1–24 | Prose |
| C-39 | Weekly unique users by cohort; pilot 120–190/week post-rebound, scale-up 816–999 Weeks 25–26 | data_note_2026-02-16 | Weeks 1–26, Feb 2026 | Prose |
| C-40 | Sessions per active user by group; scale-up 4.2 (Wk 23) → 2.1–2.2 (Wks 25–26) | data_note_2026-02-16 | Weeks 1–26 | Prose |
| C-41 | Regression on days since last session; base 3.9 days, power −2.85 days, per session −3h, per week +5h | data_note_2026-02-16 | Weeks 1–26, pilot only | Prose |
| C-42 | Return-rhythm summary; power every 1–2 days, occasional every 4–5 days | data_note_2026-02-16 | Weeks 1–26 | Prose |

### Briefing note 01 — why teachers don't return after Day 1 (3 Mar 2026)

| # | Analysis | Figure date | Script |
|---|---|---|---|
| C-43 | User counts and cluster split; ~4,560 users, pilot 645 / scale-up 3,914, power 36% pilot vs 1% scale-up | Mar 2026 | Prose |
| C-44 | Distribution of last active day by group × cluster (Fig 1) | Mar 2026 | **Script** — `analysis/briefing_notes/briefing_note_1.R` (plots week; note describes days) |
| C-45 | Day-1 churn by group × cluster (Fig 2); 26% pilot, 42% scale-up vs Duolingo ~45% | Mar 2026 | **Script** — `analysis/briefing_notes/briefing_note_1.R` |
| C-46 | Pooled logistic regression on Day-2 return (Table 1); Day-1 sessions OR 1.34, female 1.32, scale-up 9.09, per-day 0.97 | Mar 2026 | Partial — script models week-2 return, not day-2, and retains a `time_of_day` term the note says was dropped |
| C-47 | Within-group logistic regressions (Table 2); scale-up start-date OR 0.934 (p≈2e-47) vs pilot 1.01 (p=0.133) | Mar 2026 | Prose |
| C-48 | Registered vs unregistered power-user rate (38% vs 22%); 94% of power users Cohort 1 | Mar 2026 | Prose — **not refreshable**, needs the blocked phone key |
| C-49 | Missing gender rate in Scale-up; 58% | Mar 2026 | Prose |

### Briefing note 02 — what teachers are doing (13 Apr 2026)

| # | Analysis | Figure date | Script |
|---|---|---|---|
| C-50 | Session classification volume; 32,681 sessions, pilot 7,638 (day-80 cut) / scale-up 21,004 | Apr 2026 | Partial — `analysis/briefing_notes/briefing_note_2.R` computes the distribution; the day-80 like-for-like cut is absent |
| C-51 | Session type volume by week, pilot vs scale-up (Fig 1 bubble) | Apr 2026 | Partial — script filters to power users only and does not facet by cohort |
| C-52 | Module-progression share Weeks 1–5 (Fig 2); pilot ~1 in 5, scale-up ~1 in 9 → 1 in 30 | Apr 2026 | Prose |
| C-53 | Module progression by cluster; 8.4% occasional vs 23.5% power | Apr 2026 | Prose |
| C-54 | Lesson/content request share Weeks 1–8 (Fig 3); scale-up 10.8% Wk1, 13.4% peak Wk3, ~0 by Wk9 | Apr 2026 | Prose |
| C-55 | Lesson-request subtypes; 53.5% general content, 38.7% lesson plans, 3.4% schemes of work, 3.1% materials | Apr 2026 | Prose |
| C-56 | Bot outreach with no response; 17.3% overall, scale-up 64.8% by Wk9, pilot 22.7% | Apr 2026 | Prose |
| C-57 | Reminders preceding module progression; 15.6% of module sessions; 18.7% of occasional-user interactions unanswered outreach | Apr 2026 | Prose — sequence analysis, no surviving code |
| C-58 | Demand-vs-supply content gap (question topics vs module coverage) | Apr 2026 | **Script** — `briefing_note_2.R`; orphan, computed but never published |
| C-59 | Retention by first session type; micro-session-only and module-starter outcomes | Apr 2026 | **Script** — `briefing_note_2.R`; orphan, computed but never published |

### Briefing note 03 — do we trust the cluster typology (6 May 2026)

`brief_03_charts.R` hardcodes every published number as a literal tibble. The charts are reproducible; the computations behind them are not. This is the worst-served document in the corpus.

| # | Analysis | Figure date | Script |
|---|---|---|---|
| C-60 | Six-method clustering consensus; n=4,851, 35 z-scored features, pilot capped at 16 weeks, five of six select k=2 | May 2026 | Prose |
| C-61 | Silhouette k=2 vs k=3; 0.38, k=3 drops silhouette 60% for 9.5% variance reduction | May 2026 | Prose |
| C-62 | Cluster profile table; power n=585 (12%) 304 msgs / 22 sessions vs occasional n=4,266 (88%) 39 / 4.4 | May 2026 | Chart only — `…/irc_aprendia_processes/outputs/brief_03_charts.R` fig1 |
| C-63 | GMM four-tier sub-structure; GMM-1 Intensive n=106, 683 msgs, 73% pilot; GMM-4 Low n=2,668, 23 msgs | May 2026 | Chart only — `brief_03_charts.R` fig2; GMM fitting code lost |
| C-64 | Early-identification AUC and kappa by window; Day-1 AUC 0.852, Week-1 0.945 → 0.995 by Wk10; kappa 0.340 → 0.720 with a Wk7 dip to 0.650 | May 2026 | Chart only — `brief_03_charts.R` fig3; model-fitting code lost |
| C-65 | Week-1 predictor odds ratios; message volume 3.7× per SD, asked a question 1.6×, multiple active days 1.4× | May 2026 | Prose |
| C-66 | Classification asymmetry at Week 4; occasional 99% correct, power 58% | May 2026 | Prose |

### Briefing note 04 — the event schema and bot-generation reframe (27 Jul 2026)

Best-served document in the corpus: nine of eighteen analyses run from surviving check scripts and most of the rest are small compositions of existing pieces. Also the least stale, at 2 months.

| # | Analysis | Figure date | Script |
|---|---|---|---|
| C-67 | Event schema scale; 27,170 events, 4,269 contacts, 2025-08-15 to 2026-07-09 | Jul 2026 | **Script** — build chain plus `ai_led_analysis/event_schema/checks/briefing_disaggregation.R`. Current build is 28,460 / 4,445 |
| C-68 | Course-tag recall; `course_start` full, `module_complete` 60%, `course_complete` 63% | Jul 2026 | **Script** — `checks/briefing_disaggregation.R` §1c |
| C-69 | Bot generation cutover timeline; new-onboarding 7 → 1,241 Apr–May, old 121 → 9 | Jul 2026 | **Script** — `checks/briefing_charts.R` Fig 2, `briefing_disaggregation.R` §3 |
| C-70 | Population by bot-era exposure; 2,788 old-only, 956 new-only, 463 both | Jul 2026 | **Script** — `checks/onboarding_generation_and_pathways.R` §A1/C1 |
| C-71 | Exposure-correct pathway uptake; course 69% → 46%, ad-hoc 30% → 46%, Solve a Challenge 1% → 15%, toolkit 13% | Jul 2026 | **Script** — `onboarding_generation_and_pathways.R` §C2, `briefing_charts.R` Fig 1 |
| C-72 | Course-agnostic funnel; 2,583 starters → 394 quiz (15.3%) → 240 module complete → 54 course complete | Jul 2026 | **Script** — `briefing_disaggregation.R` §1a, `briefing_charts.R` Fig 3 |
| C-73 | Per-course funnel; Classroom 1,800/153/8.5%, Reading 752/147/19.5%, Maths 681/147/21.6%, Wellbeing 169/19/11.2% | Jul 2026 | **Script** — `briefing_disaggregation.R` §1b, `checks/course_funnel.R`, `briefing_charts.R` Fig 4 |
| C-74 | Module-completion nesting in quiz-reaching; 99% Maths, 94% Reading, 80% Classroom | Jul 2026 | Prose — small reconstruction |
| C-75 | Funnel by cohort, cluster, gender; pilot 35.9% vs scale-up 8.5%; power 37.8% vs occasional 4.4%; women 17.4% vs men 10.7% | Jul 2026 | **Script** — `briefing_disaggregation.R` §2 `funnel_by()` |
| C-76 | Eight-week tenure control on the cohort gap; gap unchanged, scale-up median tenure 24 weeks | Jul 2026 | Prose — `funnel_by()` has no tenure filter |
| C-77 | Completer profile; 54 completers, 57% women vs 30%, 22% scale-up, median 844 msgs vs 39 | Jul 2026 | **Script** — `briefing_disaggregation.R` §8c, `briefing_charts.R` Fig 5 |
| C-78 | Course-blind re-clustering validation; 52 of 54 completers stay in the top cluster, 3.8% completion there | Jul 2026 | **Script** — `checks/recluster_validation.R` |
| C-79 | Completion concentration; 5.8% of 924 power users complete anything; 23 Reading, 22 Maths, 4 Classroom, 5 both | Jul 2026 | **Script** — `briefing_disaggregation.R` §8a/8b/8d |
| C-80 | Completers by onboarding generation; 36 old, 16 both, 0 new-only, 2 none | Jul 2026 | Prose — composable from existing pieces |
| C-81 | Onboarding reach and bypassers; 3,665 of 4,269 (86%) answer at least one; 552 of 2,583 starters (21%) answered none | Jul 2026 | Partial — `briefing_disaggregation.R` §7c gives counts; the scale-up/date/completion breakdown is prose |
| C-82 | Onboarding depth, naive vs generation-aware; naive 5.45 vs 4.29; old script 83% vs 71%; new script 72% vs 76% | Jul 2026 | **Script** — `onboarding_generation_and_pathways.R` §A3/A4 |
| C-83 | Onboarding answer distributions; 70% limited/few materials, 79% mixed-level learners, modal class size 50, classroom management top challenge 18% | Jul 2026 | **Script** — `briefing_disaggregation.R` §6. Carries the OB-1 materials-tier under-count flag |
| C-84 | Gender reliability cross-check; 3,246 report a gender, zero conflicts, ~2% disagreement with the binary flag, 53 "other"/"prefer not to say" | Jul 2026 | **Script** — `briefing_disaggregation.R` §5a/5b |

### Distilled drops

| # | Analysis | Source | Figure date | Script |
|---|---|---|---|---|
| C-85 | Pilot decline from peak; 25 weekly actives vs ~210 peak (88% decline), 96% against the 644 base | drop_01 | Pilot Week 33 | Prose |
| C-86 | Scale-up retention; ~340 weekly of 4,080 registered (~8%), stabilising | drop_01 | Scale-up Week 14 | Prose |
| C-87 | Churn vs reactivation balance; net user balance negative by Week 31, reactivations 67 → 250+/week | drop_01 | Week 33 | Prose |
| C-88 | Scale-up intake volume; 3,000+ onboarded Weeks 22–24 then heavy churn | drop_01 | Weeks 22–24 | Prose |
| C-89 | Repeat onboarding; 38 users took onboarding three or more times | drop_01 | Week 33 | Prose |
| C-90 | Module 1→2 funnel by unique teachers; Classroom 1,642→150 (9.1%), Reading 683→67 (9.8%), Maths 581→95 (16.4%) | drop_02 | Pilot complete | Prose |
| C-91 | Course selection vs module progression; Classroom 56.5% of 10,124 course-linked sessions but 30.3% progression vs Reading 44.9% | drop_02 | Pilot complete | Prose |
| C-92 | Restart rates by course; Classroom 41–44%, Maths 15–30%, Reading ~24% | drop_02 | Pilot complete | Prose — feeds Q-010 |
| C-93 | Question-type distribution; 2,833 question sessions, general catch-all 52.3% (1,483), student support 12.9%, subject knowledge 9.7% | drop_02 | Pilot complete | Prose — feeds Q-007 |
| C-94 | Dataset scope; 32,681 classified sessions deduplicated by `contact_id` | drop_02 | Pilot complete | Prose |
| C-95 | Power-user share by cohort; ~1/3 pilot vs ~6–7% scale-up, within-cluster Wk1→2 retention near-identical | drop_2026-05-11 | May 2026 | Prose — registry now records 47.9% vs 12.6% as of 2026-08-31 |
| C-96 | Early classifier asymmetry; 99% occasional vs 58% power correct by Week 4 | drop_2026-05-11 | May 2026 | Prose — duplicates C-66 |
| C-97 | Classifier discrimination; Day-1 AUC 0.852, Week-1 0.945, kappa plateau ~Week 8 | drop_2026-05-11 | May 2026 | Prose — duplicates C-64 |
| C-98 | Scale-up occasional plateau; floor ~1.1 sessions/week by Week 4, median inter-message gap 7.8 days | drop_2026-05-11 | May 2026 | Prose — feeds Q-013 and Q-022 |
| C-99 | GMM cluster composition; GMM-1 Intensive 683 msgs avg, 73% pilot / ~27% scale-up | drop_2026-05-11 | May 2026 | Prose — duplicates C-63; feeds Q-048 |
| C-100 | Pilot vs scale-up power-user durability; pilot power users still active at Week 38 | drop_2026-05-11 | May 2026 | Prose |
| C-101 | Dataset scope and caveats; 4,851 contacts with pilot capped at 16 weeks, 4,880 ever-active at the 2026-05-08 refresh, 45-second latency of unknown onset | drop_2026-05-11 | May 2026 | Prose — the latency caveat is Q-049's subject |

### Calibration checks against the implementation research report

Not part of the inherited analysis corpus, but they belong in the same refresh because they test the behavioural instrument against an independent reference point. Drawn from `source_currency.md`, which establishes draft 2 (3 Sep 2026) as current.

| # | Claim to re-derive | Source | Figure date | Script |
|---|---|---|---|---|
| C-102 | "aprendIA had reached 5,971 users by August 2026" — compare against `contacts_data.csv`, not the event-schema contact count | Implementation research report, draft 2 | Aug 2026 | Prose |
| C-103 | "Active users averaging 1.7 sessions per week over the most recent four weeks" | Implementation research report, draft 2 | Aug 2026 | Prose |
| C-104 | Self-report vs observed frequency; 42.2% report weekly use, 43.8% two or three times | Implementation research report, draft 2 | Aug 2026 | Prose — the sharpest available test of the self-report/behaviour gap |
| C-105 | Commissioner report public figures; 642 unique teachers, 124,000+ messages, 10,000+ sessions, peaks 10–11am and 7–8pm | Commissioner report | Week 17 / Dec 2025 | Prose — matches C-30 and C-08, so refreshing those discharges this |

---

## Section D — counts and honest caveats

### Counts

**Registry questions.** Seventy questions appear under "What we're asking". Twenty-three are IN, forty-seven are OUT.

Exclusion by criterion:

| Criterion | Count | Share |
|---|---|---|
| 1 — routing includes a non-data method | 30 | 64% |
| 2 — gated on a product or definitional decision | 1 | 2% |
| 3 — blocked on another unresolved question | 5 | 11% |
| 4 — not answerable from data on disk | 11 | 23% |

Where more than one criterion failed, the first is counted. Routing is the dominant reason by a wide margin, and this is the manifest's most consequential structural fact: the registry's open backlog is disproportionately made of questions that need teachers asked, not data queried. That is a statement about the questions, not about the data.

**Corpus analyses.** One hundred and one inherited analyses plus four calibration checks. Script status:

| Status | Count |
|---|---|
| Surviving script reproduces the number | 18 |
| Partial — script exists but diverged | 5 |
| Chart code only — numbers hardcoded, computation lost | 3 |
| Prose only — full reconstruction | 79 |

Two of the eighteen surviving-script analyses (C-58, C-59) are orphans: the code runs but the finding was never published. They are included because a computed-but-unpublished finding is exactly the kind of evidence §6a wants — produced for reasons wholly unconnected to any claim.

Script survival is concentrated almost entirely in Briefing #4 and the event-schema check scripts. Everything from Oct 2025 to May 2026 is essentially prose.

### The count discrepancy with the methodology

Methodology §6a states "of 47 open questions, roughly 39 route to Data; the screen is expected to leave 20 to 25." The registry as it stands lists 70 open questions, not 47 — the August 2026 restructure added Themes 8 to 10 (Q-051 to Q-073, 23 questions) and folded in the ten "Later" questions. The estimate of 20 to 25 survivors nonetheless proves accurate at 23, because the added themes are heavily Outreach- and Product-routed. The §6a figure should be corrected to 70 rather than the surviving count being adjusted to match it.

### Close calls

Six judgements were genuinely close, and the register should carry them as such rather than presenting the screen as mechanical throughout.

**Q-049 (OUT, criterion 4) is the closest call.** `time_sent` and `last_updated` are both populated on outgoing messages in `clean_message_data.csv`, so response latency is directly computable and the onset could be detected from the data itself — which is what the registry's own Notes field proposes. But the Dependency field states "needs latency onset date from engineering", and the question asks for the effect anchored to that date. Excluding it on the stated dependency is the conservative reading. If Emma Kane or Bianca can supply an onset date during phase 2, it should be added to Section A rather than left out.

**Q-051 and Q-052 (OUT, criterion 1)** fail only because the registry routes them "Event schema + Outreach". Their data halves are fully specified, already built, and among the highest-priority items on the board. They are excluded from Section A but not lost: C-72, C-73 and C-75 refresh exactly that funnel work, so phase 2 produces the findings anyway, just under the refresh stream rather than the registry stream. Recording this matters for §6a's split reporting — these findings should be classed as refresh, not registry.

**Q-037 (IN)** is registered as blocked on "quiz-level interaction data not currently in hand". That dependency is now discharged: the event schema carries 2,651 `quiz_interaction`, 1,105 `quiz_question_feedback` and 592 `quiz_content_generated` events. It is IN on that basis. It also carries the QI-2 construct-invalidity defect, so any finding from it must state that `ever_completed_quiz` conflates in-course quizzes with teacher-supplied assessment content.

**Q-012 and Q-044 (IN)** both need a Nigerian school-calendar overlay that is not on disk. They pass criterion 4 on the reading that term dates are a public reference annotation rather than a dataset, and that the analytical content — weekly usage series — is entirely present. A stricter reading would exclude both. If the calendar cannot be sourced, the questions become descriptive weekly-pattern findings without the seasonal attribution.

**Q-030 (IN)** is registered as "builds on Q-021", which reads close to a criterion-3 block. It passes because full-history cluster labels already sit in `contacts_data.csv`, so Week-1 session type can be tested against them without re-running the early-window clustering. The dependency is conceptual, not operational.

**Q-048 (IN)** asks about GMM-1 (Intensive) users, and the GMM fit from Briefing #3 is not persisted anywhere (C-63 is chart code with hardcoded counts). The GMM must be re-fitted before the profile analysis can run. It stays IN because `recluster_validation.R` provides the vehicle and the re-fit is bounded work, but it is a two-step question, not a one-step one.

**Q-005 (OUT, criterion 3)** is blocked on Q-021, which is itself IN. If Q-021 resolves early in phase 2, Q-005 becomes answerable within the same phase. Adding it then would be a manifest amendment and should be recorded as such rather than absorbed silently.

### Data I expected to find and did not

**No language field exists anywhere in the pipeline.** `contacts_data.csv`, `session_data.csv`, `clean_message_data.csv` and `event_schema.csv` carry no language, locale or script column. The bot runs in multiple languages, and the CommCare registration export has `form.section_i.lang`, but that file cannot be joined. Q-065's engagement half is unanswerable as a result, not merely gated on outreach. This is worth raising with Bianca independently of this project — language is a segmentation variable the pipeline should probably carry.

**No school, LGA, ward or state identifier.** The registration export has all four; the pipeline has none. This blocks Q-073 outright and constrains any geographic disaggregation. The qualitative research is state-stratified (Borno, Yobe, Adamawa) and the behavioural data cannot be cut the same way — a structural asymmetry the register should record.

**No phone-to-`contact_id` bridge available to the analysis environment.** This single absence blocks Q-014, Q-015, Q-016, Q-018, Q-032 and Q-060 — six questions, and the whole of Theme 3's causal programme. The registration data exists (708 rows, Sep 2025) and the raw repository holds the key, but the key is sandbox-blocked and the join must be run in RStudio. This is the highest-value unblocking action available and it is a one-off scripted join, not a data-collection exercise.

**No per-module completion at the level Q-037 and C-74 want.** The event schema records `module_complete` (921) and `course_complete` (87), which is more than the registry assumes, but it records starts without a reliable completion pairing per module. Course starts are 3,490 against 921 module completions across all modules and courses.

### On size

**This manifest is larger than one phase-2 session can run.** One hundred and five refresh items plus twenty-three registry questions is on the order of one hundred and thirty analyses. Even at the optimistic end — the eighteen script-backed items are minutes each — the seventy-nine prose-only reconstructions are the bulk of the work, and several (C-60, C-63, C-64) are full model rebuilds.

Methodology §6a is explicit that where the surviving set exceeds what can be run, it is worked in registry priority order and **the cut-off is declared in the register, never truncated silently**. Three observations bear on where that cut-off should fall.

First, the corpus contains substantial internal duplication. C-96, C-97 and C-99 restate C-66, C-64 and C-63; C-105 is discharged by refreshing C-30 and C-08; the data notes are a running series in which later instalments supersede earlier ones on the same measure (C-01/C-05/C-12/C-19/C-25/C-31/C-34/C-39 are eight statements of one weekly-active-users series). Refreshing the latest statement of each series rather than every instalment would cut the data-note block from 42 items to roughly 15 without losing a distinct finding. This is a judgement, and it should be declared as one rather than applied quietly.

Second, staleness is not uniform, and the most stale material is also the least reproducible. The eight data notes are 7 to 11 months old, entirely prose, and describe a pilot-only population under a bot generation that no longer exists. Refreshing them may be less a refresh than a rewrite against a different product.

Third, two items are not refreshable at all. C-15 and C-48 both rest on the registration match, which the missing phone key blocks. They should be recorded as unrefreshable rather than pending.

A defensible cut-off, offered as a proposal rather than applied here: run all 18 script-backed and 5 partial items, all 4 calibration checks, the 23 registry questions, and the de-duplicated data-note and drop set (~15 plus ~12). That is roughly 77 analyses. The remainder — principally the prose-only Briefing #2 and #3 reconstructions and the superseded data-note instalments — would be declared deferred with reasons, not dropped.

**Whether to apply that cut-off is Philip's call, not the manifest's.** Nothing here has been removed; the full 105 are listed above so that any cut is visibly a cut.


---

## Decisions — 2026-09-03 (Philip)

**Cut-off: ACCEPTED at ~77.** Run all 18 script-backed items, the 5 partial, the 4 calibration
checks, the 23 registry questions, and the de-duplicated data-note (~15) and drop (~12) sets.

**Declared deferred, with reasons — not dropped:**
- The prose-only Briefing #2 and #3 reconstructions. Briefing #3 in particular has no surviving
  computation (C-63 is chart code with hardcoded literals), so the clustering validation, the GMM
  fit and the early-identification model would each be a rebuild rather than a refresh.
- The superseded data-note instalments — the earlier statements of each running series, where a
  later instalment restates the same measure. Latest statement of each series is refreshed; the
  earlier ones are not.

**Declared unrefreshable:** C-15 and C-48, both resting on the registration match.

**Phone-to-`contact_id` bridge: NOT to be built.** Philip's call, 2026-09-03. This is a decision
to accept the consequence, not an oversight. It leaves Q-014, Q-015, Q-016, Q-018, Q-032 and
Q-060 unanswerable and Theme 3's causal programme closed for this cycle, and it makes C-15 and
C-48 permanently unrefreshable rather than pending. Recorded here so the cost is visible if the
decision is revisited.

**Q-049 remains OUT** unless an onset date is supplied during phase 2, per the close-call note.
**Q-005 may become answerable** if Q-021 resolves early; adding it would be a recorded manifest
amendment, not a silent absorption.
