# Event-schema check scripts

Diagnostic / validation scripts for `event_schema.csv`. **Run from the repo root**
(`Rscript ai_led_analysis/event_schema/checks/<script>.R`); they read `data/nigeria/event_schema.csv`
and `data/clean_message_data.csv`. A couple write a small sample CSV to a temp path — edit that
line if you want the output somewhere durable. These are first-pass, single-rater checks; the
frozen gold standard (see `../event_schema_validation_plan.md`) is the certified version.

- **`course_funnel.R`** — the by-course funnel: started → took a quiz → got one right / missed one → module complete → course complete. The headline analysis.
- **`backfill_course_precision.R`** — checks whether backfilled completion course-tags agree with the completion message's own topic (the BF-1/BF-2 check).
- **`quiz_feedback_precision.R`** — samples `quiz_question_feedback` rows for reading, to verify the QF-1 wrong-answer openers.
- **`codebook_vs_data.R`** — diffs the codebook's documented columns/event-types against what the data actually contains.
