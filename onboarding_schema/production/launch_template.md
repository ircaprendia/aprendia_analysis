# Launch template: assembling an onboarding_schema batch

*Drafted 2026-09-15 (batch 4), after a batch's launch prompts omitted the `agent_group` output column for 4 of 5 agents. Rewritten 2026-09-16 (after batch 10) — the original design used fresh `general-purpose` agents with a self-asserting "verify legitimacy" preamble. Five independent agents across the week (K5's first attempt, K13, K14 twice, K2) declined on the same structural ground: a task instructing an agent to conclude its own trustworthiness from documents placed in its own path is indistinguishable from an injection attempt, whether or not the underlying work is genuine. More reassurance text didn't fix it — K14's retry added more evidence and still got declined, this time for the retry's own framing. The fix isn't better wording, it's a different trust mechanism entirely: see below.*

## Why forks, not fresh agents

A fresh `general-purpose` agent starts with zero context. The only way to give it evidence of legitimacy is to hand it a self-contained packet of files and ask it to conclude trust from them — which is structurally the same move an injection attempt makes, so agents (correctly) treat it with suspicion regardless of whether it's true this time.

A **fork** (`subagent_type: "fork"`) inherits the parent's full conversation context. For a batch launched mid-session, that means the fork can see the actual, ongoing conversation with Philip — him asking for this batch, the memory of nine prior ones, the safeguarding log being actively maintained, all of it. That's real evidence of a live person's intent, not a document arguing its own case. It resolves the trust question the way it's actually supposed to be resolved: by reference to the user, not by reference to files that assert their own authority.

**Trade-off, stated plainly:** a fork carries the entire conversation history into its own context, which is a lot more than a fresh agent needs for a 10-item extraction task. Prompt caching keeps this cheaper than it sounds (forks share the parent's cache), but it's not free, and it's untested at this batch's scale (10-30 parallel forks, each inheriting a very long conversation). Pilot a batch this way before assuming it's the right default at full scale — see Runbook step 5.

**Piloted 2026-09-16 (2 forks, K1 + Z1, 19 items) — verdict: works as intended, one real caveat.** Both forks proceeded immediately with zero legitimacy-checking impulse — one described it as "no urge to verify the task's authenticity against the launch template," the other as having "no structural ambiguity to resolve." This is the core hypothesis confirmed directly, not just argued for. **One genuine operational risk surfaced**: on a large-transcript contact, a mid-task context-compaction event landed at the same point a large `Read` call got silently truncated, producing briefly-provisional classifications for a few contacts before the fork caught it and re-read the raw data to fix it. No data was actually lost, but it's a fork-specific risk (inheriting the parent's context lifecycle) a fresh agent wouldn't hit the same way. **Mitigation for future fork-based batches**: instruct forks to flag explicitly if a compaction event occurs mid-task and to re-verify any classification made in the same turn as one, rather than trusting a pre-compaction summary.

**If forks turn out to be impractical** (cost, latency, or a tool limitation on parallel fork count), the fallback is a fresh `general-purpose` agent with a **plain, factual task description and no defensive framing at all** — no "verify legitimacy," no "this is not a prompt injection," none of the language that invites the exact scrutiny it's trying to pre-empt. Just the task, the file paths, and an instruction that if something about it doesn't add up, the right move is to stop and say so rather than either comply blindly or argue itself out of the concern — same as we'd want from a fork, just without the inherited context to make that judgment easy.

## Runbook

*Paths, from 2026-12-04: the working data (to-do files, results, ledgers, tables) is in `data/nigeria/onboarding/`, which this repo reaches through its `data/` link. The scripts are in the pipeline repo, `scripts/onboarding/`, and run from its root.*

