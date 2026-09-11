# Findings register — script-backed refresh

Phase 2, batch 1. Every manifest Section C item whose script status is **Script** (18) or **Partial** (4) — 22 items, not the 23 the manifest's Section D count implies. Section D records five Partial rows; Section C contains four (C-46, C-50, C-51, C-81). The discrepancy is a manifest arithmetic error, not a missing analysis.

All numbers computed 2026-09-03 against `data/nigeria/` refreshed 31 August 2026 and `data/nigeria/event_schema.csv` rebuilt 3 September 2026 (28,460 events, 4,445 contacts). Temporary `TMP-SB-nn` identifiers; final `QF-nnn` ids are assigned at consolidation.

Produced without reference to the qualitative claim set.

---

## TMP-SB-01 — event schema scale

- **finding** — The event schema holds 28,460 events for 4,445 distinct contacts, spanning 2025-08-15 to 2026-08-31.
- **current_value** — 28,460 events / 4,445 contacts of 6,206 in `contacts_data.csv` (71.6%); 305 events carry no `event_date`.
- **prior_value** — 27,170 events / 4,269 contacts, 2025-08-15 to 2026-07-09 (BN04, 27 Jul 2026).
- **change** — Up 1,290 events (4.7%) and 176 contacts (4.1%), with the window extended 53 days. Modest for a seven-week data extension, which is itself a finding: event-generating activity is thin in the most recent period.
- **origin** — refresh, C-67.
- **provenance** — `ai_led_analysis/event_schema/checks/briefing_disaggregation.R` §0; reads `data/nigeria/event_schema.csv`, `data/nigeria/contacts_data.csv`.
- **caveats** — OB-2 applies: 303 rows carry an event type and contact but no session, message or value, inflating onboarding counts by roughly 1%. Event-schema recall remains unconfirmed (methodology §9). All 4,445 event contacts join to `contacts_data`, so the join is clean; the 1,761 contacts with no events are unexplained.

## TMP-SB-02 — course-tag recall on milestone events

- **finding** — Course tags are complete on `course_start` but absent on 40% of `module_complete` and 36% of `course_complete` events.
- **current_value** — `course_start` 3,490/3,490 tagged (100%); `quiz_interaction` 2,236/2,651 (84.3%); `module_complete` 554/921 (60.2%); `course_complete` 56/87 (64.4%).
- **prior_value** — `course_start` full, `module_complete` 60%, `course_complete` 63% (BN04, Jul 2026).
- **change** — Essentially unchanged. The recall floor did not move despite the BF-2 backfill, which improved tag *precision* (196/196 agreement with message topic) without improving *coverage*.
- **origin** — refresh, C-68.
- **provenance** — `briefing_disaggregation.R` §1c; `data/nigeria/event_schema.csv`.
- **caveats** — This is a recall floor, not a recall estimate: untagged events may or may not belong to a nameable course. Every per-course figure in this register is therefore a lower bound.

## TMP-SB-03 — bot generation cutover

- **finding** — New-script onboarding events rose from 7 in April 2026 to 1,240 in May, a 177-fold jump across the inferred 1 May cutover.
- **current_value** — New onboarding markers (`class_size_reported`, `materials_tier_reported`, `learner_level_reported`): Mar 6 → Apr 7 → May 1,240 → Jun 2,075 → Jul 760 → Aug 298. Old markers (five 6q-script types): Mar 208 → Apr 148 → May 380 → Jun 541 → Jul 222 → Aug 85.
- **prior_value** — New 7 → 1,241 Apr–May; old 121 → 9 (BN04, Jul 2026).
- **change** — The new-script series reproduces to within one event. The old-script series does not reproduce at all. The published claim that old-script events collapsed from 121 to 9 across the cutover is contradicted: old-script events *rose* from 148 to 380 in the same months, and rose again to 541 in June. Checked on distinct contacts as well (Apr 50 → May 379) in case the published figure counted people rather than events; it does not reconcile on either reading. **I cannot reproduce the published old-script figure and do not know what it was computed from.**
- **origin** — refresh, C-69.
- **provenance** — `ai_led_analysis/event_schema/checks/briefing_charts.R` fig2 definition (lines 139–157), re-run standalone; `briefing_disaggregation.R` §3; `data/nigeria/event_schema.csv`.
- **caveats** — The 1 May 2026 cutover date is inferred, not confirmed with the development team — the script itself flags this. The two marker sets are fingerprints, not authoritative version stamps, so a question type shared between scripts would be misassigned. The bot cutover splits the behavioural series (methodology §9).

## TMP-SB-04 — population by bot-era exposure

