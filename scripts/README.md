# scripts

Research instruments and one-off analyses. Pipeline stages are not here; they live in the pipeline repo.

- `update_repository.R` (run after each Telerivet download), `build_conversation_viewer.R`, `cluster_diagnostics.R`: working tools.
- `brief03_charts.R`: the charts for briefing 03.
- `niger_phone_crosscheck.R`: the one-off check of whether Niger teachers were enrolled on the Nigeria bot.
- `AprendIA_pilot_survey.r` and `llm_pilot/`: the survey and the LLM classification pilot.
- Many scripts read `data/` by a relative path, which is a symlink to the pipeline repo's data.
