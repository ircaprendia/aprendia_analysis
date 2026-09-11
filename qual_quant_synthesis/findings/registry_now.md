# Registry questions — findings, "Now" priority batch

*Phase 2 of the qual/quant synthesis, executed 2026-09-03 against the manifest committed at the end of phase 1. Covers the twelve questions listed under manifest Section A "Priority: Now", plus the two close calls the manifest flagged for care in Section D (Q-012, Q-037). Nigeria only.*

**Data vintage.** Behavioural data refreshed 31 August 2026. Event schema rebuilt 3 September 2026 — 28,460 events across 4,445 contacts. Population on disk: 6,206 Nigeria contacts (645 Pilot, 5,561 Scale-up), 56,950 classified sessions, 524,306 messages, spanning 15 August 2025 to 31 August 2026.

**Blinding.** No qualitative source was opened, grepped or referenced during this batch. `claim_tracker.md`, `source_currency.md`, `research/aprendia_qualitative_findings_2026-08.md`, `analysis/personas/`, `analysis/aprendia_learning_agenda_synthesis_2026-08.md` and the briefing note 5 draft were not read.

**Identifiers.** `TMP-RQ-nn`, provisional. These are not `QF` ids; they are assigned a `QF` number when merged into `findings_register.md`.

**Scripts.** All numbers below are produced by three scripts in `ai_led_analysis/qual_quant_synthesis/registry/`: `registry_now.R` (Q-001, Q-006, Q-007, Q-010, Q-020, Q-021, Q-022, Q-023), `registry_now_b.R` (Q-010 sensitivity, Q-041, Q-044, Q-012) and `registry_now_c.R` (Q-062, Q-037, Q-024). Two supplementary diagnostics on reminder send timing are recorded in the Q-022/Q-023/Q-024 rows and are reproducible from those scripts' reminder sections.

**Summary.** Fourteen questions attempted. Eight answered, five partially answered, one not answerable.

| Finding | Question | Status |
|---|---|---|
| TMP-RQ-01 | Q-001 | answered |
| TMP-RQ-02 | Q-006 | answered |
| TMP-RQ-03 | Q-007 | answered |
| TMP-RQ-04 | Q-010 | answered |
| TMP-RQ-05 | Q-020 | answered |
| TMP-RQ-06 | Q-021 | answered |
| TMP-RQ-07 | Q-022 | answered |
| TMP-RQ-08 | Q-023 | partially answered |
| TMP-RQ-09 | Q-024 | partially answered |
| TMP-RQ-10 | Q-041 | answered |
| TMP-RQ-11 | Q-044 | partially answered |
| TMP-RQ-12 | Q-062 | partially answered |
| TMP-RQ-13 | Q-012 | partially answered |
| TMP-RQ-14 | Q-037 | not answerable |

---

## TMP-RQ-01

**question_id** — Q-001

**question** — Did pilot teachers complete content before leaving, or did they drop out early?

**finding** — Pilot teachers dropped early: 496 of 645 (76.9%) either never started a module or never got past module 1, and only 42 (6.5%) ever completed a course.

**value** — Never started any module 194 of 645 (30.1%). Furthest module reached was module 1 for 302 (46.8%). Module 2 for 58 (9.0%), module 3 for 28 (4.3%), module 4 for 54 (8.4%), module 5 for 9 (1.4%). Among the 451 Pilot teachers who started at least one module, 302 (67.0%) never started a second. Event-schema corroboration: of 577 Pilot contacts carrying any event, 454 started a course, 156 completed a module, 42 completed a course.

**method** — Dataset `data/nigeria/contacts_data.csv`, filtered to `group == "Pilot"` (n = 645). Unit of analysis: **teacher**. For each teacher the furthest module reached was computed per course from the fourteen `*_modN_start` count columns (Classroom modules 1–4, Maths 1–5, Reading 1–5), taking the highest module index with a non-zero start count, then the maximum across the three courses. Corroborated at teacher grain against `data/nigeria/event_schema.csv` `course_start`, `module_complete` and `course_complete` events for the same 645 contact ids.

**origin** — registry, Q-001

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now.R`, section Q-001. Data: `data/nigeria/contacts_data.csv`, `data/nigeria/event_schema.csv`.

**caveats** — The module-start flags record starts, not completions, so "furthest module reached" is an upper bound on content covered; a teacher who started module 4 may have read none of it. The two instruments disagree on the starter count — 451 teachers by the contacts-data flags against 454 by the event schema — a 0.7% discrepancy consistent with the two detectors using different evidence. Event-schema recall is unconfirmed (methodology §9), so the 42 course-completers is a floor rather than a count. OB-2 does not bear on this row, since no onboarding event is used. The registry's own framing offers a binary — completed or dropped — that the data does not support cleanly: 63 Pilot teachers (9.8%) reached module 4 or 5, which is neither completion nor early drop-out.

**status** — answered. The question asked which of two accounts holds and the distribution settles it decisively.

---

## TMP-RQ-02

**question_id** — Q-006

**question** — What proportion of sessions fall into each session type — full distribution and cross-tabulation by user type, week and subject?

**finding** — Unanswered bot outreach is the second-largest session type at 27.0% of 56,950 sessions, and it is nearly twice as prevalent among occasional users (35.8%) as among power users (18.8%).

**value** — Full distribution, n = 56,950 sessions: General engagement 17,208 (30.2%), Bot outreach unanswered 15,353 (27.0%), Micro-session 8,287 (14.6%), Module progression 4,116 (7.2%), Lesson/Content request 3,264 (5.7%), Quick question 3,000 (5.3%), User onboarding 2,854 (5.0%), Question asking 1,410 (2.5%), Session continuation 995 (1.7%), Translation request 236 (0.4%), Prayer/Religious request 134 (0.2%), Technical support 93 (0.2%).

By cluster (column percentages; power users 29,616 sessions, occasional users 27,334): bot outreach 18.8% power against 35.8% occasional; module progression 9.0% against 5.3%; general engagement 33.9% against 26.2%.

By cohort (Pilot 14,444 sessions, Scale-up 42,506): module progression 13.1% Pilot against 5.2% Scale-up — a 2.5-fold gap; bot outreach 19.0% against 29.7%.

By tenure band (share of that band's sessions): bot outreach rises from 6.4% in week 1 to 39.6% in weeks 5–8 and sits at 40.2% in weeks 17–32. Module progression falls from 11.4% in week 1 to 1.9% in weeks 17–32. Lesson/Content request falls from 8.6% to 3.4%.

**method** — Dataset `data/nigeria/session_data.csv`, all Nigeria sessions, no filter. Unit of analysis: **session**. Cross-tabulated against `cluster_label` (a teacher-level attribute joined onto each session), `group`, `which_course`, and a banded `message_week` (weeks since that teacher's first message, banded 1 / 2–4 / 5–8 / 9–16 / 17–32 / 33+). Percentages are within-column for cluster and cohort, within-band for tenure.

**origin** — registry, Q-006

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now.R`, section Q-006. Data: `data/nigeria/session_data.csv`.