- **finding** — 2,709 contacts (61%) were active only under the old bot, 1,131 only under the new, and 542 under both.
- **current_value** — 2,709 old-only / 1,131 new-only / 542 both, of 4,382 contacts with a dated event.
- **prior_value** — 2,788 old-only / 956 new-only / 463 both (BN04, Jul 2026).
- **change** — New-only up 175 (18%), both-eras up 79 (17%), old-only down 79. The old-only group falls slightly because seven further weeks of data moved some of its members into "both".
- **origin** — refresh, C-70.
- **provenance** — `ai_led_analysis/event_schema/checks/onboarding_generation_and_pathways.R` §C1; `data/nigeria/event_schema.csv`, `data/nigeria/contacts_data.csv`.
- **caveats** — Exposure is defined by activity date relative to the inferred 1 May cutover, not by which script a contact actually received. Contacts with no dated event are excluded.

## TMP-SB-05 — exposure-correct pathway uptake

- **finding** — Course-taking falls from 69% to 46% of contacts between bot eras while ad-hoc help rises from 29% to 45%.
- **current_value** — Old-bot only (n=2,709): course 69%, ad-hoc 29%, specific question 29%, Solve a Challenge 1%, toolkit 0%. New-bot exposed (n=1,673): course 46%, ad-hoc 45%, specific question 38%, Solve a Challenge 13%, toolkit 11%.
- **prior_value** — Course 69% → 46%, ad-hoc 30% → 46%, Solve a Challenge 1% → 15%, toolkit 13% (BN04, Jul 2026).
- **change** — The headline course/ad-hoc crossover reproduces exactly. Solve a Challenge uptake among the exposed falls from 15% to 13% and toolkit from 13% to 11%, both diluted by 175 new-only contacts who did not take those branches.
- **origin** — refresh, C-71.
- **provenance** — `onboarding_generation_and_pathways.R` §C2; `briefing_charts.R` fig1; `data/nigeria/event_schema.csv`.
- **caveats** — The 1% Solve-a-Challenge rate among old-bot-only contacts is a pre-cutover testing tail (21 of 233 users), not genuine old-bot availability. Cutover date inferred.

## TMP-SB-06 — course-agnostic funnel

- **finding** — Of 2,644 teachers who start a course, 400 (15.1%) reach a quiz, 240 complete a module and 55 complete a course — a 2.1% end-to-end completion rate.
- **current_value** — 2,644 starters → 400 quiz (15.1%) → 240 module complete (9.1%) → 55 course complete (2.1%).
- **prior_value** — 2,583 → 394 (15.3%) → 240 → 54 (BN04, Jul 2026).
- **change** — Almost static. 61 more starters, 6 more quiz-reachers, one more course completer over seven additional weeks of data. The funnel's shape is unchanged and the absolute completion count has effectively stopped growing.
- **origin** — refresh, C-72.
- **provenance** — `briefing_disaggregation.R` §1a; `briefing_charts.R` fig3; `data/nigeria/event_schema.csv`.
- **caveats** — QI-2 applies to the quiz stage: `quiz_interaction` conflates in-course quizzes with any quiz-shaped exchange, including teachers self-marking pasted-in external exam questions, so 400 is an over-count of genuine in-course quiz reach. Milestone counts are distinct contacts, so a teacher completing two courses counts once. Module and course completion are not nested by construction — see TMP-SB-22.

## TMP-SB-07 — per-course funnel

- **finding** — Classroom management attracts 2.4 times as many starters as Reading but converts them to a quiz at less than half the rate: 8.4% against 19.5%.
- **current_value** — Classroom mgmt 1,833 started / 154 quiz (8.4%) / 122 module complete / 4 course complete (0.2%). Reading 775 / 151 (19.5%) / 70 / 23 (3.0%). Maths 703 / 148 (21.1%) / 83 / 22 (3.1%). Wellbeing 179 / 20 (11.2%) / 1 / 1 (0.6%).
- **prior_value** — Classroom 1,800 / 153 / 8.5%; Reading 752 / 147 / 19.5%; Maths 681 / 147 / 21.6%; Wellbeing 169 / 19 / 11.2% (BN04, Jul 2026).
- **change** — Reproduces within a percentage point on every course. Growth over seven weeks is 33 Classroom starters, 23 Reading, 22 Maths, 10 Wellbeing.
- **origin** — refresh, C-73.
- **provenance** — `briefing_disaggregation.R` §1b; `ai_led_analysis/event_schema/checks/course_funnel.R`; `briefing_charts.R` fig4; `data/nigeria/event_schema.csv`.
- **caveats** — **A fifth course row now appears and is incoherent: "Active/inclusive" has 0 starters but 19 quiz interactions, giving an infinite quiz rate.** Either `course_start` detection misses the active/inclusive-learning course entirely, or the quiz tag is misassigning. This is a new defect not on the methodology §9 standing list and it should be diagnosed before any per-course figure is published. QI-2 applies to every quiz column. TMP-SB-02's recall floor applies: 40% of `module_complete` events are untagged and so appear in no course row.

