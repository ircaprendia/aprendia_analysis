# Workplan Q1 review comments (final text, ready to paste)

*Written 2026-10-07. Source: `aprendIA Strategy Roadmap Workplan 2025-2026(1).xlsx` in the aprendia processes folder, first sheet ("2027 aprendIA Roadmap v2"), the 24 rows tagged Q1. Jo's ask: review Q1 in about ten minutes, add items or comment on rows you would change or think are in the wrong quarter, so the list can go into the Jira backlog. Row numbers below are list positions in sheet order, not the sheet's own row numbers.*

## Where to put things

- Comments go in the **NOTES** column (J). Append after any existing text, starting "PB:". Do not overwrite.
- Proposed dates go in **TARGET DEADLINE** (M). It is blank on all 24 Q1 rows.
- Named dependencies go in **Dependencies** (K), appended.
- Do not change the Quarter column yourself. For row 14, write the suggestion in NOTES.
- The file in Dropbox looks like a download ("(1)"). Make the edits in the shared live version Jo is collecting from, if there is one.
- Check that "NOTES" is the header above column J before pasting. Layout was read from the data, not from how the sheet looks on screen.

## Fill in before pasting

Dates on rows 12, 13, 15, 16 and 17; the two drop names on row 15; the owner and date for the Meta and token rates on row 17; term-date owner on row 16; the held safeguarding flag count on row 21 (about 17 by an earlier count, check the log).

## Comments

| # | Row | Comment (prefix with PB:) |
|---|---|---|
| 1 | Telerivet exit (Bianca) | Three questions from the data side. (a) Today we infer course, module and step from message text. The course files carry module IDs and unlock states, so does the bot hold that state internally, and could the new integration write it into the message log as fields? Can conversation history still be exported, and can campaign IDs be carried through (we don't have them now)? See row 2. (b) Where does the AI notice and consent step live today, in Telerivet flows or in the bot, and does it carry across? (c) Broadcasts currently go out as Telerivet campaigns. How will replies to the new templates reach the bot with the right context? In our logs, about 1 in 7 first replies to one campaign were met with the welcome or a "valid option" message. Also, the gate (row 23) doesn't list the exit. Intentional? |
| 2 | WhatsApp feature map | Which Telerivet functions do we rely on today for broadcasts, reminders and campaign IDs, and which have a WhatsApp equivalent? As of the September briefing, we can't tell which campaign a message belongs to. |
| 3 | Mid-flow session recovery | Does "last confirmed step" cover (i) a reminder reply resuming the wrong course and (ii) a reply to a broadcast being met with the welcome message instead of continuing? In one researcher's read of the log, about a quarter of checkable resume prompts named the wrong course. If not, suggest widening scope or a sibling row. |
| 4 | Latency and error SLO | — |
| 5 | Release process | Please make the process produce a dated release log (version, what changed, deployment date). Row 12 needs it, and commit dates are not deployment dates. |
| 6 | Mentor-or-course spec (Shei) | Baseline for the routing question: across six readings of the log, between 54% and 64% of teachers who wrote never started a course or were never shown a module, depending on the definition. Suggest the spec uses that as its starting point and says when a first question should trigger a course offer. |
| 7 | Mentor character (Shei; Mackenzie) | The "valid option" message looks like the commonest onboarding friction in the logs: in Allen's reading, 57.6% of teachers arriving after 18 May met it, against 16.6% of the January wave. Worth covering its wording in the onboarding part of the character work. |
| 8–11 | New courses and spotlight; standardised instructions | Priority and signpost are blank on rows 8–11, and status on rows 9–11. Please fill in so they can go into Jira. |
| 11 (add) | Standardised course instructions | If "consistency" includes module openings, consider a fixed start and end line in each module's wording. Since May the openers vary so much that course starts can't be detected reliably. |
| 12 | Disaggregate reports by release (you) | Needs a dated release log with deployment dates (rows 5 and 18). Proposed target: [date]. First edition could cover the transition (about 5 April to 18 May) and the eras either side. |
| 13 | Quarterly insights template (you) | Need scope and audience from Jo by [date]. One option for content: the findings on how teachers use courses from the v5.1 readings, once finalised. |
| 14 | Unit-cost calculator (you) | Depends on row 17. Can this start in the second half of Q1, or should it move to Q2? Is the FY28 case due before then? |
| 15 | Distilled Drops to design recommendations (you) | Drops named: [drop A: decision it informs], [drop B: decision it informs]. Who is handing over the design meetings, and by when? Please confirm the BI time reserved. Target: [date]. |
| 16 | Cohort retention (you) | Does "never-activated" include teachers who use the bot only to ask questions or build lesson plans? If it is defined by course or onboarding events they would count, but they are active. Suggest three groups: held at the gate, question-only, churned. Needs term dates from country teams: [owner, date]. Dashboard target: [date]. |
| 17 | Cost model and ceiling (you) | Owner and date needed for the Meta and token rates in writing: [owner, date]. Who signs off the ceiling? Suggest Jo and the business team. If the rates slip, the gate (row 23) slips. |
| 18 | Wiki and documentation (Jo) | Weekly release notes here could be the dated release log that row 12 needs. Suggest one source, with the data definitions from row 16 published in the same structure. |
| 19 | Harm taxonomy test round 1 | — (dropped: a consent check does not belong in a harm test; row 1(b) covers consent in the new flow) |
| 20 | Red-team effort | — |
| 21 | Escalation pathways (Jo) | There is a backlog of held safeguarding flags from our transcript analysis ([count], none sent) that can't go anywhere until the pathway exists. Suggest the milestone includes handling them and says who receives them. |
| 22 | QA for AI Course Specialist | — |
| 23 | Gate | The gate lists session recovery, SLO, retention and cost ceiling. The Telerivet exit (rows 1 and 2, High) isn't among them. Intentional? Rows 16 and 17 are mine, with dates above. |
| 24 | Pit stop | — |

## New rows

None. The ideas of structured course events and a consent check are covered by row 1 as questions to Bianca. If her answers show a gap, add a row then.

## Two notes for Jo (email, not a cell)

Target deadlines are blank on all 24 Q1 rows. 13 of 24 are High, which the sheet's legend defines as "need for RCT", so if most rows are High the priority column will not help sequencing. I have not seen the other quarters, so I cannot say whether that is intended.

## What is still inference, and what is draft

- Whether the bot holds course and module state internally (row 1a) is a reading of the course source files, not seen in code. Where the consent step lives (row 1b) is unknown.
- The figures on rows 1, 3, 6 and 7 come from the v5.1 researchers' dissertations, which were reproduced in review but are still draft findings. Drop the numbers and keep the questions if you do not want draft findings in a document Jo will turn into Jira items.
- Nothing has been written into the spreadsheet or Jira.