**caveats** — Session type comes from the LLM classifier, whose measured agreement in the pilot was 55.3% against a rules baseline (project memory, `project_llm_classification`); the distribution inherits that uncertainty and should not be read to the decimal place. Sessions are the unit, so teachers with many sessions dominate; the cluster cross-tab is therefore partly a restatement of the fact that power users have more sessions. `which_course` appears to carry a teacher's course selection forward across subsequent sessions rather than marking only course-linked activity — 23,032 sessions carry "Classroom" against 1,185 Classroom module-progression sessions — so the session-type-by-course cross-tab measures course context, not course activity. The banded-tenure figures use each teacher's own week 1, not programme week, so they mix calendar periods. The Nigeria session count of 56,950 is not comparable to the 185,882 cross-country figure in the manifest.

**status** — answered. The distribution and all four cross-tabs requested were produced.

---

## TMP-RQ-03

**question_id** — Q-007

**question** — What types of questions do teachers ask most, and in which subject areas?

**finding** — One third of what teachers bring to the bot (33.5% of 7,674 question and lesson-request sessions) still lands in the "general question" catch-all, down from the 52.3% recorded in distilled drop 02.

**value** — Restricting to the three demand-side session types (Question asking 1,410, Quick question 3,000, Lesson/Content request 3,264; n = 7,674 sessions, all carrying a subtype): General question 2,569 (33.5%), General content 1,682 (21.9%), Lesson plan 1,289 (16.8%), Student support 477 (6.2%), Subject knowledge 401 (5.2%), Classroom management 345 (4.5%), Curriculum/planning 290 (3.8%), Maths instruction 185 (2.4%), Reading instruction 143 (1.9%), Scheme of work 127 (1.7%), Instructional materials 123 (1.6%), Activity ideas 31 (0.4%), Assessment materials 12 (0.2%).

Within Lesson/Content request alone: General content 51.5%, Lesson plan 39.5%, Scheme of work 3.9%, Instructional materials 3.8%, Activity ideas 0.9%, Assessment materials 0.4% — close to briefing note 2's April 2026 figures of 53.5 / 38.7 / 3.4 / 3.1.

At teacher grain: 1,130 distinct teachers asked a General question, 1,090 asked for General content, 798 for a lesson plan, 365 for student support, 282 on classroom management, 12 for assessment materials.

Subject attribution, where a course context exists: classroom management questions attach to the Classroom course 221 times against Maths 20 and Reading 49; lesson-plan requests split Classroom 496, Reading 230, Maths 163, with 400 carrying no course context at all.

**method** — Dataset `data/nigeria/session_data.csv`. Unit of analysis: **session**, with a teacher-grain restatement. Filtered to sessions with a non-missing `subtype` (11,706 of 56,950, 20.6%, covering 3,631 distinct teachers), then further restricted to the three demand-side session types, because the remaining subtypes ("Reading", "Maths", "Classroom") are module-progression course labels rather than question topics and would otherwise be counted as things teachers asked about.

**origin** — registry, Q-007

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now.R`, section Q-007. Data: `data/nigeria/session_data.csv`.

**caveats** — The definitional choice — excluding module-progression subtypes from the "what teachers ask about" denominator — drives the headline figure. On the alternative reading, where all 11,706 subtyped sessions count, General question falls to 21.9% because the course labels dilute it. The narrow denominator is the right one for the question as written, but the alternative is stated so the sensitivity is visible. Only 20.6% of sessions carry a subtype at all, so the finding describes classified demand, not all demand. The subtype taxonomy is LLM-assigned and inherits the classifier's uncertainty. The drop from 52.3% to 33.5% in the catch-all is not a like-for-like improvement measurement — drop 02's denominator was pilot-era question sessions and the taxonomy has since changed — so it should be read as a current level, not a measured reduction. Q-009, which asks what is inside the catch-all, remains open and out of this batch's scope.

**status** — answered, on the stated denominator.

---

## TMP-RQ-04

**question_id** — Q-010

**question** — Is the Classroom course's 41–44% restart rate friction (no persistent memory) or genuine re-engagement?

**finding** — Restarts are friction, not re-entry: 76.4% of Classroom module restarts follow a gap of under seven days and only 16.7% follow a gap of more than fourteen days — but the current restart rate is 18.9%, not the 41–44% the question assumes.

**value** — Restart rate, defined as the share of module-start sessions that repeat a module the same teacher already started: Reading 479 of 1,673 (28.6%), Classroom 144 of 761 (18.9%), Maths 100 of 591 (16.9%). Total 3,025 module-numbered sessions.

Gap preceding the start, Classroom only: restarts median 1.19 days, 47.2% within 24 hours, 76.4% within 7 days, 16.7% beyond 14 days. First starts median 1.20 days, 45.7% within 24 hours, 72.7% within 7 days, 21.7% beyond 14 days. Restarts are, if anything, preceded by *shorter* gaps than first starts. 14.6% of Classroom restarts follow a gap of under six hours.

Sensitivity to the definition: counting teacher × course × module pairs started more than once gives Reading 22.4%, Classroom 16.7%, Maths 15.1%. Counting teachers who ever repeated any module in a course gives Reading 22.1% of 1,050, Classroom 16.7% of 557, Maths 14.7% of 402. All three definitions agree on the ordering and the level.

**method** — Dataset `data/nigeria/session_data.csv`, filtered to sessions carrying both a `module_number` and a `which_course` (n = 3,025). Unit of analysis: **module-start session**, with two teacher-grain sensitivity definitions. Sessions ordered within teacher × course × module by `session_start`; any occurrence after the first is a restart. Gap measured as `time_since_prev_session` in days at the restarting session.

**origin** — registry, Q-010

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now.R` section Q-010, and `registry_now_b.R` section "Q-010 sensitivity". Data: `data/nigeria/session_data.csv`.