## TMP-SB-08 — funnel by cohort, cluster and gender

- **finding** — Course completion among starters is 15 times higher for pilot than scale-up teachers (9.3% against 0.6%) and 72 times higher for power users than occasional users (7.2% against 0.1%).
- **current_value** — Cohort: Pilot 454 starters, 36.1% quiz, 9.3% complete; Scale-up 2,190 starters, 8.5% quiz, 0.6% complete. Cluster: Power users 746 starters, 36.5% quiz, 7.2% complete; Occasional users 1,898 starters, 4.2% quiz, 0.1% complete (one person). Gender: women 1,081 starters, 17.5% quiz, 3.1% complete; men/other 1,563 starters, 10.4% quiz, 1.4% complete.
- **prior_value** — Pilot 35.9% vs scale-up 8.5% quiz; power 37.8% vs occasional 4.4%; women 17.4% vs men 10.7% (BN04, Jul 2026).
- **change** — Every quiz rate reproduces within 1.3 points. Stable.
- **origin** — refresh, C-75.
- **provenance** — `briefing_disaggregation.R` §2 `funnel_by()`; `data/nigeria/event_schema.csv`, `data/nigeria/contacts_data.csv`.
- **caveats** — The cohort comparison has no tenure control — pilot teachers have had far longer to complete anything (C-76 addressed this in prose and is not in this batch). The cluster split is not independent of the outcome: cluster membership is derived from message and session volume, which is what completing a course produces. The gender denominator is the `female` binary flag, which is missing for a large share of scale-up contacts (see TMP-SB-16) and here collapses missing into "male/other". QI-2 applies to quiz rates.

## TMP-SB-09 — completer profile

- **finding** — The 55 course completers are 98% power users, 60% women and carry a median of 844 messages against 40 for everyone else — a 21-fold difference.
- **current_value** — 55 completers: 98.2% power users, 23.6% scale-up, 60.0% female, median 844 messages, median 30 sessions. Non-completers (n=6,151): 15.5% power users, 90.2% scale-up, 31.1% female, median 40 messages, median 5 sessions.
- **prior_value** — 54 completers, 57% women against 30%, 22% scale-up, median 844 messages against 39 (BN04, Jul 2026).
- **change** — One additional completer in seven weeks. The profile is otherwise unchanged, including the median message count to the message.
- **origin** — refresh, C-77.
- **provenance** — `briefing_disaggregation.R` §8c; `briefing_charts.R` fig5; `data/nigeria/event_schema.csv`, `data/nigeria/contacts_data.csv`.
- **caveats** — n=55 is a small denominator; the female share carries a margin of roughly ±13 points at 95% confidence. The `pct_female` figure uses `mean(female == 1, na.rm = TRUE)`, so it silently drops contacts with no gender flag — a substantial share of scale-up (TMP-SB-16). Cluster membership and completion are both volume-driven, so 98.2% power user is close to definitional.

## TMP-SB-10 — course-blind re-clustering validation

- **finding** — Re-clustering with every course-related feature removed still places 54 of 55 course completers (98.2%) in the high-engagement cluster.
- **current_value** — Course-blind k=2 selected. High cluster n=1,523 (mean 221 messages), low cluster n=4,683 (mean 37). Of 55 completers, 54 land in the high cluster. Completion rate inside the course-blind high cluster: 3.55%. Quiz-reach rate 20.9% in the high cluster against 1.8% in the low. Agreement with the production labels: 982 of 1,008 power users land high; 541 of 5,198 occasional users also land high.
- **prior_value** — 52 of 54 completers stay in the top cluster; 3.8% completion there (BN04, Jul 2026).
- **change** — Slightly stronger: 98.2% against 96.3%. Completion rate inside the high cluster falls from 3.8% to 3.55% because the high cluster grew faster than the completer count.
- **origin** — refresh, C-78.
- **provenance** — `ai_led_analysis/event_schema/checks/recluster_validation.R`; removes `ever_completed_quiz`, the three `*_modules` counts, `n_module_sessions`, `n_lesson_sessions`, `select_course`, `selected_course_week_one`, `select_question` and everything matching `_start`.
- **caveats** — The test rules out circularity from course features, not from volume. Both the clustering and completion are driven by message volume, so 98.2% agreement is evidence that completers are heavy users, not that the typology has independent content. 541 occasional users reclassify as high-engagement, so the two solutions are not interchangeable.

## TMP-SB-11 — completion concentration

