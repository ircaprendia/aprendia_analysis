# Phase 7 — verdicts and inter-rater agreement

*2026-09-03. Three independent raters, 60 claims. Script: `refresh/phase7_agreement.R`. Per-rater verdicts in `phase7_rater{1,2,3}.csv`.*

## Headline

| Measure | Value |
|---|---|
| Unanimous (3/3) | **55 of 60 — 91.7%** |
| Majority (2/1) | 5 |
| **Three-way splits** | **0 — nothing to escalate** |
| Fleiss' κ | **0.903** (observed 0.944, expected 0.426) |
| Pairwise raw | R1–R2 93.3%, R1–R3 91.7%, R2–R3 98.3% |

κ = 0.903 falls in Landis & Koch's "almost perfect" band. **See the caveat below before quoting it.**

## Verdict distribution

| Verdict | R1 | R2 | R3 |
|---|---|---|---|
| partial | 34 | 36 | 36 |
| untestable | 17 | 15 | 16 |
| supported | 4 | 4 | 4 |
| refuted | 3 | 3 | 3 |
| both_true | 2 | 2 | 1 |

`supported` and `refuted` are **identical across all three raters**, claim for claim.

## The load-bearing verdicts — unanimous and decisive

Seven of sixty claims carry a unanimous, non-hedged verdict. Everything else is `partial` or `untestable`.

**Supported:** QC-014, QC-017, QC-035, QC-048
**Refuted:** QC-018, QC-023, QC-060

Two of the three refutations (QC-018, QC-023) rest on **bespoke** tests — the lower evidentiary class — and are additionally generation-bound: `given_options` last fires 28 April 2026, so every one of the 1,052 exposed teachers met the old bot. QC-060 is the only refutation on blind evidence.

## The five disagreements

All sit exactly where predicted — the `partial` / `untestable` / `both_true` boundary. None touches `supported` or `refuted`.

| Claim | R1 | R2 | R3 | Majority |
|---|---|---|---|---|
| QC-003 | both_true | partial | partial | partial |
| QC-009 | untestable | partial | partial | partial |
| QC-025 | untestable | partial | partial | partial |
| QC-033 | both_true | both_true | untestable | both_true |
| QC-034 | partial | both_true | both_true | both_true |

**R1 is the minority voice in four of the five.** R2 and R3 agree on 98.3% of claims. R1 applied a stricter rule at the explanandum boundary — treating matched-but-non-discriminating evidence as `untestable` where the others read `partial`.

## Caveat: what this κ does and does not mean

**These are three instances of one model, not three human coders.** Their priors, training and reading of the prompt are shared by construction, so agreement is correlated before any evidence is seen. κ = 0.903 measures **how stable the judgement is under resampling**, not whether independent minds converge on the same reading.

It is further inflated by the prompt itself, which carried **seven explicit decision rules**. Constraining judgement raises agreement mechanically. So a fair statement is: *the raters applied the stated rules consistently*, not *the evidence compels this reading*.

**Report it as "agreement across three independent passes", never as inter-rater reliability.** The distinction matters most where it flatters us.

## The convergent finding — a fault in the taxonomy, not the raters

All three raters independently identified the same gaps in §8. This is the most actionable output of phase 7.

**1. There is no label for "explanandum confirmed, no signature available."** §8a says an explanandum match can refute a mechanism but not confirm it, and that a signature match reaches `partial`. It is **silent on the modal case** — roughly twenty claims. Each rater invented a standing rule and applied it consistently; R1's rule differed from R2's and R3's, and that single difference produces four of the five disagreements. R1's words: *"the single largest source of expected disagreement, and it is a taxonomy gap, not a judgement gap."*

**2. `partial` is doing four jobs — 34 to 36 of 60 claims.** It absorbs: explanandum holds but no signature; signature holds but is equifinal; one limb of a bundled claim holds; and evidence points both ways. The `scope_limit` field carries the distinction, the verdict column does not, and **the tally alone tells a reader almost nothing.**

**3. `untestable` collapses phase 5's discard-versus-blocked distinction** — the very distinction §12a's third bucket exists to preserve. "No instrument could ever reach this" and "an instrument exists but is broken" land on the same label.

**4. Evidentiary class is invisible in the verdict.** A refutation on a bespoke, generation-bound test reads identically to one on blind evidence. All three raters pushed it into `confidence`, borrowing a field for information it was not defined to carry. A `class` column would state it properly.

**5. `both_true` is harder to reach than the rule implies.** R3's diagnosis: the qualitative claims are usually hedged or are existence claims about a segment, and a population-scale null does not *conflict* with an existence claim — it merely fails to see it. So genuine population mismatches get coded `partial` because there is no contradiction to resolve.

## What to do about it

**Do not revise the taxonomy retrospectively.** These verdicts were assigned under the stated rules and rewriting them now would destroy the comparison.

Carry the faults forward instead: into §12a's triage, where `scope_limit` rather than the verdict label should drive bucket assignment; into the methodology revision after this cycle; and into the briefing note's account of its own limits. A synthesis that reports 36 `partial` verdicts without explaining that `partial` is four different states has told the reader very little.

## Post-freeze revisions

**Two** — R-001 and R-002. All three raters reported this independently.