**caveats** — The question's premise no longer holds. Drop 02 reported Classroom at 41–44% and Reading at about 24%; the current data puts Reading highest and Classroom well below its earlier level, and no surviving script documents the original definition, so the discrepancy cannot be resolved to a definitional difference rather than a genuine change. Three plausible definitions were tested and none reproduces 41–44%, which makes a definitional explanation less likely but does not rule it out. The gap comparison is descriptive: restarts and first starts have near-identical gap distributions, so gap length does not discriminate between them, and the friction reading rests on the absolute level (three quarters of restarts within a week) rather than on a contrast. `module_number` is detected from message text and its recall is untested. The finding cannot say whether the missing persistent-memory layer is the cause; it can say the behaviour does not look like re-entry after absence.

**status** — answered, with the premise corrected. The friction-versus-re-engagement question is settled on the available evidence; the 41–44% figure it was built on is not reproduced.

---

## TMP-RQ-05

**question_id** — Q-020

**question** — Can Day-1 / Week-1 behaviour reliably predict whether someone becomes a power user?

**finding** — Week-1 behaviour ranks teachers well (AUC 0.913) but catches only two thirds of eventual power users at a prevalence-matched threshold, and the unexplained Week-7 kappa dip does not reproduce in the current data.

**value** — Population 6,206 teachers, 1,008 power users (16.2%). Univariate AUC: week-one message count 0.847, week-one session count 0.845, week-one days active 0.824, day-one message count 0.725, day-one session count 0.702, first session length 0.656, selected a course in week one 0.643, asked a question in week one 0.573, average week-one interaction ratio 0.505.

Day-1 model (message and session counts) AUC 0.771. Week-1 model (all nine features) AUC 0.913, kappa 0.603 at the prevalence-matched threshold, sensitivity 66.8%, specificity 93.6%.

Cumulative-window models built from session data: week 1 AUC 0.895 / kappa 0.576; week 2 0.914 / 0.620; week 4 0.936 / 0.668; week 6 0.944 / 0.688; **week 7 0.945 / 0.692**; week 8 0.946 / 0.694; week 10 0.952 / 0.699; week 12 0.956 / 0.720. The series is monotonic. There is no week-7 dip.

**method** — Dataset `data/nigeria/contacts_data.csv` for the week-one feature block, `data/nigeria/session_data.csv` for the cumulative windows. Unit of analysis: **teacher**. Outcome is `cluster_label == "Power users"` from the persisted full-history clustering. Logistic regression, fitted and evaluated in-sample. AUC computed from the Mann–Whitney rank statistic. Kappa computed at the threshold that reproduces the observed power-user prevalence, so sensitivity and specificity are comparable across windows. Cumulative-window features: session count, message count, distinct active days, mean session length, mean interaction ratio, all restricted to sessions in the teacher's own weeks 1 through *w*.

**origin** — registry, Q-020

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now.R`, section Q-020. Data: `data/nigeria/contacts_data.csv`, `data/nigeria/session_data.csv`.

**caveats** — Models are fitted and evaluated on the same data, so every AUC here is optimistic; no hold-out or cross-validation was run, and the figures are upper bounds. The outcome is a cluster label derived from full-history behaviour that includes the week-1 features themselves, so the exercise partly predicts a variable using its own inputs — this is inherent to the question as the registry poses it, but it inflates discrimination and the finding should not be read as out-of-sample predictive accuracy. Values are lower than Briefing #3's May 2026 figures (Day-1 AUC 0.852, Week-1 0.945) on a different population (n = 4,851, Pilot capped at 16 weeks) and a different, larger feature set; the two are not directly comparable, and the earlier model-fitting code is lost, so the gap cannot be attributed. The week-7 result is a non-reproduction on a reconstructed model, not a refutation of the original: the original model is not recoverable, so the honest statement is that the dip does not appear when the series is rebuilt, and there is no longer a documented anomaly to investigate. The `avg_interaction_ratio_week_one` odds ratio of 132 in the multivariate model reflects a variable bounded on [0,1] and is not a magnitude claim.

**status** — answered. Both halves — can it predict, and what about the week-7 dip — are addressed.

---

## TMP-RQ-06

**question_id** — Q-021

**question** — Does limiting clustering to the first 2 or 4 weeks reproduce the full-history user typology?

**finding** — Early-window clustering agrees with the full-history typology on about 90% of teachers but identifies fewer than half of eventual power users, and widening the window from one week to four raises precision (74.0% to 86.5%) while lowering recall (51.4% to 43.1%).

**value** — Week-1 window: 89.2% raw agreement, kappa 0.546; 700 teachers flagged as power against 1,008 in the full-history solution; sensitivity 51.4%, precision 74.0%. Week-1–2 window: 90.1% agreement, kappa 0.562; 582 flagged; sensitivity 48.4%, precision 83.8%. Week-1–4 window: 89.7% agreement, kappa 0.523; 502 flagged; sensitivity 43.1%, precision 86.5%. All three on the full n = 6,206.

**method** — Dataset `data/nigeria/session_data.csv` for early-window features, `data/nigeria/contacts_data.csv` for the full-history label. Unit of analysis: **teacher**. For each window (weeks 1, 1–2, 1–4 of the teacher's own tenure) seven features were aggregated — session count, message count, inbound message count, distinct active days, mean session length, mean messages per session, mean interaction ratio — z-scored, then k-means with k = 2, 50 random starts, seed 42. The higher-message-volume centroid is labelled the power cluster. Cross-tabulated against `cluster_label`.

**origin** — registry, Q-021

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now.R`, section Q-021. Data: `data/nigeria/session_data.csv`, `data/nigeria/contacts_data.csv`.

