# Event schema — design doc

Status (2026-07-03): **built and running.** R tier complete; four LLM resolution jobs
designed, validated, and run at full scale overnight 2026-07-02/03 — see each job's own
schema/prompt doc in `research/` for methodology and `event_schema_fixed_strings.md` for the
detection-side writeup. `data/nigeria/event_schema_audit.csv` currently holds 29,664 events / 3,673
contacts. Originally synthesized the 2026-07-01 course-taxonomy audit, the onboarding-field
reconciliation, the template-vs-dynamic detection audit, and the 2026-06-04 strawman schema
(`working_log.md`, Track 0 update). See `research/course_taxonomy/` for the underlying
course/version/module reference tables this design joins against.

## 1. Purpose

Replace the current pattern — wide, per-event-type boolean columns bolted onto `clean_message_data.csv` (`reading_mod1_start`, `female`, `male`, `select_reading`, etc.) — with a single long-format log of point-in-time facts about a contact. This fixes two concrete problems already found:

1. **Silent overwrite risk.** The codebook's gender flags are "carried from the specific onboarding message... and propagated to all their messages" — a first-report-wins model. If a teacher genuinely corrects their answer later, there's no record either the original or the correction happened.
2. **No audit trail.** When a detector breaks (eg the `reading_mod5_start` / `maths_mod5_start` regex bug — see `research/course_taxonomy/module_crosswalk.csv`), there's no way to trace which messages produced which flags without re-reading the detector code.

## 2. Schema

One row per fact:

```
event_schema:
  contact_id          — join key to contacts_data
  event_type          — a value, not a column (see §3)
  event_date          — when this was reported/detected
  value                — the actual content (eg "female", module number, quiz score)
  detection_method     — "R" | "LLM" | "R+LLM" (see §4)
  confidence           — for LLM-detected events; NULL for fixed-string R matches
  source_version_id    — FK to course_taxonomy/course_version.csv, course events only
  source_message_id    — semicolon-delimited message IDs, eg "48213;48214;48215" — one row per
                          event regardless of how many messages produced it. NOT a first-to-last
                          range: only the specific messages actually used as evidence, since a
                          range would silently sweep in an unrelated message sent in between
                          (eg a stray off-topic aside mid-quiz-exchange).
  session_id           — the session the source message(s) belong to (2026-07-02: already
                          assigned per-message in clean_message_data, free to carry over —
                          no new computation needed)
```

`event_type` values are namespaced, eg `gender_reported`, `reading_v2_mod1_start`, `pathway_selected`. New event types are new *values*, not schema migrations.

`session_id` is what makes the Stage 3 rollup (events → session-level features → session classifier input, corrected 2026-07-01) an actual join rather than a timestamp-matching exercise: `event_schema` groups cleanly by `session_id` to produce features like `contains_quiz_pass = TRUE` for `session_data` to consume, and it's also the direct cross-reference for validating session-type classifications against the events actually detected within them.

**Downstream:** `contacts_data`'s existing columns (gender, per-module counts) become materialized views computed from `event_schema` — eg `contacts_data.gender` = most recent `gender_reported` event per contact — rather than independently detected. Same columns the dashboard already expects; more trustworthy provenance underneath. `clean_message_data.csv` stays frozen at its current legacy columns; nothing new gets added there. `session_data`/`session_data_long` are unaffected — session-type classification is a different axis (what kind of session this was) from event tracking (did a specific milestone happen), and the two can be joined later by timestamp if needed, not merged.

## 2a. Scope decision (2026-07-02): course-level, not pathway-level

Dropped from active scope: `pathway_menu_sent`, `pathway_selected`, `course_menu_sent`, `quick_help_delivered`, a prospective `classroom_toolkit_entered`, `pii_reminder_sent`, `onboarding_gate_redirect`, `reflection_prompt_sent`. Not deferred — dropped, unless a specific future question needs them.

The last three were part of the original Tier 1 fixed-string list (`event_schema_fixed_strings.md`) but never had a strong course-level justification even before the pathway-vs-course reframing: `pii_reminder_sent` serves a PII-monitoring use case, a different project from course tracking; `reflection_prompt_sent` was already flagged at the time as weak ("doesn't identify which module") and strictly superseded once `module_start`/`deep_dive_viewed` exist; `onboarding_gate_redirect` is a UX-friction diagnostic, tangential to "which courses do people take." `event_schema_fixed_strings.md` still documents their sourced templates for reference — the strings themselves remain useful if one of these becomes a live question later, only the build priority changed.

