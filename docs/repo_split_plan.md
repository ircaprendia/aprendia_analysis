# Repository split — plan of record

*Opened 2026-09-10. Revised the same day: repositories renamed, the schema subsystems recut across both repos, and the one-analysis-repo question settled. **Status: drafted, not started.** Philip is doing the split by hand rather than running the script.*

This plan does two jobs at once, and the second is the reason it should happen now rather than later. It separates the pipeline from the analysis work, and in doing so it removes personally identifying data from GitHub. Those are the same operation, because both are solved by building new repositories with fresh history rather than by editing the existing one.

---

## The finding that drives the design

**Teacher message data is in the pushed history of `felipeazul/irc_aprendia`.** Confirmed 2026-09-10 by checking which remote refs contain the commits that added it. Four versions of `data/message_data.csv` (59.3, 50.7, 41.3 and 30.3 MB), `analysis/validation_samples.csv` at 85.2 MB, `data/registration_data.csv`, a CommCare teacher registration export, and a Nigeria baseline survey extract. Roughly 267 MB in total, which is why `.git` is 368 MB against about 90 tracked text files.

Commit `e4c46f7` untracked these files and `.gitignore` now excludes `data/`, so nothing new is being added. Untracking does not remove history. Every one of those blobs is still retrievable by anyone with read access to the repository, and the repository is on a personal GitHub account rather than an organisational one.

**This is the constraint that rules out `git filter-repo`.** Rewriting history and force-pushing leaves the original objects in GitHub's storage until support is asked to purge them, and any existing clone or fork retains them. For data of this kind that is not a clean enough outcome. Building fresh repositories and removing the old remote is cleaner, faster, and needs no coordination with GitHub support.

It also costs almost nothing here. The repository has 26 commits. The history being abandoned is not a research asset — `working_log.md` and `SESSION_LOG.md` hold the decision record, and they travel with the analysis repository as files.

## What exists now, and the second problem

Three locations, one of which is maintained by hand.

| Location | Contents | Problem |
|---|---|---|
| `felipeazul/irc_aprendia` (private) | Everything: pipeline, analysis, research, docs | PII in pushed history; 90 MB of analysis work untracked |
| `ircaprendia/data_pipeline` (public) | 37 curated files, fresh history, Apache-2.0 | A hand-made copy of the pipeline, which drifts |
| `analysis/`, `archive/` (local only) | 68 and 21 files, `.gitignore`d | No version control at all |

**The hand-copied public repository is the day-to-day cost.** In this session alone the same four corrections were applied twice, once in each repository — the no-op phone comparison, the dead `group`/`cluster` parameters, the chart gate, and the Ecuador comment. Nothing enforces that they stay in step, and nothing warns when they diverge.

**And the analysis work is unversioned.** `.gitignore` excludes `analysis/` wholesale, so briefing note #6, all thirty persona reads, the questions repository and the personas briefs have no history. That was a reasonable choice when the folder held scratch files. It is no longer reasonable now that it holds deliverables.

## Target state

Two private repositories under the `ircaprendia` organisation, each with fresh history, plus a local archive.

**`irc_aprendia_pipeline`** — everything that runs to produce data. Private for now.

**`irc_aprendia_analysis`** — everything that judges, plans or reports. Private permanently, because it contains quoted conversation material and a label-to-contact_id key.

**`irc_aprendia_retired`** — the current repository, **renamed in place** once both successors are verified. Deliberately a rename rather than a copy: renaming cannot produce an incomplete archive, which a 368 MB `cp -R` can. It keeps its full history, PII included, and must never be pushed anywhere. Avoid a name with spaces or brackets — `irc_aprendia (retired)` reads well in Finder but breaks unquoted shell commands and produces an awkward Claude Code project directory.

**Organisation, not personal account.** This is separate from the public/private question and more urgent than it. The problem with `felipeazul/irc_aprendia` was never that it was private; it was that IRC work product containing teacher data sat under an individual's account, unreachable by anyone else. Both new repositories go to `ircaprendia`.