**caveats** — The feature set is a definitional choice and not the one Briefing #3 used. Briefing #3 clustered on 35 z-scored features with Pilot capped at 16 weeks; that recipe is not recoverable (its computation survives only as hardcoded chart literals, manifest C-60 to C-64), so seven features available at session grain were substituted. A richer early feature set would plausibly raise agreement, and these figures should be read as a floor. Agreement is not monotonic in window width — kappa peaks at two weeks (0.562) and falls at four (0.523) — which is a real property of the trade-off between precision and recall as more teachers accumulate volume, not an error, but it means "longer window is better" is false as stated. The comparison is not independent: the full-history clustering was fitted on data that includes the early window, so agreement is inflated relative to a genuine out-of-sample test. Cluster-label assignment by centroid volume is deterministic here but would need re-checking if the recipe changed.

**status** — answered. The registry asks whether the typology is reproduced early; it is, at about 90% agreement, with the recall cost quantified.

---

## TMP-RQ-07

**question_id** — Q-022

**question** — What is the optimal number of inactivity days before sending a reminder?

**finding** — There is no optimal gap: within the daily automated reminder campaign, response rate falls only from 18.6% at gaps under three days to 10.8% at 45–60 days, a spread of 7.8 percentage points across a two-month range.

**value** — 6,951 reminder-started sessions reaching 4,285 distinct teachers; overall response rate 24.2%. 5,928 of these (85.3%) were sent in the 15:00 hour as part of a daily automated campaign running at roughly 88–92 sends per day.

Within the campaign (n = 5,928, response rate 12.2%), by inactivity gap at the moment of send: under 3 days 18.6% (n = 161), 3–7 days 12.7% (n = 2,246), 7–14 days 13.0% (n = 223), 14–21 days 11.8% (n = 238), 21–30 days 12.1% (n = 290), 30–45 days 12.6% (n = 964), 45–60 days 10.8% (n = 1,782), 60–90 days 9.1% (n = 22).

The naive figures across all reminders, which the registry's framing invites, are far steeper and misleading: under 1 day 78.7%, 1–3 days 66.7%, 3–7 days 17.6%, 7–14 days 37.4%, 14–30 days 21.3%, 30–60 days 12.5%.

**method** — Datasets `data/nigeria/session_data.csv` and `data/nigeria/clean_message_data.csv`. Unit of analysis: **reminder-started session**. A reminder session is one where `started_with_reminder` is TRUE; response is defined as at least one inbound message in that session (`in_msgs_per_session > 0`). Gap is `time_since_prev_session` converted to days. The send hour was recovered by joining the first message of each session, ordered by `time_corrected`, from the message data on `contact_id` × `session_id` — 56,950 of 56,950 sessions matched. The campaign subset is defined as sends in the 15:00 hour.

**origin** — registry, Q-022

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now.R` section Q-022, plus the campaign-restricted rerun documented in the same section's method. Data: `data/nigeria/session_data.csv`, `data/nigeria/clean_message_data.csv`.

**caveats** — The restriction to the 15:00 campaign is a definitional choice, and it is the one that makes the question answerable. Outside that hour, reminder-flagged sessions show a 92–96% response rate, which is not credible as reminder performance and indicates the `started_with_reminder` flag is also catching bot messages sent inside a live conversation. Pooling those with the campaign produces the steep naive gradient above, which is a selection artefact: short-gap "reminders" are disproportionately in-conversation messages to already-active teachers. The campaign subset is the clean comparison, and it shows almost no gradient. Gap bins are very unevenly filled — 3–7 days and 45–60 days hold 68% of campaign sends between them — so the middle bins rest on 200 to 300 observations each and their differences are within sampling noise. This is correlational: teachers with long gaps differ from teachers with short gaps in ways the reminder did not cause, and the registry's own Q-070 records that a randomised holdout is what would settle causal uplift. No inferential test was run; all figures are descriptive.

**status** — answered, in the negative. The question presupposes an optimum and the data does not support one, which is a more useful result for the product team than a spurious best-gap number.

---

## TMP-RQ-08

**question_id** — Q-023

**question** — Does reminder effectiveness differ by user type (power vs occasional)?

**finding** — Power users respond to campaign reminders at 14.6% against occasional users' 10.8% — a 3.8-point gap, one quarter the size the naive comparison suggests — and the gap widens with the length of the inactivity gap, reaching 22.5% against 10.2% at 45–60 days.

**value** — Within the 15:00 campaign (n = 5,928): power users 2,251 reminders to 880 teachers, 14.6% response, median 6 messages when they respond; occasional users 3,677 reminders to 3,313 teachers, 10.8% response, median 5 messages. By cohort: Pilot 13.5%, Scale-up 11.6%.

By gap and cluster within the campaign (power / occasional): under 3 days 18.3% / 19.3%; 3–7 days 13.4% / 10.8%; 7–14 days 14.0% / 12.4%; 14–21 days 16.7% / 9.6%; 21–30 days 14.6% / 11.1%; 30–45 days 21.5% / 11.1%; 45–60 days 22.5% / 10.2%.

Across all reminders including the non-campaign ones, the apparent gap is 31.7% against 18.8% — a 12.9-point difference that is largely composition, not effectiveness.

Depth of response, all reminders: among reminder sessions that got a reply, 70.0% of power-user sessions reached six or more messages against 54.2% of occasional-user sessions. Module progression is the most common session type among answered reminders (591 of 1,681).

**method** — As TMP-RQ-07. Unit of analysis: **reminder-started session**, disaggregated by the teacher-level `cluster_label` joined onto each session.

**origin** — registry, Q-023

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now.R`, section Q-023. Data: `data/nigeria/session_data.csv`, `data/nigeria/clean_message_data.csv`.

**caveats** — Same instrument problem as TMP-RQ-07: the `started_with_reminder` flag over-captures in-conversation bot messages, and power users receive proportionally more of those, which is precisely what inflates the naive 31.7% against 18.8% contrast. The campaign-restricted figures are the defensible ones. The gap-by-cluster cells are thin — the 45–60 day power-user cell holds 89 reminders — so the widening pattern is suggestive rather than established, and no significance test was run. Cluster membership is itself defined by cumulative engagement, so "power users respond more" is partly definitional: responding to reminders contributes to the volume that made them power users. The finding cannot distinguish a reminder that worked from a return that would have happened anyway.

