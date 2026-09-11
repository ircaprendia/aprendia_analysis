# LLM classification — Phase 0 spec

*Drafted 2026-06-17. Track 4, Phase 0. The groundwork that must exist before any LLM engine is built.*

*Track 4 doc set: [schema](llm_classification_schema_v1.md) · [prompt](llm_classification_prompt_v1.md) · [escape-hatch register](escape_hatch_candidates.md) · [rerun & cache policy](llm_classification_rerun_policy.md).*

## What Phase 0 is

Phase 0 builds no classifier. It produces the four things that make an LLM classifier measurable, accurate, and safe to cut over to: a frozen gold standard, a typed output schema, a reconstructed curriculum-version map, and a deterministic `engagement_level` function. Without these, "the LLM agrees 90% of the time" is a statement about agreement, not accuracy, and a cutover would be a guess.

The engine itself — the prompt, the `ellmer` calls, the LLM cache — is Phase 1 onward. Phase 0 is deliberately cheap: every run is sample-sized (low thousands), so it needs no Batch API and no production key. It runs manually from Claude Code as a subagent.

## Column scope: lean v1 (decided 2026-06-17)

v1 produces multilingual `session_type`, `subtype`, `confidence`, `rationale`, and the escape hatch (`other` + proposed label). This delivers the headline win — Ecuador (Spanish) and Niger (French) coverage the rules cannot reach — fastest. Recovered course/module identity and the four-things event fields (module completion, course completion, onboarding answers, quiz scores) are deferred to v2.

The consequence for sequencing: the curriculum-version map (D1) is a **fast-follow, not a blocker**, because lean type detection is largely version-agnostic ("is this a module start?"). The map work can proceed in parallel during the v1 window, because it is research, not engine, and it becomes a hard prerequisite only when v2 introduces recovered identity.

## Deliverables

### D1 — Curriculum-version map (the missing changelog, rebuilt from evidence)

The historical corpus spans a now-defunct Reading course, a different wellbeing course, and old maths module numbering. There is no KB changelog. D1 reconstructs one.

Build it from the **transcripts plus the current KB**, never from the rule classifier — the regex is the lossy, drifted artefact we are escaping, so reconstructing from it inherits its errors. The current KB (`B - aprendia knowledge base.md`) is authoritative for the latest version; the reconstruction job is the historical slice. An LLM pass over a stratified sample of older transcripts surfaces the distinct course/module intro messages and titles that appeared over time, clusters them, and you adjudicate. Cross-check against the current KB.

Output: a reference table — courses to modules to canonical titles, with approximate version/era date windows and the alias titles actually seen (including Hausa variants). It lives in `research/` as a canonical reference. It unlocks three things: it normalises recovered titles into structured identity, it date-bounds the legacy flags precisely, and it becomes grounding context in the LLM prompt.

Sequencing note: D1 comes before any adjudication of course/module labels in D3 — you cannot adjudicate "which module" without the catalogue to adjudicate against.

### D2 — Typed output schema

Freeze the object the LLM returns, so the engine and the cache have a fixed contract. Fields:

- `session_type` — the current working set of types, plus `other`.
- `proposed_label` — populated only when `session_type` is `other` (the escape hatch).
- `subtype` — nullable.
- `confidence` — numeric 0–1.
- `rationale` — one line.
- `language` — detected; cheap and useful.
- structural flags — `started_with_reminder`, `completed_quiz`, completion/module-start — emitted for validation against R (the recall audit), even if they ultimately stay in R.
- provenance — `model_id`, `prompt_version`, `classified_at`.
- `recovered_course`, `recovered_module`, four-things — **v2, not v1.** Listed here so the schema can grow without a breaking change.

The escape-hatch protocol is a standing rule, not a one-off. The LLM always watches for sessions that fit no current type and surfaces them via `other` + `proposed_label`. A proposed label never enters the canonical type set automatically — adoption always requires your sign-off. So the taxonomy stays open and evolving, gated by a human decision each time, rather than frozen up front.

