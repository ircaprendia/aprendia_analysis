# Event schema validation plan

Status (2026-07-09): **drafted, not started.** A plan of record for validating all 21
event types in `data/nigeria/event_schema.csv` to a defined precision and recall standard.
Companion to `event_schema_fixed_strings.md` (which records each detector's build-time
checks) and `event_schema_design.md` (the schema contract). The keystone deliverable is a
frozen, labelled gold-standard sample; this document specifies how to build it and what to
score against it.

## 1. Why this is needed

The detectors are unevenly tested. Most R detectors have a precision spot-check; only two
(`course_start`, `course_complete`) have been checked exhaustively on both sides. No
LLM-resolved dimension has a gold standard at all — every LLM value rests on test batches of
15–30 items, not a measured error rate. The standing rule from `course_start`'s postmortem
holds: a clean precision check says nothing about recall, and the size of a recall miss is
not predictable in advance (Reading titles were a 13× undercount; Maths was negligible,
using the identical method). Until a frozen truth set exists, we cannot state a defensible
precision or recall figure for the table the product team is starting to quote.

## 2. The two validation layers

Each event flows through up to two stages, and each stage fails differently.

**Layer 1 — the R detector (all 21 types).** Two questions: of the events it flags, how many
are real (precision)? Of the real events in the data, how many does it flag (recall)?

**Layer 2 — the LLM resolution (11 of 21 types).** Where an LLM assigns a value, category,
course, or role, a separate question applies: given a genuine event, is the resolved value
correct? A detector can have perfect recall and still mislabel every value. Layer 2 is
scored only on events Layer 1 correctly flagged, so the two are measured independently.

The gold-standard sample serves both layers. Labelling a session records what truly
happened (the Layer 1 truth) and the correct value of each event (the Layer 2 truth) in one
pass.

## 3. Per-type validation status and what each still owes

Six onboarding fields carry an LLM enum/numeric resolution; three (`main_challenge`,
`materials`, `priority_outcome`) are raw R text capture with no normalisation layer, so they
have no Layer 2. The table names the specific check still owed, not a generic "validate".

| Event type | Family | LLM layer | Precision now | Recall now | Owed |
|---|---|---|---|---|---|
| `course_start` | course | no | exhaustive | exhaustive (239/239) | regression only |
| `course_complete` | course | no | exhaustive (85) | broadened 3 Jul | census L1 confirm; no L2 |
| `module_complete` | course | role only | 20/20 spot | partial | L1 recall; L2 role incl. Math-3-title collision |
| `deep_dive_complete` | course | role only | spot | partial | census (n=27); L2 role reliability |
| `module_or_deepdive_complete` | course | pending | n/a (unresolved bucket) | n/a | census (n=7); confirm LLM resolves or drops each |
| `gender_reported` | onboarding | enum | 15/field spot | not closed | L1 recall; L2 enum accuracy (incl. 4th value coverage) |
| `grade_level_reported` | onboarding | numeric | 15/field spot | not closed | L1 recall; L2 numeric accuracy |
| `class_size_reported` | onboarding | numeric | 15/field spot | not closed | L1 recall; L2 numeric accuracy |
| `student_ages_reported` | onboarding | numeric | 15/field spot | not closed | L1 recall; L2 numeric accuracy |
| `materials_tier_reported` | onboarding | enum | 15/field spot | not closed | L1 recall; L2 enum accuracy; confirm field name w/ Bianca |
| `learner_level_reported` | onboarding | enum | 15/field spot | not closed | L1 recall; L2 enum accuracy |
| `main_challenge_reported` | onboarding | none (raw text) | 15/field spot | not closed | L1 recall; decide if a category L2 is wanted |
| `materials_reported` | onboarding | none (raw text) | 15/field spot | not closed | L1 recall; legacy field — confirm still wanted |
| `priority_outcome_reported` | onboarding | none (raw text) | 15/field spot | not closed | L1 recall; legacy field — confirm still wanted |
| `quiz_interaction` | quiz | type + course | 14/20 (70%) | known gap | L1 recall (the "quiz"-word gap); L2 quiz-vs-resource |
| `quiz_question_feedback` | quiz | no | 20/20 + 15/15 spot | not closed | L1 recall (correct/almost/not-quite coverage) |
| `quiz_content_generated` | quiz | reclassify | 10/10 spot | incomplete | L1 recall; confirm reclassification precision |
| `challenge_delivered` | toolkit | no | 30/30 spot | widened 3 Jul | L1 recall confirm; near-ready |
| `energizer_delivered` | toolkit | branch | 8/8 spot | to-standard | L2 branch accuracy (78% currently unresolved) |
| `wellbeing_moment_delivered` | toolkit | branch | 8/8 spot | to-standard | census (n=110); L2 branch accuracy |
| `toolkit_content_delivered` | toolkit | pending branch | 8/8 spot | to-standard | census (n=24); the unresolved branch remainder |

