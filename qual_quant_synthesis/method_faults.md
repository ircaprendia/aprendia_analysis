# Method faults — rules for the next run

*Written 2026-09-04, after the first full pass. **Safe to read at the start of any run.** Everything here is a rule about process. Nothing here is a finding about teachers, so reading it cannot bias what the next pass concludes.*

---

## What carries forward and what does not

Four categories. Three are inputs to the next run. One is deliberately held out.

| | |
|---|---|
| **Method faults** (this file) | Input. Rules, not answers. |
| **Instrument defects** (`methodology.md` §9, `event_schema_validation_results.md`) | Input. Facts about our tools, not claims about teachers. A run that doesn't know the churn flag censors permanent leavers will produce flattering retention figures again. |
| **Decisions** (`manifest.md`, `working_log.md`) | Input. Nigeria only, mutual-triangulation framing, phone bridge declined, personas from mechanism shares not re-clustering. Re-litigating these wastes a day. |
| **Findings and verdicts** (`findings_register.md`, `claim_tracker.md`, `phase7_*`, `phase9_triage.csv`) | **HELD OUT.** Not to be read by any extraction or matching agent. |

**The held-out set has a purpose.** Run the next pass blind, then diff its conclusions against this one. Where they agree you have replication, which is worth more than either pass alone. Where they differ, the frozen registers are dated and the revisions logged, so you can establish whether something was fixed or broken. Feeding last week's answers forward would destroy that and gain nothing.

---

## The faults

### 1. Every rate states its base, in the same sentence

"28%" and "1,761 of 6,206" are different claims and only the second is checkable.

**And before calling two rates convergent, confirm they share a base.** The first pass reported three figures as agreeing at "about 30%". They were 28%, 32% and 20%, computed on three different denominators, and one of them counted a population that had already done the thing being measured. Nobody noticed until a reviewer did the division.

### 2. Never restate as fact a figure the source analysis calls unexplained

The register recorded 1,761 contacts with no event row as **unexplained**. The briefing note reported them as teachers who were "enrolled, reached, and never had a first interaction". That interpretation was never made by the analysis — it was added in the write-up and then trusted by every layer above.

If the source says unexplained, the note says unexplained. Interpreting it is a separate act needing its own evidence.

### 3. Establish a group's composition by reading records, not by inferring from absence

Absence in one instrument is not presence of a behaviour. The fix took ten minutes: count how many of the group had sent any message at all. Do that before naming a group, not after a reviewer asks.

### 4. Confirm an action's premise is a practice that exists

An action that says "stop doing X" asserts that X is being done. The first pass produced several where it wasn't — one told the team to stop reporting something there is no record of anyone reporting, and another to stop conflating two groups when the instrument in question actually makes one of them invisible rather than conflated.

Three tests before an action goes in the act bucket. Is the premise a practice we can point to? Is it addressed to the party who does it? And is it a practice at all, or a recommendation from the research that the data merely fails to support? The last two are findings, not actions.

### 5. Check whether caveats survived each layer

Analysis → register → note → summary. Caveats died at every one of those boundaries in the first pass: a churn-flag caveat dropped between draft and synthesis, a scope limit dropped from an action row, a "cannot serve as evidence" flag dropped from an implications bullet.

At each handoff, list the caveats on the source row and confirm each appears downstream or was deliberately dropped.

### 6. Timezone check any hour-of-day field before using it

One field was UTC and another Lagos. Two different campaigns were both "the 15:00 campaign", and a correction was issued on the wrong one — which would have moved a correct analysis onto the wrong population had it been acted on.

Verify the offset empirically across the whole table, not on a sample.

### 7. Verify a join key is unique before joining on it

`session_id` is a per-contact ordinal, not an identifier — 279 distinct values across 56,950 rows. A join on it alone produces a silent many-to-many explosion rather than an error. Check distinct counts against row counts first.

### 8. Establish the source map and independence structure before phase 2, not during it

