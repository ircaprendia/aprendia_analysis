---
editor_options:
  markdown:
    wrap: sentence
---

# aprendIA briefing note — the event schema and what it lets us see

*Questions informed: engagement depth, course completion, early identification (map to registry UIDs before circulation)*

------------------------------------------------------------------------

## In a nutshell

The event schema is a "database" that records, for every aprendIA (Nigeria) user, a standard set of data points, such as their answers to onboarding questions and which courses they started.
For the first time this allows for detailed analysis of the paths that users take.
This briefing gives a general overview of the analysis we've been able to do so far.

The aprendIA bot changed generation around May 2026, and teacher behaviour changed with it.
The old bot offered a course or a question.
The new one offers a course, solve a challenge, or a classroom toolkit.
Once the new options appeared, course-starting fell from 69% of teachers to 46%, with ad-hoc help (teachers asking for direct problem-solving) absorbing most of that shift and the classroom toolkit a smaller addition.

This reframes the aprendIA picture.
The course funnel still leaks heavily—of 2,583 course-starters, 15.3% reach a quiz and 2.1% finish a course—but that leak is now one story among several, concentrated in the Scale-up intake, which reaches a quiz 8.5% of the time against the Pilot's 35.9% even after a tenure control.

Finishing a course is a genuinely elite behaviour, validated against course-blind clustering: 96% of the 54 completers are top-cluster teachers, and not one came from the new bot's onboarding generation.
Onboarding reaches 86% of teachers but is unenforced and a weaker signal than it first appeared.

The strategic question is no longer "why does the funnel leak." The product has already pivoted toward lighter content.
The real questions are whether this leakage matters, whether to keep building courses, whether to test them differently, or whether to pivot away from them.

------------------------------------------------------------------------

## What the event schema is, and how to read this note

The event schema is a single table in which each row is one detected behavioural event—a course start, a quiz interaction, a reported class size, a delivered challenge.
It was built in two tiers.
A code-based detector catches events with fixed, reliable bot wording.
An LLM resolver classifies the ambiguous remainder, returning a value and a confidence score.
The current build holds 27,170 events across 4,269 Nigeria contacts, spanning 2025-08-15 to 2026-07-09.