## 4. Sampling design

Split the 21 into two regimes by base rate, because a single random sample cannot serve
both.

**Census regime (label every candidate).** The four rarest types — `course_complete` (85),
`deep_dive_complete` (27), `toolkit_content_delivered` (24), `module_or_deepdive_complete`
(7) — plus `wellbeing_moment_delivered` (110), together carry roughly 253 candidate events.
Label all of them. A 200-session random draw would contain perhaps three `course_complete`
events, far too few to estimate an error rate. Census is cheaper here than sampling and
removes the base-rate problem entirely.

**Stratified-sample regime (cap per family).** The common types — the six LLM onboarding
fields, `quiz_interaction`, `quiz_question_feedback`, `module_complete`, `challenge_delivered`
— get a capped random sample of about 100 candidate events each, drawn stratified by course
where a course applies. Oversample the named hard cases inside each cap: the three
collision Math titles for `module_complete`, and the quiz-for-me-versus-resource-for-my-
students boundary for `quiz_interaction`.

**Negatives (measure false positives).** Add about 50 sessions with no detected event of the
family in question, so precision has a genuine denominator. Recall needs a second negative
frame: draw from a superset likely to contain true events — for completions, contacts who
started a course and reached late modules — and hand-count the events the detector missed.
Precision samples from what the detector flagged; recall must sample from where truth lives,
independent of the detector.

## 5. Rater workflow

**Label blind to the model.** Raters read the raw session and record events from scratch.
Showing them the detector's output anchors them into rubber-stamping and destroys the
independence the whole exercise depends on.

**Codebook first, one page per family.** Define what counts, what does not, and the recorded
value/course/role, each with a worked edge case. The boundaries are already written up in
`event_schema_fixed_strings.md`; lift them into rater-facing language.

**Double-label for reliability.** Two raters independently label the same 30–40 sessions.
Measure agreement (Cohen's kappa, or percent agreement per field), adjudicate every
disagreement together, and revise the codebook where agreement is low. This is the natural
entry point for colleagues, and it doubles as codebook QA before the bulk labelling starts.

**One flag before mobilising anyone.** The sessions are raw teacher messages and carry PII.
Raters need appropriate data access, and labelling must happen in a controlled environment
(Box, or a de-identified extract), never an open shared spreadsheet. Settle the access model
before recruiting raters.

## 6. Scoring and freeze

Compare detector and LLM output against the labels and report, per event family: precision,
recall, and F1 for Layer 1; a value/course/role accuracy and confusion matrix for Layer 2.
State each figure with its sample size, since the census types will carry wider intervals
than the capped ones.

Then version and freeze the labelled set. Its enduring value is regression: every future
prompt change or detector edit is re-scored against the same frozen truth, so a change that
helps one dimension and quietly breaks another becomes visible. Without the freeze, each
edit restarts the trust question from zero.

## 7. Sequencing and shared payoff

The order that front-loads risk: codebook and sampling script first, then the double-label
reliability round on 30–40 sessions, then bulk labelling, then scoring. Do not scale
labelling until the reliability round confirms the codebook holds.

The sample doubles as the session-classifier gold standard, already named as a prerequisite
for re-fitting the Nigeria clustering (`working_log.md`, 2026-07-04). One labelling effort
unblocks three workstreams: event-schema trust, session-type classification, and the
clustering re-fit that sits behind both.

## 8. Open decisions before starting

- **Resolved 2026-07-09: keep all three legacy raw-text onboarding fields** (`main_challenge`,
  `materials`, `priority_outcome`) in scope for validation.
- Decide whether `main_challenge_reported` warrants a category L2 layer or stays raw text.
- Confirm the `materials_tier` / `instructional_materials` field-name question with Bianca
  (open since 2026-07-02) so the enum is scored against the right target.
- Country scope: this plan is Nigeria-only. Whether Ecuador and Niger need their own truth
  sets depends on whether their bot configs diverge — itself an open question.
