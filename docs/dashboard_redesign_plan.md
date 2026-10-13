# Dashboard redesign — plan of record

*Opened 2026-09-03. **Status: parked.** Deliberately not started — the qual/quant synthesis has priority. This file exists so the thinking has somewhere to accumulate, and so the fixes found along the way are not lost.*

**Nothing here is a design yet.** This is a parking place holding three things: what already exists, what has changed since the last spec, and what is owed. The redesign itself is to be thought through, not drafted in advance.

---

## Where the prior thinking lives

**`Claude/irc_aprendia_processes/dashboard/aprendia_dashboard_v3_spec.md`** (Dropbox, 221 lines, April 2026, "Draft for review"). Written against Sheila's stated requirements. Contains the audience tiers, the "factsheet, not a portal" UX principle, filter design, a phased build (1–3), an explicit out-of-scope list, and open questions. Substantial and still worth reading.

Two problems with it. It sits in the frozen-deliverables folder, where a living plan should not be; and it is four months old, written when several of its own dependencies were hypothetical.

**Decision: this repo file supersedes the April spec as the plan of record.** The Dropbox spec stays where it is as a historical artefact rather than being moved — it records what was thought in April, which is worth preserving as written.

**`docs/dashboard_integration.md`** (46 lines) holds session-classification chart sketches. Note its code references `classified_full`, the variable name carrying the known bug in `analysis/briefing_notes/briefing_note_2.R`, so it should be treated as stale until checked. Fold or retire it as part of the redesign.

## What has changed since April 2026

The April spec's phasing assumed dependencies that have since landed. Its Phase 3 — the block gated on "requires Claude Code" — is largely unblocked.

- **The event schema shipped** (July 2026; rebuilt 2026-09-03 at 28,460 events / 4,454 contacts across 21 event types). Content consumption and the course funnel — Phase 3 items 11 and 9 — now have a data source.
- **LLM session classification exists**, with a rules doc, schema, prompt and rerun policy. Demand signals (item 10) has a source.
- **ggiraph interactivity shipped to production** (July 2026), which the April spec listed as future.
- **Ecuador and Niger pipelines are complete.** The multi-instance view (item 12) is a presentation question now, not a data one.
- **Cluster/persona work has moved on** — the two-cluster model, the July persona update, and the September persona-mapping pilot all postdate the spec.
- **Known instrument defects are now documented** (`ai_led_analysis/event_schema/event_schema_validation_results.md`, 2026-09-03: OB-1, OB-2, QI-2, LC-1, CF-1). Any redesign surfacing quiz or materials-tier figures inherits these.

The April spec's open questions should be re-read against all of this before any of them are treated as still open.

## Owed fixes — carried from 2026-09-03, deferred by decision

Found during the qual/quant synthesis calibration pass. Full detail in `working_log.md`, entry 2026-09-03. **Deferred until the synthesis is finished — Philip's call, not an oversight.**

All three country dashboards (`scripts/nigeria/05_dashboard.R`, and identically `ecuador/`, `niger/`):

1. **The sessions-per-week delta is manufactured by rounding.** `avg_sessions_4wk` and `avg_sessions_prev` are each `round(1)`'d before `delta_label()` sees them, so 1.7 against 1.6 renders as +6%. Unrounded the change is +11%; pooled at user-week level it is −0.5%. The direction reverses. Compute the delta before rounding, or drop it.
2. **The weighting is a mean of weekly means**, giving each week equal weight regardless of how many users were active. Under a shrinking active population this diverges systematically from the pooled figure. State the choice or switch to pooled.
3. **The scalar tile is labelled "Avg sessions per user"** (`functions/dashboard_module.R:125`) while the chart beneath correctly says "per *active* user". Restore the missing word.
4. **The tile carries no denominator.** It reads 1.7 with a green delta while weekly active users fell 719 → 80 (−89%) over the same period.

The chart itself is sound and its caption is good — it states the conditioning and points at the companion chart. The defect is in the tile, not the visualisation.

### 5. The trajectory chart is unfiltered and its y-axis is mostly the bot — added 2026-09-10

