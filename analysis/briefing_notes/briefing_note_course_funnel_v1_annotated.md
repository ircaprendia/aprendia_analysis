---

editor_options: 
  markdown: 
    wrap: sentence
---

# aprendIA briefing note — onboarding and the course funnel

*Philip Blue — 2026-07-10*

*Questions informed: engagement depth, course completion, early identification (map to registry UIDs before circulation)*

*Status: Draft — number to confirm (provisional #04)*

------------------------------------------------------------------------

## In a nutshell

Onboarding reaches nearly every teacher; the course itself reaches almost none of them. 86% of contacts with any activity answer at least one onboarding question — it is the broadest and most reliable thing we record. Engagement then narrows sharply: of 2,583 teachers who start a course, 394 (15.3%) reach a quiz, and 54 (2.1%) finish a whole course. The loss is front-loaded, concentrated before the first quiz. Onboarding also gives us the first behavioural link to who stays — teachers who answer more onboarding questions lean towards the committed-user cluster — though that link is partly built into how the clusters were defined and needs a clean test. The team must decide whether the pre-quiz drop is a content problem to fix or a measurement artefact to discount; the data cannot yet tell the two apart.

------------------------------------------------------------------------

## Data notes

- **Source:** `data/nigeria/event_schema.csv`, built 2026-07-10 (detector v2; LLM prompt versions onboarding v1.2, quiz v1.2, module v1.1, toolkit v1.0). 27,170 resolved events across 4,269 Nigeria contacts.
- **New capability:** every event_schema contact now joins to `contacts_data` on `contact_id`, so course and onboarding facts can be crossed with engagement, cluster, and demographics for the first time. The onboarding-cluster link below is the first use of that join.
- **Reliability differs by layer.** Onboarding enum values are the firmest (median model confidence 0.98). Quiz course-attribution is the softest — 84% LLM-assigned, median confidence 0.75. Completions carry a course tag only 62% of the time. Course starts are regex-detected and deliberately coarse.
- **Like-for-like limit:** funnel milestones come from different detectors, so cross-milestone ratios mix real drop-off with differences in detection recall. Course-agnostic totals are firmer than per-course splits.
- **Not covered:** why teachers stop, and where inside a module they stop. No gold-standard accuracy measurement exists yet — all figures are single-rater first-pass.

------------------------------------------------------------------------

[PB: before anything, else, I think we need to explain what the event_schema is, how we built it, and how we used it, as well as other possible use cases.]

[PB: Overall, can you make suggestions for visualisations we could use. Look at the other viz from the dahsboard and the briefing notes to get a sense.]

## Finding 1: The funnel loses most starters before the first quiz

[PB: I think this needs more disaggregation. Which courses does this affect? Which courses are more popular. And we need to be careful of the timings because of different course versions. But overall it would be nice to be able to say something like, reading was the most popular course people chose to start, but once started, people explored maths much more thoroughly. Additionally, things switched around once the new courses were added at x date. And in any case, all that pales, becuase by far the most popular option is the challenge option. And then can we hypothesise why that might be the case? What would we need to change, improve, pivot, etc.? What tests could we implement to really find this out?]

Of 2,583 contacts who started a course, 394 reached a quiz — a drop of 85% at a single stage. The later stages lose far less in relative terms: 394 quiz-reachers become 240 module-completers (a 39% fall) and 54 course-completers. So the start-to-quiz gap is not one step among several; it is where the funnel is decided. In absolute terms, 2,189 teachers started something and left before the product's first checkpoint.

**Possible explanations (not yet tested):** - The path to the first quiz is too long or effortful, and teachers leave mid-module before reaching it. - Starts are cheap — a menu tap, not a commitment — so the denominator is inflated by teachers who never intended to continue. - Quiz detection undercounts, recording fewer quiz-reachers than truly occurred. - Teachers get what they came for before the quiz and leave satisfied, so the drop is not failure.

**Confidence:** High for the shape, Medium for the exact rate. An 85% loss survives every detection caveat — no plausible recall gap closes an order-of-magnitude gap — but the precise percentage moves with how starts and quizzes are counted.

------------------------------------------------------------------------

## Finding 2: Onboarding depth leans towards the teachers who stay

[PB: this seems to conflate the onboarding methods. I think we need to say that onboarding was initiall x and changed to set of quesitons y, and that happened at z date. Also that onboarding is meant to be obligatory, the bot is meant to insist on it, but doesn't. Also confirm if that is true, still true, only at the beginning, etc. Additionally, it's not much of a finding to say that people who engage (do courses), engage (do onboarding). It would be much more interesting to consider, is onboarding a blocker? Does onboarding give us useful information to tailor content? Is the bot refering back to onboarding content? Does it remember it? If it's not useful and if it's a blocker, and if it doesn't give us useful info, why are we using it? I would also be interested to understand if the onboarding, for example, reliably tells us the gender of a user? In the initial analysis, we found that in a few people, the reported one gender and then another.]

[PB: should we give summary data on what the onboarding answers show us?]

Onboarding is the one layer that reaches nearly everyone — 3,665 of 4,269 active contacts (86%) answer at least one of the nine profile questions — and it is the first behaviour that tracks with engagement tier. Teachers in the committed-user cluster answer more onboarding questions than occasional users: a mean of 5.4 questions against 3.8, though the medians sit closer, at 6 against 5. The lean is real but modest, not a clean divide.

**Possible explanations (not yet tested):** - Answering onboarding is an early act of investment, and the same disposition drives later engagement. - The relationship is partly circular: the clusters were defined using an onboarding-adjacent feature (number of onboarding sessions), which correlates 0.57 with the question count used here. - It is not simply a volume effect — onboarding depth correlates only 0.31 with total message count, so it is not just "active people answer more."

**Confidence:** Medium for the gradient, Low as a usable predictor. The lean is genuine and not merely a proxy for talkativeness, but it is partly built into how clusters were defined and has not been tested out of sample. What can be said: onboarding depth is a candidate early-identification signal, available at the first interaction. What cannot yet be said: that it predicts who becomes a committed user.

------------------------------------------------------------------------

## Finding 3: Classroom management draws the crowd and converts the worst

[PB: this partly resolves my comment from finding 1, but I think it needs the temporal lens. Did the classroom toolkit essentially replace the course? Was it a better implementation of it?]

Classroom management is the most-started course by a wide margin — 1,800 starts, against 752 for Reading and 681 for Maths. It converts those starts into finished courses least often: 4 course completions, against 23 for Reading and 22 for Maths. It is not that it produces no completions — it records 122 module completions, more than either other course — but teachers finish pieces of it rather than the whole. Reading and Maths, roughly a third the size at the top, each end with five times the course completions.

**Possible explanations (not yet tested):** - Classroom management is longer or has more modules, so completing all of it is a higher bar. - Its starts are the cheapest — if it sits first or as a default in the menu, it collects taps that carry no intent. - The content genuinely fits teachers less well than the numeracy and literacy courses.

**Confidence:** Medium. The direction is clear, but per-course completion counts are floors, not totals — only 62% of completions carry a course tag, and 31 of 85 course completions are untagged entirely, so some of the apparent shortfall could sit in the untagged pool.

------------------------------------------------------------------------

## The strategic question this briefing surfaces

The funnel tells us *where* teachers are lost but not *why*, and the gap between those two is where content decisions live. Two readings fit the same data and imply opposite moves.

**Theory A — the pre-quiz journey is the problem.** If teachers genuinely intend to learn but leave before the first checkpoint, the content is losing them in the opening minutes. That argues for front-loading value, shortening the path to the first interaction, and treating the first quiz as something to reach quickly rather than earn slowly.

**Theory B — the starts are not real.** If a large share of starts are menu taps without intent, the 85% loss is partly a measurement illusion, the truly engaged base is smaller than 2,583, and its downstream conversion is healthier than the headline suggests. That argues against redesigning content for a drop that was never real engagement — and for fixing the instrumentation first.

Onboarding offers a third angle rather than a fourth [PB: third?] theory. If onboarding depth does predict who stays — once tested cleanly — it becomes a lever available before the course even begins: the product could tell early who is likely to drift and intervene at onboarding rather than after the loss. That is worth a deliberate test, because it is the one signal we hold at the first interaction. None of this is separable with what the event schema currently records: it captures milestones reached, not the message at which a teacher went quiet, and it carries no signal of whether a module was clear, too long, or off-target.

[PB: Strategic question: are courses the right thing for us to focus on. If only 23 people have completed reading and 22 maths (are they same people, by the way? what do we know about them?) out of 900 power users, should we be prioritising something else? Other aspects of the bot? Targeted course improvement?

------------------------------------------------------------------------

## What we still need to answer

| Question | What is needed |
|------------------------------------|------------------------------------|
| Where inside a module do teachers stop? | Per-step progression events; the schema records milestones, not the drop-point |
| Does onboarding depth predict cluster out of sample? | Re-fit clustering on event_schema; test onboarding-time depth against held-out cluster labels (Scale-up cohort) |
| Are Classroom management's 1,800 starts intent or menu default? | Start-source analysis + the onboarding menu-tap fix (pathway strings currently mis-paired as answers) |
| Is per-course quiz attribution trustworthy? | Gold-standard truth set — 84% of quiz course-tags are LLM-assigned and uncertified |
| Does the tagging gap hide Wellbeing or other completions? | Completion cross-session carry-forward (would lift tagging from 62% toward \~85%) |

------------------------------------------------------------------------

## Implications

- **Product:** The content team should treat the start-to-first-quiz path as the priority design surface, because 85% of starters never get past it — downstream module polish reaches only the 15% who arrive.
- **Product:** Test onboarding depth as an early-identification signal before building on it, because it leans towards committed users but the lean is modest and partly circular.
- **Product:** Classroom management's module structure warrants review, because it yields 122 module completions but only 4 course completions — teachers finish parts and abandon the whole.
- **Programme:** Report per-course completion as a floor, not a total, because only 62% of completions currently carry a course tag.
- **Programme / data:** Build the gold-standard truth set before any per-course figure is quoted externally, because the quiz attribution underneath it is single-rater and uncertified.

------------------------------------------------------------------------

*Analysis in R. Data: `data/nigeria/event_schema.csv` (build manifest `event_schema_build.json`, 2026-07-10). Funnel + precision checks: `ai_led_analysis/event_schema/checks/`. Onboarding-cluster join: contact_id → `contacts_data.csv`. Move to Dropbox deliverables when final.*
