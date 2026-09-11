# Findings register — distilled drop reconstruction

*Phase 2, batch: distilled drops. Manifest Section C items C-85 to C-101 — seventeen signals across three drops. Executed 2026-09-03 against `data/nigeria/` refreshed 31 August 2026 and `data/nigeria/event_schema.csv` rebuilt 3 September 2026 (28,460 events, 4,445 contacts).*

**Identifiers.** `TMP-DR-nn`, provisional. Not `QF` ids; those are assigned at consolidation.

**Blinding.** No qualitative source was opened, grepped or referenced. `claim_tracker.md`, `source_currency.md`, `research/aprendia_qualitative_findings_2026-08.md`, `analysis/personas/`, `analysis/aprendia_learning_agenda_synthesis_2026-08.md` and the briefing note 5 draft were not read.

**What a drop is, and what that means for this batch.** Drops are one-page decision documents distilled from the briefing notes. Their signals restate findings computed elsewhere rather than computing new ones, and distillation rounds and simplifies. Six of the seventeen signals are discharged outright by refreshes already run today and are cited rather than recomputed. Where a drop's number does not reproduce, the drop is usually the wrong place to look for the fault: the source computation is lost, so the discrepancy cannot be attributed between distillation error, definitional drift and real change.

**Script.** `ai_led_analysis/qual_quant_synthesis/refresh/refresh_drops.R`. Reads `data/nigeria/contacts_data.csv`, `data/nigeria/session_data.csv`, `data/session_data_long.csv` (filtered `country == "nigeria"`) and `data/nigeria/event_schema.csv`.

**Summary.**

| Status | Count | Items |
|---|---|---|
| reconstructed | 4 | DR-01, DR-03, DR-04, DR-06 |
| partially reconstructed | 7 | DR-02, DR-05, DR-07, DR-09, DR-12, DR-14, DR-16 |
| superseded by refreshed source | 5 | DR-08, DR-10, DR-11, DR-13, DR-17 |
| not reconstructable | 1 | DR-15 |

---

## Drop 01 — retention and re-engagement (Pilot week 33; Scale-up week 14)

### TMP-DR-01

- **finding** — The pilot's published decline reproduces exactly on the implementation-week clock, and the cohort has since fallen a further two thirds.
- **source_drop** — `drop_01.md`, signals 1 and 2. Manifest C-85.
- **published_signal** — "25 weekly active users from a peak of ~210 average (weeks 1–15), base of 644 users (96% drop of total users)."
- **traces_to** — No briefing note. Drop 01 pre-dates all four briefing notes and cites only the questions registry (Q-001, Q-002). Not refreshed elsewhere today; the Pilot weekly series in `TMP-RQ-13` (Q-012) runs on calendar weeks and covers a different span.
- **status** — reconstructed.
- **current_value** — Pilot distinct active teachers at implementation week 33: **25**. Weeks 1–15 mean: 225.3; peak week 13: 274. Decline from the 15-week mean to week 33: 88.9%. Against the 645-teacher base: 96.1%. Current level, implementation week 55: **7** active teachers, 98.9% below the 15-week mean.
- **prior_value** — 25 weekly actives, ~210 peak average, 644 base, 88% decline, 96% of base.
- **change** — The week-33 figure reproduces to the teacher. The published 15-week mean of ~210 is 15 points below the 225.3 the current data gives, which is a rounding or a slightly different week window, not a material divergence. The base moves 644 to 645. Since then the pilot has fallen from 25 to 7.
- **inferred_spec** — "Weekly active users" read as distinct `contact_id` with at least one session in the implementation week. The drop does not state its clock; the impl-week reading reproduces the number and the calendar-week reading does not, which is the evidence for it.
- **provenance** — `refresh_drops.R` §C-85/C-86; `data/nigeria/session_data.csv`.
- **caveats** — The pilot cohort is closed, so historic weeks are stable and this is a genuine like-for-like reproduction, unusually for this batch. "Base of 644" counts registered teachers, not teachers who ever became active, so 96% is a share of registration, not of ever-active users — with 645 of 645 pilot contacts carrying at least one session the distinction happens not to bite here. Week 55 is truncated by the 31 August data cut.

### TMP-DR-02

- **finding** — The scale-up denominator reproduces and the numerator does not: 193 weekly active teachers of 4,103 registered at scale-up week 14, against a published 340 of 4,080.
- **source_drop** — `drop_01.md`, signal 3. Manifest C-86.
- **published_signal** — "8% retention from total registered users… ~340 weekly users from 4,080 total."
- **traces_to** — No briefing note; registry Q-002. Not refreshed elsewhere today.
- **status** — partially reconstructed.
- **current_value** — Scale-up week 14 (implementation week 35): 193 distinct active teachers against 4,103 cumulative registered — **4.7%**. Neighbouring weeks: week 13, 416 of 4,073 (10.2%); week 15, 216 of 4,131 (5.2%). Current, scale-up week 34: 58 of 5,561 (1.0%).
- **prior_value** — ~340 of 4,080, ~8%.
- **change** — The denominator lands within 0.6% of the published 4,080, which is strong evidence the cumulative-registration reading is right. The numerator does not: no single week in the window gives 340, and the three-week mean is 275.
- **inferred_spec** — Scale-up week *w* mapped to implementation week *w* + 21, on the ground that the first scale-up teacher appears at implementation week 22. Registered read as cumulative distinct contacts first active on or before that week; the alternative — a registration roster independent of activity — is not on disk.
- **provenance** — `refresh_drops.R` §C-85/C-86; `data/nigeria/session_data.csv`.
- **caveats** — The drop's own data note says its figures "reflect both cohorts together unless otherwise noted", so 340 may be a pooled pilot-plus-scale-up count while 4,080 is scale-up alone. That would be an internal inconsistency in the drop rather than a reconstruction failure, and it cannot be settled without the original script. Cumulative registration from first activity under-counts anyone registered and never active; the published 4,080 matching so closely suggests the drop used the same proxy.