### Naming: local keeps the `irc_` prefix, remote drops it

**Decision 2026-09-11.** Local directory names and remote repository names are independent — the remote is a URL in `.git/config` — and they are deliberately different here because the two namespaces have different jobs.

| Local | Remote |
|---|---|
| `~/Documents/RStudio/irc_aprendia_pipeline` | `ircaprendia/aprendia_pipeline` |
| `~/Documents/RStudio/irc_aprendia_analysis` | `ircaprendia/aprendia_analysis` |

Locally the prefix is a filing device. `~/Documents/RStudio/` is a flat folder holding IRC work beside personal projects, so `irc_` groups them and signals which hat a directory belongs to. Remotely the organisation already supplies that, so `ircaprendia/irc_aprendia_pipeline` says IRC twice; the org's existing `data_pipeline` had already set the unprefixed convention.

**Rejected: bare `pipeline` and `analysis`.** GitHub always shows the org alongside the name, but `git clone` does not — it creates a directory named after the repository. Anyone the repo is shared with ends up with a folder called `pipeline` beside their other work, and the name carries no meaning in a Slack paste, a Jira link, or a list spanning organisations. Sharing is the case that argues *against* generic names, not for them.

When creating the remotes, do not add a README, `.gitignore` or licence. Any of those creates an initial commit and the first push is then rejected as non-fast-forward.

**The public repository is parked, not maintained.** `ircaprendia/data_pipeline` stays as published at `b9e0e7c` — a snapshot, explicitly frozen. We stop hand-applying fixes to it. Whether the pipeline becomes public is deferred; when it is decided, the public repo is rebuilt from `aprendia_pipeline` in one pass rather than patched twice. **Until then, accept that the mirror is stale and do not treat it as current.**

This leaves two pipeline-shaped repositories in the same organisation, which will mislead a visitor. **Owed: a line at the top of `data_pipeline`'s README** saying it is a frozen public snapshot at `b9e0e7c`, that `aprendia_pipeline` is the private source of truth, and that this one will be rebuilt from it rather than updated in place.

## The splitting principle

**If the pipeline cannot run correctly without it, it is pipeline. Everything that judges the output is analysis.**

This is a recut of the first draft, which moved `ai_led_analysis/` wholesale to the analysis repository and then needed an environment variable to reach `functions/` from six scripts. That was a symptom of a bad cut. Under the rule above, the executable schema work and its runtime contracts go to the pipeline repository, and only the judgement layer stays in analysis. The cross-repository dependency drops from six files to one.

Applied to the two existing subsystems, and to onboarding_schema from the start:

| | Pipeline repo | Analysis repo |
|---|---|---|
| **event_schema** | `00_run_guide`, steps `01`–`06`, `event_schema_fixed_strings.md`, `llm_event_resolution_batching.md`, and the four jobs' prompt and schema pairs under `prompts/` | design, lessons, upgrade candidates, validation plan / results / tracker, `gold_standard/`, `checks/` (9 scripts) |
| **classification** | `session_classification_rules.md` (the spec of live code), prompt and schema under `prompts/` | phase 0, rerun policy, escape hatch candidates |
| **onboarding_schema** | candidate selector, resolution job, deterministic counting layer, prompts | spec, registry derivation rules, generation signature definition, drift monitor caveats, gold standard |

**Prompts travel with the code, not with the design docs.** A prompt is a runtime input to a resolution step, and prompt versioning is a pipeline concern. Separating a program from its configuration would recreate the drift problem in a new place.

## File assignment

### To `irc_aprendia_pipeline`

