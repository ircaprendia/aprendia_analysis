# aprendIA source map — full file index

*Built 2026-09-03. One file listing every research/analysis/reference file across the repo and the Dropbox deliverables folder, with a one-line description of each. Purpose: when synthesising across the qual and quant workstreams (or any cross-cutting task), start here instead of re-discovering the layout each time.*

This is a flat index, not a routing rule. For the logic of *where new files should go*, see the "Start here" section of the project `CLAUDE.md` — this map is downstream of that convention, not a replacement for it.

Two locations, not one:
- **Repo** (`irc_aprendia/`) — canonical for anything live: code, schemas/prompts paired with their scripts, and reference material that's still actively edited (registry, codebook, product feedback).
- **Dropbox** (`Claude/irc_aprendia_processes/`) — frozen, finished deliverables (data notes, briefing notes, distilled drops) plus session/working-meeting artefacts and a few standalone documents (role ToRs, compliance tracker).

---

## Repo: `research/` — data and methodology reference

| File | What it is |
|---|---|
| `aprendIA_research_questions.md` | The live questions registry (learning-agenda format). Canonical; Confluence page 1570340868 is a one-way, read-only mirror. |
| `aprendIA_triage_doc.md` | Feb 2026 weekly-triage prep doc (Philip/Jo/Sheila). |
| `aprendia_codebook_v1.md` | Data dictionary — field-by-field definitions for the pipeline outputs. |
| `aprendia_knowledge_base_catalog.md` | Catalogue of the 53 files in Bianca's shared `aprendia_knowledge_base` repo (cloned 2026-07-01, read-only pass), so future work can find the right source file without re-reading all 53. |
| `aprendia_qualitative_findings_2026-08.md` | Full prose transcription of the Airbel/BIT qualitative deck (Vaidehi Uberoi, Aug 2026) — 13 insights (7 motivation, 6 drop-off) with quotes and behavioural recommendations. |
| `apprendIA Qualitative Learnings.pdf` | Original 35-slide deck the above transcribes. |
| `bot_flow_reference.md` | Walkthrough of the teacher's actual bot journey, cross-checking product design docs against real Nigeria conversation data — flags where they disagree. |
| `product_feedback_memo.md` | 2026-07-03 memo to Bianca/Sheila/Jo: bot-behaviour findings surfaced while building the event schema. |
| `product_feedback_notes.md` | Running/live version of the same — product/bot-behaviour findings, ongoing, not a one-off memo. |
| `course_taxonomy/README.md` | Explains the crosswalk: separates the stable course/module concept from its versions so renames/restructures don't require rebuilding reference data. |
| `course_taxonomy/course_lineage.csv`, `course_version.csv`, `module_crosswalk.csv` | The crosswalk tables themselves. |

## Repo: `analysis/` — active analysis, drafts, and generation scripts