### TMP-DR-03

- **finding** — The net user balance turned negative four weeks earlier than published, at implementation week 27, and the reactivation series reproduces almost exactly.
- **source_drop** — `drop_01.md`, précis and signal 3. Manifest C-87.
- **published_signal** — "By week 31 the cumulative net user balance turned negative… weekly reactivations have grown steadily from 67 to over 250 per week."
- **traces_to** — No briefing note; registry Q-002. Not refreshed elsewhere today.
- **status** — reconstructed.
- **current_value** — Weekly net balance (new + reactivations − churn events) first turns negative at implementation week 27 (−10), then runs −80, −319, −376, −385, −381, −388 through week 33. Reactivations: 67 (week 25), 96, 107, 138, 181, 230, 227, 247, **252 (week 33)**. Churn events over the same span rise 155 → 654. Across the full series, 6,144 of 6,206 teachers have churned at least once and 4,875 have reactivated at least once; 14,037 churn events against 8,040 reactivations.
- **prior_value** — Negative by week 31; reactivations 67 → 250+.
- **change** — The reactivation series reproduces to within one event at both ends, which is the closest reproduction in this batch. The turning point is four weeks earlier than published. Reading the published claim as "cumulative" rather than weekly does not rescue it: the cumulative balance stays positive throughout, so the drop's word "cumulative" does not describe the quantity that goes negative.
- **inferred_spec** — Churn and reactivation taken as the `churned` and `reactivated` flags in `data/session_data_long.csv` (14-day threshold, per the pipeline), counted as events per implementation week. New users counted as first session. 5,997 churn and 2,561 reactivation events carry no `impl_week` and are excluded from the weekly series but included in the totals.
- **provenance** — `refresh_drops.R` §C-87; `data/session_data_long.csv`, `data/nigeria/session_data.csv`.
- **caveats** — Churn events and churned teachers are different units and the balance mixes them with a headcount of new users, so "net user balance" is not a conserved quantity — a teacher can churn and reactivate repeatedly within the window. The 14-day threshold is the unsettled metric that put Q-002 out of scope on criterion 2 (manifest §B), so the whole row is sensitive to a definitional choice the team has not made. Week 50's churn spike of 742 is unexplained and looks instrumental rather than behavioural.

### TMP-DR-04

- **finding** — 3,369 scale-up teachers first appeared across implementation weeks 22 to 24, confirming the published intake volume.
- **source_drop** — `drop_01.md`, précis and signal 3. Manifest C-88.
- **published_signal** — "A major onboarding event in weeks 22–24 (the Scale-up) brought in over 3,000 new users, but was followed immediately by heavy churn that has not stopped."
- **traces_to** — No briefing note; registry Q-002. Not refreshed elsewhere today.
- **status** — reconstructed.
- **current_value** — First-session counts: week 22, 592; week 23, **2,165**; week 24, 612. Total 3,369. Weekly intake then falls to 248, 153, 86, 56 across weeks 25 to 28. Churn events over the same weeks rise 155, 230, 203, 274 and keep rising to 654 by week 33.
- **prior_value** — "over 3,000" across weeks 22–24.
- **change** — Reproduces. The "heavy churn that has not stopped" half also holds: churn exceeds reactivation in every week from 25 to 34.
- **inferred_spec** — "Onboarded" read as first session in the dataset, not as an onboarding event. The event-schema reading is not available for the earlier drop era and would give a different number.
- **provenance** — `refresh_drops.R` §C-88; `data/nigeria/session_data.csv`.
- **caveats** — First session is a proxy for onboarding. A teacher registered in week 22 whose first message lands in week 26 counts as week-26 intake here. There is no registration date on disk to check this against.

### TMP-DR-05