| Path | Note |
|---|---|
| `app.R`, `rsconnect/` | Shiny app and deployment config |
| `config/` | Minus `local_identifiers.R`, which stays `.gitignore`d |
| `functions/` (11 files) | The function library, single copy |
| `scripts/00_load_raw_data.R`, `01_clean.R`, `02_aggregate.R` | Universal pipeline stages |
| `scripts/nigeria/03_classify.R`, `04_cluster.R`, `05_dashboard.R` | |
| `scripts/ecuador/05_dashboard.R`, `scripts/niger/05_dashboard.R` | |
| `scripts/run_all.R`, `run_nigeria.R`, `run_ecuador.R`, `run_niger.R` | |
| `scripts/nigeria/build_event_schema.R`, `build_llm_candidates.R`, `build_resolved_event_schema.R`, `merge_llm_events.R` | |
| `scripts/nigeria/cluster_assignment_baseline.R`, `cluster_assignment_append.R` | |
| `scripts/deploy_shiny_code.R`, `update_codebook_counts.R` | |
| `event_schema/`, `classification/`, `onboarding_schema/` | Runtime halves only, per the table above |
| `research/aprendia_codebook_v1.md` → `codebook.md` | Canonical here, referenced from analysis |
| `research/bot_flow_reference.md`, `docs/aprendia_palette_guide.md` → `palette_guide.md` | Describe the live product and its presentation |

### To `irc_aprendia_analysis`

| Path | Note |
|---|---|
| `analysis/` (68 files) | **Now versioned.** Exclusions below |
| `research/` minus the codebook and bot flow reference | Questions registry, triage, course taxonomy, feedback notes |
| `process/` | The three deliverable templates |
| `docs/` | Source map, refactor plan, dashboard redesign, cluster persistence, field reliability survey, this file |
| `archive/` (21 files) | |
| `event_schema/`, `classification/`, `onboarding_schema/` | Judgement halves only |
| `qual_quant_synthesis/` (52 files) | Whole, unchanged |
| `working_log.md`, `SESSION_LOG.md`, `HANDOFF.md`, `.claude/` | The decision record and project instructions |
| `scripts/llm_pilot/` (4 files) | Pilot analysis, not a pipeline stage |
| `scripts/nigeria/cluster_diagnostics.R`, `build_conversation_viewer.R` | Research instruments. The viewer writes conversation HTML, so it belongs behind the private boundary |
| `scripts/brief03_charts.R`, `AprendIA_pilot_survey.r`, `niger_phone_crosscheck.R`, `update_repository.R` | One-off and deliverable-specific scripts |

### Tracked nowhere

`scripts/nigeria/repair_llm_caches_contact_id.R` is a completed one-off migration from the 2026-07-03 contact_id fix. `WhatsApp Image 2026-08-29 at 12.55.30.jpeg` is the retention-panel reference and should move into `docs/` in the analysis repository, since `dashboard_redesign_plan.md` cites it by path.

### Exclusions from `analysis/`, even though the repository is private

Private is not the same as safe to commit. Everything is copied, so nothing is lost locally, and `.gitignore` decides what is tracked.

`analysis/personas/course_pilot/key.csv` maps persona labels to `contact_id` values, which is the re-identification key for all thirty reads. It stays local. **Write this into `.gitignore` before the first commit, not after** — once it is in a commit it is in history, which is the problem this whole plan exists to solve.

The `.docx` and `.xlsx` files are other people's deliverables or binary duplicates of tracked CSVs, are large, and live in Dropbox already. The persona reads themselves may commit: they are labelled `P1`–`P30`, contain no identifiers, and a check of the quoted strings found bot text and field values rather than teacher speech, consistent with the de-identification rule in `course_pilot_brief.md`. That check was a sample, not an audit, and a full read should happen before the first commit.

## The one remaining technical obstacle

Under the recut, one script still reaches across repositories: `qual_quant_synthesis/refresh/reminder_recompute.R` sources `functions/`. Fix it with a second environment variable matching existing practice — the pipeline already locates data through `Sys.getenv("aprendia_data_path")`, so add `aprendia_pipeline_path` to `.Renviron` and use `source(file.path(Sys.getenv("aprendia_pipeline_path"), "functions", "..."))`.

Copying `functions/` into the analysis repository would recreate exactly the drift the split is meant to end. Rejected.

## What else moves, and what does not

Four things sit outside the file assignment and would be missed by following the tables alone.

