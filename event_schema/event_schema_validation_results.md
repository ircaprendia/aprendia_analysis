# Event schema validation results

A running log of validation measurements against the tracker
(`event_schema_validation_tracker.md`). Each entry records a **first-pass, single-rater**
measurement by Claude against real message text — genuinely more than the build-time
spot-checks, but NOT the frozen multi-rater gold standard the plan specifies. Treat these
figures as directional and defect-finding, to be confirmed by the labelled truth set.

Method note: samples are drawn with `set.seed()` so they are reproducible. Sample sizes are
small (30–40), so a reported precision of 75% carries roughly a ±13-point interval — enough
to find defects and rank detectors, not enough to certify a number.

---

## Band C

### 1. `quiz_interaction` — measured 2026-07-09

**Recall fix confirmed live.** The 2026-07-03 `feedback_opener` entry point (catching mid-quiz
turns that never say "quiz" — "Correct! … Next question: …") is present in the built data:
631 of 3,159 `quiz_interaction` rows (20%) arrive via this path, matching the ~635 the fix
predicted. The recall gap listed as "owed" in the tracker was stale — it is closed. **Tracker
corrected.**

**Precision ≈ 75% (30/40 genuine)** on a seeded random sample, read individually. Consistent
with the documented 14/20 (70%). The 10 errors are not noise — they are two specific,
already-named shapes:

- **Resource-for-students misfiled as quiz_interaction (≈6/40):** the bot generating a quiz
  or activity for the teacher's own pupils (a marriage-communication quiz, a days-of-the-week
  activity, off-syllabus science quizzes, an explicit "summary sheet or quiz questions based
  on this?" offer). These should be `quiz_content_generated`. The `resource_pattern` split
  has incomplete recall — a known, accepted limitation, but this sample quantifies it at
  roughly 15% of `quiz_interaction` volume, higher than the ~0.6% the build notes implied.
- **Module descriptions misfiled as quizzes (≈1/40):** "…reflect and take a quiz **to complete
  the course**." `description_exclusion` covers the "…to unlock" variant but not this one.

**Defects found:**
- **D1 (R-fixable, low risk):** widen `description_exclusion` to catch "reflect and take a quiz
  to complete the course". One clean false positive in-sample; likely a handful population-wide.
- **D2 (R-fixable, medium risk):** widen `resource_pattern` for explicit student-resource
  phrasings this sample surfaced ("summary sheet or quiz questions", student-activity framings).
  Risk: over-widening could pull genuine course quizzes into `quiz_content_generated`. Needs a
  precision re-check on newly-caught rows before trusting, per the standing recall/precision
  discipline.
- **D3 (LLM territory, not R-fixable):** the core quiz-for-me vs quiz-for-my-students judgment
  (off-syllabus science quizzes worded identically to course quizzes) is a semantic call. This
  is the L2 gold-standard's job, not more regex — confirms the plan's deferral was right.

**Verdict:** recall solid (fix live). Precision ~75%, error mode fully characterised and
expected. Not yet gold-standard-scored on L2 (quiz-vs-resource). Two small R fixes available
(D1, D2) pending decision.

---

## Band C — full agent sweep, 2026-07-09

Three subagents, single-rater first pass, larger samples (60 per common type, census for
rare), L1 precision + L2 accuracy against the LLM caches. Measured numbers below; the master
defect list follows.

### Measured figures

| Event type | L1 precision | L2 accuracy | Recall note |
|---|---|---|---|
| `quiz_interaction` | 80% (48/60); LLM-tier 85%, R-tier 68% | interaction_type 76–88%; course 31/31 where assigned | ~16.7% junk from merge defects, not detection |
| `quiz_content_generated` | 82.5% (33/40) | — | leak from quiz_interaction ~7% |
| `quiz_question_feedback` | 100% (40/40) | — | **wrong-answer feedback ~2× undercounted (HIGH)** |
| `module_complete` | 60/60 | role 60/60 | trustworthy core flag |
| **course backfill (my 2026-07-09 fix)** | **77% (121/157 judgeable)** | — | classroom_sel systematically mis-attributed |
| `deep_dive_complete` (census 27) | course 27/27 | **role wrong 24/27 (HIGH)** | Reading collision, never fixed |
| `module_or_deepdive_complete` (census 7) | 3/7 genuine | — | 4/7 are progress summaries, should drop |
| `toolkit_content_delivered` (census 24) | struct 24/24; as *toolkit* ~2/24 | — | residual is non-toolkit over-catch |
| `energizer_delivered` | — | **60/60** | clean |
| `wellbeing_moment_delivered` (census 110) | — | **110/110** | clean |
| `challenge_delivered` | 28/30; pool 4% substring FP | — | one-line regex fix |