- **finding** — Repeat onboarding is real and substantially larger than published, but the published figure of 38 cannot be reproduced on either available definition.
- **source_drop** — `drop_01.md`, recommendations. Manifest C-89.
- **published_signal** — "38 users have taken onboarding 3 or more times."
- **traces_to** — No briefing note; supports the persistent-memory-layer recommendation. Not refreshed elsewhere today.
- **status** — partially reconstructed.
- **current_value** — Session-classifier reading: 66 teachers have three or more sessions classified `User onboarding`; 271 have two or more; 2,467 have at least one. Event-schema reading: 208 teachers answered an onboarding question in three or more distinct sessions, of 3,777 with any.
- **prior_value** — 38.
- **change** — Both readings exceed the published figure, by 1.7 times and 5.5 times respectively. The direction of the drop's argument — that the absence of a persistent memory layer lets teachers repeat onboarding — is corroborated and strengthened. The specific count is not reproduced.
- **inferred_spec** — Two specifications were tried because the drop states none. Neither is privileged; the session-classifier reading is closer to what was available when the drop was written (the event schema did not exist), and the event-schema reading is the more direct measure of actually answering onboarding questions again. **I did not construct a third specification to land on 38.**
- **provenance** — `refresh_drops.R` §C-89; `data/nigeria/session_data.csv`, `data/nigeria/event_schema.csv`.
- **caveats** — The population has grown from roughly 4,000 to 6,206 since the drop, so some of the gap is simply more teachers. Session type is LLM-assigned and inherits the classifier's uncertainty; the classifier version has also changed since the drop. **OB-2** applies to the event-schema reading: 303 rows carry an event type and contact but no session, message or value, and rows with no `session_id` are excluded here, which will under-count. Neither figure distinguishes a teacher who genuinely restarted onboarding from one whose single onboarding was split across session boundaries.

---

## Drop 02 — what teachers are doing (pilot complete)

### TMP-DR-06

- **finding** — The module 1 to module 2 collapse reproduces almost exactly, and it is a scale-up phenomenon: pilot teachers convert at 26 to 38%, not 9 to 16%.
- **source_drop** — `drop_02.md`, signal 1. Manifest C-90.
- **published_signal** — "Unique teachers: Classroom mod1 → 1,642, mod2 → 150 (9.1%); Reading mod1 → 683, mod2 → 67 (9.8%); Maths mod1 → 581, mod2 → 95 (16.4%). The pattern is universal."
- **traces_to** — Briefing note 02 (13 Apr 2026) and its module-progression analyses. The related funnel work was refreshed today at `TMP-SB-07` (per-course event-schema funnel), but that runs on `course_start` and `quiz_interaction` events, not module-start flags, so it does not discharge this row.
- **status** — reconstructed.
- **current_value** — All Nigeria: Classroom 1,649 → 150 (**9.1%**); Reading 714 → 67 (**9.4%**); Maths 606 → 95 (**15.7%**). Pilot only: Classroom 366 → 96 (26.2%); Reading 210 → 54 (25.7%); Maths 205 → 78 (38.0%).
- **prior_value** — Classroom 1,642 → 150 (9.1%); Reading 683 → 67 (9.8%); Maths 581 → 95 (16.4%).
- **change** — Every module-2 count is identical and every module-1 count is within 4%. The conversion rates move by at most 0.7 points. This is the strongest reproduction in the batch and it confirms the published specification exactly.
- **inferred_spec** — Unique teachers with a non-zero `classroom_mod1_start` / `_mod2_start` count in `contacts_data.csv`, matching the drop's own data note ("deduplicated by `contact_id`"). No inference beyond that was needed.
- **provenance** — `refresh_drops.R` §C-90; `data/nigeria/contacts_data.csv`.
- **caveats** — **The pooled figure conceals a threefold cohort difference and the drop's word "universal" does not survive it.** A 9% pooled rate against 26% among pilot teachers means the collapse is largely about who the scale-up brought in, not about the module transition itself, and the drop's inference — that this is "a design or motivation problem, not a content gap" — rests on a pooled number that mixes the two populations. Module-start flags are regex detections on message text with untested recall; a missed module-2 start reads as a drop-off. Starts are not completions, so a teacher who started module 2 may have read none of it.

### TMP-DR-07

- **finding** — The popularity-versus-depth inversion holds in direction but every magnitude has moved, and the denominator has more than tripled.
- **source_drop** — `drop_02.md`, signal 2 and recommendations. Manifest C-91.
- **published_signal** — "10,124 course-linked sessions chose Classroom; 1,120 module progression sessions were in Classroom vs 1,660 in Reading… Classroom leads course selection (56.5%) but trails Reading in module progression sessions (44.9% vs 30.3%)."
- **traces_to** — Briefing note 02. Related session-mix work refreshed today at `TMP-SB-21` and `TMP-RQ-02`, neither of which produces this cut.
- **status** — partially reconstructed.
- **current_value** — Sessions carrying a `which_course` value, n = 33,754: Classroom **23,032 (68.2%)**, Reading 7,249 (21.5%), Maths 3,473 (10.3%). Module-progression sessions by course, n = 3,944: Reading **1,931 (49.0%)**, Classroom 1,185 (30.0%), Maths 828 (21.0%).
- **prior_value** — Classroom 56.5% of 10,124 course-linked sessions; module progression Reading 44.9% against Classroom 30.3%, on 1,660 and 1,120 sessions.
- **change** — Classroom's module-progression share reproduces to within 0.3 points (30.0% against 30.3%) and Reading's rises 4.1 points. The selection share moves 11.7 points, from 56.5% to 68.2%, and the course-linked session base moves from 10,124 to 33,754. The inversion the drop is built on — chosen most, progressed least — survives and is if anything sharper.
- **inferred_spec** — "Course-linked sessions" read as any session carrying a non-missing `which_course`. This is the reading that reproduces the module-progression percentages; it does not reproduce the 10,124 base, which is a third of the current figure and is consistent with the dataset having grown.
- **provenance** — `refresh_drops.R` §C-91; `data/nigeria/session_data.csv`.
- **caveats** — **The "course selection" measure does not measure selection.** `TMP-RQ-02` established that `which_course` carries a teacher's course context forward across subsequent sessions rather than marking only course-linked activity — 23,032 sessions carry "Classroom" against 1,185 Classroom module-progression sessions. So 68.2% describes how much of the corpus sits in a Classroom context, not how many teachers chose Classroom. The explicit-selection field tells a different story: of 1,085 sessions with `course_selected` set, 1,036 are Reading and 20 are Classroom, which is the reverse ordering and cannot be reconciled with either the drop's figure or the `which_course` reading. **The selection half of this signal should not be cited until that contradiction is diagnosed.** Session type is LLM-assigned and the classifier version has changed since April.