**The raw data does not move, and that is the point.** `aprendia_data_path` resolves to `~/Documents/RStudio/offline_data/irc_aprendia_data`, a **sibling** of the repository rather than a directory inside it. The non-anonymised download was deliberately put outside the repo tree so it could not be committed, and that containment is exactly why the two new repositories can start clean. The PII stuck in the old history predates the arrangement, from when `data/message_data.csv` was tracked. `offline_data/` is untouched by the split.

**Two gitignored files are load-bearing and invisible in Finder.** Both new repositories need `.Renviron`, which sets `aprendia_data_path` and is the only thing pointing at the offline location. The pipeline repository also needs `config/local_identifiers.R`, holding bot phone numbers and test-user names. Neither is in any commit — correctly — so neither copies, and a Finder drag will not even show them without Cmd+Shift+period.

The failure modes were asymmetric. `local_identifiers.R` was already guarded: all three country configs check for it and `stop()` with a "restore it from backup" message. `aprendia_data_path` was not, so an absent `.Renviron` produced a path silently resolving to a bare filename. **Fixed 2026-09-11** — a matching `nzchar(Sys.getenv(...))` guard now sits beside it in `config/nigeria_config.R`, `ecuador_config.R` and `niger_config.R`. Verified to pass when the variable is set and to fail with a usable message when it is not.

Other root dotfiles: copy `.claude/` but edit it, write `.gitignore` fresh per repo, and leave `.Rproj.user`, `.RData`, `.RDataTmp` and `.Rhistory` behind. `.RData` in particular can silently resurrect stale objects into a new project.

**Claude Code's memory is keyed to the directory path and will not follow.** 41 memory files plus `MEMORY.md` sit at `~/.claude/projects/-Users-philipblue-Documents-RStudio-irc-aprendia/`. Open either successor and the project context is empty — no codebook drift note, no clustering findings, no "never commit or push". Copy the `memory/` directory into both new project paths, which derive from the working directory with separators replaced by dashes:

```
~/.claude/projects/-Users-philipblue-Documents-RStudio-irc-aprendia-pipeline/memory/
~/.claude/projects/-Users-philipblue-Documents-RStudio-irc-aprendia-analysis/memory/
```

Duplication is fine at first; prune each side once it is clear which memories belong where. The four session transcripts stay findable at the old path.

**`.claude/CLAUDE.md` needs rewriting per repo, not copying.** Its "Start here" section describes a layout — `process/`, `research/`, `ai_led_analysis/`, `docs/` — that stops existing in the pipeline repository and changes shape in the analysis one. This is the only file in the split that must be edited rather than moved.

**The Shiny deployment survives untouched.** It is keyed on `appId: 16781598` in `rsconnect/shinyapps.io/philipblue/aprendia-dashboard.dcf`, not on a directory, and `rsconnect/` travels with `app.R` and `functions/` into the pipeline repository. Same app, same URL, no re-registration. There are also no hard-coded repository paths anywhere in the R code, because everything routes through `Sys.getenv("aprendia_data_path")` — the main reason the verification pass should be uneventful.

## One analysis repository, not one per investigation

**Decision 2026-09-10.** Consistent with `working_log.md:645`, which already specified "the future analysis repo", singular.

Three reasons. The shared reference layer — codebook, questions registry, `method_faults.md`, the process templates, the source map — is consumed and updated by every investigation, so per-investigation repositories would either duplicate it or need a fourth repository that all the others depend on. Cross-referencing is already the named pain point that `aprendia_source_map.md` exists to solve, and more repositories make it worse. And the scale does not demand it: the largest investigation is `qual_quant_synthesis` at 52 files and 1.0 MB, and the whole analysis side is a few megabytes of text once the `.docx` files are excluded.

### The exit criterion

**A repository boundary is a transaction boundary. An investigation stays while it still needs to change shared reference in the same commit as its own findings.**

That is the operative test, because splitting such an investigation out means two commits in two repositories with nothing enforcing that they agree — the identical failure the hand-mirrored public repository has been demonstrating. An investigation that still writes to the codebook, the questions registry or `method_faults.md` stays, whatever its size.

