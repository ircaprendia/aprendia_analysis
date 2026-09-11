# aprendIA briefing note — #6

*Philip Blue — 10 September 2026 | Nigeria*
*Questions informed: Q-008, Q-038, Q-051, Q-054, Q-003 (surfaced, not answered)*
*Status: Draft*
*Type: Synthesis note — reports a body of work, organised as triage*

## In a nutshell

Thirty teachers' entire conversation histories were read end to end, independently, and then the patterns found were checked against the full message record. The dominant finding is not that teachers lose interest in courses: it is that they are repeatedly sent back to the start. Roughly one in six to one in five of all Nigeria contacts has been put through onboarding again, one in six has had a real question of their own refused as invalid menu input, and a third of everyone who ever reached Classroom Management Module 1 has seen its opening screen more than once — one contact thirty-six times. Separately, and independently of any defect, most of what teachers actually do with aprendIA is not course-taking at all but on-demand teaching help, and my own instruments count that badly or not at all. **The team needs to decide whether that second pattern is the product finding its real market or failing to deliver what it promised — because the answer determines what "engagement" should mean, and every metric downstream of it.**

## Data notes

- **Source:** thirty full-history conversation reads (`analysis/personas/course_pilot/P1–P30.txt`), fourteen completed 4 September and sixteen completed 9 September 2026. Each reader worked blind on one contact, with no access to the others' work and no shared context.
- **Verification:** every number below was re-derived directly from `data/clean_message_data.csv` (587,408 Nigeria messages, 6,211 contacts, 15 August 2025 – 4 September 2026) rather than taken from the reads. Where a read reported something that could not be reproduced at population scale, it is marked as such and not counted.
- **Sampling:** the thirty are not a random sample. The first fourteen were drawn across a pre/post bot-era split and course-progression status; the sixteen were stratified deliberately towards Wellbeing users, quiz-active users, module-completers, and contacts with no events at all. Population figures are full-population; the reads are illustrative of mechanism, not of prevalence.
- **Out of scope:** no teacher was interviewed. Ecuador and Niger are not covered. The post-v4 window (31 August onward) holds only five days of data.
- **Safeguarding:** across all thirty reads, no safeguarding concern was raised requiring referral. Two reads noted a teacher sharing a personal name shortly after the bot's own warning not to — a data-protection observation, not a safeguarding one.

## What this evidence can and cannot reach

It can establish **that** things happened, at what scale, and in what order. It cannot establish **why**. No teacher was asked anything. A message log holds no tone, no classroom, no airtime balance, no school calendar — and every read that met a silence said so rather than attributing it. Where this note says a teacher was bounced out of a course, that describes the sequence in the record; whether it caused them to leave is exactly what the record cannot show, and is named as an alternative each time.

## How independent the sources actually are

Stronger than usual, and worth stating plainly because it is the reason to trust the mechanism. Thirty readers worked separately on thirty different contacts with no sight of each other's findings; the same patterns recur across contacts that share nothing but the product. That is different populations through the same instrument. The population checks then used a **different** instrument — direct text search of the raw message log — to size what the reads had described. Two independent routes reaching the same place is the real thing, not two analyses of one dataset agreeing.

---

## Finding 1: Teachers are not drifting out of courses. They are being sent back to the start, repeatedly, and many keep coming back anyway.

Against a denominator of all 6,211 Nigeria contacts, two independent measures of the same thing agree. **925 (14.9%) have been asked the onboarding gender question on a second occasion** — a full re-onboarding, not a partial replay — with 284 asked three or more times. **1,179 (19.0%) have received the privacy and AI-disclosure sequence on two or more separate occasions**, more than a day apart, with 371 on three or more. Those two land in the same 15–19% band by different routes, which is the reason to believe either. Separately, **991 (16.0%) have had a substantive request of their own — fifteen characters or more, so a real question rather than a menu tap — answered with "that is not a valid option."** Of everyone who ever reached the Classroom Management Module 1 opening, **638 of 1,834 (34.8%) saw it more than once**, the maximum being thirty-six times. And of 3,191 contacts who hit the "Ready to begin?" gate two or more times, **3,157 (98.9%) had already had a real exchange with the bot before it started intercepting them** — this is not people stuck at the front door on arrival, it is people being returned to it.