### TMP-DR-08

- **finding** — Discharged by `TMP-RQ-04`. The 41–44% Classroom restart rate is not reproduced on any of three definitions, and Reading now has the highest restart rate.
- **source_drop** — `drop_02.md`, signal 2. Manifest C-92.
- **published_signal** — "It also has the highest restart rate: 41–44% of Classroom module starts are repeat starts from the same teacher, compared to ~24% for Reading… Restart rates by course: Classroom 41–44%, Maths 15–30%, Reading 24%."
- **traces_to** — Registry Q-010, answered today as `TMP-RQ-04` in `findings/registry_now.md`. **This row is superseded rather than reconstructed; no new analysis was run.**
- **status** — superseded by refreshed source.
- **current_value** — Per `TMP-RQ-04`: Reading 479 of 1,673 module-start sessions repeat (28.6%), Classroom 144 of 761 (18.9%), Maths 100 of 591 (16.9%). Two teacher-grain definitions give Reading 22.1–22.4%, Classroom 16.7%, Maths 14.7–15.1%. Restarts follow shorter gaps than first starts (median 1.19 against 1.20 days), which reads as friction rather than re-entry.
- **prior_value** — Classroom 41–44%, Maths 15–30%, Reading ~24%.
- **change** — The published ordering is reversed. Classroom falls by roughly 24 points and Reading rises above it. Maths reproduces within its published range. The drop's signal 2 — "Classroom… has the highest restart rate" — is contradicted.
- **inferred_spec** — None here; three specifications were committed and tested in `TMP-RQ-04`, and none reproduces 41–44%.
- **provenance** — `TMP-RQ-04`, `ai_led_analysis/qual_quant_synthesis/registry/registry_now.R` §Q-010 and `registry_now_b.R` §"Q-010 sensitivity".
- **caveats** — As `TMP-RQ-04`: no surviving script documents the original definition, so the discrepancy cannot be attributed between definitional difference and real change. Three definitions failing to reproduce it makes a definitional explanation less likely without ruling it out. `module_number` is detected from message text with untested recall.

### TMP-DR-09

- **finding** — The "general question" catch-all has grown, not shrunk: on the drop's own denominator it is 58.3% of question sessions against a published 52.3%.
- **source_drop** — `drop_02.md`, signal 3. Manifest C-93.
- **published_signal** — "2,833 question-asking and quick question sessions total… the dominant category is 'general question' (52.3%)… student support (366 sessions), subject knowledge (274), classroom management (248), and curriculum/planning (192)."
- **traces_to** — Registry Q-007, answered today as `TMP-RQ-03`. That row reports 33.5% on a **wider** denominator that adds Lesson/Content requests, and explicitly declines to read the drop as a like-for-like comparison. This row supplies the like-for-like the other could not.
- **status** — partially reconstructed.
- **current_value** — Restricting to `Question asking` and `Quick question`, n = **4,410**: General question 2,569 (**58.3%**), Student support 477 (10.8%), Subject knowledge 401 (9.1%), Classroom management 345 (7.8%), Curriculum/planning 290 (6.6%), Maths instruction 185 (4.2%), Reading instruction 143 (3.2%).
- **prior_value** — 2,833 sessions; general question 52.3% (1,483), student support 12.9% (366), subject knowledge 9.7% (274), classroom management 248, curriculum/planning 192.
- **change** — The session base rises 56%, from 2,833 to 4,410. The catch-all rises 6.0 points to 58.3%. Every named subtype count rises in absolute terms while falling in share. The ranking is unchanged: student support, then subject knowledge, then classroom management, then curriculum/planning. **The drop's structural point — that the largest specific demand categories have no module equivalent, and that most of what teachers ask is unclassified — holds and has got worse.**
- **inferred_spec** — Denominator read as the two question session types the drop names, excluding Lesson/Content request. This is the drop's own stated denominator and needed no inference; the divergence from `TMP-RQ-03`'s 33.5% is entirely the denominator, not the data.
- **provenance** — `refresh_drops.R` §C-93; `data/nigeria/session_data.csv`.
- **caveats** — **Read alongside `TMP-RQ-03`, or the two rows will look contradictory.** 33.5% and 58.3% are the same subtype counts over different denominators; neither is wrong and the wide denominator is the right one for Q-007 as written. The subtype taxonomy is LLM-assigned and has changed since April 2026, so the 6-point rise in the catch-all is not a measured deterioration — it is a current level on a taxonomy the published figure did not use. Q-009, which asks what is inside the catch-all, remains open; the drop's proposed content audit of 1,483 sessions would now be an audit of 2,569.