An investigation leaves when **either** of the following is true:

**Freeze-out.** Its findings register is frozen and it has stopped writing to shared reference. The test is whether the repository could be made read-only today without blocking any active work. `method_faults.md` deliberately holds registers out of the next run so conclusions can be diffed, and a separate frozen repository enforces that better than a folder does.

**Carve-out.** A named person outside the current working set needs access to it and should not have access to the rest. The test is whether there is a name and a date, not a hypothetical collaborator.

`qual_quant_synthesis` is the strongest freeze-out candidate — discrete, phase-structured, registers already frozen. Not yet, because the rerun is still owed and it is still writing to `method_faults.md`. Revisit when the rerun completes.

## Sequence

Each step completes before the next begins. Philip is doing this by hand; `scripts/split_repos.sh` is retained as a written manifest of the assignment rather than as something to execute.

1. **Commit the current working tree.** 45 paths outstanding, 22 modified and 23 untracked. Nothing below is safe until this is done, because the split moves files and untracked files have no history to follow them.
2. **Build `irc_aprendia_pipeline` locally**, per the assignment above. `.claude/` and `.gitignore` are invisible in Finder until Cmd+Shift+period.
3. **Recreate `.Renviron` and `config/local_identifiers.R`** in it, by hand. Neither copies, because neither is tracked.
4. **Verify the pipeline runs from the new location** — a full pass, all three countries, against the same data — *before* any `git init`. This is the real test of the split and only Philip can run it.
5. **Build `irc_aprendia_analysis` locally**, with the exclusions written into `.gitignore` **before** the first commit.
6. **Recreate `.Renviron` there too**, adding `aprendia_pipeline_path` alongside `aprendia_data_path`.
7. **Fix `reminder_recompute.R`** to use `aprendia_pipeline_path`, and re-run to confirm.
8. **Copy the Claude Code memory stores** into both new project paths, and rewrite `.claude/CLAUDE.md` in each to describe its own layout.
9. **`git init`, commit, and push both** to `ircaprendia`.
10. **Rename `irc_aprendia` to `irc_aprendia_retired`** and add a `RETIRED.md` at its root recording what it was, the date, what replaced it, and that its history contains PII and must never be pushed. The remote stays configured in `.git/config` until the next step, so that warning is load-bearing.
11. **Remove the old remote.** Delete `felipeazul/irc_aprendia` from GitHub. This is the step that resolves the PII exposure, it is irreversible, and it happens last, only after both replacements are verified.

## Execution record

**Copy stage completed 2026-09-11**, via `scripts/split_repos.sh` into the two empty local directories. Both sides verified by checking specific paths rather than listing, because the sandbox permits reading known files in those directories but not enumerating them. Pipeline has `app.R`, `functions/`, the configs, the country stages, the `01`–`06` event-schema sequence and the prompts, and does not have `working_log.md`, `analysis/` or the design docs; analysis is the mirror image. Both `onboarding_schema/` slots created.

Also placed by hand: `.Rproj` in each, `.Renviron` in each (the analysis one carrying `aprendia_pipeline_path` as well), `config/local_identifiers.R` copied into the pipeline repo without being read, and `data/nigeria`, `data/ecuador`, `data/niger` created.

**Two faults found and fixed during the copy. Both are the drift-and-exposure failures this plan exists to prevent, which is worth recording.**

**Three files landed in both repositories.** `research/` and `docs/` were copied wholesale to analysis while three of their files were also copied into pipeline under new names, so `aprendia_codebook_v1.md`, `bot_flow_reference.md` and `aprendia_palette_guide.md` existed twice. Byte-identical at the time, so nothing was lost, but two copies of the codebook is exactly how `data_pipeline` began drifting. The analysis copies were deleted after confirming each was identical to both the pipeline copy and the source. The script now uses `rsync --exclude` for those two directories, so a re-run never creates them and the script stays copy-only.