Two of these figures were larger in the first draft of this note and were cut after checking. A count of consent-notice *messages* gave 48.3%, but the median gap between a contact's repeats was under two seconds — the notice arrives split across several messages, so most of that figure was one delivery counted twice, not a re-onboarding. A count of all invalid-option rejections gave 27.2%, but that included teachers who genuinely typed something unusable, where refusing it is correct behaviour; 16.0% is the share where a real request was refused.

The reads supply the mechanism the counts cannot. One teacher came back unprompted on three separate occasions, six weeks apart, each time with a real question, and was returned to consent screens instead of her module; her question was never answered. Another replied with the same menu digit on four occasions across six weeks and was rejected every time. A third reached Classroom Management Module 1 five times in seven months and never once got past its introduction. A fourth returned after 173 days to a bot that introduced itself from scratch with no reference to the module she had left open. A fifth asked to continue to the next module, received an empty message and a restart from the welcome screen, tried twice to redirect it, was ignored both times, and stopped for fifteen days.

**What else could explain it:** the counts measure bot behaviour, not teacher response — a teacher may be untroubled by repetition, and several complied with it without complaint. Re-onboarding may be intended in some cases (a genuine profile refresh after a long absence). Some repeat consent sequences may be a delivery-layer artefact rather than a state fault. And the causal claim in the other direction is unavailable: we cannot show that being bounced caused anyone to leave, only that both happened, in that order, at this scale.

**Confidence:** High for the counts, Medium for the interpretation. · **Basis:** the reads were produced before this question was framed; the population counts were computed to test what they described. · **Instrument:** direct text search of the raw message log — not a detector, so not exposed to the drift documented elsewhere. Counts are lower bounds: where the bot varies its wording, a text match undercounts.

## Finding 2: Most of what teachers do with aprendIA is not course-taking, and my own measures either miss it or file it as nothing.

**Roughly three in ten sessions containing an unambiguous teacher question or request are classified "General engagement"** — the residual catch-all — rather than any of the four session types built to describe exactly this (Question asking, Quick question, Lesson/Content request, Translation request). That figure holds across three independently-drawn definitions: 29.3% of the 1,725 sessions opening with an explicit question mark, 29.8% of the 1,613 that also run to 25 characters or more, and 29.4% of the 3,490 opening with an explicit request verb ("give me", "I need", "lesson plan"). A looser definition — any message containing a question word — gives 46% of 11,103 sessions, but that almost certainly over-includes (a module answer containing "what" would qualify), so **29–30% is the number to use and 46% is an upper bound, not a finding.** Independently of any definition, "General engagement" is **the largest single category in the whole taxonomy at 30.2% of all Nigeria sessions (17,267 of 57,081)** — bigger than Module progression (7.2%), Lesson/Content request (5.7%), Quick question (5.3%) and Question asking (2.5%) combined. Separately, the event schema produces **no event of any kind** for free-text assistant help: it fires for a course, a quiz, a Solve-a-Challenge delivery or a Toolkit item, but a teacher asking for a lesson plan or a Hausa translation outside a menu generates nothing, because no event type exists for it.

At least twelve of the thirty reads show the same trajectory: a genuine course start, then a permanent switch to on-demand help that never returns to the course. One teacher's reader described it as engagement that "did not decay; it changed genre" — structured course-taking, then lesson planning on request, then single-word dictionary lookups, across ninety-nine days with no gap longer than a month. Another abandoned her course within four weeks and then used the bot as a reference desk across four subjects and four grade levels for three months, her question load heaviest *after* she stopped learning. A third spent eleven of seventeen sessions on Arabic and Hausa question-answering, which his reader noted was "the product's least-designed surface" carrying "almost all the value." A fourth sent roughly 800 of his 938 messages as dictionary, translation and homework-help requests.

**What else could explain it:** the classifier's failure and the behaviour are separable — teachers might behave this way regardless, and the miscounting neither causes nor proves it. Some share of "General engagement" is genuinely unclassifiable rather than misfiled, and every figure here rests on a text match identifying what counts as a question, which is the same class of instrument this project has repeatedly found fragile. Whether this drift represents unmet demand for courses or satisfied demand for something else cannot be told from a log — the same teacher who abandons a module and asks for a lesson plan might be underserved or perfectly served.

