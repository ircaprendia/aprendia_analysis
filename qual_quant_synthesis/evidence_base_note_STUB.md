# The state of the evidence base — stub

*3 September 2026. **A stub, not the document.** It records what belongs here rather than in briefing note #5, so the routing is checkable rather than asserted.*

**Audience: Philip and Sheila.** Not the product team, and not Jo.

**Why separate.** Today's work produced a great deal about instruments and comparatively less about teachers — eight logged defects, 79 of 101 inherited analyses without a surviving script, two published findings withdrawn. Folded into the synthesis, that material would swamp it and make it unusable for a UX designer. Left out entirely, it would be lost. Methodology §12a routes it here deliberately.

**If a reader thinks briefing note #5 has omitted something uncomfortable, this is where it went.**

---

## What this document will cover

### Instrument defects found 2026-09-03

Full detail in `ai_led_analysis/event_schema/event_schema_validation_results.md` and `methodology.md` §9.

- **RM-2** — `started_with_reminder` over-captures 999 sessions and misses 10,480. Any reminder figure built on it understates volume by two thirds and overstates response.
- **QI-2** — `ever_completed_quiz` conflates in-course completion with any quiz-shaped exchange, including teachers self-marking pasted-in exam questions.
- **OB-1 / OB-2** — `some_teaching_aids` under-counted; 303 rows (1.1%) carry an event type and contact but no session, message or value.
- **ST-1** — the session timeout moved from 10 to 90 minutes, so session-grain history is not comparable and must be re-baselined.
- **CH-2** — the `churned` flag fires only where a gap is followed by a return, so permanent leavers are censored. **Every retention figure built on it flatters retention.**
- **CF-1 / CS-1** — a fifth course with zero starters and 19 quiz interactions; `course_selected` and `which_course` irreconcilable.
- **SI-1** — `session_id` is a per-contact ordinal, not a key. Joins on it alone explode silently.
- **SC-1** — the classifier leaves 79.4% of sessions with a blank subtype.

### The corpus reproducibility problem

79 of 101 inherited analyses have no surviving script. `briefing_note_2.R` contains a live bug and cannot have produced its published numbers. Briefing #1's regression reproduces under no available specification, and an intercept of 1.2e134 indicates near-separation rather than an estimate. Cluster-disaggregated figures are stated against a label set that no longer exists — the pilot power-user share moved from a published 36% to 47.9% on an unchanged population of 645.

Contact-grain and message-grain figures reproduce cleanly, often exactly. Session-grain broke for a knowable reason (ST-1) and cluster-disaggregated broke for a different one.

### Two published findings withdrawn

A reminder weekday effect of 11.8 points, produced entirely by 999 user-started sessions responding at 100% by construction; on the genuine campaign the spread is 2.8 points at p=0.56. And a 24.2% pooled reminder response rate, an artefact of the same contamination.

### The survivorship metric, and why it matters beyond us

The implementation research reports 1.7 sessions per active user per week and reads its stability as engagement being sustained. The figure reproduces. But weekly active users fell from 719 to 80 over the same window — a decline of 89% — and **a rate conditioned on survival cannot fall when users leave.** Its stability is close to tautological.

The "+6% increase" alongside it is a rounding artefact **manufactured in our own pipeline**: `avg_sessions_4wk` and `avg_sessions_prev` are each rounded to one decimal before differencing. Unrounded the change is +11%; pooled at user-week level it is −0.5%, reversing direction.

**This is load-bearing for an RCT decision and needs raising with Silvia Diazgranados and Emma Kane.**

### Questions for the implementation research team

- The cohort definition contradicts the training figure: participants are defined as educators **who received aprendIA training**, yet only 57% report having received it. The cohort definition is what makes the survey, observations and qualitative component one sample.
- The student battery has a floor effect — 42.0% score zero on EGRA, 97.7% on reading comprehension — so it cannot rank the bottom four-tenths, which is where an effect would need detecting.
- Several SEL scales are weak: aggression α = .46, conflict-resolution disengagement α = .49, hostile attribution α = .54.

### What the method itself got wrong

The verdict taxonomy has four faults, found independently by all three phase-7 raters. No label for "explanandum confirmed, no signature available", which is the modal case. `partial` doing four distinct jobs across 36 of 60 claims. `untestable` collapsing the blocked-versus-discard distinction. And evidentiary class invisible in the verdict, so a bespoke generation-bound refutation reads identically to one on blind evidence.

Fleiss' κ = 0.903 across three passes, which **must not be reported as inter-rater reliability** — three instances of one model are correlated by construction, and the prompt carried seven explicit decision rules, which raises agreement mechanically.

Two post-freeze revisions, R-001 and R-002, both logged.

---

## Status

Not written. Sequenced after briefing note #5 and the full synthesis paper. The material is fully recorded across `methodology.md` §9, `event_schema_validation_results.md`, `phase7_agreement.md`, `phase4_6_notes.md`, `source_currency.md` and `cutover_dating.md` — this document assembles it for one audience, it does not discover anything new.