### TMP-DR-10

- **finding** — Discharged by `TMP-SB-20`. The classified session base has risen from 32,681 to 56,950.
- **source_drop** — `drop_02.md`, data notes. Manifest C-94.
- **published_signal** — "Analysis draws on the full classified session dataset (32,681 sessions) and message-level module-start dummy variables from `clean_message_data`, deduplicated by `contact_id` for unique teacher counts."
- **traces_to** — Briefing note 02, refreshed today as `TMP-SB-20`. **No new analysis run.**
- **status** — superseded by refreshed source.
- **current_value** — 56,950 classified Nigeria sessions across 6,206 teachers, 15 August 2025 to 31 August 2026, implementation weeks 1 to 55 (`TMP-SB-20`, confirmed independently here).
- **prior_value** — 32,681.
- **change** — Up 74%.
- **provenance** — `TMP-SB-20`; `refresh_drops.R` §C-101.
- **caveats** — Per `TMP-SB-20`: the classifier version differs from April 2026's (v2.3 tightened Technical and Prayer, promoted Translation), so type distributions are not comparable across the two vintages. Unanswered bot outreach is 27% of the current base and is bot behaviour, not teacher behaviour, inflating every session denominator built on it.

---

## Drop 2026-05-11 — from typology to action

**Standing caveat on this drop.** Its subject is the cluster typology, and the labels have moved. `TMP-SB-16` records the pilot power-user rate going from a published 36% to 47.9% on an unchanged population of 645, and the scale-up rate from 1% to 12.6%. Cluster labels are recomputed at every pipeline run. **Most of this drop's signals are stated against a label set that no longer exists, and none of the comparisons below should be read as a like-for-like time series.** Where a figure has moved, the movement is a mixture of reclassification, population growth and real change, and the three cannot be separated because the original clustering recipe survives only as hardcoded chart literals (manifest C-60 to C-64, declared deferred).

### TMP-DR-11

- **finding** — Discharged by `TMP-SB-16`, and the cohort gap the drop's whole argument rests on has narrowed from 5-fold to 3.8-fold.
- **source_drop** — `drop_2026-05-11.md`, précis and signal 4. Manifest C-95.
- **published_signal** — "The Pilot cohort started with roughly a third of its teachers eventually becoming Power users. Scale-up with around 7%… within each cluster, retention rates are near-identical across cohorts."
- **traces_to** — Briefing note 03 (6 May 2026). Refreshed today as `TMP-SB-16`, which independently reproduces the 47.9% / 12.6% pair the registry recorded on 2026-08-31. **No new analysis run for the first half.**
- **status** — superseded by refreshed source (first half); the within-cluster retention half is not reconstructable.
- **current_value** — Pilot 309 power users of 645 (**47.9%**); Scale-up 699 of 5,561 (**12.6%**). Ratio 3.8:1.
- **prior_value** — ~33% pilot against ~6–7% scale-up. Ratio roughly 5:1.
- **change** — Both rates rise, the scale-up rate by nearly a factor of two. The pilot population is unchanged at 645, so the pilot movement is pure reclassification. The gap the drop calls "compositional" persists but is materially smaller.
- **inferred_spec** — For the second half — "within each cluster, retention rates are near-identical across cohorts, Week 1→2" — no specification is recoverable. Retention at week 1→2 within cluster could mean any of at least three things (returned in week 2, active in week 2, session count ratio), the drop states none, and the source computation is a Briefing #3 rebuild the manifest declared deferred. **I did not construct one.** Recorded as not reconstructable.
- **provenance** — `TMP-SB-16`; `analysis/briefing_notes/briefing_note_1.R` lines 71–101 as re-run there.
- **caveats** — The drop's signal 4 instructs the team not to cite pilot engagement as evidence of product performance "until the compositional gap is investigated". That instruction still stands, but the gap it names is now 3.8-fold rather than 5-fold, so any argument calibrated to the published magnitude needs restating. Cluster labels are unstable across refreshes; that instability is itself the finding.

### TMP-DR-12