- **finding** — 5.4% of the 1,008 power users complete any course, and completion is concentrated in Reading (23) and Maths (22) rather than the most-started course.
- **current_value** — 1,008 power users, 54 of whom complete any course (5.4%). By course: Reading 23, Maths 22, Classroom mgmt 4, Wellbeing 1. Five people finished both Reading and Maths; seven finished more than one course.
- **prior_value** — 5.8% of 924 power users; 23 Reading, 22 Maths, 4 Classroom, 5 both (BN04, Jul 2026).
- **change** — Per-course completer counts are identical. The rate falls from 5.8% to 5.4% purely because the power-user denominator grew by 84 while completions grew by zero among them. Not one of the 84 new power users completed a course.
- **origin** — refresh, C-79.
- **provenance** — `briefing_disaggregation.R` §8a/8b/8d; `data/nigeria/event_schema.csv`, `data/nigeria/contacts_data.csv`.
- **caveats** — n=54 across four courses; the Wellbeing and Classroom cells are too small to compare. Only tagged `course_complete` events appear here, and 36% are untagged (TMP-SB-02), so the per-course split covers 56 of 87 completion events. Power-user labels come from the current clustering run and are not stable across data refreshes.

## TMP-SB-12 — onboarding reach and bypassers (partial)

- **finding** — 3,857 contacts (86.8% of the 4,445 in the schema) answer at least one onboarding question, and 537 of 2,644 course starters (20.3%) answered none.
- **current_value** — 3,857 of 4,445 answer ≥1 (86.8%); 537 of 2,644 starters answered none (20.3%). Depth distribution: 264 answered one question, 1,237 answered five (the mode), 192 answered all nine.
- **prior_value** — 3,665 of 4,269 (86%); 552 of 2,583 starters (21%) answered none (BN04, Jul 2026).
- **change** — Both reproduce. Reach up 0.8 points, bypass rate down 0.7 points.
- **origin** — refresh, C-81 (Partial).
- **provenance** — `briefing_disaggregation.R` §7a/7c; `data/nigeria/event_schema.csv`.
- **caveats** — **Partial item.** The script produces only the two counts above. The published breakdown of bypassers by cohort, by date and by completion outcome has no surviving code and is not reproduced here; that portion belongs to the prose-reconstruction batch. The counts above do correspond to the published counts — the divergence in this item is coverage, not value. OB-2 applies: 303 valueless onboarding rows inflate the reach figure by roughly a percent.

## TMP-SB-13 — onboarding depth, naive versus generation-aware

- **finding** — Measured naively against nine questions, power users appear to answer 1.17 more onboarding questions than occasional users; corrected for which script they received, the gap survives under the old bot (82.9% against 70.7%) but disappears under the new one (72.7% against 72.1%).
- **current_value** — Naive: power users 5.37 of 9, occasional 4.20. Generation-aware completeness: old 6q script — power 0.829, occasional 0.707 (n=351 / 1,582); new 5q script — power 0.727, occasional 0.721 (n=238 / 1,071). Generation distribution: old 1,933 (50.1%), new 1,309 (33.9%), both 462 (12.0%), ambiguous 153 (4.0%).
- **prior_value** — Naive 5.45 vs 4.29; old script 83% vs 71%; new script 72% vs 76% (BN04, Jul 2026).
- **change** — The naive and old-script figures reproduce within 0.1. **The new-script comparison flips sign.** Published, occasional users completed *more* of the new script than power users (76% against 72%); now they complete marginally *less* (72.1% against 72.7%). The published gap of 4 points in favour of occasional users has become a gap of 0.6 points the other way. Either reading supports the same conclusion — that the new script erases the depth gap — but the direction of the residual is not stable and should not be reported as a finding.
- **origin** — refresh, C-82.
- **provenance** — `onboarding_generation_and_pathways.R` §A1/A3/A4; `data/nigeria/event_schema.csv`, `data/nigeria/contacts_data.csv`.
- **caveats** — Generation assignment is fingerprinted from which question types a contact answered, so contacts answering only shared questions are "ambiguous" (4%) and the 462 "both" contacts are excluded from the A3 comparison entirely — a fifth of the old-script cohort. OB-1 applies: `materials_tier_reported` is one of the three new-script markers and is under-counted, which mechanically depresses new-script completeness. That defect plausibly explains part of the sign flip and is a reason to distrust the new-script comparison rather than to reconcile it.

## TMP-SB-14 — onboarding answer distributions

