# Course taxonomy crosswalk

Tracks how aprendIA's course/module structure has changed over time, separating the stable concept from its versions so renames, restructures, additions, and retirements don't require restructuring the reference data itself.

## Files

- **`course_lineage.csv`** — one row per stable course concept (eg `reading`), regardless of how many times it's been renamed or restructured.
- **`course_version.csv`** — one row per generation of a lineage (eg legacy 5-module Reading vs current Building Strong Readers), with status and empirically-derived activity dates.
- **`module_crosswalk.csv`** — one row per raw data column, or per version with no column at all. This is the actual bridge to `clean_message_data.csv` / the codebook.

Join path: `module_crosswalk.version_id` → `course_version.version_id` → `course_version.lineage_id` → `course_lineage.lineage_id`.

## Provenance

Built from a full audit of `research/aprendia_codebook_v1.md`, `functions/message_processing.R`, Bianca's course files in `aprendia_knowledge_base/`, and empirical date ranges from `data/clean_message_data.csv` (2026-07-01). See `working_log.md` for the audit's full findings.

## Known open questions (do not treat as resolved)

- Whether a distinct, earlier wellbeing course existed before `wellbeing_v1_current` (`wellbeing_v0_possible`) — single unverified reference in `ai_led_analysis/classification/llm_classification_phase0.md`.
- Whether `classroom_sel_v2_current` is a genuine second generation or just a labelling correction of v1.
- Whether `reading_mod1_start` still firing through the end of the data window reflects true continuity with `reading_v2_current`'s module 1, or coincidental phrase overlap with the legacy (v1) detector.

## Known bug, not a taxonomy fact

`reading_mod5_start` and `maths_mod5_start` look retired but aren't — see `module_crosswalk.csv` notes and `functions/message_processing.R` lines 137-143 / 175-182. Fix this in the detector code; don't encode it into future taxonomy versions as if the modules were dropped.