- **finding** — The classifier asymmetry the drop's signals 1 and 3 rest on survives and is worse on the power-user side: 98.7% specificity against 43.1% sensitivity at week 4, not 99% against 58%.
- **source_drop** — `drop_2026-05-11.md`, signals 1 and 3. Manifest C-96 (duplicates C-66).
- **published_signal** — "The Week 4 classifier predicts Occasional with 99% accuracy but Power with only 58% — 4 in 10 early 'Power' labels will be wrong."
- **traces_to** — Briefing note 03. The Briefing #3 rebuild is deferred, but registry Q-021 was answered today as `TMP-RQ-06`, which supplies a week-1-to-4 early-window clustering against the full-history labels. **Derived from that row's published confusion figures; no new analysis run.**
- **status** — partially reconstructed.
- **current_value** — From `TMP-RQ-06`'s week-1–4 window (n = 6,206; 1,008 full-history power users; 502 flagged power; sensitivity 43.1%; precision 86.5%): true positives 434, false positives 68, false negatives 574, true negatives 5,130. **Specificity on occasional users 98.7%; sensitivity on power users 43.1%; precision on early power labels 86.5%.**
- **prior_value** — 99% occasional, 58% power.
- **change** — The occasional-side figure reproduces to within 0.3 points. The power-side figure falls 14.9 points, from 58% to 43.1%. The asymmetry the drop builds its Week-8 recommendation on is therefore larger than published, not smaller.
- **inferred_spec** — The published pair is read as specificity and sensitivity against the full-history labels, because that is the only reading of "predicts Occasional with 99% accuracy but Power with only 58%" that is arithmetically consistent with a 90% overall agreement rate. The drop's "4 in 10 early Power labels will be wrong" is a *precision* statement and does not follow from a 58% sensitivity — on the current data precision is 86.5%, so roughly 1 in 7 early power labels is wrong, not 4 in 10. **The published signal conflates two different error rates.**
- **provenance** — Arithmetic on `TMP-RQ-06`; `registry_now.R` §Q-021.
- **caveats** — `TMP-RQ-06` substituted seven session-grain features for Briefing #3's lost 35-feature recipe, so this is not the same classifier and the comparison is indicative. Its own caveat applies: the full-history clustering was fitted on data that includes the early window, so agreement is inflated. Because the recipe differs, the 14.9-point fall in power-user sensitivity cannot be attributed between the feature substitution and real change.

### TMP-DR-13

- **finding** — Discharged by `TMP-RQ-05`. Both published AUC figures are lower on rebuild, and the kappa plateau does not appear.
- **source_drop** — `drop_2026-05-11.md`, signal 1. Manifest C-97 (duplicates C-64).
- **published_signal** — "Day 1 AUC = 0.852, Week 1 AUC = 0.945, but binary accuracy (kappa) doesn't plateau until later… we cannot know in real time whether a teacher will become a Power user, only predict it with increasing confidence from around Week 8."
- **traces_to** — Briefing note 03, whose model-fitting code is lost (manifest C-64, chart-only). Registry Q-020 answered today as `TMP-RQ-05`. **No new analysis run.**
- **status** — superseded by refreshed source.
- **current_value** — Per `TMP-RQ-05`: Day-1 model AUC **0.771**, Week-1 model AUC **0.913**, kappa 0.603 at the prevalence-matched threshold with sensitivity 66.8%. Cumulative-window kappa runs 0.576 (week 1), 0.620 (2), 0.668 (4), 0.688 (6), 0.692 (7), 0.694 (8), 0.699 (10), 0.720 (12) — monotonic, with no plateau by week 12 and no week-7 dip.
- **prior_value** — Day-1 AUC 0.852, Week-1 0.945, kappa plateau around week 8.
- **change** — Day-1 discrimination falls 0.081 and week-1 falls 0.032. The drop's operational recommendation — hold power-user treatment until week 8 — is not supported by the current series, because kappa is still rising at week 12; on this rebuild there is no week at which the classifier stops improving, so "week 8" has no basis in the data as it now stands.
- **provenance** — `TMP-RQ-05`; `registry_now.R` §Q-020.
- **caveats** — Per `TMP-RQ-05`: models are fitted and evaluated in-sample, so every AUC is an upper bound; the population, feature set and clustering recipe all differ from May 2026's; the original code is lost, so the gap cannot be attributed. This is a non-reproduction on a rebuilt model, not a refutation of the original.

### TMP-DR-14

