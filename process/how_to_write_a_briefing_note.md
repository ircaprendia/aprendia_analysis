# How to write a briefing note
*aprendIA process guidance — Philip Blue. Revised 3 September 2026.*

---

## Read this first: there are two kinds of note

The old version of this guide described one document and quietly assumed it was the cycle memo. When briefing #5 tried to be a synthesis inside that shape, three writers broke the format in the same four places without being asked to, and three reviewers independently said a compliant note would have been a worse note. So: two shapes, and say at the top which one you are writing.

**A cycle note** covers what changed since the last one. Two pages, two or three findings, every fortnight. This is the default and most of this guide is about it.

**A synthesis note** is a one-off against an external evidence body or a major question. It is longer, it is organised as a triage rather than as findings, and it has its own section below. Do not try to squeeze one into two pages — you will cut the caveats, which is the one thing the format exists to protect.

We are a product team, not a journal. The point of the structure is to stop us fooling ourselves, not to look rigorous. Where a rule is not earning its keep on a given note, break it and say why in one line.

---

## Audience

The core aprendIA team. They have product context, they do not read data outputs directly, and they will read this once, quickly, before deciding something. Write for that.

---

## The four rules that actually prevent errors

Everything else in this guide is shape. These four are the ones that have caught real mistakes, and they apply to both kinds of note.

**1. Every rate states its denominator.** Not in a footnote — in the same sentence. "28.4%" and "1,761 of 6,206" are different claims, and the second is checkable. Briefing #5's original headline put three percentages on three different denominators in one sentence and called them converging. They were 28.4%, 31.5% and 20.3%. Nobody noticed until a reviewer did the division.

**2. Every number carries how it was produced.** A figure computed before anyone looked at the question is stronger evidence than one computed to answer it. If a note mixes both — and most will — say which is which. Losing that distinction destroys the only real defence against having gone looking for the answer you wanted.

**3. The caveat lives in the same paragraph as the finding.** Never a caveats section, never a footnote. If the limitation is embarrassing enough that you want it elsewhere, that is the strongest reason to keep it where it is.

**4. Do not state a number the underlying analysis calls unexplained.** If the source says "unexplained", the note says "unexplained". Interpreting it is a separate act and needs its own evidence. This is exactly how briefing #5's headline went wrong.

---

## Confidence: split it, do not compress it

The old guide had one High/Medium/Low label. It was being asked to carry statistical stability, source independence, instrument health and generation-currency at once, and it collapsed under the weight. Split it:

**Confidence** — how stable is the number? High means it holds across cuts and definitions.

**Basis** — where did it come from? Was the analysis produced before the question was asked, or written to answer it? Name it in a few words.

**Instrument** — is the thing that measured this sound, current, and measuring what its name says? "Direction only", "detector retired April 2026", "flag known to over-count" all belong here.

A finding can be statistically stable and useless because the instrument is retired. One label cannot say that. Three short ones can, and they take a line.

---

## Cycle note — structure

**Two pages. If it runs long, cut findings, not caveats.**

**Header.** Note number, date, scope (including which country — we run in three), questions informed, status.

**In a nutshell.** Four to six sentences. The one thing that matters most this cycle and why it matters now. Last sentence names what the team needs to decide. Do not summarise everything.

**Data notes.** Two to four bullets: what data, what constraints, what is out of scope. Factual and brief.

**Two or three findings.** Each one:

- *Headline* — a claim that could be wrong. "Scale-up has a Day 1 wall", not "Day 1 churn rates".
- *What we see* — the pattern, the number, the denominator. Two or three sentences.
- *What else could explain it* — two to four alternatives the data cannot yet separate. Prose or a short list, whichever reads better; a list of candidate explanations is a list of items, not an argument, so a list is fine here.
- *Confidence, basis, instrument* — one line, per above.

**The strategic question.** One to three paragraphs. Name the product or programme question the findings raise. Where there are two readings, frame them as competing and say what each implies. **Do not answer it.** The note surfaces it; the team resolves it.

**What we still need to answer.** Short table, question against what is needed, linked to Q-IDs.

**Implications.** Four to six bullets, split product and programme. Format: *[who] should [do what] because [data point]*.

---

## Synthesis note — structure

Use this when the note reports a body of work rather than a cycle's movement. It is organised as a triage, because that is what a reader needs.