### Master defect list (all Band C)

**HIGH — affects the shareable funnel**
- **QF-1** (R-fixable): `quiz_question_feedback` misses "Good try!/Nice try!/Close!/Almost there!"
  wrong-answer openers — ~146+ genuine misses, biasing any pass/fail rate toward "correct" ~2×.
  Refutes the code comment at `event_detection.R:498`. **Blocks a trustworthy pass/fail funnel.**
- **BF-1** (R core + LLM residual): course backfill mis-attributes ~23% of judgeable backfilled
  `module_complete`; classroom_sel completions (no v2 title, always arrive NA) inherit a
  co-session maths/reading course. Overstates Reading/Maths completions, understates Classroom.
- **DD-1** (R-fixable): `deep_dive_complete` role wrong on 24/27 — Reading sequential completions
  labelled deep_dive because title lookup pre-empts the linear-next-module check. Same bug fixed
  for Maths collision titles, never applied to Reading.
- **QI-1** (R-fixable): 528 `quiz_interaction` rows (16.7%) are R_prefilter placeholders the LLM
  cached as `not_a_quiz`; because not_a_quiz emits no LLM row, the placeholder survives. LLM junk
  verdict silently discarded.

**MEDIUM**
- **QI-2 / QCG-1** (R-fixable): 12 messages double-counted as both `quiz_content_generated` (R) and
  `quiz_interaction` (LLM) — stale cache pre-dating the resource_pattern widening. Two sides of one
  collision: the bot's own "here's your quiz for Module N" both leaks into resource and re-emits.
- **CM-3** (R-fixable): `module_complete` `value` extracts the *next-unlocked* module's title, not
  the completed one (~4/60). Proximate cause of DD-1.
- **CM-4** (R-fixable): progress-summary messages ("completed Module 1, 2, 3, and 4") leak into
  `module_or_deepdive_complete` (4/7). Mirror the existing summary exclusion.
- **QCG-2** (R-fixable): `resource_pattern` misses "would you like me to create quiz questions"
  offer phrasings → they leak to quiz_interaction.
- **QI-3** (process): 427 R_prefilter quiz_interaction rows never sent to the LLM — unadjudicated.
- **QI-4** (LLM-territory): off-topic teacher-requested quizzes scored genuine_quiz — prompt fix.

**LOW**
- **CH-1** (R-fixable, clean): `challenge_delivered` "I hear your" substring FP, 4% pool-wide.
  Word-boundary fix `"I hear you\\b|Do this now:"`.
- **TK-1** (pipeline): 2 genuine wellbeing rows stranded as `toolkit_content_delivered` (never
  sent to resolver).
- **TK-3 / QCG-3** (definitional): `toolkit_content_delivered` and `quiz_content_generated` names
  overpromise — both carry non-toolkit / non-quiz structural over-catch.
- **CM-6**: completion fires on "completed all strategies" before the module quiz — definitional.

### What the sweep establishes
- **L1 is largely sound**; `module_complete` and the toolkit branch L2 are genuinely strong
  (60/60, 60/60, 110/110). The core of the schema is trustworthy.
- **The funnel is NOT yet safe to share course-by-course**: BF-1 distorts which course
  completions belong to, QF-1 makes pass/fail counts ~2× biased, DD-1 makes deep_dive counts
  spurious. These three gate the funnel, and all three are R-fixable.
- **My backfill (BF-1) needs a real fix or a downgrade**, not the clean bill I gave earlier.

### Funnel-gating fixes applied and verified, 2026-07-09

All four HIGH defects fixed, chain rebuilt, each re-verified. Total events 27,035 → 26,696.