- **finding** — 70.2% of teachers report very limited or few materials, 78.7% report classes that are mixed-level or need extra help, the modal class size is 50, and classroom management is the top-reported challenge at 18.0%.
- **current_value** — Materials tier: very_limited 613 (39.8%), few_materials 468 (30.4%), many_materials 198 (12.9%), some_teaching_aids 123 (8.0%), NA 138 (9.0%). Learner level: needs_extra_help 672 (47.9%), mixed_levels 433 (30.8%), mostly_following 166 (11.8%), mostly_advanced 81 (5.8%). Class size: modal value 50 (273 reports, 15.5%), then 40 (115), 45 (70); 32.3% null. Main challenge: Classroom management 388 (18.0%), Language barriers 168 (7.8%), Student engagement 167 (7.8%). Gender: female 1,851 (50.3%), male 1,537 (41.8%).
- **prior_value** — 70% limited/few materials, 79% mixed-level learners, modal class size 50, classroom management 18% (BN04, Jul 2026).
- **change** — All four reproduce to within half a point.
- **origin** — refresh, C-83.
- **provenance** — `briefing_disaggregation.R` §6; `data/nigeria/event_schema.csv`.
- **caveats** — **OB-1 applies directly and materially.** `some_teaching_aids` is the bot's own button label but the resolution prompt treats it as an ambiguous fragment; 103 identical inputs split 64 resolved / 39 null, the only inconsistent hash of 355 in the cache. The 8.0% `some_teaching_aids` share is therefore an under-count and the 9.0% null share an over-count, both by an unknown but bounded amount. Since the headline 70.2% is the sum of the two tiers *below* `some_teaching_aids`, it is inflated by whatever share of the nulls belongs in that middle tier. Materials tier is a segmentation variable, so any disaggregation by it inherits this. Free-text fields (`class_size_reported`, `grade_level_reported`, `main_challenge_reported`) carry 32–35% nulls and heavy near-duplicate variants — "Textbooks 📚", "Text books", "Textbooks", "Text book", "Textbook" are five separate rows in the materials distribution. The 18.0% classroom-management figure is a share of *all* challenge rows including nulls and non-answers ("More details", "Quick Steps"), so it under-states the share of substantive answers.

## TMP-SB-15 — gender reliability cross-check

- **finding** — 3,444 contacts report a gender, none report two different ones, and 2.0% disagree with the pipeline's binary flag.
- **current_value** — 3,444 contacts with ≥1 gender value; 0 with more than one distinct value. Cross-tab against the `female` flag: 1,822 female/female, 1,497 male/male, 29 female-reported but flagged male-or-other, 40 male-reported but flagged female — 69 disagreements of 3,388 binary cases (2.0%). 56 contacts report "other" (50) or "prefer not to say" (6).
- **prior_value** — 3,246 report a gender, zero conflicts, roughly 2% disagreement, 53 "other"/"prefer not to say" (BN04, Jul 2026).
- **change** — 198 more contacts reporting; the zero-conflict result and the 2% disagreement rate both hold exactly.
- **origin** — refresh, C-84.
- **provenance** — `briefing_disaggregation.R` §5a/5b; `data/nigeria/event_schema.csv`, `data/nigeria/contacts_data.csv`.
- **caveats** — The `female` flag collapses "male", "other" and "not reported" into one category, so the 40 male-reported/female-flagged cases are unambiguous disagreements but the 29 the other way are not fully diagnostic. Zero conflicts is a strong result but the schema records a distinct value per contact per event, so a contact who corrected their answer within one event would not register.

---

## Briefing note 01 items

## TMP-SB-16 — population and cluster split by cohort

- **finding** — 6,206 Nigeria contacts split 645 pilot and 5,561 scale-up; 47.9% of pilot teachers are power users against 12.6% of scale-up.
- **current_value** — Pilot 645 (309 power, 336 occasional — 47.9% power). Scale-up 5,561 (699 power, 4,862 occasional — 12.6% power). Missing gender: 19.5% pilot, 47.6% scale-up.
- **prior_value** — Roughly 4,560 users, pilot 645 / scale-up 3,914, power 36% pilot against 1% scale-up (BN01, 3 Mar 2026). Missing gender in scale-up 58% (C-49, same note).
- **change** — **The scale-up power-user rate has moved from 1% to 12.6%, a twelve-fold increase, and the pilot rate from 36% to 47.9%.** The pilot population is unchanged at 645, so the pilot movement is entirely reclassification: teachers who were occasional in March have accumulated enough volume to cross the cluster boundary. Scale-up has also grown by 1,647 contacts. This figure independently reproduces the 47.9% / 12.6% pair the registry recorded on 2026-08-31 (manifest C-95), which is reassuring for the clustering but means every published statement of the cohort power-user gap is now wrong by an order of magnitude. Scale-up missing-gender falls from 58% to 47.6%.
- **origin** — refresh, C-43 context for C-44/C-45 (C-43 itself is a prose item and is not claimed here), C-49.
- **provenance** — `analysis/briefing_notes/briefing_note_1.R` lines 71–101, re-run with `data/nigeria/clean_message_data.csv` (524,306 rows, columns `contact_id, group, cluster, message_day, message_week, time_corrected, female, male`) and `data/nigeria/contacts_data.csv`.
- **caveats** — Cluster labels are recomputed at every pipeline run and are not stable across refreshes; that instability is the finding here, not a nuisance. The published 36%/1% pair and the current 47.9%/12.6% pair are not comparable as a time series — they are two different clusterings of two different populations. Gender is a binary flag with no "unknown" level, so "missing" here means neither `female` nor `male` was ever set.

