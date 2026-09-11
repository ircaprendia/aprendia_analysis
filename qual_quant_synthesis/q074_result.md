# Q-074 — reminder cessation: untestable

*Run 2026-09-04 against the specification committed at `phase5_specs.csv` before any data was seen. Script `tests/q074_reminder_cessation.R`, results `tests/q074_results.csv`.*

**Verdict: untestable.** Not a null result — the design fails its identifying assumption, so no estimate from it may be reported.

## The number that would have been reported, and why it must not be

The difference-in-differences comes out at **+0.193 sessions per teacher per week** (95% CI 0.129 to 0.258, p = 5.0×10⁻⁹). Positive: relative to the comparison group, teachers who had been receiving the daily nudge became *more* active after it stopped.

That is regression to the mean, not an effect. **Had the pre-trend test not been specified in advance, this is the number that would have gone into a briefing note** — a large, highly significant coefficient pointing at a conclusion that would have been both wrong and immediately actionable.

## Why it fails

**The two groups were already converging before anything stopped.** Joint test on the seven pre-week interactions: F = 7.95, p = 1.3×10⁻⁹. The linear pre-trend runs at +0.058 sessions per teacher per week, p = 0.00014, across all eight weeks before cessation.

The mechanism is visible in who is in each arm. The comparison group grows from 98 teachers to 282 across the pre-window, and only **34.8%** of it is observed in all eleven weeks, against **97.8%** of the treated group. It is substantially made of teachers who joined during the pre-window and were still in their high-activity opening weeks. The model is measuring their onboarding decay, not the removal of a prompt.

**A flaw in the specification itself, invisible until it ran.** The comparison arm was defined as teachers *with a teacher-initiated session* in the pre-window; the treated arm only as teachers who received a send. So the comparison group was selected on the outcome variable. 3.5% of it has zero pre-window sessions, against **52.7%** of the treated group.

**And a confound that would bite even with flat pre-trends.** Easter Sunday 2026 fell on **5 April** — the entire clean post-window sits inside the Nigerian school break. `cutover_dating.md` records the Easter problem for `course_start` and nobody connected it to this window.

## What it cannot tell us

The programme-compliance persona predicts that teachers who engage mainly because they are prompted should fall furthest when prompting stops. **The data cannot address this.** The occasional-user comparison cell holds ten teachers against 1,991 treated. The triple difference is +0.050, p = 0.159 — no detectable difference, and the sign runs opposite to the prediction. The prediction was not tested and was not refuted.

## What would settle it

Q-070's randomised holdout. **The cessation route is closed** — the retirement of 5 April is not usable as a natural experiment with the comparison group available, because that group is 87% smaller, differently selected, and already moving.

R-001 called this retirement "a natural experiment against engagement that nobody has run". It has now been run, and the answer is that it cannot bear the weight.

## Consequence for the persona work

Programme-compliance-framed remains **constructible in mechanism, unsized**. Silvia's survey gives the belief a size — 55.7% agreed they used aprendIA because instructed — and the platform shows nudges landing differently on different teachers. Neither establishes how much engagement depends on prompting. That now waits on a randomised holdout rather than on a cheap retrospective analysis.
