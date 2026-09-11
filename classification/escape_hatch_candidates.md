# Escape-hatch candidates register

*Started 2026-06-18. The standing record of candidate session types the LLM classifier surfaces
via the escape hatch, so discoveries accumulate across runs instead of evaporating. This is the
operational form of the "human-gated taxonomy review" — the model proposes, a human promotes.*

Related: [llm_classification_schema_v1.md](llm_classification_schema_v1.md) (the type set),
[llm_classification_rerun_policy.md](llm_classification_rerun_policy.md) (what happens to already-
classified sessions when a candidate is promoted), [llm_classification_phase0.md](llm_classification_phase0.md).

## What this is

When the LLM meets a session that fits none of the current types, it returns
`session_type = "other"` with a free-text `proposed_label` (the escape hatch — see the schema).
A proposed label **never** becomes a type automatically. Instead it is logged here, accumulates a
count across runs, and is promoted only on a human decision. This register is that ledger.

## The process (every classification run)

1. **Append.** After a run, add its `other` proposals to the table below — incrementing the count
   for existing candidates, adding rows for new ones.
2. **Canonicalise.** Proposed labels are free text and drift (eg, "Translation request" vs
   "Translation request — medical text"). Group near-duplicates under one canonical name; a human
   ratifies the canonical label. Do not let the same concept fragment across rows.
3. **Report.** The run should surface, for each live candidate, the standing prompt:
   > *"Candidate 'X' now appears in N sessions (P% of classified), drawn mostly from
   > {current types}. Promote? Effect: a new type; ~N sessions move out of {those types}."*
   The "effect" is just a count of which current types the candidate's sessions sit in — so the
   cost of promotion is known before deciding.
4. **Decide.** Promote (→ becomes a type in the schema, and triggers a scoped re-run per the rerun
   policy), keep watching, or reject (merge into an existing type / dismiss as noise).

## Promotion bar

There is no hard threshold — it is a judgement — but the guiding question is "does this recur at
volume, as a coherent kind of session a human would want counted?" Translation request cleared it
easily (~191 sessions, coherent, teaching-adjacent). A handful of one-off oddities do not.

## Counts: a caveat

Counts come from whatever has been classified so far. Distinguish two figures:
- **sample count** — times seen in a pilot/validation sample (small, indicative only); and
- **corpus count** — a confirmed count across all sessions (only available once a signal is checked
  corpus-wide, eg, by a regex sweep or a full run).
The register notes which is which. A small sample count is a reason to *watch*, not yet to promote.

## Register

| Candidate (canonical) | First seen | Count | Basis | Likely source types | Status | Notes |
|---|---|---|---|---|---|---|
| Translation request | 2026-06-17 (pilot) | 191 | corpus (regex sweep) | General engagement (143), Quick question (16), Micro-session (12), Question asking (8), Lesson/Content (7) | **PROMOTED v2.3 (2026-06-18)** | Now a first-class type in schema + regex. Teacher asks to translate text (English/Hausa/Arabic) — bilingual classroom support. |
| Personal writing assistance | 2026-06-17 (pilot) | 2 | sample | General engagement | watching | Teacher uses bot as a general writing aid. Likely the same concept as "Text editing/rewrite" — candidate to merge. |
| Text editing / rewrite request | 2026-06-17 (pilot) + 1000-run | ~2 | sample | Quick question, General engagement | watching | Eg, rewriting a political endorsement statement. Probably merge with "Personal writing assistance" into one "Writing assistance" candidate at next review. |
| Spam / scam forwarded message | 2026-06-17 (pilot) | 1 | sample | General engagement | watching | Forwarded non-teaching content. Low volume; watch. |
| System event / number-change notification | 2026-06-18 (1000-run) | ~106 sessions | corpus | (data artefact, not a session) | **RESOLVED — not a type** | WhatsApp system payloads (`user_changed_number`, `wa_id`) ingested as messages. Fixed at source: filtered in `scripts/01_clean.R`. Kept here as the record of why. |

## Open at next review

- **Merge** "Personal writing assistance" + "Text editing/rewrite" into a single "Writing assistance"
  candidate, then judge promotion on the combined count.
- Re-confirm the watching candidates' counts on the next wider run (Ecuador/Niger, or a larger
  Nigeria sample) before any promotion decision — current counts are sample-only.