**Parked and contested, 2026-09-11 (Philip).** "If it's an error — and I'm not convinced — it's been present for ever." Recorded as a disagreement rather than a finding, because the two halves of the claim have different standing. That `agg_user_traj` reads `clean_message_data` directly while every other aggregate builds from `active_messages` is verifiable in the code. That `message_num` counts both directions rests on my reading of `add_message_sequencing()`, which I asserted without checking, and whether that makes the chart *wrong* depends on what its axis actually claims — a labelling question I did not examine. Do not act on this until both parts are verified.

Two faults in one panel, found while checking whether "active user" counts a contact who received a message and never replied. It does not, for the headline figures — but this chart is the exception.

**It has no active filter.** `agg_user_traj` reads `clean_message_data` directly (`nigeria/05_dashboard.R:188`, and identically `ecuador/`, `niger/` at line 160), unlike every other aggregate in those scripts, which build from `active_messages` (session must contain at least one teacher message) or `active_sessions` (`in_msgs_per_session > 0`).

**And `message_num` counts both directions.** It is the running per-contact message counter from `add_message_sequencing()`, which does not distinguish sender. The bot sends **59.1% of all Nigeria messages, 56.7% in Ecuador, 60.7% in Niger**, so the y-axis labelled as a teacher's trajectory is roughly 60% bot volume in every country. A contact who received many broadcasts and replied twice climbs the chart.

**Fix:** build `agg_user_traj` from `active_messages`, and count only `direction == "Incoming"` for the trajectory measure — or relabel the axis to say what it currently is, which is total messages exchanged.

### How much the active filter is doing, and why the definition belongs on the tile

Same investigation, worth recording because the magnitude is not obvious and the definition currently lives only in code.

`active_messages` requires at least one teacher message in the session. Removing that filter would inflate Nigeria's weekly active users by a mean of **43.6%** and up to **242%** in recent weeks — 1,451 contacts received a message in implementation week 43 against 483 who replied. **26.9% of all Nigeria sessions (15,354 of 57,081) contain no teacher message at all.** Weeks showing no inflation are the ones with no broadcast; the entire gap is campaign-driven.

**This is Nigeria-specific.** Ecuador has 0.0% zero-reply sessions and Niger 0.1%, because neither runs broadcast re-engagement. So the filter matters enormously for Nigeria and not at all for the other two — which is itself a reason the definition should be visible rather than assumed uniform.

Per the denominator rule already stated in this document, the tile should carry its own definition — *active = replied at least once that week* — rather than leaving a figure that changes threefold depending on a choice made in line 42 of a script.

## A design principle this episode produced

**Any rate conditioned on survival is blind to survival, and must never appear without its denominator.**

Sessions per *active* user cannot fall when users leave, because leaving removes them from the denominator. Its stability is close to tautological. The IRC implementation research report read exactly this stability as evidence that engagement was being sustained, while weekly active users fell 89% over the same window.

For the redesign this implies a standing rule rather than a one-off correction: **every conditioned rate on the dashboard is paired with its base count in the same visual unit.** Worth auditing the existing tiles for others of the same shape — activation and survival metrics are the obvious candidates.

## Open questions to carry in

Not answered here. Listed so they are not rediscovered.

- Who is the dashboard actually for now? The April spec tiers audiences from the Nigeria team through to donors. That has probably shifted, and the answer drives nearly everything else.
- Does the "factsheet, not a portal" principle still hold, given how much more data exists?
- What is the relationship between the dashboard and the briefing-note cycle? They currently overlap without a stated division of labour.
- Which of the April spec's "permanently out of scope" items are still out?
- Does the dashboard show known-defective figures with caveats, hide them, or omit the metric?

## When this unparks

After the qual/quant synthesis. The synthesis will have produced a refreshed findings register covering much of what the dashboard reports, which is a better starting point for a redesign than the current live numbers — it will say which figures survived a refresh and which did not.

---

## Immediate: remove the "What are teachers learning about?" section

**Decision 2026-09-04 (Philip). Not deferred with the rest — take it out now.**

The section shows module-1 starts, module progression, and sessions by topic per week. **It is built on fields the conversation pilot has now shown to be wrong**, not merely stale:

- **`which_course` is unusable.** 5,869 of 33,827 sessions (17.4%) record a course where the teacher sent no message at all — it appears to keyword-match the bot's own text. Eleven of fourteen readers flagged it independently, and three separately reported it naming "Reading" for sessions that were entirely Classroom Management.
- **Module-progression flags disagree with the record.** Several teachers show `select_course` and all fourteen module-start flags at zero despite demonstrably completing a module and its quiz.
- **`course_selected` fires inconsistently** against the event tier. Renamed `course_selected_legacy` 2026-09-08 (`functions/session_classification.R`) to disambiguate from the clean, more reliable `course_selected`/`course_start` events in `event_schema.csv` — same failure this line already describes, now with a name that won't collide with its replacement.

So the chart displays a topic mix that is substantially wrong, to an audience with no way to know. Removing it is not a design decision; it is withdrawing a broken measure.

**Implemented 2026-09-08**, four days after this decision was written down — `functions/dashboard_module.R`: `course_engagement_chart_enabled <- FALSE` gates both panels off; the underlying data computation in `scripts/nigeria/05_dashboard.R` is untouched, so it comes back with a one-line flip if a sound replacement is ever built. Independently arrived at via the field reliability survey (`docs/field_reliability_survey.md`) before this document was found — same conclusion, same chart, two routes.

**Replace with nothing for now, and let the gap stand.** Only `which_course` ever answered the topic question. The temptation is to fill the slot with the event-tier funnel — that data is sound and available — but the funnel answers "are teachers progressing", which is a different question. Putting it under the old heading would quietly redefine what the section claims to show, which is how the survivorship problem happened in the first place.

**Correction to an earlier line here (2026-09-04).** I first wrote that the replacement waits on CF-1, CS-1 and WC-1. It does not. The funnel signals — the pre-quiz cliff at 85% of starters, the completion shape of 122 module completions against 4 course completions — come from the **event tier**, not the session flags. The replacement chart is designable now. Only the topic question is blocked.

**The intended eventual answer is a ranking of classified session types** (Philip, 2026-09-04). It is the only thing in the pipeline that reads what teachers actually asked about, rather than keyword-matching the bot's own text — which is precisely the fault that broke `which_course`. It is not ready: the classifier's 55.3% figure is agreement with a second LLM pass, not accuracy, and no labelled truth set exists to convert one into the other. That makes the event_schema gold standard — already on the list as the keystone item — the thing this waits on.

## A reference worth borrowing from

A retention panel shared 2026-08-29 (six tiles, by signup cohort) does three things this dashboard does not:

- **Every figure carries its target beside it** — 21% against a target of 25–35%, so a reader can tell instantly whether a number is good. Ours require prior knowledge to interpret.
- **Every figure defines itself** — "active any day 2–7", "active any day 22–28". That is denominator discipline made visible, and it is exactly what let three different rates sit in one sentence under the word "converging" in briefing note #5's first draft.
- **It is cohort-based rather than point-in-time.** A signup-cohort retention figure *can* fall when users leave. Sessions-per-active-user cannot, which is the survivorship fault documented in `working_log.md` (2026-09-03) and now sitting in an IRC report.

If the redesign takes one thing from it, take the cohort framing. It structurally prevents the fault we have already shipped once.

**Decision 2026-09-04: build cards in this shape, alongside removing the learning section.** The reference image is at the repo root, `WhatsApp Image 2026-08-29 at 12.55.30.jpeg`. Three properties are non-negotiable if we copy it: a target beside every figure, a denominator written into the label itself rather than the caption, and a cohort rather than a point-in-time base.

The card set is not designed here — that is the redesign's job. What is settled is the form. Candidates worth considering are the ones the reference makes easy to state honestly: share of registered teachers active in their first week, share reaching a first course start, share reaching a first quiz, and month-one active base. Each of those can fall when teachers leave, which is the property the current sessions-per-active-user tile lacks.

Targets are the open question, and they are not ours to invent. Every figure on the reference carries one, and a card without a target is a number the reader still cannot judge. Where no target exists, say so on the card rather than omitting the line.

## Design option: three box rows, onboarding included — 2026-09-15

