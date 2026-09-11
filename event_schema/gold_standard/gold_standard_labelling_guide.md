# Gold-standard labelling — how to do it

*For: Philip. A self-contained guide for labelling event-schema sessions offline. Everything you need is on this page; you do not need the internet once the files are generated.*

## What this is and why it matters

You are building the frozen truth set that every event-schema accuracy claim will rest on. The detectors have only ever had small spot-checks; no LLM-resolved value has a measured error rate. Until a human-labelled set exists, the funnel numbers the product team is starting to quote carry no defensible precision or recall figure. This is the keystone.

This session is the **rater-1 pass of the reliability round** — about 30 sessions, labelled once by you. A colleague later labels the same sessions independently, you compare, and disagreements refine the codebook before anyone scales up. So the goal now is not volume. It is to label carefully and note every point where the rules feel ambiguous.

## The one rule that matters: label blind

Read each thread and record what you see happening, from the messages alone. **Do not open `gold_answer_key.csv` until you have finished labelling.** That file holds the detector's output. If you read it first, you will anchor to it and rubber-stamp, which destroys the entire point — an independent check has to be independent.

## Setup (do this before you lose signal)

1. In RStudio, with the project open, run once:
   ```r
   source("ai_led_analysis/event_schema/gold_standard/build_gold_sample.R")
   ```
   This reads the raw messages on your machine and writes three files into `ai_led_analysis/event_schema/gold_standard/`. The raw messages never leave your laptop.
2. Open **`gold_label_tool.html`** in any browser (double-click it). It works with no internet.
3. Label. Your work autosaves in the browser as you go. **Hit "Export labels CSV" every few sessions anyway** — the autosave is a safety net, the export is the real output. It downloads `gold_labels.csv`.
4. Backup route, if the browser tool ever misbehaves: `gold_sample_sessions.csv` has the same threads as a flat table; you can label in Excel instead.

Realistic target: all ~30 sessions if the flight is long, but even 15 carefully-labelled sessions is a genuine rater-1 start. Quality over count.

## Using the tool

Each card shows one session's thread — Teacher messages on the right, Bot on the left. Below it are two label sections. **Onboarding** is drilled to one row per question: tick the questions the bot actually asked, type the teacher's raw answer, and record the normalised value — a dropdown for the three enum fields (gender, materials tier, learner level), a text box for the rest. **Other events** is the simpler form: tick what occurred and add a value. Use the notes field for anything ambiguous — those notes are the most valuable output of this pass, because they are what fixes the codebook. A session where nothing happens (a greeting, an off-topic message) is a real and useful label: leave all boxes unticked and add a note if you like.

Why onboarding is drilled: it is the one family with a normalisation layer to check. Recording the raw answer *and* the normalised value lets us score whether the detector mapped, say, "50 pupils, mostly boys" to `class_size 50`, or "I use a board and my voice" to `materials_tier very_limited`. That mapping is Layer 2, and it is currently unmeasured.

## Codebook — what counts as each event, and what to record

Record the value in the plain form shown. Where a course applies, use one of: `maths`, `reading`, `classroom`, `wellbeing`, `active_inclusive`.

**Course path**
- `course_start` — the teacher picks a course and it begins. *Record:* the course. *Edge:* picking a course from the menu counts even if they never go further.
- `module_complete` — the teacher finishes a module (the bot sends a completion/congratulations line and moves on). *Record:* the course, and the module name if visible. *Edge:* a module ending in a quiz still counts as complete once the bot signals completion.
- `deep_dive_complete` — a deep dive (the advanced follow-on after core modules) is finished. *Record:* the course. *Edge:* if you cannot tell whether it was a module or a deep dive, tick `module_or_deepdive_complete` instead and note why.
- `course_complete` — the whole course is finished (all required parts). *Record:* the course. *Edge:* rare; the bot sends a distinct course-completion message, not just a module one.

**Onboarding** (a teacher may see the older 6-question script or the newer 5-question one — label whatever is actually asked and answered; put the teacher's words in the raw-answer box and the value below in the normalised box)
- `gender_reported` — *Record:* `female` / `male` / `other` / `prefer_not_to_say`.
- `grade_level_reported` — the grade or level the teacher's students are in. *Record:* as stated (eg `Primary 4`, `Grade 3-5`).
- `student_ages_reported` — *Record:* the age or range (eg `9-12`).
- `class_size_reported` — *Record:* the number (eg `50`). *Edge:* if they give a gender breakdown with no total, record the sum.
- `materials_tier_reported` — the multiple-choice materials level. *Record:* `very_limited` / `few_materials` / `some_teaching_aids` / `many_materials`.
- `learner_level_reported` — the multiple-choice learner level. *Record:* `needs_extra_help` / `mixed_levels` / `mostly_following` / `mostly_advanced`.
- `main_challenge_reported`, `materials_reported`, `priority_outcome_reported` — free-text answers. *Record:* the gist of what they said, in a few words.

*Onboarding edge, important:* a menu navigation tap ("Learn a Skill", "Solve a Challenge", "Classroom Toolkit") is **not** an onboarding answer, even though it can look like one. If a "materials" or "priority" answer is really the teacher choosing a menu option, do not tick it — note it.

**Quiz**
- `quiz_interaction` — a genuine quiz happens: the bot poses a question to check the teacher's own understanding and they engage. *Record:* the course, and note whether this is a quiz **for the teacher** or a quiz the bot generated **as a resource for the teacher's students**. This boundary is the hardest judgement in the set — the two are worded almost identically. Only the first is a real `quiz_interaction`; the second is `quiz_content_generated`.
- `quiz_question_feedback` — the bot marks an answer. *Record:* `correct` or `incorrect`. *Edge:* "Good try!", "Almost!", "Not quite" are all **incorrect**; only clear praise ("Correct!", "Well done!") is correct.
- `quiz_content_generated` — the bot produces quiz questions as teaching material for the classroom, not to test the teacher.

**Toolkit** (only offered by the newer bot, roughly from May 2026 — you will see these only in later sessions)
- `challenge_delivered` — the bot delivers a classroom challenge.
- `energizer_delivered` — the bot delivers an energizer activity.
- `wellbeing_moment_delivered` — the bot delivers a wellbeing moment.
- `toolkit_content_delivered` — other delivered toolkit content that is none of the above.

## When you land

Send me `gold_labels.csv` (and I'll want your notes especially). I score it against `gold_answer_key.csv` and report, per event family: Layer-1 precision and recall, and Layer-2 value accuracy with a confusion matrix — each with its sample size. Then we freeze the set, and it becomes the regression baseline every future prompt or detector change is re-scored against.

## PII note

The threads are real teacher messages. They stay on your laptop — the generator reads them locally and the labeller runs in your browser with no network. Keep `gold_sample_sessions.csv` and the answer key out of any shared/synced folder, consistent with the plan's controlled-environment rule.
