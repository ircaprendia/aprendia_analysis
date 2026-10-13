# engagement_schema

Started 2026-10-06. Design notes live in `docs/engagement_schema_design.md`. This folder holds the code. It will move to the pipeline repo once a detector is validated.

## Purpose of the detectors

A detector proposes boundaries. Agents confirm and characterise them, as in `onboarding_schema/`. So the design priority is **recall**: a missed span is never read by an agent, while a false positive costs a few thousand tokens to reject. Precision matters only as review cost (the 2026-10-06 onboarding batch averaged about 19,000 tokens per item).

The dangerous failure is the **partial miss**: a contact with two detected courses and a third undetected looks covered, so no zero-match sweep ever reads them. `checks/residual_coverage_v0.R` measures it.

## Layout

- `detectors/course_selected_v0.R` — course-selected events from bot messages. Recall-first pattern family.
- `checks/residual_coverage_v0.R` — compares the courses a contact received activity for against the courses detected for them.

## Running

Both scripts write run outputs (event tables, flagged contacts) that contain contact ids. Set an output directory **outside any tracked path** first:

```r
Sys.setenv(engagement_schema_output = "/path/outside/the/repo")
```

The scripts stop if it is unset. The repo-root `/scratch/` is gitignored (since 2026-10-06), but an output directory outside the repo is safer still.

## Status

v0 covers the current era only (from 2026-05-01). The earlier era uses different wording ("Module N –" openers, "Strategy N/M" markers) and needs its own patterns, starting from the v1 flags in `functions/message_processing.R` of the pipeline repo. Era boundaries are not settled.