**status** — partially answered. The direction and magnitude of the difference are established on the clean subset; the mechanism, and whether the difference reflects reminder effectiveness rather than user composition, is not.

---

## TMP-RQ-09

**question_id** — Q-024

**question** — What time of day and day of week is optimal for sending reminders?

**finding** — The reminder question cannot be answered because 85.3% of reminders go out in a single hour, but the demand-side answer is clear: teacher-initiated sessions peak at 10:00 (3,922 starts) with a second peak at 20:00 (2,479), and run 2.2 times higher on Tuesdays (7,532) than Saturdays (3,495).

**value** — Reminder sends by hour: 15:00 holds 5,928 of 6,951 sends (85.3%); every other hour holds between 3 and 126. Response rate at 15:00 is 12.2%; at every other hour band it ranges from 81.6% to 100.0% on 45 to 244 observations. Those near-perfect rates are an artefact, not a timing effect (see caveats).

Reminder sends by weekday, which does vary: Thursday 29.9% response (n = 1,008), Tuesday 28.0% (902), Monday 26.7% (1,052), Wednesday 26.5% (889), Friday 22.1% (971), Sunday 19.0% (1,112), Saturday 18.1% (1,017).

Teacher-initiated session starts by hour, n = 39,853: 00:00 293, rising through 08:00 2,948, 09:00 3,599, **10:00 3,922** (peak), 11:00 3,062, dipping to 13:00 1,718, recovering through 19:00 2,279, **20:00 2,479**, 21:00 2,121, falling to 23:00 581. By weekday: Tuesday 7,532, Monday 7,463, Wednesday 6,527, Thursday 6,304, Friday 4,934, Sunday 3,598, Saturday 3,495.

The morning peak is a weekday phenomenon. On Mondays, 10:00 draws 934 session starts against 433 at 20:00; on Sundays, 10:00 draws 175 against 320 at 20:00.

Calibration: incoming message volume by hour peaks at 10:00 (22,435) and 20:00 (13,290), reproducing the 10–11am and 7–8pm peaks reported in data note 2025-10-20 and in the Commissioner report (manifest C-08, C-105).

**method** — Dataset `data/nigeria/clean_message_data.csv` (524,306 messages), read directly rather than from dashboard aggregates, as the registry requires. Unit of analysis: **session**, keyed by its first message. For each `contact_id` × `session_id`, messages were ordered by `time_corrected` and the first message's `hour_num` and `weekday` taken as the session's send or start time. Joined to `data/nigeria/session_data.csv` for `started_with_reminder`, response and `cluster_label`; 56,950 of 56,950 sessions matched. `hour_num` is Lagos-corrected in the pipeline.

**origin** — registry, Q-024

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now_c.R`, section Q-024. Data: `data/nigeria/clean_message_data.csv`, `data/nigeria/session_data.csv`.

**caveats** — There is essentially no variation in reminder send hour to exploit. The 15:00 concentration is a daily automated campaign at roughly 88–92 sends per day, and 5,203 of its 5,928 sessions (87.8%) classify as unanswered bot outreach. The 1,023 reminders sent at other hours behave completely differently — 92% to 96% response — because they are predominantly bot messages inside a live conversation rather than dormancy reminders, so comparing hours compares two different mechanisms. Any statement that "18:00 outperforms 15:00 by 85 points" would be false. The weekday comparison is cleaner, since the campaign runs daily and weekday is therefore roughly balanced within it, and the Thursday-versus-Saturday spread of 11.8 points is the one reminder-timing result this batch supports. The demand-side timing finding is descriptive and says when teachers are available, which is an inference about the best send window, not a measurement of one. The prior draft was pulled because dashboard figures did not verify; this run reproduces the published 10–11am and 7–8pm peaks directly from message data, which discharges that concern.

**status** — partially answered. The demand-side timing is established and the weekday comparison holds; the hour-of-day reminder question is unanswerable from current send behaviour and would need the campaign hour deliberately varied.

---

## TMP-RQ-10

**question_id** — Q-041

**question** — Are teachers coming to the bot to ask a question and then inspired to take a course, or starting with a course first?

**finding** — Teachers start with the course: only 12.1% of the 1,772 teachers who ever started a module asked a question first, and a quarter (24.9%) began a module in their very first session.

**value** — 1,772 teachers have at least one module-progression session. 441 (24.9%) reached it in their first session. Session immediately preceding the first module session, among the 1,331 who had one: General engagement 438 (32.9%), User onboarding 341 (25.6%), Micro-session 199 (15.0%), unanswered bot outreach 162 (12.2%), Lesson/Content request 66 (5.0%), Question asking 46 (3.5%), Quick question 38 (2.9%), Session continuation 33 (2.5%), Technical support 8 (0.6%).

Any question session anywhere before the first module session: 215 of 1,772 (12.1%) on the narrow definition, 339 (19.1%) on the wide definition that counts lesson and content requests as questions.

By cohort: Pilot 18.6% narrow (n = 371), Scale-up 10.4% (n = 1,401). By cluster: power users 20.8% (n = 655), occasional users 7.1% (n = 1,117).

**method** — Dataset `data/nigeria/session_data.csv`. Unit of analysis: **teacher**. All sessions ordered within teacher by `session_start` and indexed; the first Module progression session located; the session type at the preceding index recorded; and all earlier sessions searched for a question type. Narrow definition of a question session: Question asking or Quick question. Wide definition adds Lesson/Content request.

**origin** — registry, Q-041

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now_b.R`, section Q-041. Data: `data/nigeria/session_data.csv`, `data/nigeria/contacts_data.csv`.