- **QI-1 fixed.** `build_resolved_event_schema.R` now drops `quiz_interaction` rows the LLM
  cached as `not_a_quiz`. quiz_interaction 3,159 → 2,631 (−528 exactly). Audit + cache
  untouched (provenance intact).
- **QF-1 fixed.** `detect_quiz_question_feedback` opener widened to catch Good try!/Nice
  try!/Good effort!/Close!/Almost there!/Not exactly!, all mapped to `not_quite`.
  quiz_question_feedback 907 → 1,096; incorrect bucket (`not_quite`) 3 → 192, so wrong
  answers roughly doubled — pass/fail no longer ~2× biased toward correct.
- **DD-1 fixed.** Linear-next-module framing now overrides a title-lookup `deep_dive` role
  (event_detection.R). deep_dive_complete 27 → 3 (genuine only); the 24 sequential Reading
  completions moved to module_complete (898 → 924).
- **BF-1 fixed** (the one I earlier mis-validated). Added v1 Classroom titles ("Sense of
  Control" ×1,541, "Positive Social Relationships", "Sense of Belonging", "Engagement &
  Self-Worth", "Creating a Healing Classroom", "Co-Create Rules", "Praise Progress and
  Effort") to `module_title_lookup` as course anchors. Classroom completions now self-tag and
  are visible to the single-course guard. classroom_sel completions 229 (was suppressed);
  Maths/Reading de-inflated to 173/172. **Mis-attribution on classroom-signature completions:
  ~23% → ~3%** (99/102 now correctly classroom_sel; 3 residual are genuine two-course
  sessions). Title-known cross-check 254/255 = 99.6%. Residual: 321 completions still depend
  on backfill (down from more), not individually session-audited this pass.

### QF-1 precision re-check, 2026-07-10

Owed follow-up on the QF-1 widening. `not_quite` = 192 rows, **189 of them via the new
openers** (Good try / Good effort / Nice try / Close / Almost there / Not exactly) — so the
widening carries essentially the whole incorrect-answer bucket (the old "not quite!" fired
only 3×, as the original comment predicted). Read a seeded sample of 30 of the new catches.

- **Precision: 30/30 genuine per-question quiz feedback.** The widening pulled in no junk —
  every row is the bot marking a teacher's answer and correcting it.
- **Value nuance (~1–2/30):** a few "Good try!/Good effort!" openers front a *correct or
  acceptable* answer (encouraging tone), so mapping all of them to `not_quite` slightly
  over-counts "incorrect". A value-accuracy wrinkle for the eventual gold standard, not a
  false positive; direction (wrong answers now captured) holds.
- **Off-syllabus share:** many sampled rows are chemistry / biology / grammar — the bot
  quizzing the teacher on their own subject matter, not an aprendIA course quiz. These carry
  no course tag, so they only affect the pass/fail funnel where they land in a course-tagged
  session. A course-attribution subtlety for `quiz_question_feedback`, flagged not fixed.

**Verdict:** QF-1 confirmed high-precision; `quiz_question_feedback` moves from "recall just
fixed, precision unchecked" toward Ready. Pass/fail counts are safe to report directionally.

### Backfill topic-consistency re-check, 2026-07-10

Sibling of the QF-1 check — tests whether BF-1's session-inferred course tags are right, using
the completion message's own topic words as the independent signal (no full session read).

- **321 backfilled completions** (tagged; message names no recognised title).
- **214 judgeable** (message has one clear topic): **196 agree / 18 disagree = 91.6%** — up
  from the ~77% the pre-fix agent measured. BF-1 worked.
- **103 unjudgeable** (topic-less "completed Module N" messages) — error rate unknown.
- The 18 disagreements still skew one way: **11 are Classroom content tagged Reading/Maths** —
  the classroom-victim pattern is much smaller but survives in multi-course sessions the
  single-course guard can't resolve.

**Implication:** completion-by-course counts carry a residual anti-Classroom bias (Reading/Maths
slightly inflated, Classroom slightly understated). "Classroom = shallowest funnel" holds
directionally; exact counts are ~92% + 103 unverifiable, not precise.

**BF-2 (logged, not fixed):** when a backfilled completion's own message topic contradicts the
session-inferred course, withhold the tag (or tag by topic) rather than trust the session. Would
catch these 18. Needs a code change + rebuild — deferred.

**Honest status after fixes:** the four defects that gated the course-by-course funnel are
resolved and verified by construction and cross-check. This remains single-rater first-pass
validation — the frozen gold standard still owed. But the funnel is now safe to share as
*directional*, which it was not before these fixes.

---

## Pass of 2026-09-03 — four defects found during the step-04 resolution

Context: full `00_run_guide.md` pass (01→06) against the 31 Aug 2026 data, landing the eight
fixes the guide's fix log held as applied-in-memory (DD-1, QF-1, QI-1, BF-1, CH-1, CM-4, CM-3,
BF-2). Build: **28,460 events / 4,454 contacts**, against 28,114 / 4,400 on 12 Aug.
`quiz_interaction` resolved to 2,651 against the R tier's 3,412 — the LLM reclassified ~22% of
candidate quiz turns as not-quizzes or classroom resources.