## TMP-SB-17 — distribution of last active point by cohort and cluster

- **finding** — Pilot occasional users have a median last-active week of 3; pilot power users, 39 — a thirteen-fold spread within the same cohort.
- **current_value** — Last active *week* (what the script plots): Pilot occasional median 3 / mean 11.8 / 39.9% never past week 1 (n=336); Pilot power median 39 / mean 32.9 / 0.3% (n=309); Scale-up occasional median 8 / mean 8.8 / 10.3% (n=4,862); Scale-up power median 24 / mean 20.4 / 0.3% (n=699). Last active *day* (what the note describes): Pilot occasional median 18 / 29.5% never past day 1; Pilot power median 267; Scale-up occasional median 52 / 8.6%; Scale-up power median 164.
- **prior_value** — None as a number. BN01 Fig 1 is a distribution plot with no figure stated in the manifest entry.
- **change** — Not assessable as a value. The manifest's note that the script plots weeks while the text describes days is confirmed: the two give materially different pictures, and the day version is the one the note's prose refers to.
- **origin** — refresh, C-44.
- **provenance** — `briefing_note_1.R` lines 109–124; `data/nigeria/clean_message_data.csv`, `data/nigeria/contacts_data.csv`.
- **caveats** — `message_day` and `message_week` are indexed from each contact's own first message, so "last active week 39" means 39 weeks of tenure, not calendar week 39. Right-censored: contacts still active on 31 August 2026 are indistinguishable from those who stopped that day. Cluster labels unstable across refreshes (TMP-SB-16).

## TMP-SB-18 — Day-1 churn by cohort and cluster

- **finding** — Day-1 churn is now 15.5% among pilot teachers and 7.5% among scale-up — the scale-up rate is less than a fifth of what was published, and the ordering between cohorts has reversed.
- **current_value** — Pilot 15.5% (100 of 645), Scale-up 7.5% (417 of 5,561). By stratum: Pilot occasional 29.5%, Pilot power 0.3%, Scale-up occasional 8.6%, Scale-up power 0.0%.
- **prior_value** — 26% pilot, 42% scale-up, against a Duolingo reference of roughly 45% (BN01, 3 Mar 2026).
- **change** — **The largest divergence in this batch.** Scale-up day-1 churn falls 34.5 points, from 42% to 7.5%; pilot falls 10.5 points. Scale-up went from churning at 1.6 times the pilot rate to churning at half of it. Two mechanisms are available and neither is verified: day-1 churn as defined here (`max(message_day) == 1`) can only fall as a contact accumulates history, so six months of additional data will mechanically reduce it; and the scale-up population has grown by 1,647 contacts whose composition is unknown. The size of the fall — from a figure benchmarked against Duolingo's 45% to one a sixth of that — is large enough that the metric's definition should be re-examined before it is used again. I am recording the number, not defending it.
- **origin** — refresh, C-45.
- **provenance** — `briefing_note_1.R` lines 128–157; `data/nigeria/clean_message_data.csv`.
- **caveats** — "Day 1" is the contact's own first message day, not a calendar day, and the measure is monotone decreasing in observation time, so it is not comparable across data vintages. The Duolingo 45% benchmark is a published external figure for a different product and retention definition and should not be read as a like-for-like comparison. Cluster labels unstable (TMP-SB-16).

## TMP-SB-19 — logistic regression on early return (partial)