**caveats** — The narrow-versus-wide definitional choice moves the answer from 12.1% to 19.1%, and both are reported; the direction of the conclusion is unaffected because even the wide figure leaves four fifths of module-starters arriving without a prior question. The dominant preceding session type is General engagement at 32.9%, a category broad enough that some of it may be question-like — this is the same catch-all problem Q-009 tracks, and it is the main reason the true rate could be higher than 12.1%. Sequence is measured, not motivation: the finding says what came first, not that the course start was uninspired by anything. Teachers who asked questions and never started a module are outside the denominator by construction, so this cannot say whether question-asking predicts course-starting; it says only that among course-starters, few came via a question. The power-user rate of 20.8% against occasional users' 7.1% partly reflects that power users have more prior sessions of every kind.

**status** — answered.

---

## TMP-RQ-11

**question_id** — Q-044

**question** — What patterns do we see in teacher interactions by school calendar period (term start, exam weeks, holidays) — are interactions increasing, steady, or declining?

**finding** — Two deep troughs recur in the weekly series — teacher-initiated sessions fall to 36 in the week of 29 December 2025 and to 72 in the week of 20 July 2026, against a January peak of 2,681 — but no seasonal attribution is made, because Nigerian term dates could not be sourced.

**value** — Weekly teacher-initiated session starts, all Nigeria, selected points: 549 (week of 1 Sep 2025), 564 (10 Nov 2025), then a sustained fall to 159 (24 Nov), 101 (1 Dec), 78 (8 Dec), 53 (22 Dec), **36 (29 Dec)**; recovery to 660 (12 Jan 2026), **2,681 (19 Jan, the series peak)**, 1,186 (26 Jan), 819 (2 Feb). Through spring: 274 (9 Mar), 187 (16 Mar), 173 (6 Apr), 585 (18 May). Then 306 (6 Jul), 186 (13 Jul), **72 (20 Jul)**, 117 (27 Jul), 123 (3 Aug), 80 (10 Aug), 52 (24 Aug).

Monthly teacher-initiated sessions, all Nigeria: Aug 2025 761, Sep 1,975, Oct 1,734, Nov 1,414, **Dec 327**, Jan 2026 4,538, Feb 2,462, Mar 1,182, Apr 865, May 1,703, Jun 1,382, Jul 866, Aug 385.

Pilot cohort only, monthly, which removes the confound of scale-up intake: Aug 2025 761, Sep 1,975, Oct 1,734, Nov 1,414, **Dec 327**, Jan 2026 779, Feb 671, Mar 262, Apr 279, May 518, Jun 320, Jul 194, **Aug 88**.

**method** — Dataset `data/nigeria/session_data.csv`. Unit of analysis: **session**, aggregated to calendar week (Monday-starting) and calendar month, with distinct active teachers counted alongside. Teacher-initiated sessions (`start_direction == "Incoming"`) are reported as the demand measure in preference to total sessions, because total sessions are inflated by the daily bot outreach campaign from March 2026 onward. Reported for all Nigeria and for the Pilot cohort separately.

**origin** — registry, Q-044

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now_b.R`, section Q-044/Q-012. Data: `data/nigeria/session_data.csv`.

**caveats** — **The seasonal attribution is not made.** A web search for 2025/26 term dates for Borno, Yobe and Adamawa returned only aggregator sites reporting a federal second-term resumption of 12 January 2026, with the explicit qualification that federal dates do not bind states and that northern states set their own. No state circular was located. Guessing term boundaries and then finding troughs at them would manufacture the confirmation the question is asking for, so the finding is left descriptive. What can be said is that two troughs exist and that their timing — late December and mid-July to August — coincides with the periods when Nigerian schools are conventionally out. What cannot be said is that the school calendar caused them: the December trough also coincides with the pilot's natural attrition curve, and the July–August trough coincides with the end of the observation window, where the last weeks are truncated (the week of 31 Aug holds 9 sessions because data collection stops on 31 August). The January 2026 peak of 2,681 is scale-up intake, not a seasonal return; the Pilot-only series shows January at 779 against November's 1,414, so the Pilot cohort recovered to 55% of its pre-trough level, not above it. The behavioural data carries no geographic identifier (methodology §9), so even with term dates in hand the overlay could not be cut by state, and the three states' calendars may differ.

**status** — partially answered. The descriptive weekly and monthly pattern is established, including the two troughs and the asymmetric recovery. The calendar attribution the question asks for is not made and requires state term dates from the Nigeria country programme.

---

## TMP-RQ-12

**question_id** — Q-062

**question** — How do reach, engagement, retention and outcomes differ by gender — are we serving women teachers equitably?

**finding** — Among the 3,388 teachers who reported a gender, women and men are close on every measure — women 24.4% power users against men 22.8%, and 17.7% of women course-starters reach a quiz against 15.2% of men — but 44.5% of the population reports no gender at all, and non-reporting tracks disengagement so strongly that the comparison excludes exactly the teachers most at risk.

**value** — Reach: 3,444 of 6,206 teachers (55.5%) report a gender in the event schema — 1,851 female, 1,537 male, 50 other, 6 prefer not to say. Pilot 80.6% report, Scale-up 52.6%. Among reporters, women are 53.9% of Pilot (280 of 519) and 54.8% of Scale-up (1,571 of 2,869).

Engagement: median sessions 7 for women against 6 for men; median messages 62 against 58; mean messages 125.5 against 107.2; power-user share 24.4% against 22.8%. Within cohort — Pilot women median 14.5 sessions and 58.9% power, Pilot men 10.0 and 51.5%; Scale-up women 6.0 and 18.2%, Scale-up men 5.0 and 17.6%.

Retention: returned within the first week 49.9% of women against 47.4% of men; ever reactivated after a churn 53.9% against 52.2%; median churn count 1 for both.

Outcomes (event-schema funnel, teacher grain): women 1,029 of 1,851 start a course (55.6%), 182 of those starters reach a quiz (17.7%), 128 complete a module (12.4%), 30 complete a course (2.9%). Men 904 of 1,537 start (58.8%), 137 reach a quiz (15.2%), 89 complete a module (9.8%), 23 complete a course (2.5%).

The non-reporting group is the outlier: 1,001 teachers, 679 course-starters (67.8%), but only 44 reach a quiz (6.5% of starters) and 2 complete a course (0.3%). Gender reporting rates by segment: Pilot power users 93.2%, Scale-up power users 76.3%, Pilot occasional users 69.0%, Scale-up occasional users 49.2%.

Cross-check against the binary `female` flag: of 1,851 event-reported women, 1,822 (98.4%) carry `female = 1`; of 1,537 event-reported men, 1,497 (97.4%) carry `female = 0`. Disagreement is 2.0% overall, matching briefing note 4's reported ~2%.

**method** — Datasets `data/nigeria/event_schema.csv` and `data/nigeria/contacts_data.csv`. Unit of analysis: **teacher**. Gender assigned per teacher from the last `gender_reported` event value, per the routing briefing note 4 specifies (event-level gender, not the binary flag). Engagement and retention read from `contacts_data.csv`; the funnel built from teacher-level presence or absence of `course_start`, `quiz_interaction`/`quiz_question_feedback`, `module_complete` and `course_complete` events, with funnel stages conditioned on having started a course.

**origin** — registry, Q-062

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now_c.R`, section Q-062. Data: `data/nigeria/event_schema.csv`, `data/nigeria/contacts_data.csv`.