**The analysis repository briefly held raw message threads with no `.gitignore` rule covering them.** The script's `.gitignore` was written before the gold-standard files were identified as sensitive, and it copies `gold_standard/` wholesale — so `gold_sample_sessions.csv` (506 KB), `gold_label_tool.html` (508 KB, message text embedded in the page) and `gold_answer_key.csv` (51 contact_ids) sat unignored, along with `pilot_sample.csv` (14 contact_ids). The rules added to the source repository would not have matched anyway, because the script flattens `ai_led_analysis/event_schema/` to `event_schema/`. Rules added at the correct flattened paths in both the repository and the script. `build_gold_sample.R` and the labelling guide remain tracked, correctly.

**Gitignore rules confirmed working 2026-09-11.** The first pipeline commit (`8620d9b`, 62 files) contains no `.Renviron`, no `config/local_identifiers.R` and no `data/`, and the pre-commit grep printed nothing. Run the equivalent check in the analysis repo before its first commit, where the stakes are higher:

```
git status --porcelain | grep -E "gold_sample_sessions|gold_label_tool|gold_answer_key|pilot_sample|key\.csv|\.Renviron|local_identifiers"
```

**`aprendia_pipeline` pushed 2026-09-11**, 78 objects, 189 KiB.

**Verification passed 2026-09-11. The split is sound.** A full pipeline pass ran from `irc_aprendia_pipeline` across all three countries, and reproduced the previous repository's output rather than merely completing:

- The session-classification cache returned **57,081 hits and 3 misses** at version v2.3. 57,081 is exactly the prior session count, so every previously-classified session matched on both key and content hash.
- The session-type distribution reproduced exactly, `General engagement` at 17,267.
- k = 2 held in all three fits (overall, Pilot, Scale-up), labels assigning consistently to Power and Occasional users, and 4,638 + 1,574 reconciling to the 6,212 contact count.
- Nigeria came out at 6,212 contacts and 57,084 sessions against a reference of 6,211 and 57,081. The difference is the repository CSV having moved on, not the split.
- Ecuador (254 contacts, 1,850 sessions) and Niger (139 contacts, 1,617 sessions) both completed and wrote all five aggregates.

**Three faults the verification run exposed, all pre-existing.** None were caused by the split; the split surfaced them.

`scripts/update_repository.R` had been filed to the analysis repo, but it is pipeline step minus one — `run_all.R` sources it at line 7 and `00_load_raw_data.R` depends on its output. `run_all.R` was therefore broken in the pipeline repo. Moved, and the manifest corrected.

The session-classification cache still carried the pre-rename column `course_selected`, while the code expected `course_selected_legacy` after the 8 September Phase 2 rename. The rename had never migrated the cache, so anyone running `03_classify` after that date would have hit the same opaque `all_of()` error. Fixed as a header-only rename, verified by checksum against the data body, preserving 154,780 usable v2.3 rows. **Owed: a guard that fails clearly when cache column names diverge from `classifier_output_cols`.** The cache has a locked *type* spec for exactly this reason but nothing checks its *names*.

Ecuador and Niger dashboards never created `processed_data_path` before writing to it, unlike Nigeria at `03_classify.R:72`. They only passed here because the directories had been made by hand. `dir.create` added to both.

**And one fault of my own, recorded because it is the exact failure this plan exists to prevent.** For two hours after the copy I continued editing `docs/repo_split_plan.md` in the *retired* repo while its canonical copy in the analysis repo fell 759 words behind, losing the naming decision and this execution record. Caught by comparison, resolved by copying forward. The lesson is not "be careful" but that **the moment a file has two homes, the stale one will be edited** — which is why the three duplicated reference files were removed rather than left in sync by discipline.

**One snag worth recording, because it will recur on the analysis repo.** The first push failed with `remote: Repository not found` despite the repository existing at the stated URL. GitHub returns "not found" rather than "permission denied" for private repositories the credential cannot see, so the error does not distinguish a wrong name from missing access. The cause was the latter: the `ircaprendia` organisation grants no automatic access to new private repositories, so `felipeazul` had to be added under **Settings → Collaborators and teams**. `data_pipeline` had masked this by being public. Note also that SSH would not have helped — it bypasses token *scope* limits, not repository *access*. Grant access on `aprendia_analysis` before attempting its push.

