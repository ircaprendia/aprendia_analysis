# Event schema validation tracker

Working companion to `event_schema_validation_plan.md`. One row per event type, ordered
**least-validated first** — work down the list from the top. Counts are from
`data/nigeria/event_schema.csv` (Nigeria, 27,035 events), 2026-07-09.

**How to use.** Each row states what the event captures, its value options, how it is
detected, its current testing status across the two layers, and the next action owed. Update
the Status column as each is validated against the gold-standard sample. Legend:
✅ done · ◐ partial / spot-check only · ✗ not done · — not applicable.

**Two layers** (see the plan doc §2): **L1** = does the detector flag the right events
(precision + recall); **L2** = where an LLM assigns a value/category/course/role, is that
value correct. 11 of 21 types have an L2.

---

## Confidence tiers (post-2026-07-09 fixes) — the authoritative current view

The per-row cells in the band tables below are the *pre-fix* diagnostic snapshot. This
section supersedes them: it reflects the funnel-gating fixes (DD-1, QF-1, QI-1, BF-1) and the
validation sweep. Three tiers, matched to what each can currently support.

**Ready — share as a figure.** Both L1 sides checked, or L2 measured strong.
- `course_start` — exhaustive precision + recall.
- `course_complete` — exhaustive precision (census 85); recall broadened.
- `module_complete` — 60/60 precision, 60/60 role; the reliable core-completion flag.
- `energizer_delivered` — L2 branch 60/60.
- `wellbeing_moment_delivered` — L2 branch 110/110 (census).
- `challenge_delivered` — 28/30; one known 4% "I hear your" substring FP (fix CH-1 pending).

**Directional — share with a maturity label, not as a rate.** Measured ~80%+ or freshly fixed.
- `quiz_interaction` — ~80% precision; 528 not-a-quiz rows removed.
- `quiz_question_feedback` — recall fixed (wrong answers now caught); new catches need a
  precision re-check before it graduates.
- `quiz_content_generated` — 82.5% precision; some resource phrasings still leak.
- `deep_dive_complete` — now genuine-only (n=3) after DD-1; tiny base.
- Completion **course attribution** — ~97% correct on classroom-signature rows after BF-1;
  321 completions still rest on session backfill, not individually audited.
- `main_challenge_reported`, `materials_reported`, `priority_outcome_reported` — raw-text
  capture reasonable; no normalisation layer exists, so no value to certify.

**Provisional — flag, do not lean on.** L2 value accuracy unmeasured, or known over-catch.
- `gender_reported`, `grade_level_reported`, `class_size_reported`, `student_ages_reported`,
  `materials_tier_reported`, `learner_level_reported` — L2 value normalisation never scored
  against truth. High volume, but the assigned value is the unmeasured part.
- `toolkit_content_delivered` — mostly non-toolkit content sharing the Title/Steps/Notice
  shape; read as "unresolved structural block", not toolkit content.
- `module_or_deepdive_complete` — 5 rows, mostly progress summaries that should be dropped
  (defect CM-4), not genuine single completions.

**The funnel that is now safe to share (directional):** starts → quiz activity → quiz
pass/fail → module/course completion, by course. All four gates cleared 2026-07-09.

---

Row cells below are current as of the 2026-07-09 sweep + fixes. `Conf` = confidence tier
(R = Ready, D = Directional, P = Provisional). Counts are post-fix. Band grouping preserves
the original test-priority order in which the rows were worked, not current confidence.

## Band C — worked first (originally weakest)

| # | Event type | Captures / options | Detect | L1 precision | L1 recall | L2 value | Conf | Next action |
|---|---|---|---|---|---|---|---|---|
| 1 | `quiz_interaction` (2,631) | A quiz turn; value = course context (classroom_sel/maths/reading/…, or NA) | R+LLM | ◐ ~80% (48/60) | ✅ feedback-opener path live | ✗ | D | **QI-1 fixed** (528 not-a-quiz dropped). L2-score quiz-vs-resource on gold set |
| 2 | `module_complete` (924) | A core module finished; value = module title/number; course = source_version_id | R+LLM (role) | ✅ 60/60 | ◐ | ✅ role 60/60 | R | Reliable core flag. Open: CM-3 `value` grabs next-unlocked title (~4/60) |
| 3 | `quiz_content_generated` (538) | Bot generates quiz *for the teacher's own students*; value = NA | R (reclassify) | ◐ 82.5% (33/40) | ✗ incomplete | ◐ | D | QCG-1/2 open (course-quiz collision + offer-phrasing recall) |
| 4 | `quiz_question_feedback` (1,096) | Per-question result; value = correct / almost / not_quite | R | ✅ 30/30 on QF-1 catches (2026-07-10) | ✅ **QF-1 fixed** (wrong-answer openers) | — | R | Precision confirmed. Minor: a few "Good try!" openers front near-correct answers → not_quite slightly over-counts incorrect; some feedback is off-syllabus (no course) |
| 5 | `deep_dive_complete` (3) | A genuine deep dive finished; value = title; course = source_version_id | R+LLM (role) | ◐ | ✅ **DD-1 fixed** (24 Reading→core) | ◐ tiny n | D | Genuine-only now; confirm on gold set |
| 6 | `toolkit_content_delivered` (24) | Structural Title/Steps/Notice block whose branch didn't resolve | R (pending branch) | struct 24/24; as *toolkit* ~2/24 | ◐ | ✗ | P | Mostly non-toolkit over-catch — read as "unresolved block", consider rename |
| 7 | `module_or_deepdive_complete` (5) | Completion where role is unresolved | R (pending LLM) | 3/7 genuine (census) | — | ✗ | P | CM-4: 4/7 were progress summaries that should drop |

