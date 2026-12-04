# onboarding_schema

Design half: the episode model, the detector logic, the extraction prompts,
and the validation record behind them. The runtime code moved to the
pipeline repository on 2026-12-04 (`scripts/onboarding/`, steps `06a` to `06e`; the
working data is in the pipeline's `data/nigeria/onboarding/`) — see
`docs/episode_model_design.md` for the model itself and the repo-split
principle in this repo's top-level `CLAUDE.md`.

## Layout

- **`production/`** — the actual working machinery, run regularly:
  - `episode_start_detection.R` — detects onboarding episode boundaries
    (start, end, outcome) from raw messages; writes `episode_starts_v2.csv`
    and `episodes_with_end_v1.csv`.
  - `generate_extraction_todo.R` — generates each batch's reproducible,
    stratified-random assignment list, checking the two ledgers below so
    already-completed episodes/contacts aren't re-sent unless the prompt
    version bumps or the episode boundaries change. Run it whenever the
    underlying message data refreshes, and whenever the detector or a
    prompt changes.
  - `episode_starts_v2.csv`, `episodes_with_end_v1.csv` — current detector
    output.
  - `known_episode_extractions.csv`, `no_start_found_extractions.csv` —
    the ledgers: one row per completed extraction, keyed on contact/episode
    identity + prompt_version. Append to these after each agent batch.
  - `todo_known_episodes_*.csv`, `todo_zero_match_*.csv` — dated batch
    assignment lists, each with a `batch_order` column (seeded, stratified
    by generation/time-period or engagement band) and a `message_ids_included`
    column recording the exact messages each row's extraction covers.
  - `build_long_dataset.R` — rebuilds the two canonical long-format tables
    (`onboarding_attempts.csv`, `onboarding_answers.csv`) from the raw
    per-agent CSVs in `results/`, joining in the detector's own
    generation/boundary fields alongside the agent's answers. Regenerated
    fresh each run, not incrementally appended — the raw per-agent files
    are the permanent source of truth. Run after every batch.
  - `results/` — one raw CSV per agent per batch, kept forever (never
    deleted or overwritten) as the immutable source `build_long_dataset.R`
    rebuilds from.
  - `launch_template.md` — the reusable launch-time preamble and per-batch
    substitution slots for assembling agent prompts. Use this, not memory
    or a prior batch's prompt text, when launching a new batch — added
    2026-09-15 after hand-retyping the scaffolding let a required output
    column (`agent_group`) silently drop from 4 of 5 agents in one batch.
  - `onboarding_attempts.csv` — one row per (contact_id, episode_number,
    source, agent_group): completeness, never-onboarded category,
    safeguarding, both the detector's `detector_generation` guess and the
    agent's own `agent_generation` determined from content, counting only
    fields actually asked (`asked == "yes"`) — genuine hybrid episodes
    (both old-gen and new-gen fields really asked) are rare, ~2.4%.
  - `onboarding_answers.csv` — one row per (contact_id, episode_number,
    field, agent_group): the actual question-answer data. Both tables carry
    full prompt-version history (no stored "current" flag — compute it by
    taking the max `prompt_version` per key at query time) and both keep
    audit-double-coded rows (tagged `is_audit_pass`) rather than collapsing
    them to one answer.
- **`prompts/`** — the two LLM extraction prompt templates,
  `extract_known_episode.md` (for episodes with a known start) and
  `extract_no_start_found.md` (for contacts with no detected start). Each
  documents its own revision history and the bot bugs found while piloting.
- **`checks/detector_validation_pilots/`** — archived, not live: the pilot
  and validation-round CSVs from building and testing the detector
  (precision/recall samples, pilot batches, stratified validation rounds).
  Kept for the record, not part of ongoing production.

## Workflow

1. Run `production/episode_start_detection.R` after any data refresh, or
   after a detector logic change.
2. Run `production/generate_extraction_todo.R` to get the current to-do
   list — it's a no-op for anything already in the ledger at the current
   prompt version.
3. Pull the next batch by `batch_order` (stratified random, so any prefix
   is proportionally representative — see the comment header in
   `generate_extraction_todo.R`), launch extraction agents by assembling
   each prompt from `production/launch_template.md` (legitimacy preamble +
   per-batch substitutions) plus the matching file in `prompts/` copied
   verbatim, and append results to the ledger.
4. 10% of each batch is flagged `is_audit_double_code` for a second,
   independent agent — an ongoing inter-rater reliability check rather
   than double-coding everything.
5. After a batch: spot-check one result file's header against its prompt
   file's "Launch checklist" section, append the ledgers, rebuild the two
   long tables (`build_long_dataset.R`), and update
   `bot_bugs_escalation_tracker.md` with any new dated evidence.