| File | What it is |
|---|---|
| `aprendia_data_and_learning_landing_page.md` | Top-level orientation page: where the data lives, how it becomes evidence, open questions. |
| `aprendia_learning_agenda_synthesis_2026-08.md` | Existing cross-reference of all findings against the 12 learning-agenda categories — the prior synthesis version, not to be over-anchored on for the next pass. |
| `2026.01.07 Dr Chris Yaw aprendIA literacy and numeracy report and findings.docx` | Research fellow's content analysis of literacy and numeracy messages. **Covers 21 Aug – 4 Sep 2025 only** — a two-week window at pilot start, on the earliest bot generation. Narrowest currency of any source. |
| `Commissioner report.docx` | Report to the Adamawa State Commissioner (Jan 2026). Government-facing advocacy framing, but its factual claims check out: 642 contacts and 124,450 messages at week 17 both reproduce exactly, as do the 10am–noon and 7–9pm peaks. |
| `GRIP Research & Learning Agenda_Draft 2.docx` | The multi-country GRIP research framework (Bangladesh, DRC, Nigeria), Sep 2025. **A framework document, not evidence** — sets research priorities, yields no claims. Same class as the implementation research's own learning agenda. |
| `aprendia_briefing4_action_plan_2026-08.md` | Plan for the 25 Aug team call — findings-to-action, proposed owners. |
| `aprendia_sso_focus_group_guide_2026-08.md` | Draft focus-group guide for school support officers (EGC-501/502). |
| `aprendia_noncompletion_ux_research_logistics_2026-07.md` / `.docx` | Logistics brief answering Q-053 (why teachers don't complete courses), for April's operational coordination. |
| `activation_chart_example.R`, `retention_by_type.R`, `dashboard_dev_sandbox.R` | Standalone analysis/charting scripts. |
| `briefing_notes/briefing_note_1.R`, `briefing_note_2.R` | Generation scripts for early briefing notes (now finished, live in Dropbox `02_briefing_notes/`). |
| `briefing_notes/briefing_note_bot_generation_DRAFT.md` | Draft — event schema / bot-generation reframe (blocked on May cutover date confirmation). |
| `briefing_notes/briefing_note_5_qual_quant_synthesis_DRAFT.md` | Draft — the in-progress qual/quant synthesis this map was built to support. |
| `briefing_notes/briefing_note_course_funnel_v1_annotated.md` | Annotated version of the course-funnel briefing note. |
| `implementation_research/2026 Implementation Research Learning Agenda.docx` | The learning agenda for the implementation research (16 KB, 24 Aug 2026). Not yet read into markdown. NB: "IRB" refers to the ethics approval process the study went through, not to a separate body of research — do not use it as a label for the report. |
| `implementation_research/Aprendia Implementation Research Report.docx` | Implementation research report — **draft 1** (1.47 MB, 24 Aug 2026). |
| `implementation_research/Aprendia Implementation Research Report(1).docx` | Implementation research report — **draft 2**, the newer and larger of the two (1.90 MB, 3 Sep 2026). Not a duplicate: different content from draft 1. Establish which is current before citing. |
| `personas/README.md` | Explains the two-round structure: ML behavioural clusters vs Vaidehi's qualitative "why" — unifying them is open/ongoing. |
| `personas/persona_update_2026-07.md` | July 2026 refresh of the two-cluster persona model (Committed Returner / Drifter), candidate personas the model misses. |
| `personas/pilot_stories_2026-09.md` | Five individual user-journey stories mapped against the typologies (Sept 2026, active). |
| `personas/course_pilot_brief.md` | The reader brief for the fourteen-teacher conversation pilot — one brief, fourteen independent readers, blind to the findings. |
| `personas/course_pilot/P1–P14.txt` | The fourteen stories. **Gitignored** — they summarise real teacher conversations. De-identified, no quotes, safeguarding flagged separately. |
| `personas/deck_edits_slide_by_slide.md` | In-progress edits to the canonical persona deck. |
| `questions_repository/questions_repository_landing_page.md` | Orientation page for the questions repository system. |
| `questions_repository/aprendia_questions_repository_v2.csv`, `aprendIA questions repository table.xlsx` | The registry data itself in tabular form. |
| `questions_repository/archive/*` | Superseded design docs for the Confluence database build, column spec, and Rovo landing page. |
| `sesion_classification/classify_sessions.R`, `validate_classification.R`, `validate_simple.R`, `validation_samples.csv` | Session-type classifier scripts and validation sample data (note folder is spelled `sesion_`, not a typo to fix silently — matches existing path). |

## Repo: `ai_led_analysis/` — the two LLM-classification subsystems

**`classification/`** — session-type LLM classification:

| File | What it is |
|---|---|
| `session_classification_rules.md` | v1.0 (Mar 2026) human-readable rules for manual classification / LLM prompts. |
| `llm_classification_schema_v1.md`, `llm_classification_prompt_v1.md` | Schema and prompt for the classifier. |
| `llm_classification_phase0.md` | Phase 0 spec — groundwork required before any LLM engine is built. |
| `escape_hatch_candidates.md` | Standing register of candidate session types surfaced via the escape hatch, accumulated across runs. |
| `llm_classification_rerun_policy.md` | How to handle already-classified sessions when the taxonomy changes, without a full re-run. |

**`event_schema/`** — the event-detector + LLM resolution build:

| File | What it is |
|---|---|
| `00_run_guide.md` | Start-here run guide for the R + LLM subsystem (run from repo root). |
| `01_build_r_tier.R` → `06_check_output.R` | The ordered build pipeline (R tier build/check, LLM candidate staging, resolution prompt spec, merge/resolve, output check). |
| `event_schema_design.md` | Design doc — status, architecture, what's built. |
| `event_schema_fixed_strings.md` | Fixed-string detection reference. |
| `event_schema_lessons.md` | Gotchas paid for by real defects — read before trusting or extending the schema. |
| `event_schema_validation_plan.md`, `_tracker.md`, `_results.md` | Plan of record for validating all 21 event types to a precision/recall standard, working tracker (least-validated first), and running results log. |
| `llm_event_resolution_batching.md` | Batching approach for LLM resolution jobs. |
| `llm_onboarding_enum_*`, `llm_quiz_interaction_*`, `llm_module_role_*`, `llm_toolkit_branch_*` (`_prompt_v1.md` / `_schema_v1.md` pairs) | Prompt/schema pairs for each of the four LLM resolution jobs. |
| `04_resolve_llm.md` | Spec for the LLM resolution step (paired with `05_merge_and_resolve.R`). |
| `checks/README.md` + `checks/*.R` | Diagnostic/validation scripts against `data/nigeria/event_schema.csv` (course funnel, quiz feedback precision, briefing charts/disaggregation, codebook-vs-data, onboarding pathways, recluster validation, backfill course precision). |
| `gold_standard/gold_standard_labelling_guide.md`, `build_gold_sample.R`, `gold_sample_sessions.csv`, `gold_answer_key.csv`, `gold_label_tool.html` | Gold-standard sample build and manual labelling tool for validation. |

### `ai_led_analysis/qual_quant_synthesis/` — the qual/quant synthesis (opened 2026-09-03)

The third subsystem, added when the synthesis outgrew a single document. In progress.

| File | What it is |
|---|---|
| `methodology.md` | Plan of record. Framing, scope, the four evidence bodies, claim extraction, the findings-first protocol (§6a), mechanism testing (§8a), the five-verdict taxonomy (§8), the standing quant-limitation list (§9), multi-rater protocol, phases. Read this first. |
| `manifest.md` | Phase 1 output. The committed execution list for phase 2 — 23 registry questions IN, 47 OUT with reasons, 105 corpus analyses to refresh. Built blind to the claim set. Carries Philip's accepted ~77 cut-off and the phone-bridge decision. |
| `claim_tracker.md` | Phase 3 output. 60 sub-claims (QC-001…QC-060) extracted from the Airbel/BIT deck, each with verbatim source text, claim type, recorded ambiguity, and qual limitation. **40 of 60 are mechanism claims.** No verdicts yet. |
| `source_currency.md` | Phase 1 output. Which implementation research draft is current (draft 2, 3 Sep), what the report actually contains, and the flag that the BIT deck **may not be independent** of the report's own qualitative component. |
| `findings/` | Phase 2 output, one file per batch: `refresh_script_backed.md`, `calibration_checks.md`, `registry_now.md`, plus the in-flight data-note and drop reconstructions. Temporary `TMP-` ids, to be consolidated into `findings_register.md` with `QF-nnn` ids before the freeze. |
| `method_faults.md` | **Read at the start of any run.** Twelve process rules learned from the first pass, plus the four-way split of what carries forward (faults, instrument defects, decisions) and what is held out (findings and verdicts, so the next run can be diffed against them). |
| `action_register.md` | The ten actions scored against Sheila's three criteria — backed by multiple methods (evidenced), easier to do (draft), pain bigger than it should be (draft). May move inside the questions repository. |
| `q074_result.md` | The reminder-cessation natural experiment: **untestable.** Pre-trends fail, the comparison arm was selected on the outcome, and Easter fell inside the window. Records the estimate it would have produced and why it must not be reported. |
| `sheila_prebrief.md` | Page-and-a-half pre-read for Sheila: the four three-source convergences, example actions and investigations. |
| `sheila_conversation_notes.md` | Talking notes — not for circulation. |
| `pilot_sample.csv`, `refresh/pilot_sample.R` | The fourteen-teacher purposive sample for the conversation pilot. Reproducible, seed 74. Not representative — selected for range. |
| `briefing_note_5_draft_{A,B,C}.txt` | Three independent drafts to one brief. Kept because all three broke the format spec in the same four places, which is what prompted its rewrite. |
| `refresh/`, `registry/` | Scripts produced by phase 2 batches, kept separate so refreshed pre-existing analyses and purpose-built tests stay distinguishable. |

## Repo: `docs/` — standing reference docs and engineering plans

| File | What it is |
|---|---|
| `aprendIA_product_deck.md` / `aprendIA Product Deck 2025-2026.pdf` | Canonical product reference deck (markdown transcription + original PDF). |
| `aprendia_palette_guide.md` | Colour palette usage guide for charts/dashboard. |
| `aprendia_source_map.md` | **This file.** Full index of research/analysis files across the repo and the Dropbox deliverables folder. |
| `dashboard_integration.md` | Session-classification chart sketches. **Probably stale** — its example code references `classified_full`, the variable carrying the known bug in `briefing_note_2.R`. Check before using; folding or retiring it is part of the dashboard redesign. |
| `dashboard_redesign_plan.md` | Plan of record for the dashboard redesign (opened 2026-09-03, **parked** until the synthesis finishes). Holds the four owed fixes from the survivorship-metric finding, a staleness audit of the April 2026 v3 spec, and the "any rate conditioned on survival is blind to survival" principle. Supersedes the Dropbox v3 spec. |
| `cluster_persistence_design.md` | Design note (2026-09-03, **not implemented**) for freezing the cluster model and logging dated assignments, so cluster-disaggregated figures stop moving for reasons unrelated to behaviour. Prompted by the pilot power-user rate moving 36% → 47.9% on an unchanged population. |
| `holiday_messaging_ab_test_proposal.md` | Draft A/B test design for holiday messaging (ties to Q-044/Q-012). |
| `pipeline_refactor_plan.md` | Plan of record for the universal-pipeline refactor (clean/aggregate unification, classification isolation, caching). |

## Repo: `process/` — output templates for the learning cycle

| File | What it is |
|---|---|
| `how_to_write_a_briefing_note.md` | Template/spec for briefing notes. |
| `how_to_write_a_distilled_drop.md` | Template/spec for distilled drops. |
| `how_to_update_the_questions_repository.md` | Process for the repo-master → Confluence-mirror sync. |

---

## Dropbox: `Claude/irc_aprendia_processes/` — frozen deliverables and working artefacts

Full index for `data_products/` (data notes, briefing notes, distilled drops) already lives in `data_products/00_data_hub.md` — that file is the authority for those three subfolders, including known quirks/errata; not duplicated here. Everything else in the Dropbox folder:

| File | What it is |
|---|---|
| `data_products/00_data_hub.md` | Master index for data notes / briefing notes / distilled drops — start here for anything finished. |
| `aprendia_role_tors_2026-09.md` / `.docx` | Sept 2026 post-role ToRs. |
| `UNICEF_Compliance_Asks_Tracker.xlsx` | Compliance tracker. |
| `2026-05-05_brief03_analytical_notes.md` | Analytical notes behind briefing note #3. |
| `dashboard/aprendia_dashboard_v3_spec.md` | Spec for dashboard v3. |
| `dashboard_data/*.rds` + `how_to_read_dashboard_data.md` | Cached aggregate data objects feeding the live dashboard, with a guide to reading them. |
| `jira_management/aprendia_jira_triage_2026-08-25.md`, `jira_actions_2026-08-25.md` | Jira triage and actions log (EGC project). |
| `outputs/brief_03_charts.R` + `README.md` | Chart-generation script for briefing note #3. |
| `sessions/2026-04-30_facilitator_guide.md`, `2026-04-30_sprint_candidates_card.md`, `2026-05-04_clustering_tasks.md` | Working-meeting artefacts from specific sessions. |
| `archive/` | Superseded material — original PDFs, memos, the raw Box-to-markdown conversion, and pre-repo research docs. Nothing deleted; see `00_data_hub.md`'s "what's not in this folder" section for what moved where and why. |

---

## Quick pointers for the qual/quant synthesis specifically

**Start at `ai_led_analysis/qual_quant_synthesis/methodology.md`** — it is the plan of record and supersedes anything below that conflicts with it.

- **Qual source, primary:** `research/aprendia_qualitative_findings_2026-08.md` (Airbel/BIT deck transcription). Extracted into `claim_tracker.md` as of 2026-09-03.
- **Qual source, secondary:** `analysis/implementation_research/Aprendia Implementation Research Report(1).docx` — **draft 2, 3 Sep, is current**; the 24 Aug file is superseded. See `source_currency.md` for what it contains and for the **independence flag** — the BIT deck may be an analysis of this report's own qualitative component, in which case their agreement is not triangulation.
- **Prior synthesis (don't over-anchor):** `analysis/aprendia_learning_agenda_synthesis_2026-08.md`.
- **Persona/segment claims:** `analysis/personas/persona_update_2026-07.md`, `pilot_stories_2026-09.md`. Downstream consumers of the finished register, not part of this pass.
- **Quant evidence, chronological:** Dropbox `data_products/01_data_notes/` (Oct 2025–Feb 2026) → `02_briefing_notes/` (Mar–Jul 2026) → `analysis/briefing_notes/briefing_note_5_qual_quant_synthesis_DRAFT.md`.
- **Known limitations, both sides:** `methodology.md` §9 is now the maintained list (QI-2, OB-1, OB-2, RM-1, CF-1, missing geography/language/phone-bridge, non-random gender missingness). Underlying detail in `ai_led_analysis/event_schema/event_schema_validation_results.md` (2026-09-03 entry) and `event_schema_lessons.md`; `data_products/00_data_hub.md` "known quirks" covers the corpus.
- **The spine to key claims into:** `research/aprendIA_research_questions.md` (Q-IDs, Method routing).

**Standing caution for anyone citing the older corpus.** The 2026-09-03 refresh found that 79 of 101 inherited analyses have no surviving script, `briefing_note_2.R` cannot have produced its published numbers, Briefing #1's regression reproduces under no available specification, and cluster-disaggregated figures are stated against a label set that no longer exists. Check `findings/` before quoting any published figure.