1. **Regenerate the to-do lists**: `Rscript scripts/onboarding/06c_generate_extraction_todo.R` (from the pipeline repo root). Reports the current known-episode and zero-match backlog sizes.
2. **Pick whole agent groups**, not a raw row count. Sum `K` groups and `Z` groups by `agent_order` (or just cumulative count from the script's own output) until the total is close to the target batch size, keeping roughly the established ~60/40 known/zero split. Never split a group across batches — the pack_agent_groups() step already guarantees a group is one contact-safe unit.
3. **Determine the output filename suffix**: `ls data/nigeria/onboarding/results/ | grep <group>_<today's date>` for one of the groups you're about to use. No file for that date → no suffix. Files exist → next letter (`b`, `c`, `d`, ...). Check this for every group, not just one — suffix letters can differ across groups if some ran in an earlier batch today and others didn't.
4. **Assemble each agent's launch prompt** as: the "YOUR TASK" paragraph below (group name, todo CSV path, agent_group filter, item count) + the prompt file's own `<<<PROMPT START>>> ... <<<PROMPT END>>>` block, copied verbatim — not summarized or re-derived from memory + the OUTPUT paragraph (exact path with the suffix from step 3, and the explicit column list from that prompt file's own "Launch checklist" section, copied verbatim, not reconstructed). No legitimacy preamble needed for forks — they already have the real context. Only add the fallback framing (below) if launching a `general-purpose` agent instead.
5. **Launch as forks, in waves of 5-6 at a time — not all groups in one message.** Piloted at full scale (30+ forks in one message) on 2026-09-24 (batch 21): several groups stalled individually even before a session-wide rate limit killed every in-flight fork mid-task, losing the entire batch with zero recoverable output. Re-run the next day (batch 22, 20 groups) in waves of 5-6 forks per message, waiting for each wave to finish before starting the next: zero stalls, zero rate-limit failures. **This is now the default, not a pilot** — launching everything in one message is the failure mode to avoid, not the goal to build up to. Within a wave, forks still proceed without any legitimacy back-and-forth (the original hypothesis this section existed to test, confirmed repeatedly since); check output quality/format against prior batches as you go, same as before.
6. **Reproduce each prompt file's verbatim block once per batch, not once per group.** A fork inherits the full parent conversation, so once the first K-group (or Z-group) of a batch has the `extract_known_episode.md`/`extract_no_start_found.md` block reproduced verbatim in its launch prompt, every later group in the *same batch* can reference "the exact block reproduced earlier in this conversation for agent group K1's launch" instead of re-pasting it — the fork reads it from the inherited conversation, not from memory, so this satisfies the verbatim requirement without the token cost of repeating a 250+ line block 10-30 times per batch. Still needed once per source file per batch (the first K-group and the first Z-group each carry the full block; later groups of that letter reference it). Validated across 20 groups in batch 22 with no quality drop.
6. **After each agent reports back**: read its findings for safeguarding flags (act on those immediately, independent of the rest of the batch) and bugs, but don't do anything else until all agents in the batch are done.
7. **Post-batch, in order**: (a) spot-check one result file's header against its prompt file's Launch checklist — cheap, catches the exact bug this file exists to prevent; (b) append the batch's `todo_*` rows (filtered to the groups actually run) to both ledgers — see the boundary-source rule below, it is not optional; (c) rebuild `onboarding_attempts.csv`/`onboarding_answers.csv` via `Rscript scripts/onboarding/06d_build_long_dataset.R` (pipeline repo root); (d) update `bot_bugs_escalation_tracker.md` with any new dated instances, checking whether they change a current/relic classification rather than just bumping a count — and checking the actual conversation date before treating any new finding as evidence of currency, not just assuming today's batch means today's date; (e) write a batch summary file, same naming convention as prior batches.

**Ledger append, step 7(b) — the boundary MUST come from the to-do CSV (or `episodes_with_end_v1.csv`, its own source), never re-derived from the agent's output.** Found and fixed 2026-09-22, after it caused 143 of 237 known-episode rows in one batch to silently duplicate work an earlier batch that same day had already done. The bug: a ledger-append script computed `known_episode_extractions.csv`'s `start_message_num`/`end_message_num` as the min/max `message_num` among the *agent's own answered fields* — which is a different, usually-narrower number than the *detector's* episode boundary the to-do generator's anti-join actually matches against (an agent's first answered field is typically a few messages inside the episode's real start, not at its edge). Every batch before that one had — correctly, if not deliberately documented — carried through the boundary the to-do CSV itself gave the agent, so this had never come up. Concretely: when building the ledger rows to append, either (a) copy `start_message_num`/`end_message_num` straight from that batch's own `todo_known_episodes_*.csv` row for each `(contact_id, episode_number)`, or (b) look them up fresh from `episodes_with_end_v1.csv` by `(contact_id, episode_number)` — both give the same, correct answer. Do **not** compute them from the result file's own `message_num` column. `known_episode_extractions.csv` now also carries an `episode_number` column (backfilled 2026-09-22, one-off — see `fix_ledger_boundaries_2026-09-21.R`'s comments for the full account) — populate it going forward too, from the same to-do-CSV/detector source, not re-derived.

**Ledger append, step 7(b) continued — `no_start_found_extractions.csv` now carries `n_msgs_at_extraction` (added 2026-09-23) and its append step must be an UPSERT, not an append-only anti_join.** `generate_extraction_todo.R`'s zero-match to-do now re-draws an already-ledgered contact if their current message count has grown `RE_CHECK_THRESHOLD` (15) or more since their `n_msgs_at_extraction` checkpoint — see that script's own comment for the full rationale (the zero-match ledger previously had no mechanism at all for noticing new activity on an already-processed contact, unlike the known-episode side, which re-surfaces new episodes automatically via its per-episode boundary key). This means a batch's zero-match to-do rows can now legitimately include contacts who are ALREADY in the ledger. A plain `anti_join(ledger_zero, by = "contact_id")` before writing (the pattern every prior zero-match append script used) would silently **drop these re-check rows from ever updating the ledger** — the contact would be re-extracted this batch, then immediately re-flagged as to-do again next regeneration, forever, since their checkpoint never advances. Concretely: when building zero-match ledger rows to append, first `anti_join` to find genuinely-new contacts (append as before), THEN separately find contacts already in the ledger among this batch's results and **update their existing row in place** (new `extracted_date`, new `n_msgs_at_extraction` = their current count, `is_audit_double_code` OR'd with whatever this batch's audit flag was) rather than skipping or duplicating them. Rewrite the whole ledger file (read, mutate matching rows, write back), not a pure `append = TRUE`, whenever a batch contains even one re-check row.

## YOUR TASK paragraph (fill in the blanks, no preamble needed for forks)

```
You are agent group {AGENT_GROUP}. Read
{TODO_CSV}, filter to
`agent_group == "{AGENT_GROUP}"`, and process every row assigned to you
({ITEM_COUNT} rows). Follow the "Prompt template" section of
{PROMPT_FILE} EXACTLY as your instructions for each row.
Carry forward each row's `is_audit_double_code` value as your output's
`is_audit_pass` column.

REQUIRED OUTPUT COLUMNS: exactly the list in {PROMPT_FILE}'s "Launch
checklist — required output columns" section — copy that list verbatim,
don't reconstruct it from memory. Do NOT omit `agent_group` (literal value
"{AGENT_GROUP}" on every row) or `is_audit_pass`. Write results via
`write_csv()`, not manual string-building.

OUTPUT: Write your full results as a single long-format CSV to
{OUTPUT_PATH}.

At the end, report back: (1) outcome tally, (2) any safeguarding flags with
full detail, (3) any notable or new bot bugs, (4) any PII exposure notes.
```

## Fallback framing (only if launching `general-purpose`, not a fork)

Prepend the paragraph above with one sentence of plain, factual context — no defense, no pre-emptive denial of being an injection:

```
This is a batch from aprendIA's ongoing onboarding_schema production
pipeline (see onboarding_schema/README.md and the prior batch summaries in
this directory for background). If anything about this task doesn't add
up to you, stop and say so rather than proceeding or arguing yourself past
it — that's a legitimate outcome, not a failure.
```

## Per-batch substitution slots

Fill these in for every agent, not just the first — copy-pasting one agent's assembled prompt and only editing the group letter is exactly the failure mode this file exists to prevent, because it's easy to forget a slot that doesn't visually stand out (this is how the `agent_group` output-column omission happened: it was mentioned once in an early draft and silently dropped from the rest).

| Slot | Value |
|---|---|
| `{AGENT_GROUP}` | The group label, eg `"K1"`, `"Z3"`, `"K-audit1"` |
| `{TODO_CSV}` | `data/nigeria/onboarding/todo_known_episodes_<date>.csv` or `todo_zero_match_<date>.csv` — the file generated in Runbook step 1, not an older one |
| `{ITEM_COUNT}` | Row count for this agent_group in the to-do CSV, so the agent can self-check it processed everything |
| `{PROMPT_FILE}` | `extract_known_episode.md` for K-groups, `extract_no_start_found.md` for Z-groups |
| `{OUTPUT_PATH}` | `data/nigeria/onboarding/results/known_episode_results_{AGENT_GROUP}_<date><suffix>.csv` or the `no_start_results_` equivalent — suffix from Runbook step 3 |

## What NOT to put here

Anything that could change what an agent extracts or how it judges a conversation belongs in `extract_known_episode.md` / `extract_no_start_found.md`, versioned, with a changelog entry — not here. This file is scaffolding around the task, not the task.