Now for every user, in addition to message-level metrics like number of messages per week, we can see permanent data about aprendIA use by that user.
Note that the detectors differ in recall: `course_start` is fully tagged to a course (ie, we know when someone starts Reading, for example), but `module_complete` and `course_complete` carry a course tag only 60% and 63% of the time, so per-course completion counts are floors, not totals (ie, we know that someone completed *a* module, but we can't always tell which course and which module).

One method rule governs the whole note: **option uptake is measured only among teachers who were offered that option.** Because the bot's menu changed, comparing "who chose the toolkit" against the whole population would be meaningless—most teachers were never shown it.
Every uptake figure below uses an exposure-correct denominator.

------------------------------------------------------------------------

## Data notes

- **Source:** `data/nigeria/event_schema.csv`, built 2026-07-10 (detector v2; LLM prompt versions onboarding v1.2, quiz v1.2, module v1.1, toolkit v1.0).
- **The bot-version cutover is inferred, not confirmed.** The \~May 2026 date comes from event fingerprints (below), not a deployment record.
- **Reliability differs by layer.** Onboarding enums are firmest (median confidence 0.98); quiz course-attribution is softest (84% LLM-assigned, median 0.75); completions carry a course tag 60–63% of the time.
- **No gold-standard accuracy measurement yet.** All figures are single-rater first-pass. The truth set is in progress and must precede any per-course figure quoted externally.
- **Not covered by the schema:** why teachers stop, where inside a module they stop, and whether the bot uses onboarding answers to tailor or recall content. Those are product questions, flagged where they arise.

------------------------------------------------------------------------

## Finding 1. The bot changed generation around May 2026

We can broadly see two generations of the aprendIA bot in the dataset.
It appears that the bot version change occurred around May 2026, in a slightly staggered fashion, rather than a clean switch.
Before \~May 2026 the bot mostly ran an older six-question onboarding script and a two-way menu—take a course, or ask a question.
From \~May 2026 the newer five-question onboarding script and three-way menu—course, solve a challenge, or classroom toolkit—became the norm.
The inflection is sharp.
New-onboarding events—answers to the questions only the new five-question script asks, such as class size or learner level—rise from 7 to 1,241 between April and May.
New-menu content (Solve-a-Challenge plus toolkit) climbs from near-zero to \~180 over the same window, exactly as old-onboarding events fall from 121 to 9.
But the new features were trialled in small numbers from late 2025—Solve-a-Challenge first appears in September 2025—so the change is a steep ramp, not an overnight flip.

The population divides accordingly.
Of contacts with any event, 2,788 were active only under the old bot, 956 only under the new bot, and 463 straddle both—active on either side of the \~May cutover.
Separately, 410 contacts answered questions from both onboarding scripts, so they were re-onboarded when the version changed.
Whether that was a deliberate re-onboard on rollout or a reset is a question for Bianca.
So a majority never saw the toolkit or the challenge option at all, which is why every uptake figure below is measured against the population actually exposed to the feature.

**Confidence:** High that two generations exist and roughly when they switched.
Medium on the exact date—it is inferred from event fingerprints, not a deployment log, and a small testing tail of new-bot events predates the main cutover.
The onboarding-script generation is a visible proxy for the wider version change (menu, content logic), not a direct record of it.

------------------------------------------------------------------------

## Finding 2. When the new options appeared, the course lost ground—mostly to ad-hoc help

Course-starting fell as the new options arrived, and ad-hoc help rose in popularity.
Among teachers active only under the old bot, 69% started a course and 30% used the ad-hoc help path (then framed as "ask a specific question").
Among teachers exposed to the new bot, course-starting dropped to 46% while ad-hoc help—the same pathway, now split between asking a question and the new "Solve a Challenge"—rose to 46%.
So under the new bot, course and ad-hoc help draw teachers equally.
The classroom toolkit, genuinely new, reached 13%.

| Path                       | Old bot (n = 2,788) | New bot (n = 1,419) |
|----------------------------|---------------------|---------------------|
| **Course**                 | 69%                 | 46%                 |
| **Ad-hoc help** *(merged)* | 30%                 | **46%**             |
| — specific question        | 29%                 | 37%                 |
| — Solve a Challenge        | 1%                  | 15%                 |
| **Classroom toolkit**      | *not offered*       | 13%                 |

Read the table with the split in mind.
"Ad-hoc help" merges the old menu's "specific question" with the new menu's "Solve a Challenge" — the same behaviour (a teacher wanting direct help, not a curriculum), slightly modified and renamed across generations.
The 23-point fall in course-starting is matched almost entirely by the rise in ad-hoc help, **not** the toolkit: teachers didn't stop wanting the bot, they shifted from structured courses to asking it to solve a problem now.
This is the exposure-correct version of "lighter content displaces courses," firmer than a time-series because it compares like-exposed populations.

**Confidence:** Medium-high for the direction and magnitude, Low for the causal reading.
The uptake shift is clear and denominator-correct.
One caveat on the merge, sharper than a source mismatch.
The old bot had a "Specific Question" menu button, a real pathway choice.
The new bot dropped it: teachers now ask free-text questions inline, and the bot answers without returning them to a menu.
So the new-bot 37% is measured behaviourally, from the session classifier, not from a menu selection—and it overlaps with the course path rather than excluding it.
Solve-a-Challenge and the toolkit remain crisp, event-detected choices.
The specific-question half does not, so the ad-hoc total merges two different constructs across the two generations.

------------------------------------------------------------------------

## Finding 3. Within the course path, the funnel narrows dramatically before the first quiz

For teachers who do start a course, the funnel loses most of them before the first module quiz.
Of 2,583 course-starters, 394 reach a quiz—a fall of 85% before the product's first checkpoint.
Later stages lose less in relative terms: 394 quiz-reachers become 240 module-completers and 54 course-completers.
The start-to-quiz gap is where the funnel is decided.

Per-course, the popular course converts worst.
Classroom management is the most-started by a wide margin, at 1,800 starts against 752 for Reading and 681 for Maths, yet it reaches a quiz only 8.5% of the time, against 19.5% and 21.6%.
Classroom management draws the crowd.
Maths is explored most thoroughly.

| Course | Started | Reached a quiz | Quiz rate | Completed a module | Completed the course |
|----|----|----|----|----|----|
| Classroom mgmt | 1,800 | 153 | 8.5% | 122 | 4 |
| Reading | 752 | 147 | 19.5% | 70 | 23 |
| Maths | 681 | 147 | 21.6% | 83 | 22 |
| Wellbeing | 169 | 19 | 11.2% | 1 | 0 |

Read these as independent milestones, not a nested funnel.
Each column comes from a separate detector, so "completed a module" is not a subset of "reached a quiz"—and neither is "passed the quiz," which is a different measure (correct-vs-incorrect answers) not shown here.
Where a module ends in a quiz the nesting does mostly hold—99% of Maths and 94% of Reading module-completers reached a quiz—but only 80% of Classroom management's did, a hint the courses are not structured identically.

The collapse belongs to one cohort, and it is not recency.
The Pilot reaches a quiz 35.9% of the time; the Scale-up cohort, 8.5%.
Restricting to starters with at least eight weeks of tenure—Scale-up's median is 24 weeks—leaves the gap unchanged.
It aligns with cluster (occasional users reach a quiz 4.4% of the time and complete nothing; power users 37.8% and 7.8%) and gender (women reach a quiz 17.4% of the time against men's 10.7%).
Cohort is not the same as bot generation—the Scale-up intake spans both—but the two correlate, and the pattern is the same on either cut.

**Confidence:** High for the shape and cohort split, Medium for exact rates.
An 85% loss survives every detection caveat, and the Pilot–Scale-up gap survives a tenure control.

------------------------------------------------------------------------

## Finding 4. Finishing a course is elite—and largely a behaviour of the old bot

Fifty-four people finished a whole course.
Every one is a power user, and they are unrepresentative: 57% are women against 30% of non-completers, only 22% come from the Scale-up cohort, and their median message count is 844 against 39.
Completion, as recorded, describes roughly fifty unusually intensive teachers, not the programme.

This is not a definitional artefact.
The clusters are partly built on course-progression features, so completers could land in the power cluster by construction.
Re-fitting the clustering with every course-progression feature removed—leaving only message volume, session timing, and engagement pattern—still places 52 of the 54 completers (96%) in the top cluster, where the completion rate is 3.8%.
So the concentration is a real property of engagement intensity.
Even among the 924 power users, only 5.8% complete anything, and the completers split across courses rather than forming one dedicated core: 23 finished Reading, 22 Maths, 4 Classroom management, and only 5 finished both Reading and Maths.

Completion is also concentrated in the old bot.
Of the 54 completers, 36 came from the old onboarding generation and 16 from teachers who saw both scripts; **none came from the new-generation-only group.** The honest reading is not that the new bot cannot produce completions—those teachers are recent, had ad-hoc help and the toolkit as alternatives, and started courses at 46% rather than 69%, so the confound is threefold.
The defensible statement is that the new bot redistributes teachers toward ad-hoc help and the toolkit and away from course completion, consistent with Finding 2.
One confound dominates the generation split.
The new-bot-only population is almost entirely Scale-up—950 of 956—and the Pilot cohort received exceptional hands-on facilitation the Scale-up intake did not.
So "no completer came from the new bot" is inseparable from "the new bot's teachers are Scale-up teachers with less support." Whether that facilitation could be scaled is an open question, listed below.

**Confidence:** High that completion concentrates among the most intensive users, now that the circularity objection is answered.
Medium on per-course counts (60–63% of completion events carry a course tag).
The generation split is directional, not causal, given the recency-and-alternative confound.
Caveat on the re-cluster: it omits the production tenure cap, slightly favouring long-tenure Pilot users.

------------------------------------------------------------------------

## Finding 5. Onboarding is broad and unenforced—and a weaker signal than it looks

Onboarding reaches nearly everyone—3,665 of 4,269 contacts (86%) answer at least one question—but it is not enforced.
Of 2,583 course-starters, 552 (21%) answered no onboarding at all yet still reached a course.
These bypassers are overwhelmingly Scale-up: 531 of 552.
Most started under the old bot—537 of 552 before May—across a wide window, with a median first start in late January 2026.
Almost none complete: 2 of the 552 finished a course.
Whether the bot was meant to insist is a product-history question.

The onboarding-depth signal is weaker than it first appeared, once the two generations are separated.
A flat "questions answered of nine" showed power users at 5.45 against occasional users' 4.29.
But no single onboarding asked nine: the old script asked six, the new one five, overlapping only on gender and grade.
A teacher could reach nine distinct answers only by being re-onboarded across the version change, as 230 contacts were.
So the flat count partly measures who was re-onboarded, not who engaged more.
Measuring completeness within a teacher's own generation collapses the gap: in the old script, power users complete 83% against 71%; in the new script, 72% against 76%—flat, if anything reversed.
Onboarding is closer to all-or-nothing (those who onboard finish 70–83% of it), and depth is a poor early predictor of who stays.
The apparent gradient was largely a generation artefact.

The answers themselves are consistent and content-rich.
Two cleanly-normalised enums carry a clear story: 70% of teachers report very limited or few materials, and 79% teach learners who need extra help or span mixed levels.
The modal class size is 50, and the most-reported main challenge is classroom management (18%) — mirroring exactly why that course draws the largest crowd.
Whether the bot uses this profile to tailor or recall content is not observable in the schema and should go to the dev team.
On gender: of 3,246 contacts reporting one, none gave a conflicting value across events, so onboarding gender is reliable; but the binary `female` flag in `contacts_data` disagrees for about 2% and cannot represent the 53 who answered "other" or "prefer not to say", so prefer the event-level value for any gender-disaggregated figure.

**Confidence:** High for reach, enforcement, the answer profile, and gender consistency.
Low for onboarding depth as a predictor — the corrected, generation-aware measure shows little signal.

------------------------------------------------------------------------

## The strategic question this briefing surfaces

The product has already changed.
The question is whether the roadmap should follow that shift or push back against it.

**Is the course still the right unit?** Course-starting fell to 46% under the new bot, and completion is a 54-person behaviour.
The lighter options rose sharply: Solve-a-Challenge to 15% and the toolkit to 13%.
Counting broader question-asking takes the ad-hoc total to 46%, level with courses—but that half is behavioural, not a clean menu choice.
If the product is drifting toward lighter, on-demand help, then judging it by course completion measures a shrinking part of what it does — and the ad-hoc help and toolkit paths may hold more of its real value.

**Was the pivot deliberate, and is it working?** Finding 2 shows the shift; it cannot show intent or effect.
If the shift to lighter, on-demand options was a considered response to the funnel leak Finding 3 documents, the next question is whether ad-hoc-help and toolkit users come back more than course-starters did.
If it was incidental, the leak still needs addressing on its own terms.

**Where should the course effort go, if it stays?** The leak is a Scale-up phenomenon and sits before the first quiz.
Fixing the opening minutes for the Scale-up intake would reach far more teachers than polishing later modules, which only the surviving 15% ever see.

Onboarding offers a lever before any of this, but a weaker one than hoped — the depth signal did not survive correction.
What the schema cannot say remains large: the message at which a teacher went quiet, and whether a module was clear, too long, or off-target.

------------------------------------------------------------------------

## What we still need to answer

| Question | What is needed | Owner |
|----|----|----|
| Confirm the bot-version cutover date | Deployment record for the new menu / onboarding script (\~May 2026) | Bianca |
| Were the new lighter options (ad-hoc help + toolkit) meant to replace course delivery, and do their users return? | Product history + a retention cut of lighter-option vs course users | Bianca / data |
| Why does the Scale-up intake convert 4× worse than Pilot, tenure aside? | Intake-process review; was Scale-up a bulk push? | Data + product |
| Could the Pilot's hands-on facilitation be scaled to the Scale-up intake? | Programme review of the Pilot support model and its cost | Programme / product |
| Is onboarding meant to be enforced? | Bot-flow history; the schema shows 21% bypass but not intent | Bianca |
| Does the bot use or recall onboarding answers? | Bot-design answer; not observable in the schema | Bianca / Jo |
| Where inside a module do teachers stop? | Per-step progression events | Data |
| Is per-course quiz/completion attribution trustworthy? | Gold-standard truth set (in progress) | Data |

------------------------------------------------------------------------

## Implications

- **Product:** Reconsider course completion as the headline success metric, given course-starting fell to 46% under the new bot and only 5.8% of power users complete anything. Track ad-hoc help and toolkit uptake alongside it.
- **Product:** Establish whether the pivot to lighter options is working — do ad-hoc-help and toolkit users return more than course-starters did? That decides whether to formalise it or treat it as a distraction from the funnel.
- **Product:** If courses stay, target the start-to-first-quiz path for the Scale-up cohort, where 85% of the loss sits.
- **Product:** Review why Classroom management draws the largest crowd yet converts worst, given it is also teachers' top self-reported challenge — the demand is real even if the format is not landing.
- **Product / data:** Do not build on onboarding depth as an early signal; the generation-aware measure shows little predictive gradient.
- **Programme:** Report per-course completion as a floor, not a total (only 60–63% of completion events carry a course tag).
- **Data:** For gender-disaggregated figures, use the event-level reported gender, not the binary `female` flag.

------------------------------------------------------------------------

## Suggested visualisations

Following the dashboard and brief-03 idiom: `dash_theme()`, Inter type, the ramp palette (`docs/aprendia_palette_guide.md`).
Scripts would live in `ai_led_analysis/event_schema/checks/`.

1.  **Two-era pathway uptake (Finding 2).** Grouped bars, old bot vs new bot, for course / ad-hoc help / toolkit (with the ad-hoc split — question vs Solve-a-Challenge — shown as a stack), and the toolkit's "not offered" cell shown as absent rather than zero. Course in Violet, ad-hoc help in Teal, toolkit in Amber. The lead chart — it carries the whole reframe.
2.  **Bot-version timeline (Finding 1).** Monthly small-multiple lines of the fingerprint streams (old onboarding, new onboarding, Solve-a-Challenge, classroom toolkit) showing the May-2026 ramp. Establishes the axis the note hangs on.
3.  **Funnel step chart, faceted by cohort (Finding 3).** Four stages, one panel per cohort, Violet bars; Pilot tapers, Scale-up cliffs at stage two. Annotate 35.9% vs 8.5%.
4.  **Per-course slope: starts vs quiz rate (Finding 3).** A lollipop like brief-03 fig 1 — Classroom management high on starts, low on conversion; Maths the reverse.
5.  **Completer profile bars (Finding 4).** Paired bars comparing completers with non-completers on four normalised dimensions, completers in Green — makes "completion is elite" legible.

------------------------------------------------------------------------

*Analysis in R. Data: `data/nigeria/event_schema.csv` (build manifest `event_schema_build.json`, 2026-07-10). Funnel, disaggregation, re-cluster validation, generation-aware onboarding, pathway and bot-era exposure analysis: `ai_led_analysis/event_schema/checks/` (`course_funnel.R`, `briefing_disaggregation.R`, `recluster_validation.R`, `onboarding_generation_and_pathways.R`). Joins on `contact_id` → `data/nigeria/contacts_data.csv`. Move to Dropbox deliverables when final, after the cutover date is confirmed.*