Silvia's implementation research arrived mid-pass. It was treated first as a second evidence body, then as same-cohort corroboration, then as unchecked context — each step defensible, the sequence unplanned. By the time its role was settled, the phase 2 manifest was already committed.

Settle before starting: what sources exist, what each contains, how independent they actually are, and which are in scope for claim extraction.

### 9. Write the evidence-base note early

The briefing note ended up carrying product decisions, method questions and instrument critique simultaneously, because the two documents meant to take the second and third didn't exist. Most of its length problem was that. Draft the evidence-base note during phase 2, when the defects are being found, not after the briefing note is written.

### 10. Watch for stale internal cross-references

A section of the register asserted that a mechanism had no signature test, on the grounds that five rows were provisional. Two sections later, those rows had been recomputed and were no longer provisional. Both were pre-freeze; the earlier text was never updated. It took a matching pass to notice.

When a revision changes the status of rows, grep the document for anything that reasons from the old status.

### 11. Never define a comparison group by the outcome variable

Q-074's specification defined its comparison arm as teachers who had a teacher-initiated session in the pre-window, and its treated arm only as teachers who received a send. The comparison group was therefore selected on activity — the very thing being measured. 3.5% of it had zero pre-window sessions against 52.7% of the treated group, and the resulting estimate measured the comparison group's onboarding decay rather than any effect of the intervention.

This was invisible on paper and obvious the moment the arms were described. **When specifying any two-group comparison, state the selection rule for each arm side by side and check they are symmetric on the outcome.**

### 12. Check the calendar before fixing an analysis window

Q-074's clean post-window ran from 5 April 2026. Easter Sunday 2026 fell on 5 April, so the entire window sat inside the Nigerian school break. `cutover_dating.md` had already recorded the Easter problem for a different measure, and nobody connected the two.

Before committing a window, list what else happened in it.

### 13. A count of messages is not a count of occasions

Added 2026-09-10, from briefing #6's pre-send checks, where this same error appeared three times in one draft and each time inflated a headline figure.

- "48.3% of contacts received the consent notice more than once" became **19.0%** once repeats were required to be more than a day apart. The median gap between a contact's repeats was under two seconds: the notice arrives split across several messages, so most of the original figure was one delivery counted twice.
- "27.2% were told their answer was invalid" became **16.0%** once the preceding teacher message had to be substantive. The rest were teachers typing something genuinely unusable, where refusing it is correct behaviour, not a defect.
- "46% of question sessions are misfiled" became **29–30%** once the definition of "question" was tightened, and held at 29.3%, 29.8% and 29.4% across three independently-drawn definitions.

The shape is always the same: a regex counts *message events*, and the claim needs *distinct occasions*, *distinct contacts*, or *cases where the behaviour was actually wrong*. **Before quoting any count from a text search, state what one unit of the thing you are claiming looks like, then check the query returns that unit and not message rows.** The related trap, from the same day: `contacts_data.csv` appeared stale for four contacts and was reported as a pipeline bug across four separate updates, before checking found `cap_contacts_to_weeks()` truncating cumulative features by design. Same lesson from the other direction — confirm what a number means before deciding it is broken.

---

## Two things the first pass got right and should be kept

**The ordering.** Quantitative findings produced before any claim was read, both registers frozen and committed before matching. That is the only real defence against fitting evidence to claims, and it survived every review.

**The review design.** Parallel drafts to one brief, then critics with the full evidence chain and three standards — does it follow its spec, does its confidence match its evidence, and is the spec right for this content. The drafts exposed a format fault by all breaking it identically; the critics caught a substantive error in the headline finding. Neither would have found the other's fault.

---

## One thing to decide differently

Silvia's 38 claims were extracted and never put through matching or verdicting. The reason given at the time — same cohort, so instrument divergence rather than corroboration — was the weaker of the two available. The stronger one is that most of her claims measure things the platform does not record. But that was asserted rather than demonstrated, and demonstrating it is exactly what the matching phase is for.

Next run: put her claims through the same process, or state in advance and in writing that they are out of scope and why.
