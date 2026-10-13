# Weekly onboarding_schema intake: runbook

Defined 2026-10-13. Replaces the one-off backlog draws. `launch_template.md` still governs how a batch is launched and ledgered; this file governs what runs each week and when the week is done.

## What "done as of this week" means

A week is done when every contact whose first message is at least 7 days before the data end has a row in `onboarding_attempts.csv`, and no re-check is due. `weekly_intake_status.R` prints the statement, including the data end date, so the claim carries its own cut-off. A contact under 7 days old is "maturing", not outstanding.

## Rules

| Rule | Value | Where it lives |
|---|---|---|
| Wait before a first read | 7 days from the contact's first message | `WAIT_DAYS` in `generate_extraction_todo.R`; `wait_days` in `weekly_intake_status.R` |
| Re-check, growth trigger | 8 or more messages since the last read | `RE_CHECK_THRESHOLD`; `recheck_growth` |
| Re-check, age trigger | last read 30 or more days ago, and at least one new message | `RE_CHECK_DAYS`; `recheck_days` |
| Re-check scope | the agent reads only from `read_from_message_num` onward | to-do column, and the "RE-CHECK ROWS" paragraph in `extract_no_start_found.md` |
| Audit sample | a seeded fraction of each to-do list is flagged for a blind second read | `audit_sample_rate` in the generator |
| Detector | runs over all messages in the data, every week, before the to-do is generated | see step 3 |

The generator and the status script apply the same rules. If one changes, change both.

## The weekly cycle

1. **Refresh the pipeline** (Philip runs R). Check `data/run_manifest.csv`: the Nigeria row's data window must be later than last week's. If `clean_message_data.csv` is behind the manifest, run the clean step first.
2. **Run the status check:** `Rscript onboarding_schema/production/weekly_intake_status.R`. Read the counts. It writes nothing.
3. **Refresh the detector tables.** `episode_start_detection.R` produces `episode_starts_v2.csv` and `episodes_with_end_v1.csv` from all messages. Until this runs, a contact who has onboarded since the last run looks like a zero-match contact and takes the more expensive path. Back up both tables first.
4. **Generate the to-do once:** `Rscript onboarding_schema/production/generate_extraction_todo.R`. Never regenerate partway through a batch, because group labels change. The known-episode to-do can legitimately be empty.
5. **Agree the cost with Philip before any agent starts.** About 28k tokens per item for a first read. Re-checks read less. Use whole agent groups, waves of 5 or 6, and fresh sessions of about 150 items, per `launch_template.md`.
6. **Run the batch**, including the audit-flagged rows as ordinary rows. Read each agent's safeguarding flags first and act on them immediately.
7. **After the batch:** spot-check one result file's header against the prompt's launch checklist, append to both ledgers (boundaries from the to-do rows; zero-match is an upsert, see `launch_template.md`), then run `build_long_dataset.R`.
8. **Second reads for the week's audit-flagged rows.** Launch them blind as fresh agents that do not open the results folder, the ledgers or the tracker. Compare with the first pass and record the agreement in the batch summary, apart from the ledger. Also work through the older flagged rows gradually (decided 2026-10-13): a seeded batch of about 25 per week, in a fixed order, until about 150 are done. The selection script is not yet written.
9. **Re-run the status script** until it prints DONE.
10. **Write the batch summary** (`batch_summary_<date>.md`, kept in this folder; move the previous one into `batch_history/summaries/`), update the safeguarding log and the bot-bug tracker with dated evidence (message dates, not read dates), and update Row 3's backlog counter if it has changed.

## Quarterly, and on any prompt or bot version change

Re-run a seeded, blind, stratified sample of 120 to 200 older items and record the agreement apart from the ledger.

## Known limits

The agents read text only. Voice notes and images are invisible to them, and the bot has not repeated voice-note transcriptions back to teachers since February 2026. A contact's engagement band in the tables uses the message count at the time of the build, not at the time of the reading.
