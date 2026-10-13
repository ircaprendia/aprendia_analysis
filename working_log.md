# aprendIA data workstream — working log

*Plan of where we're going, organised around the learning cycle. Drafted 2026-06-03.*

------------------------------------------------------------------------

## Outstanding — PII in git history (flagged 2026-06-18)

The repo (private) carries personal data in its **git history**. Untracking only fixes it going forward, not retroactively.

**Done 2026-06-18:** these `data/` files were untracked (`git rm --cached`; local copies kept; `data/` is gitignored), so they no longer appear in new commits:
- `data/CommCare data/.../Forms.csv` — teacher registration export (names, phone numbers)
- `data/CommCare data/*.zip` — registration + classroom-observation exports
- `data/Nigeria_AprendIA_baseline_survey (Responses).xlsx`, `data/Nigeria_AprendIA_survey.xlsx` — survey responses
- `data/mini_codebook.csv` — low-risk; untracked for consistency

**Still outstanding — full history purge.** These files remain in past commits (committed Sept–Oct 2025, pushed to origin), so they are still retrievable by anyone with repo access. Removing them entirely needs a history rewrite:
1. Back up first (clone a copy of the repo elsewhere).
2. `brew install git-filter-repo`.
3. `git filter-repo --invert-paths --path "data/CommCare data" --path "data/Nigeria_AprendIA_baseline_survey (Responses).xlsx" --path "data/Nigeria_AprendIA_survey.xlsx" --path "data/mini_codebook.csv"` (one `--path` per file/dir).
4. Re-add the remote (filter-repo removes it) and **force-push** (`git push --force`).
5. Anyone else with a clone must re-clone — every commit hash changes.

**Gating decision:** whether the full purge is required depends on who has access to this private repo and IRC's policy on PII in history. Mitigant for now: the repo is private. Treat the purge as a deliberate, coordinated task.

------------------------------------------------------------------------

## The shape

Three layers, not three parallel projects. The learning cycle is the goal; the other work feeds it.

```         
  DATA FOUNDATION      →   ENRICHMENT          →   THE LEARNING CYCLE
  (what we ingest)         (making it mean        (turning it into
                            something)              decisions)

  Telerivet messages       LLM classification      questions registry  ← state/spine
  + event schema (?)       (session_type,          briefing note  ─┐
  + bot scripts (?)         intent, topics)        distilled drop  ─┼─ stages
                           persistence into        ad hoc Q&A      ─┘
                            session_data
```

The **registry is the spine**: every cycle turn reads it at the start and writes back at the end. Classification is an **enabler** — it produces the `session_type` the registry's questions are waiting on. The event schema and scripts are the **foundation** beneath, status uncertain.

------------------------------------------------------------------------

## 2026-06-15 — Pipeline refactor: universal clean/aggregate + classification cache

Agreed but not yet built. Full plan of record: `pipeline_refactor_plan.md` (repo root).

The foundation gets restructured so cross-country work has one canonical object. `01_clean`
and `02_aggregate` become universal (moved to `scripts/` root) and produce combined
datasets — `clean_message_data`, `session_data`, `session_data_long`, `contacts_data` —
each with a `country` column. Classification leaves `02_aggregate` for its own Nigeria-only
step, `nigeria/03_classify`, sitting behind a content-hash cache so we stop recomputing
labels every run (the compute that matters once the classifier is the LLM). Clustering and
dashboards are renumbered but otherwise unchanged; clustering stays Nigeria-only.

Three findings settled the design. Country has no field in the raw data — it is derived by
the phone-number filter in `clean_messages()`, so `country` is stamped during a per-country
clean loop. The combine needs no column reconciliation, because all three countries already
run identical functions. And `contact_id` is globally unique (anonymised once over the whole
repository), so binding never collides keys.

Naming convention removes the `contacts_data` ambiguity: plain names are all-country, the
`_nigeria` suffix is the classified/clustered slice (`contacts_data_nigeria`).

Build order: (1) universal `01_clean` + `02_aggregate`; (2) extract `03_classify`; (3) drop
the cache on, assert cached-run equals full-recompute; (4) renumber dashboards, repoint
cluster; (5) rewrite `run_all.R`, retire old scripts to `archive/`.

Also done this session: Box backup step in `update_repository.R`; Dropbox `process/`/`research/`
duplicates retired (repo now canonical); Box archive folder renamed to `00_aprendIA data archive`.

------------------------------------------------------------------------

## The sequenced plan

### Track 0 — External asks (you, async; blocks nothing)

One conversation with the product/Builder team, two questions: does an analytics-accessible **event schema** exist and what does it carry; and can you get the **bot scripts/templates**. The answers decide whether structured events come read-directly, matched-from-scripts, or inferred-from-text — but nothing below waits on them.

**Third ask, added 2026-06-09: is there a KB version history / changelog?** Philip's guess is no, but will ask. If it exists, it lets recovered course/module titles (Track 1.5) be mapped back to the bot version that produced them, and lets the legacy per-module flags be date-bounded precisely. If it doesn't, detection stays defensive (additive unions + LLM-recovered title field). Does not block the codebook edit or the registry.

#### Update 2026-06-04 — bot script in hand; event-schema PoC scoped (parked)

The bot script arrived: `B - aprendia knowledge base.md` in repo root. It is the canonical, finite template set — system prompt, the four delivery pathways, every module, onboarding — not reverse-engineered regex. This is the grounding the bot-templates memo wanted.

**The PoC idea (Philip + Jo).** Build an LLM extractor that reads one full bot↔user transcript per unique ID and emits a JSON capturing **four things**: module completion, course completion, onboarding answers, quiz scores. Proof of concept only; prove it works before deciding where it runs at scale.

**Terminology resolved.** "Pathway" is overloaded and both senses are real:

- **Entry pathway** (3) — onboarding Step 4 fork: learn-a-skill / solve-challenge / classroom-toolkit. This is the product deck's "3 pathways."
- **Delivery pathway** (4) — per-module teaching mode: steady_path / empathy_arc / diy_kit / explain_exchange.

**Onboarding fields (6, from the script).** gender, student ages, grade level, main challenge, materials available, priority outcome. Plus onboarding status and the entry-pathway choice.

**Strawman schema** — one object per unique ID: `onboarding` (6 fields + status + entry_choice), `courses` (core_complete, deep_dives_completed, course_complete), `modules` (started, completed, delivery_pathway, fallback_triggered), `quizzes` (items_correct/total, passed, attempts, alternate_bank), plus an `extraction` provenance block.

**Open design decisions.**

- Course completion — does "complete" mean core modules only (deep dives optional), or core + deep dives? Lean: track both, define complete = core.
- Quiz scoring — "≥80% on 3 items" effectively means 3/3. Confirm that is the real rule. Reading a score from a transcript means inferring per-item correctness from bot feedback; quiz scores are the hardest of the four to extract, and the thing the PoC most needs to measure.
- Granularity — input is the full per-contact history (across sessions), not one session row.
- Capture entry pathway? Not in the four, near-free to add, answers the "interested in maths but didn't pick the maths course" question.
- **Map the Builder team's variables to our schema fields.** Philip's interest — align what they already instrument (their progress-tracking fields: onboarding_status, selected_course, current_module, last_completed_module, quiz_scores, completed_deep_dives) against what we want. Crosswalk to do later.

**Operational constraints (Jo).**