**caveats** — The finding is conditioned on reporting gender, and reporting is not random. It requires reaching a specific point in onboarding, and the reporting rate runs from 93.2% among Pilot power users to 49.2% among Scale-up occasional users. The non-reporting group's funnel — 6.5% of starters reaching a quiz against 17.7% and 15.2% — shows how different that excluded population is. Any statement about equity therefore covers the engaged 55.5%, and the 44.5% we cannot see are disproportionately the disengaged. This is Q-067's survivorship problem in a specific form and it is the dominant limitation on this row. The quiz stage carries defect **QI-2**: `quiz_interaction` and `quiz_question_feedback` conflate in-course quizzes with any quiz-shaped exchange, so "reach a quiz" is not a clean course-progression measure and the female–male difference of 2.5 points at that stage should not be relied on. **OB-2** applies directly — 303 rows (1.1%) carry an event type and contact but no session, message or value — which touches the gender-reported counts and inflates the reporting denominator slightly. The registry's premise that Scale-up reached 22% women against Pilot's 42% is not reproduced on event-level gender, where both cohorts sit near 54% women among reporters; the earlier figure came from the binary flag with its 58% missingness in Scale-up (manifest C-49), and the two measures are not comparable. Outcome measurement stops at course completion; the question's "outcomes" in the learning sense are Q-061 and are not answerable from usage data. No significance test was run on any of the male–female differences, all of which are small relative to the sample sizes involved.

**status** — partially answered. Reach, engagement, retention and the completion funnel are all disaggregated and the male–female differences are small and favour women slightly. The equity verdict is withheld because the measurement instrument excludes the disengaged.

---

## TMP-RQ-13

**question_id** — Q-012

**question** — Was the Week 16–17 usage decline structural or seasonal, and is the pattern now stabilising?

**finding** — Seasonal in its timing and structural in its level: Pilot weekly active teachers fell from 205 in mid-November 2025 to 29 in the week of 29 December, recovered to 139 by 19 January 2026 — 68% of the pre-decline level — and then resumed a decline to 30 by late August 2026.

**value** — Pilot weekly active teachers, calendar weeks: 176 (6 Oct 2025), 205 (10 Nov, local peak), 181 (17 Nov), 109 (24 Nov), 73 (1 Dec), 54 (8 Dec), 46 (15 Dec), 36 (22 Dec), **29 (29 Dec, trough)**, 46 (5 Jan 2026), 91 (12 Jan), **139 (19 Jan, rebound peak)**, 114 (26 Jan), 95 (2 Feb), 75 (9 Feb), 72 (16 Feb), 67 (23 Feb).

The rebound recovers to 67.8% of the 10 November level (139 of 205) and does not exceed it. Pilot monthly active teachers thereafter: Mar 2026 70, Apr 77, May 117, Jun 136, Jul 127, Aug 77.

By implementation week, which is how the original data note framed it, the decline is smeared rather than sharp — Pilot weekly actives fall 122 (week 13), 90 (14), 67 (15), 56 (16), 56 (17), 52 (18), 48 (19), then recover 79 (20), 112 (21), 109 (22) — because Pilot teachers joined across a nine-week window, so a single calendar event lands on different implementation weeks for different teachers. Pilot message-week 16 spans 3 December 2025 to 20 February 2026.

Both clusters declined, but not proportionally. Power-user weekly actives fell from 169 (week 11) to 45 (week 19), a 73.4% fall; occasional-user weekly actives fell from 13 to 3 over the same span. In absolute terms the decline is almost entirely a power-user phenomenon, because occasional users had already left.

**method** — Dataset `data/nigeria/session_data.csv`, filtered to `group == "Pilot"`. Unit of analysis: **teacher-week** (distinct active teachers per week), reported on two clocks — calendar week and the teacher's own `message_week` — because the original claim was framed on the second and the second obscures the pattern.