Reasoning: the actual analytical goal is course-level ("which courses do people take, in what order, and how does that relate to churn"), which needs only `course_selected` (done) plus progression events — none of it depends on the pathway layer. Chasing pathway-level signals turned out to be genuinely messier than course events: `pathway_menu_sent` had four incompatible message shapes sharing vocabulary, and the Classroom Toolkit entry point turned out to have at least two distinct routes (explicit pathway choice, and a proactive bot-initiated suggestion injected elsewhere in conversation, unrelated to the formal menu) — resolving that ambiguity would be its own project, disproportionate to a question nobody's actually asked yet. `select_course`'s original purpose (a binary course-vs-question demand signal, later superseded by the three-way pathway system) is the same category of question — real, but explicitly not being reconstructed, consistent with the 2026-07-01 "actuals over archaeology" call.

If pathway-level demand ever becomes a live question, this section is where that decision gets revisited — not a reason to build it defensively now.

## 2b. Scope decision (2026-07-02): Toolkit content, occurrence not save/reuse

`classroom-toolkit.md` documents a "Save/Reuse" retention mechanic (replacing an unsupported "remind me later" function). Explicitly deferred, not dropped: the priority need is whether a contact used Challenge/Toolkit at all and how often (`challenge_delivered` / `energizer_delivered` / `wellbeing_moment_delivered`, one row per occurrence, already answers both via `count(contact_id)`). Whether a contact deliberately saved a specific item for reuse is a nice-to-have, not investigated in the data yet — revisit if a specific question needs it.

## 3. Event type taxonomy

### 3a. Profile-fact events (onboarding)

From the reconciliation pass (`working_log.md`'s old 6-field list vs Bianca's current `onboarding_profile_fields.md` vs the live `onboarding-agent.md` script):

| event_type | Status | Notes |
|---|---|---|
| `gender_reported` | Extend existing detection | Currently binary `female`/`male` dummies; live product supports 4 values (male/female/other/prefer-not-to-say). Needs a proper enum, not two independent flags. |
| `grade_level_reported` | New | No current tracking. |
| `class_size_reported` | New | No current tracking. Not in the old 6-field list at all — a genuine product addition, not a rename. |
| `materials_tier_reported` | New | No current tracking. **Naming inconsistency to flag to Bianca**: `onboarding_profile_fields.md`/`onboarding-agent.md` call this `instructional_materials_tier`; `system_prompt.2.0.md`'s own state-fields table calls it `instructional_materials`. Confirm the live column name before locking this. |
| `learner_level_reported` | New | No current tracking. Occupies the "Q5" slot that "priority outcome" used to occupy (see below) — a different concept, not a rename. |
| `pathway_selected` | New (as a clean field) | Step 4 choice (learn_a_skill / solve_a_challenge / classroom_toolkit). Currently only loosely proxied by legacy `select_*` course flags, which the codebook itself flags as version-pinned and unreliable (`aprendia_codebook_v1.md:30`). |
| `onboarding_status_changed` | New | State-machine field (incomplete → profile_complete → complete), not a profile value — tracks transitions, not a single fact. |

**CORRECTED 2026-07-02 — the "confirmed dropped" call below was wrong.** This section originally claimed `student_ages_reported`, `main_challenge_reported`, and `priority_outcome_reported` had "no trace in current onboarding flow" based on reading `system_prompt.2.0.md`'s spec, which describes onboarding as a newer `onboard` worker. Checking actual message data instead of the spec found all three questions asked verbatim, in messages dated as recently as 2026-04-30 — Nigeria was still running (at least some of the time) the older `onboarding-agent.md` six-question script the spec assumed had been retired. Live data also confirmed `class_size_reported`, `materials_tier_reported`, and `learner_level_reported` (the "new" v2-generation fields below) are genuinely asked too, with their own distinct question text. Both generations of the onboarding script are live in the data, not one superseding the other cleanly — per the 2026-07-02 decision, `functions/event_detection.R`'s `detect_onboarding_facts()` was built against everything that's ever actually been asked (9 fields total, all listed in `event_schema_fixed_strings.md`), rather than picking one generation as canonical. Which generation asked which field, and when the cutover happened, is a "nice to know if it comes up" detail, not something worth gating detection on.

### 3b. Course-milestone events

Grain: `contact_id × source_version_id × module × event_type`. Full status per module already captured in `research/course_taxonomy/module_crosswalk.csv` — this design doesn't repeat it, just references it.