- **finding** — The surviving regression script and the published table do not correspond, and the script's own coefficients have moved so far from the published ones that they cannot be treated as a refresh of the same model.
- **current_value** — Script as written (outcome `wk_2`, `time_of_day` retained, n=6,206): female OR 3.56 (p=8e-25), scale-up OR 73.58 (p=2e-103), day-one sessions OR 1.71 (p=2e-10), per calendar day OR 0.985 (p=1e-92), morning OR 2.99, evening OR 1.84, night OR 1.31 (p=0.24). Variant matching the note's stated specification (outcome `day_2`, `time_of_day` dropped, n=6,206): female OR 4.25, scale-up OR 93.09, day-one sessions OR 2.17, per calendar day OR 0.982.
- **prior_value** — Day-1 sessions OR 1.34, female 1.32, scale-up 9.09, per day 0.97 (BN01 Table 1, 3 Mar 2026).
- **change** — **These do not correspond and I am not reconciling them.** Every odds ratio has moved in the same direction — away from 1 — and the scale-up term has moved from 9.09 to 73.58 under the script's own specification, or 93.09 under the note's. The direction and significance of all four published terms survive; the magnitudes do not. Two known problems compound: the manifest already records that the script models week-2 return while the note reports day-2 and retains a `time_of_day` term the note says was dropped, and separately the underlying churn measure has shifted by 34 points (TMP-SB-18). A scale-up odds ratio of 73 on a binary outcome is implausibly large and, with an intercept of 1.2e134, indicates near-separation on the `start_date_only` term rather than a stable estimate. **This model should be refitted from a written specification, not refreshed.**
- **origin** — refresh, C-46 (Partial).
- **provenance** — `briefing_note_1.R` lines 160–166; `data/nigeria/clean_message_data.csv`, `data/nigeria/contacts_data.csv`.
- **caveats** — `start_date_only` enters as a raw Date coerced to a numeric day count, so its coefficient is per-day and the intercept is the fitted value at 1970-01-01 — hence the astronomical intercept. `female` is a binary flag with missingness treated as zero, so the female coefficient is confounded with the 47.6% scale-up missing-gender rate (TMP-SB-16). No interaction terms, no tenure control, and the outcome is right-censored. Both fits use all 6,206 contacts including those whose first message is days before the extract ends.

---

## Briefing note 02 items

## TMP-SB-20 — session classification volume (partial)

- **finding** — The pipeline now holds 56,950 classified sessions for 6,206 teachers, running to implementation week 55; under the published day-80 like-for-like cut the split is 7,645 pilot and 31,910 scale-up.
- **current_value** — All sessions: 56,950 (Pilot 14,444, Scale-up 42,506), 6,206 contacts, 2025-08-15 to 2026-08-31, weeks 1–55. With `message_day <= 80`: 39,555 total — Pilot 7,645, Scale-up 31,910. Type distribution: General engagement 30.2%, Bot outreach unanswered 27.0%, Micro-session 14.6%, Module progression 7.2%, Lesson/Content request 5.7%, Quick question 5.3%, User onboarding 5.0%, Question asking 2.5%. Substantive engagement 20.7%; deep engagement 17.0%; module sessions average 27.5 messages.
- **prior_value** — 32,681 sessions; pilot 7,638 (day-80 cut) / scale-up 21,004 (BN02, 13 Apr 2026).
- **change** — Total sessions up 74%. The pilot day-80 figure reproduces almost exactly (7,645 against 7,638, a 7-session difference in a partial item where the cut had to be reimplemented). The scale-up day-80 figure has grown 52%, from 21,004 to 31,910, consistent with 1,647 additional scale-up contacts reaching day 80.
- **origin** — refresh, C-50 (Partial).
- **provenance** — `analysis/briefing_notes/briefing_note_2.R` lines 39–77, re-run against `data/nigeria/session_data.csv` (pre-classified) rather than by calling `classify_all_sessions()` live.
- **caveats** — **Partial item, and the reimplementation is mine.** The surviving script has no day-80 cut; I applied `message_day <= 80`, which is my reading of "day-80 like-for-like" and may not be what BN02 did. The pilot figure landing within 7 sessions of the published one is weak evidence that it is the right reading, but it is not proof. The script also has a live bug — it assigns to `classified_full2` then references `classified_full` throughout — so it cannot have run as committed; whatever produced the published numbers is not this file. I used the pipeline's cached classification rather than reclassifying, so the classifier version differs from April's (v2.3 tightened Technical and Prayer and promoted Translation), and the type distribution is not comparable to any April figure.

## TMP-SB-21 — session type mix by cohort (partial)

- **finding** — Module progression is 13.1% of pilot sessions but 5.2% of scale-up sessions, while unanswered bot outreach is 19.0% of pilot and 29.7% of scale-up.
- **current_value** — Pilot (14,444 sessions): General engagement 30.7%, Bot outreach unanswered 19.0%, Micro-session 15.4%, Module progression 13.1%, Quick question 5.3%, Lesson/Content request 4.8%. Scale-up (42,506): General engagement 30.0%, Bot outreach unanswered 29.7%, Micro-session 14.3%, Lesson/Content request 6.0%, Quick question 5.3%, Module progression 5.2%. Power-users-only counts, which is what the script actually produces: General engagement 10,053, Bot outreach 5,567, Micro-session 4,658, Module progression 2,676.
- **prior_value** — None as a stated number. BN02 Fig 1 is a bubble chart of session type by week faceted by cohort; the manifest records no figure.
- **change** — Not assessable as a value. The divergence the manifest flags is confirmed: the script filters to power users and does not facet by cohort, so it cannot have produced the published figure.
- **origin** — refresh, C-51 (Partial).
- **provenance** — `briefing_note_2.R` lines 83–94; `data/nigeria/session_data.csv`.
- **caveats** — **Partial item.** I report both the script's own output (power users only, unfaceted) and the cohort facet the published figure shows, because they are different analyses. The cohort split is my composition, not the script's. Classifier version differs from April's (see TMP-SB-20). Unanswered bot outreach at 27% of all sessions is a classification of bot behaviour, not teacher behaviour, and inflates every session denominator in this table.