- **finding** — The scale-up occasional plateau reproduces at a slightly higher floor, 1.23–1.38 sessions per week rather than 1.1, and the 7.8-day inter-message gap reproduces at 7.2 days — but the inference drawn from it no longer holds.
- **source_drop** — `drop_2026-05-11.md`, signal 2. Manifest C-98.
- **published_signal** — "Scale-up Occasional users plateau at ~1.1 sessions/week by Week 4 and stay there — they stall, they don't churn… Median inter-message gap for Scale-up Occasional users is 7.8 days, matching the current reminder threshold."
- **traces_to** — Dashboard data at the 2026-05-08 refresh, per the drop's own data note. Registry Q-013 (sessions per active user per week) is manifest "Soon" priority and was not run in the "Now" batch, so this row required new computation. Q-022 was answered today as `TMP-RQ-07` and bears on the reminder-threshold inference.
- **status** — partially reconstructed.
- **current_value** — Scale-up occasional users, sessions per active teacher by tenure week: 2.00 (week 1), 1.41, 1.38, **1.33 (week 4)**, 1.36, 1.35, 1.29, 1.23, 1.25, 1.31, 1.27, 1.32, 1.27, 1.47, 1.42, 1.28 (week 16). Median `time_since_prev_session` 6.38 days; median `gap_secs` in the long file **7.21 days**; mean 34.21 days.
- **prior_value** — ~1.1 sessions/week floor from week 4; median inter-message gap 7.8 days.
- **change** — The plateau shape reproduces exactly: a fall from week 1 to week 4 and then a flat series with no further decline for at least twelve more weeks. The level is 0.2 to 0.3 sessions higher than published. The gap reproduces within 0.6 days.
- **inferred_spec** — "Sessions per week" read as sessions divided by distinct active teachers in that tenure week — that is, per *active* teacher, not per registered teacher. The per-registered reading gives a decaying series with no plateau and cannot be what the drop meant. "Inter-message gap" read as the pipeline's `gap_secs` between consecutive sessions; the drop says messages and the available field is sessions, so this is a substitution, not a match.
- **provenance** — `refresh_drops.R` §C-98; `data/nigeria/session_data.csv`, `data/session_data_long.csv`.
- **caveats** — **The clause "matching the current reminder threshold" is the load-bearing part of this signal and it no longer supports the action.** `TMP-RQ-07` found no optimal inactivity gap: within the 15:00 daily campaign, response rate falls only from 18.6% under three days to 10.8% at 45–60 days. **RM-1** also applies — the `started_with_reminder` flag over-captures bot messages inside live conversations, which roughly doubles apparent reminder performance — so any reminder-threshold reasoning in this drop was built on a distorted instrument. The mean gap of 34 days against a median of 7 shows a heavily right-skewed distribution in which the median is a poor summary. Cluster labels have moved (standing caveat above), so "scale-up occasional users" is a differently constituted group from the one the drop described.

### TMP-DR-15

- **finding** — Not reconstructable. The GMM fit is lost and re-fitting it was declared deferred.
- **source_drop** — `drop_2026-05-11.md`, signal 4 and the open-questions table. Manifest C-99 (duplicates C-63).
- **published_signal** — "GMM-1 (Intensive, avg 683 messages) is 73% Pilot… What characterises the ~27% of GMM-1 Intensive users from the Scale-up cohort."
- **traces_to** — Briefing note 03. Manifest C-63 records the finding as chart-only: `brief_03_charts.R` carries the counts as hardcoded literals and the Gaussian mixture model fitting code does not survive.
- **status** — not reconstructable.
- **current_value** — None. No GMM-1 label is persisted anywhere on disk. Registry Q-048, which asks exactly this question, is manifest "Soon" priority and was not in the "Now" batch; its own manifest entry records that the GMM must be re-fitted before the profile analysis can run.
- **prior_value** — GMM-1 Intensive, n = 106, mean 683 messages, 73% pilot.
- **inferred_spec** — **None constructed deliberately.** A four-component Gaussian mixture could be fitted today on some feature set and a component labelled "Intensive", but nothing would tie it to the published GMM-1 — the feature set, the component count selection and the labelling rule are all lost. A number produced that way would look like corroboration and would corroborate nothing.
- **provenance** — Manifest C-63; `…/irc_aprendia_processes/outputs/brief_03_charts.R` fig2.
- **caveats** — This is a recoverable gap, not a permanent one: re-fitting is bounded work and `recluster_validation.R` provides the vehicle. It belongs to Q-048, not to this batch. Until it is done, drop signal 4's "GMM-1 is 73% Pilot" — one of only two `High` confidence signals in the drop — has no current evidential basis.

### TMP-DR-16

- **finding** — Half of pilot power users reach tenure week 38 and no scale-up power user can, because the scale-up cohort's observation ceiling is week 33. The published comparison is not one.
- **source_drop** — `drop_2026-05-11.md`, open-questions table under Q-043. Manifest C-100.
- **published_signal** — "Even among retrospectively-classified Power users, Pilot retention is strikingly more durable — a significant share of Pilot Power users are still actively using the bot at Week 38, a level Scale-up Power users reach within just 8 weeks."
- **traces_to** — Briefing note 03 and the 2026-05-08 dashboard refresh. Not refreshed elsewhere today.
- **status** — partially reconstructed.
- **current_value** — Pilot power users (n = 309): median furthest tenure week **39**; 76.4% reach week 17; **50.5% reach week 38**. Scale-up power users (n = 699): median furthest tenure week 24; 67.2% reach week 17; **0% reach week 38**, because the maximum observed scale-up tenure week is 33.
- **prior_value** — "A significant share" of pilot power users active at week 38; no number stated.
- **change** — Not assessable as a value, since the published claim carries no figure. The pilot half is confirmed and quantified at 50.5%.
- **inferred_spec** — Durability read as the furthest tenure week (`message_week`) a teacher reaches, per teacher, within cluster and cohort. The drop states no specification.
- **provenance** — `refresh_drops.R` §C-100; `data/nigeria/session_data.csv`.
- **caveats** — **The comparison is structurally impossible and the published sentence is not interpretable.** Scale-up teachers first appear at implementation week 22 and the data ends at week 55, so their tenure ceiling is 33 weeks; "a level Scale-up Power users reach within just 8 weeks" does not parse against any quantity computed here, and I could not determine what it was meant to say. The pilot-versus-scale-up durability contrast is right-censoring before it is anything else. On the one window where both cohorts are observable — reaching tenure week 17 — the gap is 76.4% against 67.2%, a 9-point difference rather than a categorical one. Cluster labels have moved (standing caveat).

