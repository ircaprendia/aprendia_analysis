# LLM classification — rerun & cache policy

*Drafted 2026-06-18. How the LLM classifier runs at steady state, and — the part that matters —
how to handle already-classified sessions when the taxonomy changes, without re-running the whole
corpus every time. This is the operational counterpart to the cache built into
`functions/session_classification.R`.*

Related: [llm_classification_schema_v1.md](llm_classification_schema_v1.md),
[escape_hatch_candidates.md](escape_hatch_candidates.md),
[llm_classification_phase0.md](llm_classification_phase0.md),
[pipeline_refactor_plan.md](../../docs/pipeline_refactor_plan.md) (the rule-classifier cache this mirrors).

## The cache model (recap)

Classification is content-addressed, exactly like the rule-classifier cache. Each label is keyed
on `country + contact_id + session_id` and stamped with:

- `content_hash` — a fingerprint of the classifier's inputs (the transcript and counts). If the
  session's content is unchanged, the hash is unchanged.
- a **version** — `classifier_version` for the rules; for the LLM, the `prompt_version` +
  `model_id`. A version change marks "the labeller itself changed", independent of content.

A session is a **cache hit** only when its key, its `content_hash`, **and** the version all match.
Anything else is a miss and gets (re)classified. This is what makes the steady state cheap.

## Steady state: incremental, new sessions only

In normal weekly operation nothing about the taxonomy changes. New sessions arrive; their hashes
are new; they miss the cache and get classified; everything already classified is a hit and is
reused. A grown session (more messages since last run) gets a new hash, so it too is recomputed —
correctly. **This is identical in spirit to the rule cache: only-new-or-changed gets work.** A
weekly Nigeria increment is a few hundred sessions, not 44,000.

## The wrinkle: the taxonomy changes under already-classified sessions

When we promote an escape-hatch candidate to a new type — or change an existing type's definition —
the labels already in the cache are now potentially stale: some session labelled last month might
*now* belong to the new type. Finding and relabelling those requires re-examining sessions, which
costs tokens. The naive fix is to bump the version and reclassify everything; for ~44k Nigeria
sessions that is the full Batch job, and doing it on every small taxonomy tweak is wasteful.

The policy below scopes the re-run so it stays small. **Do not full-reclassify for a taxonomy
addition.** Reserve that for a genuine wholesale change of the prompt.

### Case A — a new type is promoted (eg, Translation request)

A genuinely new type is, by definition, one the existing types could not capture — so the sessions
that belong to it were previously dumped in the **catch-all / low-confidence pool**, never in the
high-confidence structural types. A new "Translation request" will never reclaim a
"Bot outreach (unanswered)" or a "Module progression". So:

1. **Scope the candidate pool** to sessions whose current label is a catch-all or low-confidence
   one: `General engagement`, `Micro-session`, `Quick question`, `other`, plus anything with
   `confidence` below a threshold (eg, < 0.6). The confident structural labels are left untouched.
2. **Pre-filter cheaply.** If the new type has a lexical signal, narrow the pool further with a
   regex first. For Translation, "translat" reduces the pool from ~14k catch-all sessions to ~191.
3. **LLM re-examines only the filtered pool**, under the new schema version. Their labels update;
   everything else stays a cache hit.

**The dual classifier earns its keep here.** The rule classifier is free to re-run, so it does the
candidate-finding pass across all 44k at no token cost — promote a type in *both* R and the LLM
(as we did for Translation), let R flag the candidate pool instantly, and the LLM only confirms
where R fires. R is the cheap sieve; the LLM is the expensive judge applied sparingly.

### Case B — an existing type's definition changes (eg, the Prayer boundary)

This moves sessions *between existing types*, not out of the catch-all. Scope the re-run to the
**changed type plus its confusable neighbours**, read off the confusion matrix. When we tightened
Prayer, the sessions at risk were those labelled Prayer and its neighbours (Question asking,
Subject knowledge) — not the whole corpus. Re-examine those; leave the rest.

### Case C — a wholesale prompt overhaul

Only here is a full reclassify warranted: the labeller itself fundamentally changed, so every label
is suspect. Bump `prompt_version`, which invalidates the entire cache, and run the full corpus —
which is the Batch-API job (project key required), not a subagent run.

## The two levers

The cache needs two distinct invalidation mechanisms, not one global switch:

1. **Version bump** (`prompt_version` / `model_id`) → full reclassify. Rare; Case C only.
2. **Scoped re-run** → recompute only a named pool of sessions (Case A: catch-all + low-confidence,
   R/keyword pre-filtered; Case B: changed type + neighbours), leaving confident labels as hits.

Implementation note: the scoped re-run is "force these specific keys to miss." In practice that
means selecting the candidate keys, dropping their rows from the LLM cache (or marking them stale),
and running the classifier — which then sees them as misses and recomputes just those.

## Procedure: promoting a type

1. Add the type to `llm_classification_schema_v1.md` (and, if a clean keyword exists, to the rule
   classifier with a `classifier_version` bump — as done for Translation v2.3).
2. Mark it **PROMOTED** in `escape_hatch_candidates.md`.
3. Identify the candidate pool: run the (free) rule classifier to flag sessions, scoped to the
   catch-all/low-confidence set, pre-filtered by the type's signal where one exists.
4. Scoped LLM re-run over that pool under the new schema version; update those labels only.
5. Re-point the canonical `session_type` column for the affected sessions; leave the rest.

## Cost framing

- Steady-state increment: a few hundred sessions — trivial.
- Scoped re-run on a promotion: hundreds, occasionally low thousands — small.
- Full reclassify (Case C) or the one-time Nigeria backfill: ~44k sessions — **the Batch-API job**,
  gated on the project API key. Never attempt this via interactive subagents.

The whole point of this policy is to keep taxonomy evolution in the "small scoped re-run" regime and
out of the "full backfill" regime, so the taxonomy can stay open and evolving (per the escape-hatch
design) without a large bill each time it changes.