Step 03 staged 8,704 candidates but only **206 were genuine cache misses** (onboarding_enum
179, quiz_interaction 27, module_role 0, toolkit_branch 0). Both batches were resolved by
agent against the verbatim prompt docs, validated with `validate_llm_batch()`, and written via
`update_llm_cache()`. Cache backups: `data/nigeria/cache_backup_2026-09-03_pre_step04/`.

These four are **found and logged, not fixed.** None was fixed in this pass.

### OB-1 — the onboarding enum prompt misreads the bot's button labels

**The bot sends short button labels, not the authored option sentences the prompt doc lists.**
The staged pool shows a clean four-way set mapping in order to options 1–4:

| `materials_tier_reported` | n | `learner_level_reported` | n |
|---|---|---|---|
| "Very limited" | 405 | "Many students" | 471 |
| "Few material" | 386 | "Different levels" | 335 |
| "Some" | 111 | "Follow lesson" | 127 |
| "Many" | 133 | "Learn quickly" | 58 |

Confirmed arithmetically: "Many" (133) + bare "4" (58) = 191 = the cache's `many_materials`
count exactly.

So **"Some" is option 3's button label**, not an ambiguous fragment. The prompt doc's v1.1
worked example declares it ambiguous between options 2 and 3 and instructs `null`, reasoning
from vocabulary overlap with option 2's authored sentence — written without knowing the bot
sends "Some" as a discrete button.

**Measured consequence.** Of 355 distinct `content_hash` values in the onboarding cache,
**exactly one resolves inconsistently** — this one. 103 rows of identical input split
**64 `some_teaching_aids` / 39 `null`**, within a single prompt version. Same input, two
answers. `some_teaching_aids` is therefore under-counted, and materials tier is a segmentation
variable.

**Proposed fix.** Prompt v1.3: rewrite rule 2a and the "Some" worked example to recognise
button labels and positional mapping. A version bump invalidates the whole cache, so the
efficient path is a documented migration — bump the version, seed the new cache from the old
for every hash the rule change cannot affect, and re-resolve only the affected hash. Avoids
re-deriving identical answers for 354 of 355 hashes.

### OB-2 — 303 empty onboarding rows carry no information

**303 rows (1.1% of the schema) have no `source_message_id`, no `session_id`, and no `value`.**
All `R_prefilter`, across nine onboarding event types, 302 distinct contacts. They assert that
an onboarding fact exists for a contact while carrying nothing.

| event_type | n | | event_type | n |
|---|---|---|---|---|
| `gender_reported` | 62 | | `priority_outcome_reported` | 36 |
| `student_ages_reported` | 42 | | `materials_tier_reported` | 29 |
| `main_challenge_reported` | 39 | | `class_size_reported` | 21 |
| `grade_level_reported` | 37 | | `learner_level_reported` | 21 |
| | | | `materials_reported` | 16 |

**Consequence.** Onboarding event counts are inflated by ~1.1%. `gender_reported` reads 3,679,
but 62 of those carry no gender. Any onboarding-completion rate computed off this table
over-counts.

**Why it was not caught.** `05_merge_and_resolve.R`'s duplicate check keys on
`source_message_id` — the field these rows are missing — so they are invisible to it.