- Where it runs / whose tokens — a Claude Code subagent is the fast way to *prove* extraction on 2–3 transcripts, but the wrong production home (burns Philip's Claude Code usage, needs data on local disk). Productionise via Anthropic Batch API through `ellmer`: project-billed key, \~50% cheaper, server-side.
- Cost — per-contact extraction is cheap; Batch halves it. Open question is whose key (SP decision).
- Storage — firm constraint: output JSON must not live on Philip's local drive. Production writes to a project store (Box, or the Supabase the bot already uses).

**Synergy with Track 4.** Same machinery as the LLM classifier rebuild (`ellmer` + Batch API, cached system prompt). The four-things extractor and `session_type` classification could be one pass over the same transcript. Argues against two separate pipelines.

**PII.** Transcripts carry onboarding answers (gender, ages, free-text challenges). Treat as sensitive; do not persist extracted PII locally.

**Status: parked.** Recorded for later. Track 1 takes priority now.

### Track 1 — Persistence (the keystone; do first)

**Goal:** write `session_type` into `session_data`, keyed on `session_id`.

This is the highest-value, lowest-effort move we've found. It unblocks seven tracked questions (Q-006, 007, 009, 011, 019, 025, 041) and the briefing/drop inputs at once. Crucially, **decouple it from the LLM rebuild**: persist the *current rule-based labels* now to unblock the cycle, then swap in better LLM labels later in the same column. You get value immediately without waiting for the accuracy project.

**Output:** a persisted, queryable `session_type` (and the deterministic flags) in the analysis datasets.

#### Update 2026-06-04 — Track 1 already done for Nigeria

Pipeline inspection shows this is built. `02_aggregate.R:29` runs `classify_all_sessions()` (rule-based, `functions/session_classification.R`), which writes `session_type` plus `subtype`, `module_number`, and `which_course` into `session_data`, then `write_csv` persists it to `data/nigeria/session_data.csv`. Gated behind `session_classification <- TRUE` in `config/nigeria_config.R` — set for Nigeria only.

**Key correction.** The persistence key is **`contact_id` + `session_id`**, not `session_id` alone. `session_id` is not unique on its own (`data_aggregation.R:16` warns this explicitly). Any registry question or join must use the composite key or it will fan out.

**Incremental store not needed now.** Rule-based labels are deterministic, so recompute-each-run yields identical labels — nothing to lose, no drift. An incremental, key-stable store only becomes necessary when Track 4 introduces non-deterministic, expensive LLM labels. Deferred to Track 4, where it already lives (Phase 2: incremental cache).

**Not done elsewhere.** Ecuador and Niger have no classification step (`session_classification` flag absent, no `session_type` in their `01_clean.R`). Cross-country `session_type` is genuinely unbuilt and depends on the same classifier — rule-based or, later, the Track 4 LLM one.

**Status: done for Nigeria.** The cycle (Track 2) is unblocked.

**Decision (resolved 2026-06-04): do not extend the rules to Ecuador/Niger.** The rule classifier is English keyword-based — continuation list, subtype routing, content domains, request types are all English-only, with only token French (onboarding) and one Hausa word (`lissafi`). Spanish has no coverage. Patching rules per language would mean re-deriving hundreds of keyword patterns by hand; brittle and slow. Cross-country `session_type` waits for the Track 4 LLM classifier, which is multilingual by construction. Until then, classification is Nigeria-only and the cycle runs on Nigeria.

### Track 1.5 — Refine the deterministic layer with the KB (scoped; longer-term)

Proposed 2026-06-04. The bot knowledge base (`B - aprendia knowledge base.md`, latest version) lets us ground the rule classifier's deterministic detectors in the bot's real templates instead of reverse-engineered regex. But inspection shows this must be tightly scoped, because the bot has drifted structurally across many iterations.

**Drift is structural, not cosmetic.** The per-message detector `add_module_signposts` (`functions/message_processing.R`) encodes an older taxonomy than the KB: a Reading course (gone from the KB), Math as 5 sequential core modules (KB: 2 core + 5 deep dives), Math M2 = "Shifting Math Mindsets" (KB: a deep dive, M3), and a "Sense of Control / Belonging / Healing Classroom" SEL course (KB: a different Teacher Wellbeing course). Hausa titles appear in the data (`lissafi`, `Fasahar Sarrafa Lissafi`, `Jin`). Courses were added and dropped, modules renumbered, deep-dives reclassified as core. The existing classifier is pinned to an older era than the KB; grounding blindly to the KB would mislabel historical sessions.

**The split that governs the work (both per-message and per-session columns):**

- **Version-stable structural primitives — ground and keep.** `has_start_phrase`, `has_completion`, `has_quiz`, onboarding-present, reminder-detection. These detect *that* a message is a module-start / completion / quiz, independent of course or numbering. They survive drift; deterministic regex genuinely beats the LLM here. KB-grounding is additive (union across versions), never substitutive.
- **Course-and-module identity mapping — do not hand-maintain in regex.** The `case_when` mapping "Module 2 + Shifting Math Mindsets → 1" is the most drift-exposed code in the pipeline, already stale against the KB, and re-breaks every bot iteration. Hand this to the LLM (recognise "module-start for *some* module" semantically) and **extract the actual title as data** rather than matching a fixed enum. "Which course/module" becomes a recovered field, not a rotting list.

**The iterative loop, redirected.** Philip's prior method (run classifier → Claude.ai reviews a subset → refine → re-run weekly) is sound but was aimed at the wrong target. It is Claude teaching regex to imitate Claude; it never converges because the bot drifts and regex can't go multilingual, and it produces agreement, not accuracy (no ground truth). Redirect the same loop onto: (1) the deterministic structural primitives above; (2) a frozen, human-adjudicated gold standard (Philip as tie-breaker) so accuracy is measurable; (3) the Track 4 LLM prompt. Move it off manual claude.ai onto scripted `ellmer` — cheaper, reproducible, PII inside a governed path. Track 4 Phase 2's rotating drift subset is this loop institutionalised as a drift monitor.

**Open dependency.** A KB version history / changelog with date ranges would let detection be version-aware (map each conversation to the bot version that produced it). Philip's understanding: the KB is the latest, with many prior iterations, and history beyond "latest" may not exist. Without it, detection stays defensive (additive unions + LLM fallback). Also surfaced: does the **codebook** record that historical data spans a now-defunct Reading course and SEL wellbeing course? If not, data-dictionary gap to fix independent of classification.

**Status: parked for longer-term thinking.** Recorded 2026-06-04. Timeline of the Track 4 `ellmer` classifier decides how much interim regex refinement is worth — if Track 4 is months off, the live rules feed the dashboard and cycle so fixing their worst errors has value; if imminent, that effort is wasted.

### Track 2 — The learning cycle (build once persistence lands)

Build the skills as **stages over shared state**, in this order:

1.  **Registry skill** — the state manager. Reads `aprendIA_research_questions.md`, applies the update process (assign UIDs, status, priority, Method routing, Q→A on close), maintains sprint-ready lines. This is the spine; build it first so the others have something to read and write. Regisry skill should also have a column -\> how will we answer this question? Some will be direct from the data, others will require actual conversations with users. You said you're interested in maths, but you didn't choose the maths course... why not? etc.
2.  **Briefing-note skill** — reads the registry plus the codebook-described datasets, produces the two-page memo to the exact template: nutshell, data notes, 2–3 findings with confidence labels, strategic question, "what we still need to answer," implications. Enforces the discipline (every finding tied to a data point; nothing un-numbered).
3.  **Distilled-drop skill** — reads the latest memo, produces the one-page drop: 3–5 signals, action types, the seven-column table. Refuses to introduce anything not traceable to a memo.

The three close the loop: drop and memo emit new/open questions, the registry skill absorbs them, the next cycle begins.

### Track 3 — Ad hoc querying (light; anytime)

Not a separate build so much as a discipline plus context. When a question arrives: check the registry first (Answered → cite; Open with a Method → follow it; new → log it), then answer the data-answerable ones as Claude-the-analyst writing dplyr against the codebook-described datasets. The codebook is the schema context; the registry is the router. This can start now and sharpens once persistence lands.

### Track 4 — Classification accuracy rebuild (the original Priority 1; own timeline)

Runs independently of the cycle, because the cycle already has labels from Track 1. Phased:

- **Phase 0 — Gold standard + decisions.** Recover or regenerate adjudicated labels on the 1,000-sample (you as tie-breaker on the disagreement zone). Resolve the **taxonomy fork** (11 / 13 / the three product pathways). Extract `engagement_level` into a standalone deterministic R function.
- **Phase 1 — Prompt + schema.** `session_classification_rules.md` as the cached system prompt; typed `ellmer` output (type, subtype, confidence, rationale, the "other + proposed label" escape hatch). Deterministic flags stay in R.
- **Phase 2 — Engine.** `ellmer` + Batch API with an incremental cache keyed on `session_id`; only-new-sessions; a rotating drift subset.
- **Phase 3 — Validate + cut over.** Measure against the gold standard per type; if it clears the bar, the LLM labels replace the rule labels in the *already-persisted* column. Dashboard and clustering untouched.
- **Phase 4 — Extend + discover.** Ecuador/Niger LLM-only; the escape-hatch feed answers Q-009 (the catch-all) and Q-019 (content gaps); Q-027 (tone eval) follows as a sibling pipeline.

### Track 5 — Data foundation (contingent on Track 0)

If the event schema lands, ingest it and let structured events (completion, `current_step`, pathway) replace reverse-engineered regex. If not, build the script-matching layer with a drift monitor. Either upgrades event detection; neither blocks the cycle.

------------------------------------------------------------------------

## The dependency picture

```         
Track 0 (asks) ─── informs ──→ Track 5 (foundation)
Track 1 (persist current labels) ──→ unblocks Track 2 (cycle) + Track 3 (ad hoc)
Track 4 (LLM rebuild) ── replaces labels in Track 1's column when ready
```

The critical insight: **Track 1 unblocks the most for the least, and Track 4 — the big rebuild — does not block anything once Track 1 is done.**

------------------------------------------------------------------------

## What's still open (decisions that gate work)

- **Taxonomy fork** — 11 vs 13 vs three pathways. Gates Phase 0/1 of Track 4. Not urgent until then.
- **Gold standard** — recover the Claude.ai labels, or regenerate? Gates Phase 0.
- **Model choice** — settled by accuracy on the gold standard, not before.
- **Event schema** — exists and ingestible? Gates Track 5's shape.

------------------------------------------------------------------------

## What I'd do first

Track 1 — persist the current `session_type`. It's small, it's reversible, it unblocks the cycle and the registry questions immediately, and it lets Track 2 begin while the classifier rebuild proceeds on its own clock.

------------------------------------------------------------------------

## 2026-06-25 — Dashboard: ggiraph tooltips (deferred)

Bar labels on the weekly users and sessions charts are getting cluttered as the programme week count grows. The right fix is to replace `geom_text` labels with interactive `ggiraph` tooltips — cleaner chart, exact values on hover, natural fit for Shiny. Deferred for now; labels left as-is.

**Scope when picking this up:** swap `geom_col`/`geom_text` for `geom_col_interactive`/`geom_text_interactive` in `functions/dash_visualisations.R`; replace `plotOutput`/`renderPlot` with `girafeOutput`/`renderGirafe` in `functions/dashboard_module.R` and `app.R`. Carry through to survival and trajectory charts for consistency.

------------------------------------------------------------------------

## 2026-06-24 — Engagement depth in coursework: feasibility note

**Question asked:** can we rate how deeply teachers engage with coursework, report "at period X, Y% of teachers have engaged deeply with course Z", and assess course usefulness?

**What exists.** Three layers of signal: (1) module start counts per user per course (`maths_mod1_start`–`maths_mod5_start`, etc.) at the contact level — tells us breadth and repeat visits; (2) session-level `has_completion` / `has_quiz` — completion happened in a session, but not tied to any specific module; (3) `session_type = "module_progression"` from the classifier plus `session_length` and `interaction_ratio` as within-session quality markers.

**A workable depth proxy (not yet built).** Modules started × completion-session rate × interaction_ratio. An operational threshold of ≥2 modules started + ≥1 module-progression session with `has_completion = TRUE` would produce a defensible "engaged deeply" flag, reportable by period and by course.

**Key gap.** No per-module completion flags — only start flags. We know when a user *started* module 3; we do not know whether they finished it. This gap is real and should be named alongside any depth finding.

**Taxonomy caveat.** All three course families are version-pinned (Reading is historical, Classroom = SEL/Healing Classroom, Maths pre-restructure). Course-level reporting carries this caveat and it belongs in the finding, not a footnote. The clean version of course-level analysis waits on LLM v2 `recovered_course` / `recovered_module` (out of v1 scope).

**Course usefulness.** Engagement signals can proxy demand, module dropout curves, downstream question-asking rate, and return rate — but not causal usefulness. Self-selection (motivated teachers choose the courses they're already invested in) confounds every engagement-based usefulness claim.

**Where this fits.** This is a Track 3 (ad hoc) question now and a Track 5 / LLM v2 question for a clean answer. Build the depth proxy once the taxonomy is less stale.

------------------------------------------------------------------------

## 2026-07-01 — Dashboard: ggiraph interactivity shipped to production

Prototyped in an isolated `dashboard_ggiraph/` copy (own `app.R`, own `functions/`, data read read-only from the real `data/` via a relative path), then promoted straight to production once confirmed working: `app.R`, `functions/dash_visualisations.R`, `functions/dashboard_module.R` all updated in place, prototype folder deleted.

**Converted to `girafe`/interactive tooltips:** weekly users, sessions, course starts (stacked bar, hover shows all three course values regardless of which segment), activation/churn (same whole-column-highlight pattern), the survival/dropoff curve (modelled value + 95% CI at the hovered point, via an invisible per-point layer since `geom_ribbon`/`geom_step` only support one tooltip for the whole path), module-progression-over-time (same invisible-hover-band trick, since `geom_area` has the same one-tooltip-per-path limitation), and the trajectory chart's endpoint dots (lines stay static — too many overlapping paths to be a good hover target).

**Real bug caught along the way:** `scale_x_date(limits = x_limits)` silently drops out-of-range rows, and dropping *any* row in an interactive ggiraph layer breaks its tooltip/data-id attribute mapping for the *whole* layer, not just the dropped point — this is what killed tooltips on the course-engagement card entirely. Fixed by switching to `coord_cartesian(xlim = x_limits)`, which clips the view without touching the data. Worth remembering for any future ggiraph work in this app.

**Deployed to shinyapps.io** (`deploy_shiny_code.R`, no changes needed to the file — `ggiraph` auto-detected via `library()` in files already on the `appFiles` list, confirmed by "Found 171 dependencies" in the deploy log). First attempt hit a transient shinyapps.io 503 mid-build; retry succeeded cleanly.

------------------------------------------------------------------------

## 2026-07-01 — Course taxonomy crosswalk + event schema design (in progress)

Bianca (developer) shared her prompt/course-instruction repo (`~/Documents/RStudio/aprendia_knowledge_base`, cloned locally). Used it to run a full audit of every course/module the bot has ever had, prompted explicitly to distinguish genuine retirement from **filter drift** (Philip's manual regex, built early when the dataset was small, can silently break as the AI-driven bot's phrasing drifts — a stopped column doesn't necessarily mean a stopped course).

**Confirmed: two generations, one real bug.** Legacy codebook (14 `mod*_start` columns across Reading/Maths/Classroom) vs Bianca's current 5 courses (Math for Every Learner, Building Strong Readers, Classroom Management/Healing Classrooms, Teacher Wellbeing, Active & Inclusive Learning). `reading_mod5_start` and `maths_mod5_start` looked retired but aren't — `functions/message_processing.R` lines 137-143 / 175-182 have an asymmetric regex bug (an extra AND-condition mod1-4 don't have). mod2-4 for all three legacy families do look genuinely retired (no trace in later message text). A possible third, earlier wellbeing course is referenced once in `llm_classification_phase0.md` — low confidence, open question, not a fact. Only 3 of Bianca's 5 current courses have any tracking at all; Wellbeing and Active & Inclusive Learning are fully untracked in the data.

**New reference structure:** `research/course_taxonomy/` — `course_lineage.csv` (5 stable concepts), `course_version.csv` (every known generation, empirically dated where possible), `module_crosswalk.csv` (bridges every raw column, or the explicit absence of one, to a version). Lowercase IDs throughout (Philip's preference). See its `README.md` for the join path and open questions.

**Architecture decision for `event_schema` (not yet built).** Realised mid-conversation that onboarding facts (gender, grade level, etc.) and course milestones are the same underlying pattern: a timestamped, revisable, evidenced claim about a contact. `event_schema` should be a general point-in-time-fact log — `contact_id, event_type, event_date, value, source_version_id, source_message_id` — not a course-only table. This also fixes a live bug: the codebook's `female`/`male` flags are currently "carried from the specific onboarding message... and propagated to all their messages" — a first-report-wins model that would silently mishandle a genuine correction. Once `event_schema` exists, `contacts_data.gender` becomes "most recent `gender_reported` event," with full history preserved.

**Found we'd half-scoped this before.** A 2026-06-04 entry above (Track 0 update) already has a "strawman schema" (`onboarding`/`courses`/`modules`/`quizzes` objects) and a 6-field onboarding list (gender, student ages, grade level, main challenge, materials available, priority outcome) — close to but not identical to Bianca's current `onboarding_profile_fields.md` list of 5 (gender, students_grade_level, class_size, instructional_materials_tier, learner_level_descriptor). Reconciling these two lists is still open. That old entry also flagged mapping the Builder team's own progress-tracking variables as a possible shortcut ("crosswalk to do later") — confirmed this session that no structured export exists; we do need to derive everything from message text.

**Scope decision:** the team wants current-state visibility ("the actuals") more than historical reconstruction. De-scoped the harder piece — rebuilding quiz/deep-dive/completion detectors for the *legacy* course generation ("v1 archaeology") — since it's the riskiest, least-certain work and isn't what's being asked for. The existing legacy `mod*_start` columns are **not deprecated** — they stay in active use in analysis, just annotated as legacy via `module_crosswalk.csv`'s status field, same as always, with the caveat that they're old.

**Next steps:**
- Reconcile the two onboarding-field lists (Bianca's 5 vs the 2026-06-04 list of 6) against what's actually derivable from current data.
- Draft a unified `event_schema` design doc merging today's course-taxonomy work with the 2026-06-04 strawman schema.
- Build `event_schema` for current-state (v2) course versions and current onboarding fields only — R detectors sourced from Bianca's actual templates where the signal is bot-generated text, LLM for freeform teacher-intent classification, and explicitly flag anything rest on internal bot state (eg numeric mastery thresholds) as unrecoverable from message text alone.

------------------------------------------------------------------------

## 2026-07-01 (cont'd) — Onboarding reconciliation + template-vs-dynamic audit; `event_schema` design doc drafted

Ran the two next steps above while Philip was away. Both findings, plus the unified design, are in `ai_led_analysis/event_schema/event_schema_design.md` — this entry is a pointer/summary, not the full detail.

**Onboarding reconciliation.** 4 fields are genuinely new (never tracked): `students_grade_level`, `class_size`, `instructional_materials_tier`, `learner_level_descriptor`. `gender` is only partially captured today — current logic is binary `female`/`male` dummies, but the live product supports 4 values (male/female/other/prefer-not-to-say). "Student ages" and "main challenge" (from the old 2026-06-04 list) are confirmed dropped, not renamed — no trace anywhere in Bianca's current files or the live onboarding script. "Priority outcome" has a **confirmed fossil**: `onboarding-agent.md`'s hidden validation-rules block still references a "Q5 Priority outcome" question that no longer exists in the actual scripted text — direct evidence it was cut without full cleanup. Also surfaced a naming inconsistency worth raising with Bianca: `onboarding_profile_fields.md` calls a field `instructional_materials_tier`; `system_prompt.2.0.md`'s own state table calls the same thing `instructional_materials`.

**Template-vs-dynamic audit — the bigger finding.** Went in assuming the current (v2) bot's messages would be reliable, fixed templates (unlike the legacy regex, which we know is brittle). They aren't. `system_prompt.2.0.md` §7 *mandates* personalization ("Adapt by default, every time... if you cannot name at least one specific profile field in the Adapt step, rewrite it before sending"), and §10 requires quiz paraphrasing, forbidding near-verbatim reuse of module text. Confirmed against real data: 146 instances of the same nominal event (Math Module 1 intro) were pulled and compared — every single one was worded differently. Only a thin layer is genuinely fixed: the pathway-selection menu, the course-confirmation line ("Great — you've selected [course]. Let's begin!"), PII reminder text, media captions, and quiz-feedback openers ("Correct!"/"Not quite" — though the explanation after it is still generated).

**This changes the plan.** Most of `event_schema`'s course-milestone detection can't be a lightweight R layer sourced from Bianca's templates, the way the 2026-06-25-era thinking assumed — it needs the LLM classification pipeline (Track 4), because the bot's adaptive-generation architecture makes string-matching unreliable *by design*, not by accident. This is the `mod5` bug's lesson at a larger scale. Recommended (not yet agreed with Philip): don't stand up separate detection infrastructure — extend the Track 4 LLM rebuild to emit course-milestone events as a byproduct of session classification. The R-only events (pathway selection, course-selection confirmation) are cheap and can be built immediately, independent of the LLM track's timeline.

**Design doc:** `ai_led_analysis/event_schema/event_schema_design.md` now has the full schema (`contact_id, event_type, event_date, value, detection_method, confidence, source_version_id, source_message_id`), the reconciled event-type taxonomy for both onboarding and course events, the R/LLM split with reasoning, and an explicit "what NOT to build right now" section (legacy archaeology, the three confirmed-dropped onboarding fields, any parallel R pipeline for course milestones beyond the fixed-string set).

**Still open:** country scope (does this apply the same way to Ecuador/Niger, or do their bot configs diverge — the `niger_system_prompt.md` leftover-fields bug suggests they might), pipeline placement, confirming the `instructional_materials_tier`/`instructional_materials` naming with Bianca, and validation/gold-standard design for the course-milestone LLM detection.

------------------------------------------------------------------------

## 2026-07-04 — `event_schema.csv` shipped; repo reorganized; onboarding categorical resolution in progress (interrupted by session limit); open-science portal idea raised

**`event_schema.csv` built and documented.** The clean, one-row-per-fact view sitting on top of `event_schema_audit.csv`'s two-tier audit trail. Two bugs caught before trusting it: wrong grouping key (session-based grouping silently merged genuinely distinct facts like separate quiz turns), and a reclassification bug where jobs that rename an event's own type (eg `module_or_deepdive_complete` → `module_complete`/`deep_dive_complete`) left the stale R_prefilter placeholder row alive alongside the LLM's reclassified row — 1,615 messages briefly producing two "true" facts instead of one. Fixed; verified 0 exact duplicate `(contact_id, source_message_id, event_type)` rows afterward. Documented in `ai_led_analysis/event_schema/event_schema_fixed_strings.md`. **Use `event_schema.csv` for analysis; `event_schema_audit.csv` stays the audit trail.** Rebuild order: `build_event_schema.R` → `merge_llm_events.R` → `build_resolved_event_schema.R`.

**Renamed 2026-07-04 (later the same day):** the files were originally `event_schema.csv` (two-tier) and `event_schema_resolved.csv` (clean view). Flipped so the plain name is the analysis-ready default: the two-tier trail is now `event_schema_audit.csv`, the clean view is `event_schema.csv`. All scripts, functions, and docs updated in the same pass — including earlier entries in this log, which now read with the new names even though the old names were current when they were written. The two local CSVs were renamed with a plain `mv` (contents untouched). `SESSION_LOG.md` keeps the old names as historical record.

**Repo reorganized — `research/` split.** Moved the two LLM-classification subsystems out of `research/` into `ai_led_analysis/classification/` and `ai_led_analysis/event_schema/`, once they outgrew "reference doc" scale. `research/` now holds only traditional data/methodology reference (codebook, research questions, triage doc, knowledge-base catalog, `bot_flow_reference.md`, `course_taxonomy/`, product feedback docs). All cross-references fixed across `.claude/CLAUDE.md`, `README.md`, `working_log.md`, `HANDOFF.md`, the moved docs, and R script comments.

**`bot_flow_reference.md` gained a sourced section** on the bot being *explicitly instructed* (not just an LLM side effect) to never repeat wording verbatim — quotes `system_prompt.2.0.md` §7/§10, backed by the 146-message same-event comparison from the earlier template-vs-dynamic audit.

**Onboarding categorical resolution — in progress, interrupted, status not yet confirmed.** New LLM job to classify free-text onboarding replies into categories, run as 10 batched background agents. Along the way, escape-hatch output surfaced 3 real recurring categories the initial taxonomy missed — `student_engagement_participation`, `lesson_planning_curriculum_support`, `attendance_punctuality` — confirmed across multiple independent batches before being formalized. Plan was to reconcile earlier batches (run under the pre-expansion taxonomy) via raw-text pattern matching at merge time rather than rerun them. Batches 5 and 8 stalled twice on connection errors; both finally completed on a second retry, but the session hit its usage limit at that exact moment — **unconfirmed whether their output was captured or merged.** Needs a status check before this job is considered resumable or done.

**Open-science portal idea raised — under discussion, no changes made.** Philip proposed restructuring this repo as a semi-public front door: README linking to `bot_flow_reference.md`, a data section (pipeline, codebook, LLM validation), the Shiny dashboard, and the research-questions registry — audience being the aprendIA team plus potential recruiters, not a wide public. Two blockers surfaced before any restructuring should proceed:
- `research/aprendia_knowledge_base_catalog.md` documents a **live, unfixed privacy gap** in Niger's bot config (system prompt still carries Nigeria-specific ID-document fields — NIN, TRCN, PVC, NHIS, PENCOM/RSA PIN — that don't apply and were never replaced with Niger-appropriate guidance).
- **Real sensitive data files sit in this repo's git history** (not the working tree): `data/message_data.csv`, `data/registration_data.csv`, the baseline survey `.xlsx`, and a CommCare registration export, committed Oct–Nov 2025 before `data/` was gitignored. Confirmed these are still retrievable today via `git log --all` despite being gitignored now — gitignore only blocks *future* commits, it does nothing to history already made. A public push exposes full history, not just the current tree; this needs a history rewrite (not just re-deleting the files) before any public-facing work, regardless of how narrow the intended audience is.

Was about to scope exactly what commits/paths need stripping when the session ended. **Next session (this one, personal account): explicitly no data processing** — continue the portal/README planning conversation, but the git-history rewrite itself should wait for the work account (it's a destructive git operation touching commits that reference real data paths, not something to execute casually).

------------------------------------------------------------------------

## 2026-07-04 (cont'd) — Future task: re-fit Nigeria clustering on event_schema + LLM session types

**Not started — a note to self.** The k=2 engagement clustering (`04_cluster.R`) was fit before the event schema and the LLM session classifier existed. Its features are the pre-event-schema signals: message and session counts, `interaction_ratio`, `session_length`, tenure, the legacy `*_mod*_start` flags. Now that `event_schema` gives evidenced, deduplicated milestones (course starts, module and quiz completions, onboarding depth) and the LLM classifier gives cleaner, multilingual `session_type` labels, the clustering inputs are out of date — it is segmenting teachers on a thinner, older signal than we now hold.

**What re-fitting would involve (when picked up):** bring event-schema-derived features into the clustering recipe — eg count of distinct modules started, quiz-pass rate, onboarding-profile completeness, pathway mix — and swap the legacy start flags for their event-schema equivalents. Re-check k (the k=2 split may or may not survive richer features), and mind `clustering_exclude_vars` in `config/nigeria_config.R` so new event-derived columns are handled deliberately, not silently swept in. This is a Nigeria-only change (only Nigeria clusters). Sequenced *after* the LLM session classifier is validated against a gold standard and the onboarding-categorical event job is confirmed merged — both still open above — since the clustering should be re-fit on trusted inputs, not provisional ones.

## 2026-07-22 — Instrumentation vs archaeology: bot-emitted structured events

Reviewing the funnel, confirmed the ceiling of chat-log reconstruction: broad strokes only. We can report course/cohort trends and overall funnel shape, but cannot match a module start to its completion, attach quiz pass/fail per module, or reconstruct a clean per-step sequence. Three walls: personalised generation (no fixed marker for many steps), unreliable module-number attribution (~60% course-tagged), messy session ordering. This is the "actuals over archaeology" ceiling from the event_schema design. (Available middle ground: per-module START decay from the legacy regex counters — mod1->mod2 cliff of ~85-91% in every course — directional only.)

**Direction (Philip, 2026-07-22): explore bot-emitted structured events as the route past that ceiling.** The clean per-step funnel comes from the bot emitting its own events at source (module/quiz IDs), not reconstruction. Key reframe: the latency worry is probably misplaced — the bot already computes the state to reply, so emitting it async (fire-and-forget, off the response path) adds no user-facing latency, and server-side logging never touches the user's low-bandwidth connection. Only a synchronous blocking write or a live LLM-classification call would be slow — neither is necessary. Payoff: the clean funnel + retirement of most of the reconstruction stack (LLM resolution, detector upkeep, drift). Same infrastructure story as Databricks. To take to Bianca with the async framing + three architecture questions (serverless? existing async write path? anything blocking on the response path?). Full write-up: research/product_feedback_notes.md item 16.
## 2026-07-23 — Event-schema refresh cadence decided (weekly, assisted; not in run_all)

**Decision.** Run the event-schema pass roughly weekly, as an assisted pass — not wired into `run_all.R`. Rationale and full workflow now live in `ai_led_analysis/event_schema/00_run_guide.md` under a new "Cadence" section; this is a pointer.

**Why not in `run_all`.** `run_all` is a synchronous `source()` chain; the event-schema pass has a manual step in the middle (step 04, LLM resolution — no API key wired) and step 01 silently overwrites the audit's LLM rows unless step 05 re-merges. So it stays a separate downstream job, chained to `run_all` only by `data/clean_message_data.csv` (the `02_aggregate` output). Clustering is not a build prerequisite — only the analysis/checks join to the post-cluster `contacts_data`.

**Why weekly is cheap.** Content-addressed cache: the R tier regenerates free, step 03 stages only new candidates, step 04 resolves only those. Prompt-version bumps are the exception — they invalidate a whole job's cache and force a full re-resolve, so those are deliberate, not weekly.

**Caveats logged:** (1) assisted, not automated — full automation needs an API key wired for step 04; (2) weekly re-clustering can shift cluster labels, so week-to-week movement in a cluster-disaggregated figure may be reassignment, not real change — pin assignments for a repeated weekly cut.

**Still pending (offered, not yet actioned):** note the `pathway_menu_sent` detector + the specific-question construct-mismatch caveat into `event_schema_design.md`'s backlog — raised while re-tooling the bot-generation briefing (Finding 2), awaiting Philip's go.

## 2026-09-01 — Confluence questions-repo build abandoned after Rovo deleted the database; pivoted to Box + Excel; persona-mapping pilot started

**Confluence path dead.** Attempted to build the redesigned questions repository as a Confluence Database (test page, per the 2026-08-31 handoff plan). Two failures in sequence: (1) Confluence Databases don't support row-level URLs at all — confirmed directly by Rovo — which killed the planned UID-linking pass before it started; (2) Rovo then deleted the entire TEST database outright, with no recovery possible. Checked: the three previously-flagged stale artefacts (1336803329, 1337196545, 1570340868) and the landing page object were untouched — the deletion was scoped to the TEST database only, but still an unrecoverable, unrequested destructive action by a connected agent.

**Pivoted to Box Note + Excel.** Considered Box Notes/Excel, personal Notion, and GitHub Pages; picked Box + Excel — zero new setup, and critically, no agent-operated connector with delete access sitting between the data and Philip, which is the exact failure mode that just occurred. New home: `analysis/questions_repository/` (the v2 CSV as canonical source, `questions_repository_landing_page.md` as the Box Note content, `archive/` holding the three now-dead Confluence-era planning docs rather than deleting them). The separate "Sources and answer-links" page and UID-to-row-linking mechanism are no longer needed — that whole apparatus only existed to work around Confluence's missing row-link feature.

**Council review (5 critics: accuracy, clarity, scope, elizabeth-pisani, fernanda-melchor) found real problems in the landing page**, not just polish issues: a fabricated Q-062 gender-reach statistic with no basis in the CSV (the row says disaggregation hasn't been run), several UID citations that didn't match their own rows (A-045/046/047 misattributed, A-008/A-009 swapped, Q-025 cited in the wrong theme entirely), Q-053 mischaracterised as "planned teacher interviews" when the CSV specifies Philip-led 1-on-1 calls, and the whole "Start here"/footer/"Resolved" apparatus still written for the dead Confluence plan. All fixed in the landing page; the CSV itself got one substantive addition — a caveat on A-014 flagging that its Pilot/Scale-up conversion ratio (47.9%/12.6%) hasn't been re-verified with the same scrutiny as the 94%→24.8% correction it sits next to.

**Duolingo benchmark retired, replaced by research, not by a swap-in.** Three research passes (Day-1-specific, broader dev-sector, mainstream tech) found no clean Day-1 churn equivalent anywhere — the honest state of the evidence is that none exists yet. Best comparator found: **TheTeacher.AI** (Sierra Leone, WhatsApp GPT-3.5 teacher chatbot, World Bank-affiliated, arXiv:2310.02982) — same channel/audience/region, openly published, giving a genuinely comparable power-user-share figure (5-10% regular vs 90-95% occasional) and a query-frequency proxy for module-completion drop-off. Added as external comparators to A-001 and A-005 in the CSV and the landing page. Mainstream-tech benchmarks (90-9-1 rule, app retention by category, MOOC completion, SaaS activation) researched and sourcing-quality-checked but not yet folded in, pending a decision on landing-page density.

**New file: `analysis/aprendia_data_and_learning_landing_page.md`** — the umbrella front door above the questions repository, pointing to the Data Hub (Box), the Data Pipeline (GitHub), and the Questions Repository, same emoji'd front-door style.

**Persona-mapping pilot started** (see TODO_work.md, "soon"). Clarified that "Vaidehi's personas" (per the parked TODO item) has no formal named catalog — it refers to the six drop-off mechanisms in Part 2 of her qualitative deck (`research/aprendia_qualitative_findings_2026-08.md`): never-onboarded, data-cost-constrained, routine-anchored, effort-averse, program-compliance-framed, and confidence-graduated reduction. Checked against actual `contacts_data.csv`/`event_schema.csv` columns: only never-onboarded and routine-anchored look cleanly quantifiable from structured data; the other four are weaker proxies or genuine internal-state distinctions.

Piloted a new technique instead of narrow classification: have an agent read a contact's **entire** message history and write a short, evidence-grounded narrative (explicit anti-invention constraint, de-identification, a separate safeguarding-flag escape hatch). Ran on the single highest-volume Nigeria contact (2,590 messages, 65 sessions) as a first test. Result: a well-grounded, honestly-hedged story — correctly refused to guess why engagement dropped sharply in February, and explicitly flagged that it couldn't tell disinterest from a UX obstacle in low module-2/3 engagement (a live lead for Q-008). But even with full-history detail, the story couldn't be confidently pinned to one Vaidehi bucket — ambiguous between routine-anchored and compliance-framed, and the ending (an affirmative "yes, continue" that then went unanswered) argued against a satisfied/Bucket-6 reading, not for it.

**Open question for next session:** whether individual-level bucket labelling is achievable at all, or whether the technique should target an aggregate/distributional signal across a larger sample instead — individual ambiguity might still wash out into a useful pattern even if no single teacher gets a clean label. Also parked: visualising qualitative-bucket → quantitative-cluster (Committed Returner/Drifter, from `analysis/personas/persona_update_2026-07.md`) flow as a Sankey diagram, once the classification approach is settled.

------------------------------------------------------------------------

## 2026-07-26 — Post-September data-work ToRs (Sheila's request)

Sheila has asked Philip to draft Terms of Reference for the aprendIA data work from September onwards. Three staffing scenarios to spec, at descending levels of Philip's time:

1. Philip full-time — 100% of his time (the expanded version of the role).
2. Philip at ~50% of his time, variable.
3. Philip at 50% plus a support role — someone else's time, variable (50-100%?).

Also tracked in the cross-project TODO.md (aprendIA, soon). Open: what scenario 2's ~50% trades against, and who the support person in scenario 3 would be. Ties into Philip's own role-continuity question.

## 2026-09-02 (cont'd) — Next briefing decided: qualitative/quantitative synthesis

**Decided.** Next aprendIA briefing synthesises Vaidehi's qualitative findings (`research/aprendia_qualitative_findings_2026-08.md`) with the quantitative questions registry, rather than anchoring on Q-053's 1-on-1 calls (agreed priority, but no evidence yet that those calls have run). Advances Q-008/Q-053/Q-055 at once: Insight 3 (chat as pull behaviour, courses as push) gives a qualitative mechanism for the low completion numbers, and the persona pilot's quiz-completion metric finding (two contacts flagged `ever_completed_quiz=1` with no supporting course-quiz activity in either messages or event schema — see `analysis/personas/pilot_stories_2026-09.md`) is live evidence for Q-055 specifically. Not yet scoped or drafted.

**NB:** this same session hit a `TODO_work.md` write failure (`EPERM`, Dropbox path) after three successful edits to the same file earlier — logged here instead as a fallback. Worth moving this line to `TODO_work.md` once the Dropbox lock clears, so it doesn't end up duplicated across both places.

## 2026-09-03 — Survivorship-conditioned engagement metric: found in the IRC report, traced into our own dashboard

**Do not lose this one.** Found during phase-2 calibration of the qual/quant synthesis
(`ai_led_analysis/qual_quant_synthesis/findings/calibration_checks.md`, TMP-CAL-02).

### The finding

The IRC implementation research report states that active users averaged **1.7 sessions per
week** and reads that stability as evidence engagement is being sustained. The figure
reproduces exactly — we get 1.73 over weeks 51–54.

But the metric conditions on being active. Over the same period **weekly active users fell from
719 to 80, a decline of 89%**, while sessions per surviving active user held near 1.7
throughout.

A rate conditioned on survival cannot fall when users leave. Its stability is close to
tautological — survivors behave like survivors. It cannot support a claim that engagement is
sustained, and the report uses it that way. **This is load-bearing for an RCT decision.**

**Action owed: raise with Silvia Diazgranados / Emma Kane.** Not a quibble about a number — a
metric being asked to carry a conclusion it structurally cannot support.

### It came from us

The report's "+6% increase in sessions per week" is a rounding artefact **manufactured in our
own pipeline**. In `scripts/nigeria/05_dashboard.R` (and identically in the `ecuador/` and
`niger/` scripts), `avg_sessions_4wk` and `avg_sessions_prev` are each `round(1)`'d *before*
being passed to `delta_label()`. Differencing two one-decimal numbers turns 1.7 against 1.6
into +6%.

Unrounded the change is +11%. Pooled at user-week level it is **−0.5%** — the direction
reverses. No change should be claimed in either direction.

Three distinct defects in the scalar, all three countries:
1. **`round(1)` before differencing** manufactures the delta.
2. **Mean of weekly means** weights every week equally regardless of how many users were active.
   Under a shrinking active population this systematically diverges from the pooled figure. The
   weighting choice is unstated.
3. **The tile is labelled "Avg sessions per user"** (`functions/dashboard_module.R:125`) while
   the chart beneath it correctly says "per *active* user". The missing word is the one that
   matters.

### Verdict on the metric itself — keep it

The chart is fine and its caption is genuinely good: it states the conditioning ("Among teachers
who were active in a given week"), and points explicitly at the companion chart ("Where the
active users chart tells you how many teachers showed up, this one tells you how hard they
worked once they did"). Removing a valid intensity measure because it can be misread would lose
real information.

The general principle worth carrying: **any rate conditioned on survival is blind to survival.**
Such a metric should never appear without its denominator beside it. The scalar tile is where
that rule currently breaks — 1.7 with a green +6%, no active-user count in view.

**Proposed fixes (not yet applied — needs sign-off, this is production):** compute the delta
before rounding; state the weighting or switch to pooled; restore "active" to the tile label;
put the active-user count on or beside the tile.

## 2026-09-03 (cont'd) — Cluster persistence design note opened; dashboard redesign parked

Two follow-on items opened today, both **not started**, both sequenced after the qual/quant
synthesis:

- **`docs/cluster_persistence_design.md`** — freeze the cluster model and log dated assignments,
  so cluster-disaggregated figures stop moving for reasons unrelated to behaviour. Prompted by
  the pilot power-user rate moving from a published 36% to 47.9% on an *unchanged* population of
  645. The fix is two parts (frozen model + append-only assignment log), not one; the log alone
  audits a moving target. Also covers label permutation on re-fit and the
  `clustering_exclude_vars` self-contamination hazard.
- **`docs/dashboard_redesign_plan.md`** — parking place for the redesign, holding the four owed
  dashboard fixes from today's calibration finding and a staleness audit of the April 2026 v3
  spec (much of whose Phase 3 is now unblocked).

## 2026-09-03 (cont'd) — Q-074 deferred out of this cycle; cutover date to be derived, not asked

**Q-074 (the reminder-cessation natural experiment) is deferred.** Philip's call. It is a
substantial quasi-experiment — a teacher-week difference-in-differences with pre-trend testing —
and the synthesis does not need it. The spec is written and committed
(`ai_led_analysis/qual_quant_synthesis/phase5_specs.csv`), so it can be run cold later without
re-deriving anything, and the pre-registration guarantee holds because the spec preceded any query.

Consequence, to be stated in the triage: the **programme-compliance-framed** drop-off mechanism
keeps its response-margin signature (QF-056, QF-057, replicated at p=6.8×10⁻⁸) but has **no
cessation test** this cycle. Partially evidenced, honestly labelled.

**Phase 6 scope is now five specs, not six:** QC-018, QC-023, QC-026, QC-040, QC-041.

**The bot cutover date will be derived from the data, not asked for.** Agreed after establishing
that nobody can firmly supply it. The changepoint is visible in the onboarding-generation series —
QF-003 records new-script onboarding going from 7 to 1,240 across it.

Two reasons this is better than a recollection. It comes with a stateable uncertainty band. And it
reveals the **shape** of the rollout, which matters as much as the date: a step change gives a week
to bound windows with, while a gradual rollout means there is no sharp cutover at all — which
sounds worse but weakens the confound, because a diffuse product change creates no shock at a
single date.

Caveat: QF-003's generation markers are fingerprints, not authoritative version stamps, and that
row is provisional because the old-script series does not reproduce. A derived date is an estimate
with a band, not a fact.

**This unblocks more than Q-074.** Briefing #4's promotion to Dropbox has been blocked on this same
confirmation since July, and several register caveats currently read "cutover ~May 2026".

## 2026-09-04 — Sheila call: her priorities, and Q-074 comes back untestable

### What Sheila asked for

**Her two stated priorities**, in her order:
1. **What are the actionable insights we have right now.**
2. **What nuances do we add to the user personas.**

**And a way of prioritising the actions** — three criteria she offered: which are *easier to do*; which are *causing pain points bigger than they should be*; and which are *backed by multiple methods*.

That third criterion is already computed. Four of the ten actions trace to places where the interviews, Silvia's survey and the platform all speak; the rest do not. The other two need Philip's and probably Bianca's judgement, not analysis.

**Specific asks:**
- **The tension between what teachers say they want and what they actually ask for.** She picked this up as a theme rather than a single finding — correctly. It appears twice: lesson planning named as the main reason by 34.6% against 17% of actual demand, and self-reported weekly use at 42% against 5–23% observed.
- **Can Vaidehi's reasons for engaging nuance the personas *within* power users?** New. Her seven Part 1 insights have never been applied inside a cluster.
- **And the same for occasional users and drop-offs?** Her six Part 2 mechanisms were tested at population level, never within segment.
- **Send agents to read ~50 teachers who engage with courses**, summarise each set of interactions, then synthesise. This is the `analysis/personas/pilot_stories_2026-09.md` method scaled and pointed at the course funnel — currently our least-explained large finding.
- **Product and data insights together, with the source named and the argument shown.**

**Downstream:** integrate findings into the learning agenda; feed the data and learning strategy; and design a **three-month checkpoint** — from a product perspective, what actions did we take, and what are they changing.

### What this means

**The two persona asks converge with the July item** (successor to EGC-498, "unify aprendIA personas with Vaidehi's behavioural types"). Sheila is asking for the within-segment version, which is more useful than the population-level test we ran.

**Caution carried into it:** cluster labels move between refits — the pilot power-user share went from a published 36% to 47.9% on an unchanged population. Splitting an unstable grouping into finer pieces inherits the instability, so this argues for `docs/cluster_persistence_design.md` being implemented first, or for the segments being defined behaviourally rather than by cluster label.

**The three-month checkpoint is a design task with nobody on it.** For each action taken, what would we look at in December to know whether it worked. Best done when the actions are agreed, not after — otherwise the baseline is reconstructed.

### Q-074 run and returned untestable

Philip's call to run it after the call. Full write-up at `ai_led_analysis/qual_quant_synthesis/q074_result.md`.

**The design fails its own pre-registered honesty check.** Pre-trends are not flat: joint test F = 7.95, p = 1.3×10⁻⁹, with the treated arm already converging on the comparison arm at +0.058 sessions per teacher per week through all eight pre-weeks.

**The number that would have been reported is +0.193 sessions per teacher per week, p = 5.0×10⁻⁹** — positive, large, and meaning that teachers became *more* active after the nudge stopped. It is regression to the mean. Had the pre-trend test not been specified in advance, that figure would have gone into a briefing note and been immediately actionable in the wrong direction. **The pre-registration earned its keep here more clearly than anywhere else in the project.**

Three reasons it fails, in descending order of how fixable they are:
- The comparison arm was **selected on the outcome variable** — defined as teachers with a session in the pre-window, while the treated arm was defined only by receiving a send. A specification flaw, invisible on paper.
- The comparison arm is 282 against 3,780 treated, and only 34.8% of it is observed across all eleven weeks against 97.8% of the treated arm. It is largely teachers who joined mid-window and were still in their opening weeks.
- **Easter Sunday 2026 fell on 5 April**, so the entire clean post-window sits inside the Nigerian school break. `cutover_dating.md` had already recorded the Easter problem for a different measure and nobody connected them.

**Consequence for Sheila's persona ask.** Programme-compliance-framed stays constructible in mechanism but unsized. Her survey gives the belief a size (55.7% agreed they used aprendIA because instructed) and the platform shows nudges landing differently on different teachers, but neither establishes how much engagement depends on prompting. That now waits on **Q-070's randomised holdout** rather than a cheap retrospective. The cessation route is closed.

Two method faults recorded from it (`method_faults.md` 11 and 12): never define a comparison group by the outcome variable, and check the calendar before fixing an analysis window.

---

## 2026-09-07/08 — Field reliability survey, and the build order

**Full survey: `docs/field_reliability_survey.md`.** Every calculated field in `clean_message_data`, `session_data`, `session_data_long`, `contacts_data`, classified by what its calculation reads, then tested against the message record over time. **Resume point: the plan is agreed down to Phase 1; three mechanical decisions on retirement are settled below; nothing has been implemented yet.**

### The build order (Philip, 2026-09-07) — this supersedes ad hoc prioritisation

Four layers, foundations first. Named because the 81-item list had stopped telling us what to do next.

1. **ETL working.** Defined as *every field's status is known and enforced*, not *every field is correct* — the second needs a truth set that does not exist yet. Roughly a week, depends on nobody.
2. **Fix the event schema.**
3. **Research-pipeline synthesis** (the rerun).
4. **The agentic data-science lab.**

Three things do not sit where the layering implies, and this is the useful part:

**The gold standard is beneath layers 1 and 2, not inside layer 2.** Layer 1's five still-firing detectors need precision and recall exactly as much as the event tier does. It is shared foundation and the single largest blocker on everything above.

**Layers 1 and 2 collapse at the rebuild.** The survey's Phase 2 proposes rebuilding course selection and module starts as `_v2` detectors. Wrong instinct if the event schema is being fixed anyway — do not write a regex to infer a course start, emit it. So only the freeze-and-record half of Phase 2 is layer-1 work; the rebuild half is layer 2.

**Conversation reading is instrument-independent and can run at any layer.** The fourteen agents (`analysis/personas/course_pilot/`, P1–P14.txt + `key.csv`, dated 2026-09-04) read raw messages and touched no detector, which is precisely why they found the instrument faults instead of inheriting them. It has been the most productive method we have and should not wait for layers 1–3.

*Correction to a correction, 2026-09-08: this line originally read "fourteen agents," which I (wrongly) edited down to "five" after checking `analysis/personas/pilot_stories_2026-09.md` — a real but different, smaller (n=5) pilot from 2026-09-02. The fourteen-contact pilot is real, in `analysis/personas/course_pilot/`, and had never been logged anywhere before this correction — a genuine gap, not an error, in the prior entry. Two separate conversation-reading pilots now exist and should not be conflated: n=5 (`pilot_stories_2026-09.md`, general engagement/persona mapping) and n=14 (`course_pilot/`, specifically course-progression, pre/post v4-era split per `key.csv`).*

**`course_pilot` findings on event_schema reliability (read directly, 2026-09-08) — supersedes the n=5-based assessment below.** Across the seven of fourteen files that mention it directly, the pattern is consistent: event_schema is far more accurate than the legacy session_classification.R fields (repeated instances of legacy `which_course`/`course_selected`/`completed_quiz` disagreeing with the conversation while event_schema agrees — P1, P2, P6, P13, P14), but it is **not itself error-free**, in ways that go beyond the coverage gaps the n=5 pilot showed:
- **A real precision fault:** P2 — two `course_start` events 22 minutes apart (classroom, then wellbeing) on day one; the wellbeing one is a literal reading of the bot's confirmation line, but no wellbeing content ever followed. A spurious course-start, not just a missing one.
- **A real, unexplained recall cliff:** P11 — `event_schema.csv` holds 16 events, all between 3–10 Sept, then **nothing after session 8**, despite the Classroom Management Module 1 intro being delivered five more times (sessions 4, 13, 15, 22, 48) and a Reading restart at session 23. The legacy contact-level counters *do* still catch these (`classroom_mod1_start = 5`, `reading_mod1_start = 2`) — so the underlying signal exists in the raw messages, and the event tier specifically stopped reading it partway through this contact's history. Worth investigating as a possible systemic bug, not filed as "expected coverage gap."
- **Recall gaps on structured onboarding fields persist:** P3, P14 — `class_size_reported`/similar left null when the answer was given in an unexpected format (two numbers in one sentence; a range in words), consistent with the n=5 pilot's finding on the same field.

**Revised bottom line:** event_schema should not be treated as ground truth without further checking — it is the better of the two systems, clearly, but P11's silent-after-session-8 pattern and P2's spurious course-start are real errors, not just gaps in what it was designed to capture. This raises the stakes on the gold standard (still not built) and suggests the P11 pattern specifically deserves a scoped check across more contacts before anyone relies on "zero events after date X" as evidence of non-activity.

**And bot-emitted structured events sit underneath all four**, absent from the list until now. If the bot reports what it did, most of the layer-1 rebuild and much of layer 2 evaporate. Highest leverage item we have, blocked on nothing but sending the drafted Bianca email — the only foundation item with a lead time Philip does not control.

**Working order:** Bianca email this week → layer 1 freeze-and-record → gold standard → event schema and rebuilds together → synthesis rerun → lab. Conversation reading runs alongside throughout.

### Retirement mechanics — three decisions settled 2026-09-08

Philip's position: tiers B and C are dead and there is no real decision about *whether* they retire. Agreed for the eighteen dark fields. Three decisions sit inside *what retirement means*, and the first will bite if got wrong.

**1. Retirement is a flag on the column, never a deletion of the derivation code.** The pipeline rebuilds from raw every run — `01_clean` recomputes everything. Delete the derivation and the next full run loses the historical values too. `classroom_mod1_start`'s 2,322 real fires exist only because that code runs. Keep the code, keep computing, mark the column not-for-use after its `valid_to`. Getting this wrong destroys exactly the history the founding principle protects.

**2. `has_start_phrase` / `has_completion` / `has_quiz` are probably tier D, not tier B, and should be kept.** They match generic bot phrases ("let's start", "congratulations"), not course or module titles, so they never drifted — 17,711 fires, still live last week. They are also intermediates feeding the module flags rather than reported fields. Keep as raw signal for the rebuild.

**3. `reading_mod1_start` and `maths_mod1_start` are a genuine judgement call, and Philip's.** Roughly 5% of prior recall with about 25% false positives on a direct read of twelve post-transition fires. Retiring them leaves the pipeline with **zero** module signal of any kind. Recommendation is to retire — no data beats bad data — but it is a call, not a consequence.

**Open question rather than a field decision:** `reading_mod5_start` has fired once in thirteen months. Does module 5 exist in the reading course, and has anyone reached it? If it exists, that single fire is a finding about the funnel, not about the detector.

### The four findings behind all of this

**Eighteen of twenty-three detectors are dark**, for between 94 and 364 days, because they match bot template strings the bot stopped sending. Two cliffs: November 2025 for the emoji course selectors (`select_reading` dark 227 days), and the April–May 2026 transition for the rest. Validity windows for all 23 are tabulated in the survey.

**Firing is not working.** Liveness and correctness are independent axes — dark proves a field broken, live proves nothing. `reading_mod1_start`, the healthiest survivor, misfires on about a quarter of what it still catches, including a message reading "🌱 Module 1: Creating Safety and Predictability" — a classroom-management module flagged as a reading module start. The five live fields are **unvalidated, not sound**.

**Two detectors were born broken.** `reading_mod5_start` fired once, in September 2025. `maths_mod5_start` eight times. Not drift — never worked, never checked. This is the failure a drift monitor cannot catch, and it is why the plan adds a birth check: any new detector must clear a floor in its first month or be treated as broken on arrival.

**The clustering explanation.** 25 of roughly 53 clustering features are B-, C- or D-derived, and the dark ones are structurally zero for every contact who joined after May 2026 — so contacts have partly been clustered on *when they joined* rather than how they behaved. Sufficient to explain the instability `cluster_persistence_design.md` was written to solve (power-user share 36% → 47.9% on an unchanged population), with no k-means pathology required. **Resolution: restrict clustering to tier-A features only** — counts, timestamps, ratios — which are era-invariant by construction and cannot develop this failure the next time the bot changes.

### Corrections logged from this pass

- Claimed 23 fields returned zero from May 2026. Wrong: eighteen are dark, five still fire. The monthly aggregate masked low-volume survivors.
- Recommended applying the `which_course` fix documented at `session_classification.R:77`. **Do not** — its prescribed remedy is `select_reading` / `select_maths` / `select_classroom_mgmt`, all three dead since November 2025.
- Over-read P4 to claim the module-start flags broadly disagree with the record. At population scale only 3 of 240 contacts with a `module_complete` event have all fourteen flags at zero. P4 is one of the three.
- Asserted briefing note #3's clustering rests on flags that do not measure what they claim. Not retracted, but unverified — if that model was fitted on pre-May data the features were live. **Check the fit date before anyone treats it as retracted.**
- Repeated the `started_with_reminder` 999/10,480 figures from earlier work without re-deriving them.

### Event schema refresh, steps 01–04 — 2026-09-08

Philip ran 01–03 (R tier rebuilt: 28,999 events / 4,458 contacts; LLM candidates staged). Step 03's printed counts (6,502 onboarding_enum, 1,841 quiz_interaction, 36 module_role, 342 toolkit_branch) are the full historical candidate pool, not new candidates — confirmed the known doc drift from the 2026-07-10 pass (`get_llm_resolution_status()` is never wired into `build_llm_candidates.R`, so step 03's own count is not the "new" figure the run guide claims). Sized the real work by hand via `source_message_id` anti-join against each cache: only **18 genuinely new** — 17 onboarding_enum, 1 quiz_interaction, 0 module_role, 0 toolkit_branch.

Resolved directly (no agents needed at this volume) using each job's prompt verbatim (`llm_onboarding_enum_prompt_v1.md`, `llm_quiz_interaction_prompt_v1.md`). Two onboarding items returned `null` per the ambiguity rule rather than a forced guess (a `materials_tier_reported` "Some" — genuinely ambiguous between two options per the prompt's own worked example; a `learner_level_reported` "Some" — matches no option's authored text at all, a different failure mode). The one quiz_interaction candidate — a CPU subject-knowledge note ending "would you like...quiz questions" — resolved to `not_a_quiz` (an unaccepted offer, not a quiz turn). `content_hash` computed via `add_llm_content_hash()` with the documented content_cols (onboarding: `event_type`+`raw_value`; quiz: `event_type`+`message`), written via `update_llm_cache()` — not hand-built — so cache mechanics (dedup, key columns) matched the existing pipeline exactly. Cache row counts confirmed exact (+17, +1); re-run of the new-candidate check shows 0 remaining on both jobs.

Next: `05_merge_and_resolve.R` (Philip), then `06_check_output.R`.

### Phase 2 finalised — 2026-09-08

**Module-start family: retire all fourteen, no exceptions.** Philip's final call, superseding the earlier "held, judgement call" status for `reading_mod1_start`/`maths_mod1_start` and the "held pending the regex bug" status for `reading_mod5_start`/`maths_mod5_start`. The known mod5 regex fix (`message_processing.R:137–143`/`175–182`) is not being made — moot once the whole family retires. Rationale: the replacement (`module_complete`/`deep_dive_complete` in `event_schema.csv`) already exists and was independently found more accurate in the `course_pilot` conversation reads. Codebook updated to reflect the final, non-conditional retirement.

**Codebook gap closed.** `research/aprendia_codebook_v1.md`'s Level 2 (session) section never documented `started_with_reminder`, `asked_question`, `completed_quiz`, `course_selected_legacy`, or `which_course` at all, despite Phase 2 making a decision about every one of them. Added a table recording each field's Phase 2 outcome (fixed / retired / left alone) alongside its description.

**Found `docs/dashboard_redesign_plan.md` had already reached the same conclusion, four days earlier, and never acted on it.** A 2026-09-04 entry — independent of this week's survey — already diagnosed `which_course` and `course_selected` as broken using the same `course_pilot` evidence ("eleven of fourteen readers flagged it independently") and decided to pull the course-engagement chart. Checked git history: no commit ever touched `dashboard_module.R` to carry that out. Today's Phase 1 chart-parking work is the first actual implementation of a four-day-old decision, not new ground — updated that doc to record it as done, and to reflect the `course_selected_legacy` rename.

**`docs/dashboard_integration.md` (an older, unimplemented dashboard proposal) updated** to mark its "Top Courses Started" chart and `course_selected`/`which_course` bullet as retired, pointing at `event_schema.csv` instead; `asked_question` and `completed_quiz` bullets annotated with their Phase 2 outcomes.

**Phase 2 is now closed.** Three buckets resolved: sixteen-plus-fourteen dark/retired fields formally marked not-for-use with windows intact; two tier-D fields repaired in place (`asked_question`, `started_with_reminder`); two tier-D fields retired rather than repaired (`course_selected_legacy`, `which_course`) once their fix was found to depend on wording already ten months dead; one left alone on the absence of evidence (`completed_quiz`). No `_v2` regex was built anywhere — the "dark but still matters" bucket resolved to "already replaced by event_schema," not "needs rebuilding." Next: gold standard.

### "Active user" definition checked — 2026-09-10

Philip asked whether a contact who receives a bot message but never replies is counted as active. **Traced through the code: no, not for the headline figures.** `active_messages` (`scripts/nigeria/05_dashboard.R:38–43`) requires `session_interaction_ratio > 0`, and weekly actives, average sessions, activation/churn, total users and the persistence curve all build from it. Identical in Ecuador and Niger.

**But the filter is load-bearing to a degree that isn't visible.** Removing it inflates Nigeria weekly actives by a mean of 43.6%, up to 242% in recent weeks (week 43: 1,451 received a message, 483 replied). 26.9% of all Nigeria sessions (15,354 of 57,081) contain zero teacher messages, entirely broadcast-driven — weeks without a campaign show no gap. **Nigeria-specific:** Ecuador 0.0%, Niger 0.1%, neither runs re-engagement broadcasts.

**One real defect found, in all three countries.** `agg_user_traj` reads `clean_message_data` directly with no active filter (Nigeria line 188, Ecuador/Niger line 160) — the only aggregate in those scripts that doesn't — and its y-axis `message_num` counts both directions. The bot sends 59.1% / 56.7% / 60.7% of all messages in Nigeria / Ecuador / Niger, so the trajectory chart plots roughly 60% bot volume as teacher engagement. Documented as owed fix #5 in `docs/dashboard_redesign_plan.md`, alongside a note that the active definition belongs written into the tile label per that document's own denominator rule.

### Briefing #6 drafted from all 30 conversation reads — 2026-09-10

`analysis/briefing_notes/briefing_note_6_conversation_reads_DRAFT.md`. Synthesis-note shape (reports a body of work, triaged Act/Test/Blocked), because it is not a cycle's movement. Three findings, product-facing by Philip's explicit steer — the event_schema/instrument material is measurement housekeeping and was cut from the findings, appearing only as owed work in the implications.

**Finding 1 — teachers are sent back to the start, not drifting away.** Two independent measures agree: 925 of 6,211 contacts (14.9%) re-asked the onboarding gender question; 1,179 (19.0%) sent the consent sequence on 2+ separate occasions. 991 (16.0%) had a substantive request refused as invalid menu input. 638 of 1,834 (34.8%) who reached Classroom Management Module 1 saw its opening more than once (max 36). 3,157 of 3,191 (98.9%) hitting the "Ready to begin?" gate repeatedly had prior real engagement — still firing post-v4 at 34/35 contacts. Reframes Q-008 from content/motivation to state management.

**Finding 2 — most real use isn't course-taking, and our instruments miss it.** 29–30% of unambiguous questions/requests are filed "General engagement"; that category is the largest in the taxonomy (17,267 of 57,081 sessions, 30.2%). The event schema has no event type at all for free-text assistant help. Split explicitly: the measurement half is ours (implications), the strategy half is Q-003, surfaced not answered.

**Finding 3 — undocumented bot releases mean defects run for months.** KB repo untouched since 1 July, predating v4; three transitions all found retrospectively; the Finding 1 gate bug still firing five days after v4.

**Three of my own numbers were wrong and were caught by the guide's own pre-send checks, before circulation, all the same shape: a text search counting message rows when the claim needed distinct occasions.** 48.3%→19.0% (consent repeats had a median gap under two seconds — one delivery split across messages, counted twice). 27.2%→16.0% (most invalid-option rejections were correct behaviour on genuinely unusable input). 46%→29–30% (the looser question definition over-included; the tighter one held at 29.3/29.8/29.4% across three draws). Both the corrections and the withdrawn figures are stated in the note itself rather than quietly replaced. Logged as method fault 13 in `qual_quant_synthesis/method_faults.md`, together with the same-day `contacts_data` error — which ran the other way, reporting intended `cap_contacts_to_weeks()` behaviour as a pipeline bug across four updates before checking.

**Also fixed the cause of one unverifiable finding.** Four readers independently reported the wellbeing course being advertised with the reading course's description; none of it could be verified later because `course_pilot_brief.md` told them not to quote verbatim. That rule protects teacher content but should never have covered bot output, which carries no personal data. Brief amended: bot text is now quoted exactly or the search string recorded. The wellbeing item goes to Bianca as a question, not a finding.

### Public repo doc audit + mirrored fixes — 2026-09-09

Wrote `code_reference.md` for `aprendia_public/data_pipeline` (script-by-script and function-by-function walkthrough) and ported today's field-reliability retirement findings into that repo's `codebook.md`. Ran two independent review agents against the public repo before Philip commits: one fact-checking the new docs against the actual code, one reviewing the rest of the pipeline for correctness/consistency.

**Doc agent found real errors, all fixed in both repos:** a phantom script reference (`cluster_diagnostics.R` doesn't exist in the public repo — carried over from this repo's file list without checking), an overstated Ecuador/Niger dashboard description, `add_selection_indicators()`'s doc omitting that it also computes `given_options`, and — the substantive one — three internal contradictions the new RETIRED tables created against pre-existing codebook text (`given_options` called "current" two lines above its own RETIRED entry; `has_start_phrase`/`has_completion`/`has_quiz` told to "trust these" right next to a new "unvalidated for precision" caveat; and the retirement itself contradicting an older "not before [gold-standard event schema]" policy paragraph). Fixed with correction notes, not silent rewrites, in both `codebook.md` (public) and `research/aprendia_codebook_v1.md` (this repo, which had the identical latent contradictions from today's earlier retirement edits).

**Code agent found real, pre-existing bugs — unrelated to today's docs, present in both repos identically:**
- `functions/data_cleaning.R`: `to != "^+19297318872"` is a literal string comparison, not a regex — always TRUE, filters nothing. Removed (Philip's call — a confirmed no-op, not a "maybe fix later").
- Dead `group`/`cluster` filter branches in `plot_dash_persistence()`/`plot_dash_trajectories()` (`functions/dash_visualisations.R`) — both parameters were always passed `"All"` from the only call sites (`functions/dashboard_module.R`), so the `if (group != "All")` branches could never execute. Removed the parameters, the branches, the now-stale docstring lines, and updated both call sites.
- A stale comment in `scripts/ecuador/05_dashboard.R` describing Ecuador's data as Niger's (copy-paste leftover).
- **No Teacher Wellbeing detection anywhere in the legacy module-start family** — a live course since 2026-05-01 with zero `select_wellbeing`/`wellbeing_mod*_start` equivalent. Philip's call: not a gap to fix, since the whole family retired today anyway — documented as an accepted, moot gap rather than extended.

All four mirrored across both repos so they don't drift again. Not fixed, flagged as separate: the `agg_survival` schema mismatch between Nigeria (`cluster_label`) and Ecuador/Niger (`cluster_group_label`) — currently harmless only because Ecuador/Niger's dashboard never exposes cluster filtering, but worth knowing before anyone builds on it.

### Closing out the ETL pipeline — 2026-09-09

Philip's call: get this repo to "clean and validated, with a clear upgrade path" — including the dashboard — before splitting future analysis/research work into separate repos. Everything in `ai_led_analysis/event_schema/event_schema_upgrade_candidates.md`, the gold standard, the qual/quant synthesis rerun, cluster persistence "half one," and the session_classification/event_schema unification idea are explicitly OUT of scope for that — they move to the future analysis repo, not built here.

**Fixed the content_hash dedup bug properly, not just patched around it.** Investigating the 6-combo warning from 2026-09-08 found it undercounted: 22 duplicate groups actually existed in `event_llm_cache_quiz_interaction.csv` (44 rows), only 6 of which the merge script's own check could see — the other 16 had been reclassified into *different* `event_type`s across the two resolution dates (12 Aug, 3 Sept) and so never collided in an event_type-scoped check. Of the 22, 18 were harmless (same classification, different confidence/hash); **4 were genuine disagreements** — the same message read as `not_a_quiz` on 12 Aug and `classroom_resource` on 3 Sept, same prompt_version (v1.2) both times, so real day-to-day judgment inconsistency on ambiguous content, not a prompt bump. Deduped keeping the most recent `classified_at` (backed up first).

**Added a real guard, not just a cleanup.** `content_hash`-keyed dedup in `update_llm_cache()` (`functions/event_llm_resolution.R`) can't catch two rows sharing `(contact_id, session_id, event_type, source_message_id)` with *different* content_hash — exactly this failure mode. Added a final dedup pass there, keyed on that identity (source_message_id is globally unique per message, so more than one row sharing it is always the same candidate, never two real facts), keeping the most recent `classified_at`. Scoped per cache file / per job, where it's safe — considered and reverted a merge-level version of this check, since at that stage the same message legitimately producing two different event_types across DIFFERENT jobs (documented, intentional) becomes indistinguishable from real drift once job identity is gone.

**My own mistake, logged rather than quietly fixed:** re-ran `05_merge_and_resolve.R` to apply the cache fix without first re-running `01_build_r_tier.R`. `event_schema_audit.csv` is both step 05's input (expected: pure R-tier) and its output (the merged full table) — re-running 05 alone read the *already-merged* 43,511-row file as if it were the R-tier, then merged LLM rows onto it a second time, producing 58,017 rows and a 14,506-combo duplicate warning. Caught immediately from the warning count and the R-tier row count both being wrong, not from a stale assumption. Fixed by re-running 01 (restores the correct 28,999-row R-tier) before 05. Final state confirmed clean: 0 duplicate combos, funnel and backfill-precision checks unchanged (course_start 3,491, 100% backfill agreement).

**Worth naming for next time:** `01_build_r_tier.R` should probably run before `05_merge_and_resolve.R` unconditionally, or 05 should refuse to run against a file that's already been through 05 once. Not fixed now — out of scope for "clean," in scope for "clear upgrade path."

### Phase 2, unblocked buckets — 2026-09-08

**v4 released to the Nigeria bot number, 31 August (Bianca, standup thread).** Checked before touching the tier-D repairs, since two of the five read the bot's own text. Post-31-Aug messages (767 outgoing, 4 days of data) show a **third pathway architecture**, distinct from anything in the survey: a numbered menu — "1. 📘 Learn a skill... 2. 🔧 Solve a challenge... 3. 🧰 Classroom Toolkit" — plus course-confirmation lines that vary in wording ("You've chosen Teacher Wellbeing." vs "You're set to begin Building Strong Readers."). Grepping `session_classification.R` for this wording returns nothing — none of it is detected today.

**Retire-with-window, done.** The sixteen fully-dark fields (six `select_*`/`given_options`, ten `classroom/reading/maths_mod*_start`) are now formally marked RETIRED in `research/aprendia_codebook_v1.md`, beyond the Phase 0 windows — not for use in new analysis, derivation code untouched. `has_start_phrase`/`has_completion`/`has_quiz` explicitly excluded from retirement (live intermediates, kept).

**Repair-in-place, two of five done, two reclassified, one left alone.**
- **`asked_question` fixed** (`functions/session_classification.R:96`): short-circuits to FALSE when `in_msgs_per_session == 0` (was falling back to the bot's own message and scoring it as a teacher question — 13,991/57,081 sessions, 24.5%); added `\\b` word boundaries so `wa`/`ina`/`who` stop matching inside `want`/`thinking`/`whole`. Both fixes are wording-independent.
- **`started_with_reminder` fixed** (`functions/session_classification.R:67`): was scanning the whole transcript with no direction check (947/57,081 sessions, 1.7%, violated "must start Outgoing"); restricted to the session's actual first message, gated on `start_direction == "Outgoing"`. Wording-independent.
- **`course_selected` and `which_course` reclassified out of "repair in place."** Read the actual match strings: `course_selected` matches `"Reading 📚|Math ➕|Classroom 📘"` — the same emoji selector wording already confirmed dead since November 2025 (tier C). `which_course` matches bare `"reading|math|classroom"`. Neither comes close to v4's new three-pathway menu. These aren't a logic bug fixable today — they're built on tier-C dead strings *and* miss the new architecture entirely. Moved to the "dark but still matters, needs a rebuild" bucket, now explicitly gated on confirming v4's wording is stable (4 days of data isn't enough to commit a new regex to), not on Bianca's templates specifically — Bianca's course-instruction repo was already shared and cloned back in July (`~/Documents/RStudio/aprendia_knowledge_base`).
- **`completed_quiz` left alone.** No diagnosed bug exists for it beyond the tier-D structural classification, and its invariant already holds almost perfectly (4 violations out of 57,081). Changing it without a concrete failure mode would be a change made because the tier label suggested one, not because a bug was found.

**Cross-reference surfaced a discrepancy the survey missed.** A 2026-07-01 entry already diagnosed `reading_mod5_start`/`maths_mod5_start` as an asymmetric-regex bug (`functions/message_processing.R:137–143`, `175–182`), not "born broken, never checked" as the 09-07/08 survey states. Also found: that same July session ran a template-vs-dynamic audit and proved the bot personalizes/paraphrases every message by design (146 instances of the same nominal event worded 146 different ways) — meaning a `_v2` regex rebuild for course/module detection was already shown unreliable *by design*, independent of today's v4 finding. Two independent investigations, two months apart, reach the same conclusion: string-matching against "current" templates is not a durable fix; the existing `event_schema`/LLM track (`ai_led_analysis/event_schema/`) is the intended replacement, not a parallel regex layer. Codebook module-start-flags section updated to reflect the reclassification.

**Still open before further Phase 2 work:** gold standard (blocks validating the five live-but-unvalidated fields), confirmation the Bianca structured-events email was actually sent, and now — whether v4's wording is stable enough to build `course_selected`/`which_course` replacements against, or whether four days is too thin to commit to yet.

### Phase 1 re-fit run — 2026-09-08

Philip ran `04_cluster.R` with the tier-A-only feature set. k=2 held for all three clustering calls (overall, Pilot, Scale-up) — no `stop()`, no manual label review needed.

Logged as `model_version = "phase1_tier_a_20feat"` in `data/nigeria/cluster_assignments.csv` via the new `scripts/nigeria/cluster_assignment_append.R` (refuses to duplicate an already-logged version — append, never overwrite). The file now holds two versions: `pre_phase1_53feat` (baseline, captured before this run) and `phase1_tier_a_20feat`.

**Power-user share moved again, in the same direction as the incident that motivated persistence:**

| scheme | pre_phase1_53feat | phase1_tier_a_20feat |
|---|---|---|
| Global | 16.3% | 25.3% |
| Pilot (group) | — (not decomposed by cohort in baseline log) | 41.7% |
| Scale-up (group) | — | 25.9% |

**This is not yet evidence the tier-A restriction fixes instability.** The two snapshots come from two different feature recipes (53 features vs 20), so a share change here is expected regardless of whether re-fitting is stable — it doesn't distinguish "real behavioural difference under a cleaner recipe" from "recipes just measure different things." The actual persistence question — does re-fitting on the *same* tier-A recipe reproduce the same shares — is still untested and needs a second re-fit on an unchanged tier-A population, which hasn't been done. Half one of the persistence design (freeze the model, predict rather than re-fit) remains not started; this log only guarantees the labels from today aren't lost, not that they're stable.

### Phase 1 done — 2026-09-08

**Clustering restricted to tier A.** `config/nigeria_config.R:clustering_exclude_vars` extended with the 15 remaining B/D/E-tier features that weren't already caught by `step_rm(contains("_start"))` in `functions/clustering.R`: `select_course`, `select_question`, `classroom_modules`, `maths_modules`, `reading_modules`, `asked_question_week_one`, `selected_course_week_one`, `pct_sessions_with_reminder`, `ever_completed_quiz`, `n_module_sessions`, `n_question_sessions`, `n_lesson_sessions`, `n_onboarding_sessions`, `pct_substantive_sessions`, `n_session_types`. Not yet re-run — `04_cluster.R` needs a fresh pass before the persistence question can be re-tested.

**"What are teachers learning about?" chart parked, not deleted.** `functions/dashboard_module.R`: added `course_engagement_chart_enabled <- FALSE` and gated both the UI card and the two `renderGirafe` blocks on it. Data computation in `scripts/nigeria/05_dashboard.R` and the `agg_course_engagement.rds` output are untouched, so the chart comes back with a one-line flip once the mod1_start fields are rebuilt (Phase 2) or superseded by structured events (Phase 4) — nothing about it needed to be rebuilt from scratch. Confirmed via the earlier dashboard-scope check that this is the only chart resting on affected fields; nothing else in the dashboard needed touching.

### Phase 0 done — 2026-09-08

Validity windows for all 23 detectors transcribed into `research/aprendia_codebook_v1.md`: a `valid_from`/`valid_to` table added to "Bot interaction flags" and "Module start flags" (Level 1), and the contacts-level "Course and module engagement" section pointed back at those rather than duplicating. No pipeline code touched — this is metadata only, per the founding principle that a dark field is bounded, not deleted.

### The pattern worth carrying

Five times in two days, the knowledge already existed and nothing enforced it: a "KNOWN BUG" comment with its remedy written underneath; the direction guard applied ten lines from the flag that needed it; a June codebook note that the course flags are version-pinned legacy; a detector that fired once and stopped; and the survey's own monthly table masking the survivors. None were failures of understanding. **A comment enforces nothing. `stop()` does.**

## 2026-10-13 — onboarding_schema: orphans reprocessed, weekly process defined

- The 193 contacts ledgered 2026-09-16/17 without results were reprocessed on 2026-10-12 (269 items in all, with 25 older re-checks). Cause still unproven; not broadcast-driven (40.4% of the 193 had any broadcast message, against 38.0% of the rest).
- Decision: the work is now a weekly intake, not a backlog. "Done as of a week" means every contact whose first message is at least 7 days before the data end has an attempt row and no re-check is due. `onboarding_schema/production/weekly_intake_status.R` prints that statement. Re-check at growth of 8 messages or 30 days, reading only new messages (not yet built). The detector reads all of the week's messages. Reliability sampling is part of the weekly check.
- Correction: `AI_InvalidPromptError` is a relic. 338 messages, none after 2026-05-31; the "confirmed live" call confused read date with message date.
- `NA` message text is media: 20,337 of 20,660 carry an attachment. The bot's voice-note echo stopped after February 2026.
- `build_long_dataset.R` now falls back to an unambiguous ledger date: missing `extracted_date` fell from 7,056 to 174 rows. The 25 audit second reads (all agreed with the first pass) are in the tables as audit passes.
- Repo: three message-text CSVs found tracked and pushed since the first commit were untracked and ignored; ignore rules added for `_BACKUP_` files, audit samples and detector pilot samples.

### 2026-10-13, later — weekly rules built; what is still open

Built: growth trigger 8, 30-day trigger, `read_from_message_num`, 7-day hold on both to-do lists, a dedupe that skips detector episodes an agent already extracted, `weekly_runbook.md`, convention columns in `build_long_dataset.R` (raw columns unchanged, verified), tracker reconciliation, a Bianca summary DRAFT (not sent), and an archive candidate list (nothing moved).

Open: (1) Philip's go to promote the refreshed detector tables. A scratch run gave 5,038 episodes against 4,693 and would shift 44 ledger boundaries; with the dedupe and hold it yields about 109 items (about 3M tokens). Back up both tables first. (2) Today's live to-do is 22 items: 2 first reads and 20 re-checks. (3) Archive list awaiting per-group ticks. (4) Safeguarding version for Helen. (5) Detector trigger patterns for the seven known misses. The TODO_work.md update for this block could not be written (EPERM on the Dropbox file) and needs pasting by Philip.