**origin** — registry, Q-012

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now_b.R`, section Q-044/Q-012. Data: `data/nigeria/session_data.csv`.

**caveats** — The seasonal reading rests on the same absent term dates as TMP-RQ-11 and is asserted no more strongly than the shape supports: the decline reversed, which a purely structural account does not predict, and it reversed in mid-January, which is when the federal second-term resumption fell. That coincidence is suggestive and is not evidence, because state term dates were not obtained. The structural reading rests on the recovery being incomplete and on the subsequent eleven-month trend, which is firmer. The registry's own framing — "both clusters declined proportionally" — is not reproduced: proportionally they did (73% and 77%), but the occasional-user series was already down to 13 teachers before the decline started, so the proportional statement is arithmetically true and substantively misleading. The reframing from implementation week to calendar week is a definitional choice and it is what makes the pattern legible; on the implementation-week clock the "Week 16–17 decline" is real but is an artefact of aggregating teachers whose week 16 falls anywhere from December to February. The August 2026 figures are truncated by the 31 August data cut. This finding also serves as the routine-anchoring signature test the methodology's §8a table specifies, and it was produced blind to any claim, so it retains the higher evidentiary class.

**status** — partially answered. The stabilising half of the question is answered — it did not stabilise, it recovered partially and resumed declining. The structural-versus-seasonal split is answered as "both", with the seasonal component's attribution left open pending term dates.

---

## TMP-RQ-14

**question_id** — Q-037

**question** — Are the quizzes the right length and difficulty? Do completion or drop-off patterns within quizzes suggest they are a barrier to progression?

**finding** — Not answerable as a quiz-design question: 63.1% of the 609 recorded quiz sittings contain exactly one question, 35.7% of quiz feedback events occur outside a module-progression session, and the QI-2 defect means the instrument cannot separate in-course quizzes from teachers self-marking their own material.

**value** — 1,105 `quiz_question_feedback` events across 274 teachers and 609 sittings. Outcomes: correct 745 (67.4%), not quite 195 (17.6%), almost 165 (14.9%).

Length: 384 of 609 sittings (63.1%) hold one question, 122 (20.0%) hold two, 50 (8.2%) three, 24 (3.9%) four; median 1, mean 1.81. Four sittings hold nine or more, including one of 41.

Difficulty by position: question 1 66.5% correct (n = 609), question 2 67.1% (225), question 3 73.8% (103), question 4 71.7% (53), question 5 72.4% (29), question 6 82.4% (17). Difficulty does not rise across a sitting; apparent success rises, which is survivorship among those still present.

Abandonment: restricted to sittings of two or more questions, a wrong answer is followed by the end of the sitting 31.4% of the time against 32.2% after a correct answer and 27.0% after a near miss. There is no wrong-answer abandonment signal.

Reach: 2,644 course starters, 400 teachers with any quiz interaction, 274 with recorded question-level feedback, 240 with a module completion.

Construct-validity exposure: of the 1,105 feedback events, 711 (64.3%) sit in a session the classifier called Module progression; 240 sit in General engagement, 97 in User onboarding, 38 in a Lesson/Content request, and 19 elsewhere — 394 events, 35.7%, outside course progression.

**method** — Dataset `data/nigeria/event_schema.csv`, event types `quiz_question_feedback` (1,105), `quiz_interaction` (2,651) and `quiz_content_generated` (592). Unit of analysis: **quiz sitting**, defined as a `contact_id` × `session_id` pair, with question-level and teacher-level restatements. Events ordered within sitting by `event_date` and indexed. Joined to `data/nigeria/session_data.csv` on `contact_id` × `session_id` to recover the classifier's session type.

**origin** — registry, Q-037

**provenance** — `ai_led_analysis/qual_quant_synthesis/registry/registry_now_c.R`, section Q-037. Data: `data/nigeria/event_schema.csv`, `data/nigeria/session_data.csv`.

**caveats** — **QI-2 applies directly and is the reason this row is not answerable.** The quiz detectors conflate in-course quiz completion with any quiz-shaped exchange, including teachers pasting external exam questions and having the bot mark them. The 35.7% of feedback events falling outside module-progression sessions is a lower bound on the contamination, not a measurement of it, since a self-marked exchange inside a module session would not be caught by that test. Every length and difficulty figure above is therefore computed over a mixture of two populations, and the mixture proportions are unknown.

Independently of QI-2, the instrument cannot see quiz length as designed. A median of one question per sitting is not credible as a description of the bot's quiz design and is far more likely to mean the detector fires on a subset of questions, or that session boundaries split a single quiz across sittings. Event-schema recall is unconfirmed (methodology §9), which is exactly the failure mode that would produce this. Until recall is measured, "63% of quizzes are one question long" cannot be distinguished from "we detect one question in 63% of quizzes".

The drop-off analysis is the one part that survives partially: within detected sittings there is no wrong-answer abandonment signal, and that null result is fairly robust to under-detection provided detection is not correlated with outcome. It is reported here as a negative, not as evidence the quizzes are well-calibrated.

The apparent relationship between accuracy and module completion is non-monotonic (59.0% of teachers scoring under 50% complete a module, 89.8% of those scoring 50–80%, 65.0% of those above 80%, n = 105 / 49 / 120) and should not be interpreted; with a median of one question per teacher the accuracy bands are largely noise.

**status** — not answerable. The manifest admitted Q-037 on the ground that the event schema now supplies quiz-level data. It supplies quiz-level *events*, but their construct validity is compromised (QI-2) and their recall is unmeasured, so neither the length question nor the difficulty question can be answered. Fixing QI-2 — adding a bucket for teacher-supplied assessment content, per the §18 phase-0 fix list — and measuring recall would make this answerable, and the row should be re-run once both are done.

---

## Cross-cutting notes for the register

**Instrument defects that materially limited answers.** QI-2 alone accounts for one `not answerable` (Q-037) and degrades one funnel stage in Q-062. The unmeasured event-schema recall is the binding constraint on Q-037 and a stated limit on Q-001. OB-2 touches Q-062's gender denominators at roughly 1%. OB-1 did not bear on this batch, since no analysis here disaggregates by materials tier.

**A defect not on the standing list.** The `started_with_reminder` flag in `session_data.csv` over-captures: 1,023 of 6,951 reminder-flagged sessions show a 92–96% response rate and are almost certainly bot messages sent inside a live conversation rather than dormancy reminders. This distorted Q-022, Q-023 and Q-024, and pooling them produces reminder response rates roughly double the real ones. It should be added to the standing `quant_limitation` list and raised with the pipeline.

**Questions whose answer turned on a definitional choice.** Q-007 (which session types count as "asking"; 33.5% narrow against 21.9% wide). Q-010 (what counts as a restart; three definitions tested, all within 16.7% to 28.6%, none reproducing the published 41–44%). Q-021 (seven features substituted for Briefing #3's lost 35-feature recipe). Q-022 and Q-023 (restricting to the 15:00 campaign, which reverses the apparent conclusion). Q-041 (narrow against wide question definition; 12.1% against 19.1%). Q-012 (calendar week against implementation week, which is what makes the pattern visible at all).

**Premises the data did not support.** Q-010's 41–44% Classroom restart rate is not reproduced on any of three definitions. Q-020's Week-7 kappa dip does not reproduce. Q-062's "Scale-up reached 22% women against Pilot's 42%" is not reproduced on event-level gender. Q-012's "both clusters declined proportionally" is arithmetically true and substantively misleading. In each case the original computation is lost, so the discrepancy cannot be attributed between a definitional difference and a real change.