### TMP-DR-17

- **finding** — Discharged by `TMP-SB-16` and `TMP-SB-20`. The population has grown from 4,851 to 6,206 and the latency caveat is still unresolved.
- **source_drop** — `drop_2026-05-11.md`, data notes. Manifest C-101.
- **published_signal** — "This drop combines Brief 03 (full message history, 4,851 unique contacts, Pilot capped at 16 weeks to match Scale-up history) with dashboard data refreshed 2026-05-08 (4,880 ever-active users)… Latency issues affecting both cohorts from an unknown onset date are not quantifiable from data in hand and likely depress engagement metrics throughout this analysis."
- **traces_to** — Briefing note 03 and the dashboard. Population figures refreshed today at `TMP-SB-16` and `TMP-SB-20`. **No new analysis run for the counts.**
- **status** — superseded by refreshed source.
- **current_value** — 6,206 Nigeria contacts (645 Pilot, 5,561 Scale-up), all of them ever-active — every contact carries at least one session, so the contacts-versus-ever-active distinction the drop drew has collapsed. 56,950 sessions, 15 August 2025 to 31 August 2026. Pilot is no longer capped at 16 weeks; pilot tenure runs to week 55 against scale-up's 33, so the two cohorts are still not comparable beyond week 33.
- **prior_value** — 4,851 contacts with pilot capped at 16 weeks; 4,880 ever-active at the 2026-05-08 refresh.
- **change** — Up 1,355 contacts (27.9%). The pilot cap is gone, which changes what any pilot-versus-scale-up comparison in this drop means.
- **provenance** — `TMP-SB-16`, `TMP-SB-20`; `refresh_drops.R` §C-101.
- **caveats** — **The 45-second latency caveat remains unquantified and unquantifiable in this pass.** Q-049 is the registry question that would settle it and it was excluded from the manifest on criterion 4 — response latency is computable from `time_sent` and `last_updated`, but the onset date the question anchors to must come from engineering and is not on disk. Per the manifest's close-call note, if Emma Kane or Bianca supply an onset date it should be added as a manifest amendment. Until then, every engagement figure in this drop and in this batch carries an unmeasured downward bias of unknown size and unknown start.

---

## Cross-cutting notes for the register

**Work already discharged.** Six of seventeen signals — DR-08, DR-10, DR-11, DR-12, DR-13, DR-17 — needed no new computation and are cited to `TMP-SB-16`, `TMP-SB-20`, `TMP-RQ-04`, `TMP-RQ-05` and `TMP-RQ-06`. A seventh, DR-09, uses today's subtype counts on the drop's own denominator. This is what §6a predicts: drops distil, so refreshing the briefing notes and the registry questions discharges most of the drops for free.

**Signals that contradict their published value.** Seven. DR-05 (38 repeat-onboarders against 66 or 208), DR-07 (Classroom's selection share 56.5% against 68.2%, and an explicit-selection field that reverses the ordering entirely), DR-08 (Classroom restarts 41–44% against 18.9%, and Reading now highest), DR-09 (catch-all 52.3% against 58.3%), DR-11 (pilot power share ~33% against 47.9%), DR-12 (power-user classification accuracy 58% against 43.1%, plus a conflation of precision with sensitivity), DR-13 (Day-1 AUC 0.852 against 0.771). In every case the original computation is lost, so none can be attributed between distillation error, definitional drift and real change.

**Two signals reproduce to the unit,** which is worth stating because it calibrates the rest. DR-01 gives 25 pilot weekly actives at implementation week 33, exactly as published. DR-06 gives identical module-2 teacher counts on all three courses. Both come from closed or slow-moving populations computed on specifications the drops effectively stated. Where a drop said what it did, it reproduces.

**Instrument defects bearing on this batch.** **RM-1** applies to DR-14, whose reminder-threshold inference was built on the over-capturing `started_with_reminder` flag. **OB-2** applies to DR-05's event-schema reading. **QI-2** and **CF-1** did not bite: no drop signal runs through the quiz detectors or the per-course event funnel, because drop 02's funnel is built on message-level module-start flags rather than on the event schema. The cluster-label instability recorded in `TMP-SB-16` is the dominant limitation on `drop_2026-05-11` and is carried as a standing caveat on that whole section rather than repeated per row.

**A defect not previously logged.** `course_selected` and `which_course` disagree irreconcilably about which course teachers choose: 1,036 of 1,085 explicit selections are Reading, while 68.2% of course-context sessions are Classroom. One of the two fields does not mean what its name says. This is separate from `TMP-RQ-02`'s carry-forward observation and should be diagnosed before any course-choice figure is published. Raised here because DR-07 is the row it breaks.
