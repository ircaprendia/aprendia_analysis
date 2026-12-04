# onboarding_schema/production

The weekly onboarding extraction. **Start with `weekly_runbook.md` in the pipeline repo (`scripts/onboarding/`)**, then run `06a_weekly_intake_status.R`.

**Moved 2026-12-04:** the scripts and the runbook now live in the pipeline repo, `scripts/onboarding/`, run from its root as steps `06a` to `06e`. The working data (ledgers, tables, detector tables, to-do files, `results/` and `batch_history/todo/`) is in `data/nigeria/onboarding/`, which this repo reaches through its `data/` link. The originals are archived in `backups/moved_to_pipeline_2026-12-04/` (git-ignored). The lists below describe this folder as it was before the move.

**Live files (this folder's top level):**
- Process: `weekly_runbook.md`, `launch_template.md`, `bot_bugs_escalation_tracker.md`.
- Scripts: `weekly_intake_status.R` (read-only status), `generate_extraction_todo.R`, `build_long_dataset.R`, `episode_start_detection.R`, `build_row3_feed.R`, `archive_to_box.R`.
- Ledgers (what has been read): `known_episode_extractions.csv`, `no_start_found_extractions.csv`.
- Tables for analysis: `onboarding_attempts.csv`, `onboarding_answers.csv` (local only, ignored).
- Detector tables: `episode_starts_v2.csv`, `episodes_with_end_v1.csv`.
- The latest to-do and the latest `batch_summary_*.md`.

**Folders:**
- `results/`: the raw per-agent result files, the source of truth that the builder reads by filename pattern. Do not rename or move files in it.
- `batch_history/`: older batch summaries, to-do files, wrap-up files and the one-off ledger-append scripts.
- `backups/`: dated restore points for the ledgers and tables.
- `reliability_audits/`: the September 2026 second-read audit (report, samples, agreement files and the `audit2_*` results).
- `repairs/`: one-off ledger repair scripts and artefacts.
- `scratch/`: disposable agent working space; nothing reads it.

`backups/`, `batch_history/`, `reliability_audits/` and `repairs/` are ignored by git because they hold quotes and contact ids.

Also here until reviewed: `bianca_bug_summary_DRAFT_*.md`, `bug_families_dated_*.csv`, `archive_candidates_*.md` and `restructure_manifest_*.csv` (the record of the 2026-10-13 move; reverse its from and to columns to undo it).