**Confidence:** High for the measurement gap — the 29–30% holds across three separately-drawn definitions, and the "General engagement is the largest category" figure depends on no definition at all. Medium for prevalence of the behaviour, which rests on twelve of thirty non-randomly-sampled reads. · **Basis:** the reads surfaced the pattern before it was framed as a question; the session-type counts were computed afterwards to size it, and the robustness check that cut the headline from 46% to 29–30% was run before this note was circulated. · **Instrument:** `session_type` is unvalidated — its 55.3% figure is agreement between two classifier passes, not accuracy against any truth set, and multiple reads found it labelling question-heavy teachers with zero question sessions.

## Finding 3: Bot changes ship without documentation, so defects like the two above run against real teachers for months before anyone notices.

Three separate changes to the bot's wording and structure (around November 2025, April–May 2026, and v4 on 31 August 2026) were each discovered retrospectively, by noticing that measurement had broken and tracing backwards — not from any release note. The canonical source of truth for the bot's own scripts and course content was last updated on 1 July 2026, which predates the most recent release entirely; we have no document describing what v4 changed. The concrete cost is visible in this note: **the gate defect in Finding 1 is still firing in the five days of data since v4 shipped — 35 contacts, of whom 34 (97%) had prior real engagement, the same rate as before** — so had we accepted a general "that's addressed in v4," we would have been wrong, and had nobody read these conversations, nobody would have known either way.

**What else could explain it:** documentation may exist outside the repository we hold. The three transitions may have been communicated verbally at the time and simply not recorded where the data team could find them. And the absence of an early-warning system is not the same as the absence of anyone noticing — teachers may have reported these issues through channels this evidence cannot see.

**Confidence:** High. · **Basis:** produced before this question was asked — this is the same obstacle that has repeatedly derailed detector work over the past several months. · **Instrument:** not applicable; this is a claim about process, not a measured quantity.

---

## Ready to act on

| # | Issue | Do this | The limit that travels with it |
|---|---|---|---|
| 1 | Reselecting a course from the menu restarts it at Module 1 rather than resuming saved progress. 638 of 1,834 contacts who reached the Classroom Management opening saw it more than once; one saw it 36 times. | Fix progress persistence on course reselection. This is the single highest-volume defect in the note. | Verified as bot behaviour, but its effect on retention is not established — some of those 638 may have intended to restart. |
| 2 | The onboarding gate intercepts teachers who are already past onboarding, returning real requests to "Ready to begin?" instead of answering them. 3,157 of 3,191 affected contacts (98.9%) had prior real engagement; still firing post-v4. | Stop the gate triggering for contacts with a completed profile, and never let it swallow a substantive request. | We cannot show this caused anyone to leave; several teachers complied and continued. |
| 3 | Substantive requests are rejected as invalid menu input. 991 of 6,211 contacts (16.0%) have had a real question of their own — fifteen characters or more — answered with "that is not a valid option." One teacher's fifth onboarding question rejected five consecutive numbered answers before accepting the same option typed as words. | Never refuse a substantive message as invalid input; route it to the assistant rather than the menu matcher. | Some rejections may be a delivery-layer artefact — a tapped button arriving as unmatched text — which would change the fix, not the symptom. |
| 4 | "General engagement" is the largest session category (30.2% of all sessions, 17,267 of 57,081) and absorbs 29–30% of unambiguous questions and requests. | **Mine to fix, not the product team's.** I built these instruments; the gap is in my taxonomy, not in anyone's product decision. Build event types for free-text assistant help; fix or replace the session classifier. | The classifier has no truth set, so I can say it misfiles in this direction but not how wrong it is overall. |

## Ready to test

| # | Hypothesis | Design |
|---|---|---|
| 1 | Being sent back to the start reduces subsequent engagement. | Compare forward activity for contacts who hit a re-onboarding against matched contacts who did not, matched on prior engagement and tenure. Note: a naive comparison is confounded — being re-onboarded requires having returned at least once, which selects for engagement. This needs the matching, not a raw split. |
| 2 | Lighter options retain teachers better than course-starting (Q-054). | Retention cut of contacts whose first substantive use was Solve-a-Challenge or Toolkit against those who started a course, from the event schema. Data is in hand. |
| 3 | Open-ended reflection prompts are where teachers stop. | Four reads independently noted a teacher stopping at a reflection prompt, one whose two engaged episodes both ended at the identical prompt with an average sent-message length of 4.3 characters against 111 received. Count where in a module sequence teachers last respond, across all module deliveries. |