## Band B — worked second

| # | Event type | Captures / options | Detect | L1 precision | L1 recall | L2 value | Conf | Next action |
|---|---|---|---|---|---|---|---|---|
| 8 | `gender_reported` (3,418) | female / male / other / prefer_not_to_say | R+LLM (enum) | ◐ 15/field | ✗ | ✗ | P | L2-score enum value accuracy on gold set |
| 9 | `grade_level_reported` (3,162) | Grade/primary band (eg "Grade 4-6", "Primary 5") | R+LLM (numeric) | ◐ 15/field | ✗ | ✗ | P | L2-score normalisation |
| 10 | `class_size_reported` (1,447) | Pupil count (eg 50, 40, 30) | R+LLM (numeric) | ◐ 15/field | ✗ | ✗ | P | L2-score normalisation |
| 11 | `student_ages_reported` (2,369) | Age range (eg "9-12", "6-8") | R+LLM (numeric) | ◐ 15/field | ✗ | ✗ | P | L2-score normalisation |
| 12 | `materials_tier_reported` (1,214) | very_limited / few_materials / some_teaching_aids / many_materials | R+LLM (enum) | ◐ 15/field | ✗ | ✗ | P | Confirm field name w/ Bianca; L2-score enum |
| 13 | `learner_level_reported` (1,120) | needs_extra_help / mixed_levels / mostly_following / mostly_advanced | R+LLM (enum) | ◐ 15/field | ✗ | ✗ | P | L2-score enum |
| 14 | `main_challenge_reported` (2,151) | Free-text challenge; raw capture, no normalisation | R (raw) | ◐ 15/field | ✗ | — (raw) | D | L1 recall; decide if a category L2 is wanted |
| 15 | `materials_reported` (1,299) | Free-text materials; legacy field, raw capture | R (raw) | ◐ 15/field | ✗ | — (raw) | D | L1 recall (kept in scope per 2026-07-09 decision) |
| 16 | `priority_outcome_reported` (1,227) | Free-text priority; legacy field, raw capture | R (raw) | ◐ 15/field | ✗ | — (raw) | D | L1 recall (kept in scope per 2026-07-09 decision) |
| 17 | `energizer_delivered` (204) | An energizer from the toolkit; value = title | R+LLM (branch) | ◐ 8/8 | ◐ | ✅ **60/60** | R | Branch L2 validated; freeze on gold set |
| 18 | `wellbeing_moment_delivered` (110) | A wellbeing moment; value = title | R+LLM (branch) | ◐ 8/8 | ◐ | ✅ **110/110** (census) | R | Branch L2 validated; freeze on gold set |

## Band A — well-tested, confirm and freeze

| # | Event type | Captures / options | Detect | L1 precision | L1 recall | L2 value | Conf | Next action |
|---|---|---|---|---|---|---|---|---|
| 19 | `challenge_delivered` (323) | A Quick-Help challenge occurred; value = NA | R | ✅ 28/30 | ✅ widened 3 Jul | — | R | Known 4% "I hear your" substring FP (CH-1, one-line fix pending) |
| 20 | `course_complete` (85) | A whole course finished; value/course = one of 5 courses | R | ✅ exhaustive (85) | ◐ broadened | — | R | Census L1 confirm; no LLM-confirm pass exists |
| 21 | `course_start` (3,346) | A course chosen/started; value = classroom_sel/reading/maths/wellbeing | R | ✅ exhaustive | ✅ 239/239 | — | R | Regression only — spot-check after edits |

---

## Notes carried from the build

- **`course_start` tags all four courses; Active & Inclusive shows 0 starts** — a genuine
  coverage fact, not a detector miss (it was never tracked in the data).
- **Completion course tags: backfill fixed 2026-07-09 (BF-1).** My first check (165/165) was
  flawed — it only covered rows that already named a course, not the backfilled ones. The
  backfilled subset measured ~77%, with Classroom systematically mis-attributed. Fixed by
  adding v1 Classroom title anchors ("Sense of Control" etc.); mis-attribution on
  classroom-signature completions fell to ~3% (99/102 correct). 321 completions still rest on
  backfill and are not individually session-audited — the gold standard should confirm them.
- **NA values are expected**, not failures: onboarding NAs are questions asked but not
  answered; `quiz_interaction` NAs are turns whose course couldn't be resolved from one
  message. The plan's negatives frame measures these deliberately.