**Not a decision.** A concrete option, sized against the code that exists today, so the redesign's "card set" question has a starting shape rather than a blank page.

**The shape is three rows, not one.** Top-line scalars (what exists now, `functions/dashboard_module.R:119-143`), a usage/retention row in the reference's cohort shape, and a new onboarding row. Each row is its own `layout_columns()` call, so widths can differ row to row without disturbing the others.

**Row 1 — top-line.** Three boxes ship today at `col_widths = c(4,4,4)`: total users, avg active users past 4 weeks, avg sessions past 4 weeks. A fourth slot has been floated (new users past week) but not filled. Recommend an activation rate — share of newly-registered contacts who ever cross into active — as the fourth box, because it is the one figure in the row that can fall when teachers leave; the other three are headcounts or a survivorship-blind average (the fault this document already names at line 69). It needs a target, which per the rule above must either be sourced or the card must say none exists yet.

**Row 2 — usage/retention.** Day 1 users and days 2–7 users, matching the reference panel's cohort framing. A third candidate — share reaching a first course start — is on the redesign's own candidate list (line 123) but should **not** ship yet: it depends on the same fields already switched off at line 103 (`course_engagement_chart_enabled <- FALSE`) for documented unreliability (`which_course` mismatching on 17.4% of sessions). Putting that number on a headline box while its chart is disabled for known defects would repeat the survivorship mistake this document exists to prevent. Leave the slot open until the field-reliability fix lands.

**Row 3 — onboarding, contact-level completion funnel.** Three boxes are fully specified now, from `onboarding_schema/production/onboarding_attempts.csv`:

- Onboarded successfully — 37.2% (n=339, ±5.1pts at 95% CI)
- Started, didn't complete — 23%
- Never started — 40%

No target exists for any of the three; the card should say so explicitly rather than carry a comparator, per the rule at line 125.

A fourth box: within "started, didn't complete," the share where `possible_bot_bug` is non-blank on at least one of the contact's episodes — a bot-caused-vs-teacher-disengaged split, buildable now from the same long table with no new extraction work. This is a floor, not a causal claim: a bug can be present without being the reason the teacher stopped, so the label should read "at least X% involved a documented bot bug," not "X% caused by the bot."

**Below row 3, a breakdown chart.** The zero-match extraction already classifies why onboarding never happened or stalled — `consent_gate_bypassed`, `too_few_messages`, `bypassed_via_adhoc_qa`, `stalled_at_consent`, `used_confound_feature`, `went_straight_to_course` — plus the bot-bug flag as a cross-cut. A ranked or stacked bar under the row-3 boxes extends the pattern every other row already uses (each scalar row here sits above a full-width chart card explaining it), rather than introducing a new convention.

**Open before this can be built:** the row 1 and row 2 targets (not ours to invent, per line 125); whether 3-wide or 4-wide is the house convention going forward, since today's shipped row is 3-wide and this option assumes a 4th slot in two of the three rows; and the row 2 course-start box, gated on the same fix `course_engagement_chart_enabled` is waiting on.

## Parked: text treatment and colour, from a BBVA Instagram reference (2026-09-15)

Philip shared a BBVA Mexico ad (`Screenshot 2026-09-15 at 20.29.33.png`, repo root) with a two-tier text pattern: a small pill-boxed lead-in phrase above a large, bold, unboxed headline in the same brand colour. Different from the current flat `value_box()` title/value pairing in `functions/dashboard_module.R` — worth trying for the onboarding row (small chip "Of teachers who started onboarding," large bold "37% completed it").

Also raised: applying Wada-dictionary (Sanzo Wada, *A Dictionary of Color Combinations*) greens alongside aprendIA's existing brand greens (`#3CC98A`, `#0D2B1C` in `dashboard_module.R`). Philip referenced a prior conversation picking specific Wada greens near the aprendIA palette — not found in this session or its saved memory, so nothing carried forward from it. Not decided: which Wada greens, or whether they replace or supplement the existing two hex values.

Not designed, not built — parked for whenever the row-3 onboarding boxes actually get built.

## Design option: journey Sankey/alluvial (All → onboarding → engagement → churn) — 2026-09-22