## Blocked, and the fix

| Blocked | Fix |
|---|---|
| Whether the wellbeing course was ever advertised using the reading course's description. Four independent readers reported this in May–June 2026; the menu text now reads correctly and we cannot reproduce it. | Ask Bianca directly whether this was changed. Separately: readers were instructed not to quote verbatim, which is why four sightings left no searchable string — the reader brief has been amended so bot-side text is now quoted exactly. |
| Whether teachers noticed being re-onboarded, and what they concluded. | Interviews. Every read that met a silence named this as the question it could not answer. |
| How wrong the session classifier actually is. | The labelled gold standard (`event_schema_validation_plan.md`, drafted, not started). Without it we can say the classifier misfiles questions, not by how much. |

## What we are setting aside

Several single-contact observations are not carried into the findings because they were not checked at population scale: a "Continue Course" instruction resuming the wrong course, a quiz question silently skipped after an off-topic reply, and a fifteen-hour silence following a course name typed as free text rather than tapped. Each is real in its record and each may be systemic, but one contact is not evidence of prevalence and this note does not treat it as such. They go to Bianca as a bug list, separately from this note.

## The strategic question this note surfaces

Finding 2 puts usage evidence behind a question the team has already recorded and not resolved: **Q-003 — is aprendIA a finite professional-development product or a lifetime companion; a training tool or a pedagogical mentor?** Until now that has been a framing discussion. It now has numbers attached, and they point away from the course model: the largest category of real use is on-demand help, and the course funnel describes a minority of what teachers do.

There are two readings and they imply opposite things. On the first, the drift is the product discovering its actual market — teachers want a teaching assistant, they are using it as one, and the course architecture is scaffolding that has served its purpose and now mostly generates drop-off statistics. On that reading the fix is to instrument and improve what teachers already do, and to stop treating course non-completion as failure. On the second, the drift is a symptom: teachers wanted training, could not get through the door (Finding 1), and settled for whatever the bot would reliably give them. On that reading the on-demand usage is a workaround, and fixing the course experience would pull people back to it.

The evidence in this note cannot separate these, and neither reading is safe to assume. What can be said is that both are consistent with the data, and that the registry's own note on Q-003 is right that it must be resolved before disengagement metrics can be locked — because the two readings disagree about what counts as disengagement at all.

## What we still need to answer

| Question | What is needed |
|---|---|
| Q-008 — what prevents progression from module 1 to module 2 | Finding 1 offers a mechanism the data supports (teachers are returned to the start) that competes with the existing content/difficulty/value hypotheses. Interviews to separate them. |
| Q-038 — does absent progress tracking contribute to drop-off | Sharpened by Finding 1: progress is not merely invisible to teachers, it is in some cases actively discarded. Session-sequence analysis, then interviews. |
| Q-054 — do lighter options retain better than courses | Testable now from the event schema; see Ready to test #2. |
| Q-051 — where in the course path teachers drop | Partially answered; Finding 1 suggests a share of apparent drops are re-entries that failed. |
| Q-003 — training tool or pedagogical mentor | Team decision, not a data question. This note supplies the usage evidence it was waiting on. |

## Implications

- **Product:** Bianca should fix course-progress persistence on reselection, because 638 of 1,834 contacts who reached Classroom Management Module 1 have been served its opening more than once.
- **Product:** Bianca should stop the onboarding gate intercepting teachers with completed profiles, because 3,157 of 3,191 affected contacts had already engaged before it began returning their requests unanswered, and it is still doing so five days after v4.
- **Product:** Bianca should stop the menu matcher refusing substantive messages, because 991 of 6,211 contacts (16.0%) have had a real question of their own answered with "that is not a valid option."
- **Product:** the team should adopt a written change record for bot releases, however light, because the defects above have been running against teachers for months and we found them by reading conversations rather than by being told anything changed.
- **Programme:** the team should resolve Q-003 before any further engagement target is set, because the largest category of real use sits outside the model those targets assume.
- **Data (mine):** I should build event types for free-text assistant help and fix the session classifier's handling of questions, because 29–30% of unambiguous question sessions are currently filed as "General engagement" and none of the free-text help produces an event at all. To be explicit, since Finding 2 could be read either way: the measurement gap is mine, not a consequence of any product or programme decision. The behaviour it fails to count would be happening regardless.
