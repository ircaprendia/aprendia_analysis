# How to update the questions repository

**Repository location:** `research/aprendIA_research_questions.md`  
**When to run:** After every distilled drop; after every briefing note; after team sessions or emails that surface new questions.

---

## Step 1 — Read the current repository

Open `research/aprendIA_research_questions.md`. Note:
- Which questions are currently Open, Partial, or Answered
- Which are sprint-ready
- Which have unresolved dependencies

This establishes the baseline before reviewing new material.

---

## Step 2 — Identify new questions from briefs and drops

Read the most recent brief(s) and distilled drop(s). For each new question surfaced:

1. Check it is not already in the repository (including the Answered section — it may have been asked and closed before).
2. Assign the next available Q-number.
3. Assign it to the most relevant theme. If it spans themes, place it in the theme closest to the primary analytical action.
4. Set Status, Priority, Difficulty, Dependency, and Method (see column guide below).
5. Write a Notes entry that explains what is known, what is unknown, and what a first step would look like.

New questions from emails, team sessions, or meetings should be treated identically — record the source (e.g. "Raised by Emma Kane following Brief 03") in the Notes field.

---

## Step 3 — Identify answered and partially answered questions

Read the same briefs and drops for findings that close or advance existing questions.

- **Answered:** The question has a substantive, defensible answer based on data or research. Move it from the live table to the Answered section. Change the prefix from Q to A (e.g. Q-045 → A-045). Write a concise "What we know" entry and record the source.
- **Partial:** New evidence advances the question but does not close it. Update the Notes field with what is now known, what remains open, and what the next step is. Keep Status as Partial.

Leave detailed notes — future readers (including Claude) should be able to reconstruct the reasoning without reading the original brief.

---

## Step 3.5 — Check for questions from outside the analytical pipeline

Before moving to prioritisation, ask:
- Have any questions been raised in emails, meetings, or team sessions since the last update?
- Are there questions implied by programme decisions (e.g. a product change that creates a new data question)?
- Are there questions from partners or funders that should be tracked?

Add any that are not already in the repository using the same process as Step 2.

---

## Step 4 — Run prioritisation logic

Review Priority, Difficulty, and Dependency for every Open and Partial question. Update where circumstances have changed (e.g. a dependency has been resolved, a new dataset has come in, a question has been deprioritised by a product decision).

**Sprint-ready definition:** Now or Soon priority · Low or Medium difficulty · No unresolved dependency.

Update the sprint-ready line at the bottom of each theme table. A question should only appear as sprint-ready if all three conditions hold.

**Prioritisation principles:**
- Questions that unlock other questions (e.g. Q-014 unlocks Q-015 and Q-016) should stay at Now priority until resolved.
- Questions that depend on new data or user research that is not yet scheduled should move to Later unless there is a concrete plan to obtain the data.
- Questions that have been Open at Now priority for two or more update cycles without progress should be reviewed: either resource them or move them to Soon/Later.

---

## Step 5 — Audit the Confluence mirror before republishing

This repo file is the master. Confluence holds a **read-only mirror** ("product ↔ data questions repository") for the product team — edit-restricted to the data role, comments open. Before republishing:

- Read the Confluence page's comments (footer and inline) and any edits made since the last publish.
- Triage each into this master: a new question → assign the next Q-number and slot it into a theme (as in Step 2); a suggested answer or correction → update the relevant row; anything already captured → note and move on.
- Reply to or resolve each comment so the contributor sees it was taken up.

This is how the one-way sync stays lossless: the page is locked for editing but live for comments, and comments are the team's intake channel, harvested here before every republish. It is the same discipline as Step 3.5, applied to Confluence.

## Step 6 — Republish the Confluence page

Regenerate the Confluence mirror from this file so the two never drift. Keep the read-only banner at the top ("Generated from the repo master — do not edit here; comment instead, and comments are triaged into the master each cycle"). Never hand-edit the page. The edit restriction (edit limited to the data role, comments open) is set once in the Confluence UI by the page owner.

---

## Column guide

| Column | What to write |
|---|---|
| UID | Permanent Q-number. Never reuse. |
| Question | One sentence. Should be answerable in principle. |
| Status | Open · Partial · Answered |
| Priority | Now · Soon · Later |
| Difficulty | Low (descriptive, data in hand, ~1–2 days) · Medium (modelling, linking, or sequence work) · High (new data, causal identification, or multi-sprint pipeline) |
| Dependency | What must exist before this can be answered. "None" means work can start immediately. |
| Method | Free text. Describe how the question would be answered: data source, whether user research or direct outreach is needed, whether existing data suffices, whether Claude Code or an LLM pipeline is required. |
| Notes | Context, what is already known, what the first step would look like, and source if raised externally. |

---

## UID and status conventions

- Q-numbers are permanent. Once assigned, a number is never reused or reassigned.
- When a question is fully answered, change the prefix: Q-045 → A-045, and move it to the Answered section.
- Pre-system answered questions carry A-numbers without a corresponding Q — this is expected.
- Partial questions stay in the live table with their Q-number.