## TMP-SB-22 — demand versus supply content gap (orphan)

- **finding** — Student support draws 25.9% of teacher questions and no module content at all, while Reading absorbs 61.0% of module sessions against 7.8% of questions.
- **current_value** — Demand, of 1,841 subtyped question sessions: Student support 477 (25.9%), Subject knowledge 401 (21.8%), Classroom management 345 (18.7%), Curriculum/planning 290 (15.8%), Maths instruction 185 (10.0%), Reading instruction 143 (7.8%). Supply, of 4,032 tagged module sessions: Reading 2,460 (61.0%), Maths 855 (21.2%), Classroom management 717 (17.8%). Gap: Student support +25.9, Curriculum/planning +15.8, Classroom management +0.9, Maths −11.2, Reading −53.2.
- **prior_value** — none — computed but never published.
- **change** — Not applicable. New finding.
- **origin** — refresh, C-58 (orphan).
- **provenance** — `briefing_note_2.R` lines 168–219; `data/nigeria/session_data.csv`.
- **caveats** — The demand and supply denominators are not commensurable: demand is a share of question sessions, supply a share of module sessions, and there is no reason a well-designed course catalogue should match one to the other. A gap of +25.9 for Student support means only that no module is *tagged* to that topic, not that no module addresses it — the supply side has only three courses in its `case_when`, so Wellbeing and active/inclusive-learning modules are dropped entirely and the 61% Reading share is inflated by that omission. Subject knowledge, the second-largest demand category, has no course mapping and is silently dropped from the gap table. General questions are excluded by construction. This is a suggestive framing, not a measured shortfall, and the manifest's judgement that it was computed but not published looks sound.

## TMP-SB-23 — retention by first session type (orphan)

- **finding** — Only 4.0% of teachers are still active in the last three weeks of data, and first-session type separates that weakly: 6.7% for those who start with onboarding against 1.4% for micro-session starters.
- **current_value** — Of 6,206 contacts, active in the last 3 implementation weeks by first session type: User onboarding 6.7% (n=1,478), General engagement 4.1% (n=2,343), Technical support 4.0% (n=25), Lesson/Content request 3.3% (n=420), Module progression 2.9% (n=441), Question asking 2.4% (n=329), Micro-session 1.4% (n=787), Quick question 1.1% (n=186), Bot outreach unanswered 0.5% (n=188). Micro-session-only in first three sessions (n=59): 1.7% still active, 5.6 sessions total, against 4.0% and 9.2 for everyone else. Started a module in first three sessions (n=1,254): 3.3% still active and 17.1% reached a completion phrase, against 4.1% and 4.5% for those who did not.
- **prior_value** — none — computed but never published.
- **change** — Not applicable. New finding.
- **origin** — refresh, C-59 (orphan).
- **provenance** — `briefing_note_2.R` lines 252–322; `data/nigeria/session_data.csv`.
- **caveats** — `still_active` is defined against each contact's own implementation week, not calendar time — `last_week >= max(impl_week) - 2` compares a contact's tenure-week to the *dataset's* maximum tenure-week of 55. This is almost certainly a defect: it flags as "still active" only contacts who have been on the platform 53 or more weeks and were active at the end, which is why the overall rate is 4.0%. The figures below are therefore comparable to each other but do not measure retention in any ordinary sense. `completed_module` is a regex on session text ("completed|congratulations|you've finished"), an unvalidated proxy independent of the event schema's `module_complete` detector, and it disagrees with it — 17.1% of module-starters against a schema module-completion base of 240 contacts overall. Micro-session-only n=59 is too small to carry weight. The apparent finding that module-starters are *less* likely to be still active is an artefact of the tenure-week defect and should not be reported.

---

## Not attempted in this batch

Prose-only reconstructions (C-01 to C-43, C-47 to C-49, C-52 to C-57, C-60 to C-66, C-74, C-76, C-80, C-85 to C-105) and the three chart-only items (C-62, C-63, C-64) are out of scope here and belong to later batches.