**Not a decision.** Raised as an idea for the dashboard; recorded here before any implementation, because the idea has a real tension worth surfacing before it gets built rather than after.

**The dataviz skill's own chart-selection guide doesn't cover this form at all** — checked its "job → type" table and its anti-patterns file directly; Sankey/alluvial diagrams aren't mentioned anywhere in either. Not banned, just outside that system's vocabulary. So the reasoning below is first-principles, not a skill lookup, and should be treated with correspondingly more scepticism.

**The core problem: a literal `All → Onboarding → Engagement → Churn` Sankey draws the exact picture the briefing note is trying to correct.** Tonight's 400-item onboarding_schema batch (and batch 17 before it) found the dominant pattern is teachers being **sent back to onboarding's start repeatedly** (roughly 1 in 6 to 1 in 5 of all Nigeria contacts, per the batch data), and that a large share of real usage **bypasses onboarding entirely** into ad hoc, on-demand engagement (`bypassed_via_adhoc_qa`, already a named category in `row3_breakdown`). A strict left-to-right, four-stage Sankey is a directed acyclic graph by construction — it cannot show a contact going back to an earlier stage, and it visually implies onboarding is a gate everyone passes through once before engagement, which the data says is false for a meaningful share of contacts. Building the "clean funnel" chart is the same mistake the briefing note's whole argument is about.

**If this is still worth building, three things have to be true of it, not skipped:**
1. **Bypass has to be a real path, not an edge case.** At minimum a node for "engaged without completing onboarding" fed directly from "All," not routed through an "onboarding" node it never touched.
2. **The reset pattern needs its own visible category, not a hidden loop.** Sankeys can't draw a cycle honestly. The options are: (a) a distinct outcome category — "completed, but reset ≥1×" — sitting where "completed" would otherwise be, so the reset rate is visible as a share, not folded into a green "completed" number that hides it; or (b) skip the Sankey for this specific finding and let the briefing note's prose carry it, since a rate ("1 in 6 to 1 in 5") may just be a more honest form than a flow diagram for something that isn't really a flow.
3. **Population consistency across stages.** The onboarding outcome (Row 3) comes from `onboarding_schema`'s audit, which is a **partial, ongoing backlog** — not every contact has been read yet. Engagement and churn (Rows 1–2) come from the full message-level population, which covers everyone. Wiring both into one flow diagram risks exactly the class of bug this session already caught twice tonight (audit-pass rows and stale-extraction duplicates silently distorting a headline number) — a contact who simply hasn't been read yet would be indistinguishable from one who was read and found to have never started. Either scope the whole chart to the audited subset only (smaller, honest N, stated as such) or add an explicit "not yet audited" node rather than letting it default into "never started."

**Implementation, if it proceeds:** the dashboard is 100% `ggiraph`/`girafe()` today (`functions/dash_visualisations.R`, `dashboard_v2/app.R`). `{ggalluvial}` stays inside that convention (it's a `ggplot2` extension — `geom_alluvium`/`geom_flow`), at the cost of hand-building hover tooltips since `ggiraph` has no native alluvial-interactive geom. `{networkD3}`'s `sankeyNetwork()` gives native hover/highlight for free but is a second, D3-based interaction paradigm sitting next to `girafe()`'s SVG one — a real consistency cost the redesign has otherwise avoided (one interactivity library, one palette convention). Recommend `{ggalluvial}` if this goes ahead, on consistency grounds, not because the hover experience will be as good out of the box. Colour should reuse the existing categorical assignments already validated for this dashboard (Sanzo Wada combination 281, already keyed to cluster and funnel meaning elsewhere) rather than a new hue set, per the dataviz skill's "never generate a new hue" rule.

**Recommendation, stated plainly:** the honest version of this chart is buildable, but it's a genuinely different chart from "All → Onboarding → Engagement → Churn" — more nodes, an explicit reset category, an explicit bypass path, and a stated population boundary. Worth asking whether the branching, partially-already-built pieces (the Row 3 waterfall, the reset rate as a stat, the bypass category already in `row3_breakdown`) tell the same story more legibly than one combined flow diagram would, before committing to build it.