**Header, nutshell and data notes** as above, plus two things the cycle note does not need:

- **What the evidence can and cannot reach**, stated before any finding. If most of the claims are about *why* people do things and the data can only show *that* they do, say so up front. A reader who meets that on page three has already misread everything before it.
- **How independent the sources actually are.** Two analyses of one dataset agreeing is not corroboration. Same people through different instruments is weak corroboration. Different populations through different instruments is the real thing. Say which you have.

**Two or three findings**, exactly as the cycle note.

**Then four buckets**, which is the body of the document:

- **Act** — evidence holds and there is a lever the team can change. *Includes stopping things.* Every row carries its limitation in the same row.
- **Test** — plausible, consequential, and we know how to find out. Name the experiment.
- **Blocked** — one line each. Untestable because an instrument is broken or missing, not because the claim is weak. **Name the fix.** This bucket exists so that "we tested it and found nothing" and "we could not test it" stay different statements.
- **Discard** — brief. Tested and empty, or unreachable in principle.

Tables are right for these. A caveat compressed into a table cell is where limitations go to die, so keep the limitation column and do not let it become a single word.

**Then the strategic question, open questions and implications** as above.

---

## Things to avoid

- **Do not repeat a finding from a previous note.** Cite it and build.
- **Do not present a correlation as causal.** Name the alternatives. If the analysis could only establish that something happens and not why, say "consistent with" and not "because".
- **Do not hedge by omission.** Ambiguous data gets said so, explicitly. Silence about uncertainty is worse than naming it.
- **Do not state a magnitude the instrument cannot support.** If a defect means a measure is good for rank order but not for size, quote the rank order.
- **Do not import a number from an older document without checking it still computes.** Cluster labels move, session definitions change, detectors get retired.
- **Do not write implications before findings.**

---

## Before you send it

Four checks, and they take five minutes.

**Pick your riskiest number and re-derive it from the raw data**, not from the analysis that produced it. Briefing #5's headline survived four layers of review and was wrong; ten minutes against the message log settled it.

**Read every caveat and ask whether it travelled.** Caveats get dropped between the analysis and the note, and between the note and the summary. If the source flagged something provisional and the note does not, that is the failure mode.

**Check the notes against each other.** If the note says a metric is unsafe in one section and quotes it in another, one of them is wrong.

**Ask what a sceptic would check first**, then check it yourself. If you cannot, say so in the note.

---

## Template — cycle note

```markdown
# aprendIA briefing note — #[N]
*[Author] — [Date] | [Country / scope]*
*Questions informed: [Q-IDs]*
*Status: [Draft / Final]*

## In a nutshell
[Four to six sentences. The one thing that matters most, and what to decide.]

## Data notes
- [Dataset, rows, date range]
- [Constraints and like-for-like limits]
- [Out of scope]

## Finding 1: [A claim that could be wrong]
[What we see, with the number and its denominator.]

**What else could explain it:** [two to four alternatives, untested]

**Confidence:** [H/M/L] · **Basis:** [produced before or after the question] · **Instrument:** [status]

## Finding 2: [...]

## The strategic question this note surfaces
[One to three paragraphs. Do not answer it.]

## What we still need to answer
| Question | What is needed |
|---|---|

## Implications
- **Product:** [X] should [Y] because [Z].
- **Programme:** [X] should [Y] because [Z].
```

---

## Template — synthesis note

Same header, nutshell and data notes, plus *what the evidence can and cannot reach* and *how independent the sources are*. Then two or three findings in the format above. Then:

```markdown
## Ready to act on
| # | Insight | Do this | The limit that travels with it |
|---|---|---|---|

## Ready to test
| # | Hypothesis | Design |
|---|---|---|

## Blocked, and the fix
| Blocked | Fix |
|---|---|

## What we are setting aside
[A short paragraph. Enough that a reader knows it was considered.]
```

Then the strategic question, open questions and implications as normal.

---

## Why this changed

Briefing #5 was the first synthesis note and it broke the old guide in four places: no room for how a finding was produced, no bucket for blocked-but-fixable, nowhere to state source independence, and a two-page limit whose own escape clause — cut findings, not caveats — ran backwards when the findings *were* the deliverable.

Three independent drafts hit all four without being told to. Three reviewers with access to the evidence chain reached the same conclusion separately. That is a fault in the guide, not in the writing, and this revision is the fix.