Event types per course: `module_start`, `deep_dive_viewed`, `quiz_attempt`, `quiz_pass`, `quiz_fail`, `plan_submitted` (Wellbeing and PDF-based Classroom modules only), `fallback_triggered` (sub-typed: confusion / request-example / mastery-threshold / quiz-retry, per `global_pathway_instructions.md`), `course_complete`.

**Per the 2026-07-01 scope decision:** build these only for the current (v2) course generation. The legacy (v1) generation keeps its existing `mod*_start` columns as-is, annotated via `module_crosswalk.csv`, not expanded with new event types. No v1 archaeology.

**Build order — reversed 2026-07-02, per Jo's (Education unit TA) stated priorities:** completion events first, not start events. Jo's ask was module completion, course completion, onboarding answers, quiz scores — none of which require `module_start`/`course_selected` to exist first; they're independent detections landing in the same table. Revised order: (1) `course_complete`, (2) `quiz_pass`/`quiz_fail`/quiz score value, (3) module-level progression/completion, (4) `module_start` (pre-filter already built, on the shelf) and `course_selected` (done) — these last two are supporting/context signals, not the primary deliverable.

**Structural change from v1 to v2 that directly affects `course_complete` (flagged 2026-07-02):** v1 courses were linear — core modules unlocked strictly in sequence (`mod1` → `mod2` → ...), so reaching the last module implied every prior one was already done. A single terminal event was sufficient evidence of full completion. v2 courses are only linear for their core modules; once those unlock the deep dives, **all deep dives become available simultaneously, in any order** (per the course-instruction files: "unlocks all 5 Math deep dives simultaneously," "unlocks all 3 AIL deep dives simultaneously," etc. — see `research/aprendia_knowledge_base_catalog.md`). Someone finishing deep dive 3 tells us nothing about whether they ever touched 1, 2, 4, or 5.

This means a single "last thing completed" signal can no longer stand in for `course_complete` the way it could for v1. Two options: (a) track a completion event for every individual deep dive and derive `course_complete` as "all present," or (b) rely on the summative quiz files (`summative_quiz_math_for_every_learner.md`, `summative_quiz_active_inclusive_learning.md`), which are explicitly "gated on all N modules" — a passed summative quiz would already imply everything underneath it was done, *provided that gate is reliably enforced by the bot* (unverified; same reliability caveat as everywhere else in this doc). Option (b) is cheaper if the gate holds; needs a validation check before relying on it.

**This also caveats a pre-existing project finding, not just this design.** The 2026-06-24 engagement-depth feasibility note (`working_log.md`) proposed "≥2 modules started" as a depth signal, which implicitly assumes cumulative, ordered progress. For v2 courses, "2 modules started" could mean two sequential core modules (real progression) or two unrelated, unordered deep dives (no progression signal at all) — that proxy needs revisiting once it's applied to v2 courses rather than v1.

## 4. Detection method — the R/LLM split

This is the section that changed most based on today's audit. **Original assumption going in: template-driven bot output → R, sourced from Bianca's real templates, would be reliable for the current generation.** That assumption doesn't hold.

The template-vs-dynamic audit (2026-07-01) found the current bot's system prompt *mandates* per-teacher personalization as a design requirement, not an incidental side effect: `system_prompt.2.0.md` §7 — "Adapt by default, every time... if you cannot name at least one specific profile field in the Adapt step, rewrite it before sending" — and §10 explicitly requires quiz paraphrasing, forbidding near-verbatim reuse of module text. Real message data confirms it: 146 instances of the same nominal event (Math Module 1 intro) were compared, and every one was worded differently.

**What's actually fixed (R-viable) — verified 2026-07-02 against Bianca's files directly, see `ai_led_analysis/event_schema/event_schema_fixed_strings.md` for the full sourced inventory:**
- `pathway_menu_sent`, `pathway_selected`, `course_menu_sent`, `course_selected` (the cleanest one — one line, one variable slot, closed set of 5 values) — all from `pathway-selection-agent.md`, authored verbatim.
- `pii_reminder_sent` — `system_prompt.2.0.md` §2, authored verbatim, one variable slot.
- `onboarding_gate_redirect` — `quick-help-agent.md` §0, two exact fixed variants.
- `reflection_prompt_sent` — `global_pathway_instructions.md`, closed set of exactly 5 authored sentences.
- `quick_help_delivered` — structural only: the four slot labels ("I hear you:" / "Do this now:" / "If that's hard:" / "Quick check:") are fixed and authored; the content inside each slot is generated.
- `MEDIA OUTPUT` captions — the *mechanic* is fixed, but captions are defined per-module in each course's own file, not one global string. Deferred, not worth per-file extraction yet.