### D3 — Frozen gold standard (Nigeria only, generated fresh)

There is nothing to recover. The prior "1,000" was an extract of the R classifier's own output, not human labels, so it cannot serve as truth. The gold standard is generated fresh by **human adjudication of a stratified Nigeria sample**, stored and versioned, frozen once adjudicated. It is the measurement instrument — both R and the LLM are scored against it, never against each other.

Use **multiple human raters**. You adjudicate, and the product team each rate roughly 20 sessions, folded into the set. Multiple raters buy two things: a larger truth set for the cost of your time alone, and an inter-rater agreement figure that tells you how hard each type is to call even for humans — a ceiling on what any classifier can achieve. You remain the final tie-breaker.

Stratify the sample two ways: by `session_type` (so rare types are represented) and by bot-version era (so defunct-course sessions are not invisible — this is what catches drift). Adjudicate the structural flags too, since we have agreed they are unproven rather than given; this measures R's recall, whose failure mode is under-counting missed template wordings, not mislabelling.

This does not block the engine. The gold standard grows in parallel — you build and run the v1 prompt against whatever is adjudicated so far, and accuracy sharpens as the set fills. Once the LLM exists, the rule-vs-LLM **disagreement zone** becomes a smart way to prioritise which sessions to put in front of raters next (disagreements are the most informative), but it is an enrichment, not the starting method.

### D4 — Extract `engagement_level` to a deterministic R function

`engagement_level` is a pure function of message counts, currently computed inside `classify_session`. Pull it into a standalone R function applied in `03_classify`, independent of whichever classifier produces `session_type`. It stays in R because it is deterministic and free. Verify the extracted function reproduces the current values exactly before relying on it.

## Architecture this assumes (decided)

Two cache back-stores, one canonical column. The existing `classify_all_sessions_cached()` (rule path, six-input hash) is untouched. The LLM gets a sibling function with its own cache file, keyed the same `country + contact_id + session_id` but with a transcript-level hash, model/prompt provenance, and the richer columns. Comparison is a join on the key. `session_data$session_type` stays a single live column that `03_classify` stamps from whichever source is canonical — R during validation, the LLM at cutover. After cutover the R cache can stay as a drift monitor or be retired by simply not updating it.

## Constraints

Transcripts carry PII — onboarding answers, free-text challenges. Manual runs stay on your machine. The frozen sample contains raw message text, so it lives on Box, not in the repo; the repo holds only the adjudicated label table (keys plus labels, no text) for reproducibility.

The manual/subagent route has a ceiling: it suits samples, the gold standard, and weekly increments (a few hundred new sessions, cheap via the cache), but not a one-time relabel of all ~44,000 Nigeria sessions. That backfill waits for the Anthropic Batch API via `ellmer`, which is blocked on a project API key the IRC SSO login does not provide. Phase 0 needs none of this.

## Exit criteria

Phase 0 is done when: the schema is frozen (D2); the gold standard is frozen and adjudicated for Nigeria, structural flags included (D3); and `engagement_level` is extracted and verified equal to current (D4). The curriculum-version map (D1) is **not** an exit gate for lean v1 — it proceeds in parallel and becomes blocking only at v2.

## Decisions (resolved 2026-06-17)

1. **Column scope — lean v1.** Multilingual `session_type` + subtype + confidence + rationale + escape hatch. Recovered identity and the four-things are v2. D1 is therefore fast-follow, not blocking.
2. **Gold standard — generate fresh.** No human labels exist to recover (the old artefact was R output). Build by human adjudication; product team rate ~20 each and feed the set; you adjudicate. Does not block the engine.
3. **Confidence — numeric 0–1.**
4. **Scope of the gold standard — Nigeria only** for now.
5. **Taxonomy — escape hatch as a standing rule.** Always watch for new classifications; never adopt a proposed label without your sign-off. The type set stays open and human-gated, not frozen.
