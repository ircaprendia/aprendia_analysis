# Phases 4–6 — analytical notes

*2026-09-03. The report-level observations from matching, speccing and testing. Row-level data lives in `phase4_matches.csv`, `phase5_specs.csv` and `phase6_results.csv`; this file holds the findings about the evidence base as a whole, which those CSVs cannot carry.*

---

## Phase 4 — matching

**42 of 60 claims have usable evidence; 18 do not.** Sixteen recorded `unmatched` with a phase-5 seed note, two (QC-040, QC-041) `blocked` only. Three structural causes account for nearly all of it: offline behaviour a WhatsApp log cannot see (textbooks, head teachers, peer sharing); internal states with no separable trace (most of Insight 2, Insight 4's mental models); and the absence of a school/LGA/state identifier, which sinks QC-028 outright.

### The central limitation of the whole synthesis

**Of 30 matched mechanism claims, 29 carry an `explanandum` match and only 12 carry a `signature` match.**

We can nearly always establish that the phenomenon a mechanism describes actually occurs. We can rarely establish which mechanism produced it. **That gap is the ceiling on this synthesis** and should be stated plainly in the briefing note rather than left for a reader to infer. QC-049 is the only mechanism claim matched on signature alone.

### Equifinality, demonstrated rather than asserted

QF-030 and QF-022 recur across six claims (QC-035, QC-037, QC-038, QC-049, QC-051, QC-052) because **never-onboarded and effort-averse predict the same observable at this resolution.** The matching cannot separate them. §8a warned of this in the abstract; phase 4 shows it happening.

### Findings carrying too many claims

**QF-051 appears against 12 claims.** It is the full session-type distribution with cluster, cohort and tenure cross-tabs — general enough to bear on almost anything. **Treat it as scene-setting, not as twelve confirmations.** QF-040 (8), QF-052 (7), QF-005 (6) and QF-030 (6) follow.

### Persona candidates — the strongest result for the §3 persona thread

**Never-onboarded is the best-evidenced new persona, at roughly 30% of the population, on three independent instruments:**

| Instrument | Figure |
|---|---|
| QF-001 | 1,761 of 6,206 contacts (**28.4%**) carry no event row at all |
| QF-030 | **31.5%** of occasional users have a single active day |
| QF-012 | **588** onboarding non-answerers |

Three separate measurements converging near 30% is a real share. Subject to unconfirmed event-schema recall.

**Programme-compliance-framed is constructible** from QF-051 (unanswered outreach at 35.8% of occasional-user sessions against 18.8% for power users) plus QF-057's differential response.

**Confidence-graduated cannot support a share** without the blocked discriminator — flat intensity among survivors is equally consistent with attrition of everyone else.

**The existing "Q&A-only teacher" persona is corroborated** by QF-059 (12.1% of module-starters asked a question first) and QF-005, matched under QC-014/QC-015.

### Where matching declined to stretch

QC-006 (time to finish a lesson plan offline — QF-027 measures time *inside* a session, a different construct); QC-018 (nothing records what a teacher saw at the point of choice); QC-028 (QF-043's intake bunching is programme intake, not peer diffusion); QC-030 (the reminder rows are bot prompts, not supervisors — matching them would have quietly substituted one prompt source for another).

---

## Phase 5 — speccing

**6 spec, 4 blocked, 9 discard**, below the 8–10 expected. Ten of the eighteen unmatched claims assert offline behaviour or an internal state; speccing those would have manufactured evidence rather than found it.

**The blocked/discard line:** blocked means the obstacle is *fixable* (QC-020 needs course detection extended to all seven catalogue courses; QC-028 and QC-030 need the school/LGA identifier and SSO contact logs; QC-043 needs per-message payload size from Telerivet). Discard means unreachable in principle.

**Data-cost recovered.** QC-040 and QC-041 were `blocked`-only at phase 4 because QF-027 is unreconstructable. Both proved speccable on data already held — taking the flagship dead-end mechanism from "self-report and nothing else" to testable.

**QC-026 was a find phase 4 missed** — the four delivery detectors make the concreteness half of the claim directly observable.

**Two refusals, both correct:**
- **QC-039** — testable, but QF-001 and QF-012 already carry it at the *higher* evidentiary class. A bespoke test would substitute worse evidence for better.
- **QC-008** — an explanandum check is constructible, but §8a names this claim *in advance* as having no observable explanandum. Building one now would be exactly the post-hoc test-shopping §6 exists to stop.

**Close call flagged for overrule:** QC-019 discarded (needs a new survey instrument) against QC-043 blocked (needs a pipeline field). The line drawn is "repair to this instrument" versus "new instrument", and a reader could fairly disagree.

---

## Phase 6 — testing

Results in `phase6_results.csv`. Two things that file does not record.

### The two places re-specification was declined

**Neither is in the CSV. Both are the pre-registration discipline working under pressure, and they are the strongest evidence that phase 6 was run honestly.**

**QC-026.** The obvious move was to restrict problem-bringing sessions to the post-May window where the delivery detectors exist, which would have produced a publishable-looking rate. That was run as a **labelled post-hoc diagnostic** and the verdict left at `untestable`.

**QC-041(a).** Dropping the calendar-month fixed effects leaves a statistically significant opening-week effect. The spec said explicitly that if the effect moves under month fixed effects, nothing can be concluded. **It moved, and reversed** — OR 1.15 to 0.80. The null was kept.

### A limitation on both refutations

**QC-018 and QC-023 are generation-bound.** The `given_options` exposure marker last fires **28 April 2026**, inside the transition window established in `cutover_dating.md`. **Every one of the 1,052 exposed teachers met the old bot.** These refutations cannot speak to the current product, and the caveat must travel with them into any document.

QC-018's recall bias runs in the *safe* direction, though: a missing `course_start` would only push the true start rate above 74.4%, strengthening the refutation rather than weakening it.

### The triage judgement from phase 6

**Act:** QC-023 alone. 641 started-then-stalled against 269 never-started — the barrier sits *after* content exposure, so the lever is module-1 content and progression design, not course titling. QC-018 supports the same move.

**Test:** QC-040. A 47.7% truncation rate persisting across tenure warrants a low-data-mode or zero-rating experiment. But equifinality is not a formality here — reading the sampled final messages, many are complete answers followed by a closing invitation, and **a satisfied teacher is indistinguishable from an interrupted one.** The claim earns an experiment, not an action.

**Stays blocked:** QC-026 (needs detector coverage across the same period as the classifier) and QC-041 (only the purchase-cycle *signature* is discarded; the data-cost mechanism remains blocked, and the postpone-versus-abandon result is too entangled with right-censoring to quote as a churn rate).