## What could go wrong

**The pipeline fails to run from the new location and the failure is subtle.** Step 4 exists for this, and it must be a full pass rather than a smoke test. The likely culprits are hard-coded relative paths, which is why verification precedes any push.

**Something needed turns out to have been left behind.** Mitigated by the retired directory keeping everything, and by not disposing of it until well after the split. It is the insurance policy for the whole operation, which is why the rename happens at step 10 rather than the beginning — every path in this plan points at `~/Documents/RStudio/irc_aprendia` while the copying is under way.

**Committing `analysis/` exposes something.** The exclusion list is a judgement made from file names and a sample of contents, not an exhaustive audit. The personas folder and the questions repository CSV should be read for identifiers directly before step 5.

**The split increases friction for cross-repo work.** Real, and worth naming. Analysis that touches pipeline code now spans two repositories and two commits. The compensation is that the code has one home instead of two.

## Outstanding at the point of parking, 2026-09-11

Parked to start the onboarding schema. The split itself is verified and both repositories are live; everything below is finishing work.

**Uncommitted in the pipeline repo — nine paths.** `scripts/update_repository.R` (untracked, and `run_all.R` needs it), the two `dir.create` additions, the synthetic-ID fix in `event_schema_fixed_strings.md`, and `code_reference.md`, `pipeline.md`, `README.md`, `LICENSE`, `NOTICE` copied from the public repo.

**The three carried-over docs describe the wrong repository.** They were written for the public repo's 37 files; this one has 67. **Twelve scripts are undocumented**, including the whole event-schema build sequence and `update_repository.R`, which is step one of the ETL. `code_reference.md` mentions none of them. This matters more than its size suggests — it is the document you would point someone at if they asked to see the ETL.

**Today's cluster fit is unlogged.** `cluster_assignments.csv` still holds 24,844 rows across two model versions; the 11 September fit exists nowhere. Needs `cluster_assignment_append.R` with a new version string. Worth doing because the feature set was unchanged and only one contact was added, so any movement in assignments is instability worth knowing about.

**A guard is owed on the classification cache**, failing clearly when its column names diverge from `classifier_output_cols`. The locked type spec already guards against type drift; nothing guards names, which is why the Phase 2 rename produced an opaque `all_of()` error.

**Bookkeeping:** Claude Code memory stores copied into both new project paths; `CLAUDE.md` rewritten per repo, with the pipeline one describing both since an added directory's `CLAUDE.md` may not load; `reminder_recompute.R` pointed at `aprendia_pipeline_path`; a note at the top of `data_pipeline`'s README marking it a frozen snapshot; annotated tags marking the split state in both repos; a 25 MB cache `.bak` to delete.

**One finding to chase:** the pipeline warns that 213 contact_ids appear in more than one country, against 51 recorded in June as genuine dual users. A fourfold rise, unexplained.

## Two decisions still open

**What happens to the retired directory, and when?** The standing rule is archive rather than delete, but that rule is about logs. This is 368 MB of git history containing teacher WhatsApp messages, registration exports and a baseline survey extract, and keeping it has its own risk. Renaming it makes it inert but does not make it safe — the label can make the question feel settled when it is not. Recommendation: it moves to Box, where PII belongs, and comes off the laptop once the split is verified. A data-protection judgement, not a technical one.

**Is this the moment to report the exposure internally?** Not a technical question and not mine to decide. Teacher message data has been in a personal-account repository, and there may be an obligation to say so regardless of how quickly it is remediated. Worth asking IRC's data protection contact before step 8 rather than after.

*Settled since the first draft: both repositories go to the `ircaprendia` organisation rather than a personal account; the old remote is deleted rather than emptied, since emptying leaves the objects in GitHub's storage; the public repository question is deferred with `data_pipeline` explicitly frozen at `b9e0e7c`.*