**Corrected from the original 2026-07-01 draft:** quiz-feedback openers ("Correct!" / "Not quite") do **not** belong in the R-viable tier. They were only observed empirically in real messages, never found as an authored instruction anywhere in Bianca's files — `system_prompt.2.0.md` §10 actually mandates generated, rubric-based feedback. This is a model habit, not an enforced template, and could drift without any change on Bianca's side. Moved to the LLM-detected tier, flagged for the periodic drift-monitor (§6 discussion, 2026-07-01) rather than trusted as a stable regex target.

**What requires LLM-based detection:**
- Module intros, concept/strategy delivery, `empathy_arc` narrative scenes
- Quiz stems (explicitly required to be paraphrased, not scripted)
- Quiz feedback, including the opener (see correction above)
- Completion messages
- Anything downstream of course selection — which is nearly everything a teacher receives

**Practical consequence:** the R-viable event list is small but genuinely solid — sourced from authored text, not inference. Everything else in §3b — the bulk of course-milestone tracking — needs the LLM classification pipeline (Track 4: `ellmer` + Batch API, per `ai_led_analysis/classification/llm_classification_phase0.md`), not a lightweight regex layer. This is materially more expensive than the original plan assumed, and mirrors the `mod5` bug's lesson at a larger scale: it wasn't a one-off authoring slip, it's what an adaptive-generation architecture does to any string-matching detector by design.

**Sequencing — finalized 2026-07-02, four stages, each independent of the next:**

1. **Regex pass, message by message.** The R-viable fixed-string events above. No model call.
2. **LLM pass, message or narrow bundle.** Everything requiring judgment (`module_start` v2, `quiz_pass`/`quiz_fail`, `deep_dive_viewed`, `course_complete`). Scoped to the smallest reliable window — a single message for self-contained events, a small bundle (question + answer + feedback) where the event can't be judged from one message alone. Blind to the rest of the session; never told what the eventual session-type label will be.
3. **Consolidate into sessions.** Both stage 1 and stage 2 output land in the same `event_schema` table regardless of `detection_method`, grouped by `session_id` into session-level features (`contains_quiz_pass = TRUE`, etc.) — the same role `has_quiz`/`has_completion` already play in `session_data`.
4. **LLM session classification.** Reads the raw session text *and* the consolidated event list from stage 3 together, and produces `session_type`.

**This supersedes the v2 plan in `llm_classification_schema_v1.md`/`llm_classification_prompt_v1.md`** (drafted 2026-06-17), which planned to fold the four-things event fields into the *same* per-session call that produces `session_type`. That's the architecture stages 3-4 above deliberately avoid: if one call decides both, the model can rationalize events to fit whatever label it already picked, which defeats using event presence as an independent check on classification quality (a `Module progression` session with zero detected events would no longer be a visible red flag — it'd just be internally consistent with itself). When Track 4 moves from v1 to this design, `llm_classification_schema_v1.md`/`_prompt_v1.md` need updating to reflect the two-pass split, not just extending their single-call structure with more fields.

The R-only events (stage 1) can be built immediately, independent of the LLM track's timeline.

## 5. Open questions

- **Country scope.** Everything audited so far is Nigeria-specific. Does Bianca's 5-course structure and onboarding flow apply identically in Ecuador/Niger, or does each country run a distinct bot config? (`niger_system_prompt.md` was flagged earlier as possibly carrying leftover Nigeria-specific fields — NIN, TRCN — suggesting country configs do diverge in at least some respects.) Not yet investigated.
- **Pipeline placement.** Where does event detection run in the existing `01_clean → 05_dashboard` chain? Not yet decided.
- **Materials-tier field name.** `instructional_materials_tier` vs `instructional_materials` — confirm the live Supabase/product column name with Bianca before locking the schema.
- **Validation.** No gold-standard sample yet exists for course-milestone LLM detection, separate from the session-classification gold-standard already planned in Track 4 Phase 0. May be the same sample, may need its own.

## 6. What NOT to build right now

- Legacy (v1) course-milestone detectors beyond `module_start` (archaeology, explicitly de-scoped 2026-07-01).
- Detectors for `student_ages_reported`, `main_challenge_reported`, `priority_outcome_reported` (confirmed dropped from the live product).
- A parallel R-based detection pipeline for course milestones beyond the fixed-string set in §4 (would repeat the `mod5` bug pattern at scale).
