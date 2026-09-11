# How to write a distilled drop
*aprendIA process guidance — Philip Blue*

---

## What it is and what it is not

The distilled drop is a one-page briefing for a Tuesday design session. It is distilled from the briefing note — it does not contain analysis that did not appear in a memo first. Its job is to give the product team three to five signals they can act on, with enough evidence to trust them and enough caveats to not over-trust them.

The drop is **not** a summary of the memo. It is a selection and a sharpening. The memo argues; the drop prompts decisions.

---

## When to write it

- **Week 2** of each sprint: the first drop, triggering product decisions
- **Week 4** of each sprint: the second drop, closing the sprint cycle

Write it after the memo, never before. If you find yourself writing new analysis for the drop, it belongs in the memo instead.

---

## Audience

The product team in a meeting — Sheila, Jo, Emma, and the design lead for the current session. The drop will be read on screen or printed, in a room, with limited attention. Every sentence must earn its place.

---

## Length and format

**Hard limit: one page.** The précis, signals table, and open questions are mandatory. Data notes and new questions are brief. Recommendations are optional and should be short.

---

## How to select signals

Start with the findings from the memo. For each finding, ask:

1. **Is there a concrete action implied?** If the finding does not point toward something the team could do, commission, or stop, it is not a signal.
2. **Is the action within the team's reach in this sprint or the next?** If it requires data or decisions that are months away, hold it.
3. **Is the confidence level high enough to act on?** Low confidence findings belong in "what this cycle doesn't yet answer," not in signals.
4. **Does it link to a question in the tracker?** If it does not, surface it as a new question.

Aim for three to five signals. Fewer is better. One strong signal with clear evidence is more useful than five weak ones.

---

## Action types

Each signal must be assigned an action type. Use these four:

| Type | When to use |
|---|---|
| **Data action** | The team needs more or better data before a decision is possible |
| **Product action** | The team should change, commission, or stop something in the product |
| **Content action** | The team should change, commission, or stop something in the content |
| **Programme action** | The team should change something in how the programme operates |

If a signal does not fit one of these types, it is probably an observation, not a signal.

---

## Structure

### Header block
```
Title: Distilled drop [N] — [theme or central question]
Questions informed: [Q-UIDs]
Current week: [Pilot week X / Scale-up week Y]
Prepared by: [name]
For: [session name / audience]
```

---

### Précis
One paragraph, three to five sentences. This is not a summary of the signals — it is a framing of the tension or the central finding that makes the signals matter. The précis should give a reader who reads nothing else a sense of what is at stake.

**The test:** does the précis name something that is surprising, unresolved, or in tension? If it reads like a neutral summary, it needs sharpening.

---

### Signals and actions

The core of the drop. A table with seven columns:

| # | Action type | Action | Signal | Justification & data point | Question UID | Confidence |
|---|---|---|---|---|---|---|

Guidelines for each column:

- **Action:** one sentence, imperative, specific. Not "investigate X" but "run module completion analysis on pilot users before any re-engagement decision."
- **Signal:** the data pattern that motivates the action, in one clause.
- **Justification & data point:** the specific number, percentage, or finding that supports the signal. If you cannot cite a number, the signal is not ready.
- **Question UID:** the Q-number from the tracker this signal informs or responds to. If there is no UID yet, mark Q-TBC and surface it in the new questions section.
- **Confidence:** High, Medium, or Low. Be honest. Medium confidence signals are valid — the team should know the evidence is not settled.

---

### What this cycle doesn't yet answer

A table with two columns: Question UID and what remains open. This section is not a failure — it is evidence of rigour. Every cycle should have something here. If it does not, you are probably over-claiming.

| Question UID | What remains open |
|---|---|
| [Q-UID] | [What specifically is unresolved and why] |

---

### New questions surfaced this cycle

A table with two columns: the question, and a suggested UID. These questions go into the tracker after the session. The drop surfaces them; the triage session assigns them a priority.

| Question | Suggested UID |
|---|---|
| [question] | [Q-TBC or next number] |

If no new questions were surfaced, omit this section.

---

### Data notes
Two to three sentences only. Cover the dataset used, any known gaps, and anything that limits generalisability. This is not the place for extended methodological discussion — that belongs in the memo.

---

### Recommendations and thoughts (optional)
Short prose — two to three paragraphs maximum. This is the section where you can go beyond what the data strictly says and name the bigger picture: the question the team is implicitly avoiding, the design decision that sits upstream of all the data questions, the thing worth naming even if it cannot be quantified. Write in first person. This is judgment, not analysis.

If you have nothing substantive to add here, omit it. Do not use this section to restate the signals.

---

## The relationship between the drop and the memo

| | Memo | Drop |
|---|---|---|
| Purpose | Record and argument | Decision prompt |
| Length | 2 pages | 1 page |
| Audience | Core team, async reading | Product team, in a meeting |
| Findings | 2–3, fully argued | 3–5 signals, sharply framed |
| Confidence | Explained in prose | Single-word label |
| New questions | In "what we still need" | In new questions table |
| Tone | Analytical | Action-oriented |

The drop should never contain a claim not traceable to the memo. If you are tempted to add a finding to the drop that was not in the memo, write it into the memo first.

---

## Things to avoid

- **Do not include more than five signals.** More signals dilute attention and make prioritisation impossible.
- **Do not use vague action verbs.** "Explore," "consider," and "look into" are not actions. Actions have a subject, a verb, and a specific object.
- **Do not mark everything High confidence.** If everything is high confidence, the label means nothing. Medium is not a weakness — it is an honest description of the evidence.
- **Do not write a précis that reads like an executive summary.** The précis should name a tension, not report findings.
- **Do not put new analysis in the drop.** If you find yourself writing something that was not in the memo, stop and add it to the memo first.
- **Do not skip the Q-UIDs.** Linking signals to the tracker is what makes the drops cumulative rather than episodic.

---

## Template scaffold

```markdown
# Distilled drop [N] — [theme or central question]

---

**Questions informed this cycle.** [Q-UIDs]
**Current week.** [Pilot week X / Scale-up week Y]
**Prepared by.** [name]
**For.** [session / audience]

---

## Précis
[One paragraph. Name the tension or central finding and why it matters now.]

---

## Signals and actions

| # | Action type | Action | Signal | Justification & data point | Question UID | Confidence |
|---|---|---|---|---|---|---|
| 1 | [type] | [action] | [signal] | [justification + number] | [Q-UID] | [High/Med/Low] |
| 2 | | | | | | |
| 3 | | | | | | |

---

## What this cycle doesn't yet answer

| Question UID | What remains open |
|---|---|
| [Q-UID] | [what is unresolved] |

---

## New questions surfaced this cycle

| Question | Suggested UID |
|---|---|
| [question] | [Q-TBC] |

---

## Data notes
[2–3 sentences. Dataset, scope, known gaps.]

---

## Recommendations and thoughts
[Optional. 2–3 paragraphs. Judgment, not analysis.]
```