### QI-2 — the quiz_interaction enum has no bucket for teacher-supplied assessment content

Teachers paste external exam questions (JAMB past papers, ICT exam stems) and have the bot mark
them. This is quiz-shaped but is neither the bot's own course quiz nor content the bot generated
for the teacher's pupils. The three-way enum
(`genuine_quiz` / `classroom_resource` / `not_a_quiz`) has no home for it.

In the 27-item batch, two such items landed in **different buckets** — one `not_a_quiz`, one
`classroom_resource` — split on whether the bot happened to reframe the material for the class.
That criterion is unrelated to what the teacher was doing, which was the same in both cases.

Corroborates the persona-mapping pilot (`analysis/personas/pilot_stories_2026-09.md`, stories
1 and 2), which found `ever_completed_quiz` conflating in-course completion with any
quiz-shaped exchange, one instance traced to self-marked JAMB questions. This is **construct
invalidity**, distinct from the ~75% precision measured 2026-07-09.

Secondary ambiguity found in the same batch: the trailing-offer pattern (bot answers a subject
question, then closes "Would you like a quiz?") drove 9 of 14 `not_a_quiz` calls. Defensible
under the prompt's own worked example, but the `classroom_resource` definition reads as
covering it too. Moves roughly a third of the batch between buckets depending on reading.

### LC-1 — superseded cache rows are not evicted when a detector change alters candidate content

`update_llm_cache()`'s anti_join evicts by `key_cols + content_hash`. When an R-detector change
alters the text passed as a candidate, the new candidate gets a **new hash**, a new cache row is
written, and the **old row survives** — both then build into events.

**Measured.** 6 duplicate `(source_message_id, event_type, detection_method)` combos in the
2026-09-03 build, all quiz-related LLM pairs identical but for confidence. Two are messages
from this pass's own 27-item batch. 6 extra rows in 28,460 = 0.02%.

Negligible now. But it is a **mechanism that accumulates on every detector change**, and this
pass landed eight of them. Worth fixing before the next detector-touching pass rather than
after several.

### Status

All four are logged for the next event-schema update, not fixed here. OB-1 and QI-2 both bear
on `quant_limitation` fields in
`ai_led_analysis/qual_quant_synthesis/methodology.md` §9 and are recorded there.

### CF-1 — a fifth course appears in the funnel with zero starters and non-zero quiz activity

Found 2026-09-03 during the phase-2 script-backed refresh (`qual_quant_synthesis/findings/refresh_script_backed.md`, C-73).

The per-course funnel now returns a fifth row, **"Active/inclusive": 0 `course_start` events, 19
`quiz_interaction` events** — an undefined quiz rate on a zero denominator.

Two candidate causes, not yet separated:
1. `course_start` detection misses the Active/Inclusive course entirely, so its starters are
   uncounted or absorbed into another course; or
2. the quiz course tag misassigns to Active/Inclusive quizzes that belong elsewhere.

Either way **any per-course funnel figure is affected**, because the two candidates imply
different corrections — the first under-counts one course's starters, the second contaminates
another course's quiz counts.

Note the 2026-09-03 `06_check_output.R` course funnel printed only four courses
(Classroom mgmt, Reading, Maths, Wellbeing). The fifth row surfaces in `course_funnel.R` run
standalone, so the two funnel views disagree — worth establishing which is authoritative before
either is cited.

**Diagnose before publishing any per-course figure.** Q-051 and the course-funnel briefing both
depend on this.

### Corpus provenance defects found in the same pass

Not event-schema defects, but recorded here since they were found by the same work and bear on
what the refreshed corpus can support.

**`analysis/briefing_notes/briefing_note_2.R` contains a live bug.** It assigns to
`classified_full2` and then references `classified_full` throughout. The committed file
therefore cannot have produced Briefing #2's published numbers, and those numbers have no
reproducible provenance until the script is repaired or the analysis respecified.

**The Briefing #1 logistic regression does not correspond to its published table under either
specification.** Refreshed, the scale-up odds ratio moves from a published 9.09 to 73.58 (the
script's own specification) or 93.09 (the specification the note states). An intercept of
1.2e134 indicates near-separation on the date term. This needs refitting from a written
specification, not refreshing.
