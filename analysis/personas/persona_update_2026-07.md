# User persona update — July 2026

*Philip Blue — 2026-07-20. Deliverable for EGC-498 (User persona updates + product deck). Anchored to the live deck `aprendIA Product Deck 2025-2026.pdf` (slides 29–33), not the June-3 markdown transcription.*

## State of the live deck (slides 31–32, v.1.0)

The two personas exist and are titled **Power Users** and **Occasional Users** (v.1.0). Their **Summary snapshot** boxes are filled — but with the old ~618-contact numbers (n = 139 / 479). Both the **Behavioral DNA** box (Motivators, Trigger hooks, Chatbot design tip, Dropout risk) and the **Usage mapping / Analytics** box (flows, ideal module starter, reward mechanism, analytics flags) are **empty** — field labels only. The persona avatars are blank.

So the update is three jobs: refresh the snapshot numbers, **fill the two empty boxes** (the real gap), and bump v.1.0 → v.2.0. The framing (slide 30) and principles (slide 29) hold and need no change.

## What the current data changes

Both personas remain behavioural, not demographic — both groups report the same field reality: 70% teach with very limited or few materials, 79% teach learners who need extra help or span mixed levels, and classroom management is the top self-reported challenge in both. Context does not separate them; engagement does. That is the natural fill for the slide-27 "why personas" placeholder.

The population has grown roughly tenfold since v.1.0 (618 → 6,015 contacts) with the Scale-up intake, and the new arrivals are far less engaged. Every engagement average has fallen, and the occasional group has ballooned from 78% to 85% of contacts. The persona *shapes* hold; the *magnitudes* have shifted down.

### Snapshot refresh (drop-in for slides 31–32)

| Metric | Power v1.0 | **Power v2.0** | Occasional v1.0 | **Occasional v2.0** |
|---|---|---|---|---|
| n (share of contacts) | 139 (22%) | **924 (15%)** | 479 (78%) | **5,091 (85%)** |
| % female | 60% | **49%** | 36% | **27%** |
| Mean messages | 402 | **286** | 68 | **42** |
| Mean sessions | 31 | **26** | 7 | **5** |
| Week-1 messages | 142 | **93** | 38 | **26** |
| Interaction ratio | 0.43 | **0.42** | 0.41 | **0.38** |
| Emojis sent / message | 0.12 | **0.095** | 0.096 | **0.085** |
| Start a course *(event schema)* | — | **75%** | — | **37%** |
| Reach a quiz | — | **30.6%** | — | **2.2%** |
| Finish a course | — | **5.8%** | — | **~0%** |

*The v1.0 "course/question selections per user" metric is retired — it's on the old `select_*` counter, which undercounts course-starting (logs ~460 occasional-user selections where the event schema finds ~1,890 starters). Use the event-schema reach rows above.*

**Do not auto-refresh these three — definitions don't match, flag to whoever built v.1.0:**
- **Chars per message** (v1.0: ≈12 / ≈7): the current `avg_msg_length` includes bot messages, so it isn't the same measure. Need the teacher-only message-length field to refresh honestly.
- **% registered** (v1.0: 39% / 23%): no registration field in the current pipeline data — can't source.
- **Churn / reactivation %** (v1.0: 38.8%/50.4%, 82%/37%): the pipeline holds `churn_count` / `reactivate_count`, but a naive ">0" rate gives ~91% churn for both clusters — clearly a different definition from v1.0's. Need the original rate definition before touching these cells.

------------------------------------------------------------------------

## Persona 1 — Power Users → "The Committed Returner" (v.2.0)

**Summary snapshot**
- **Name:** The Committed Returner.
- **Teaching context:** Large classes (modal size 50), very limited materials, learners needing extra help — the same context as everyone; a different response to it.
- **Digital behaviour:** n = 924 (15% of contacts). 49% female. Mean 286 messages across 26 sessions (median 194 / 20). Strong first week (93 messages), interaction ratio 0.42.
- **Primary need:** Sustained, structured support they can return to.
- **Preferred flow:** All of them — 75% start a course, 73% use the question path, 11% touch the toolkit.
- **Steady path:** Return, explore, occasionally go deep. 30.6% reach a quiz; 5.8% finish a whole course — rare even here.
- **AI prompts used most:** Course content and ad hoc classroom questions, in roughly equal measure.

**Behavioral DNA** *(fills the empty box)*
- **Motivators:** Progress and depth. They come back after chaos — re-entry, not completion, is their signal.
- **Trigger hooks:** Depth rewards, next-step clarity, being remembered between sessions.
- **Chatbot design tip:** Give them somewhere to go deeper; they will use it. Cross-session continuity matters most.
- **Dropout risk:** Lower, but not zero — 94% never finish a course, so the drop is depth, not presence.

**Usage mapping / Analytics** *(fills the empty box)*
- **Flows:** Course, question, and toolkit — all three.
- **Ideal module starter:** Advanced or strategy-first; they can handle it.
- **Reward mechanism:** Depth rewards; streaks that respect their return behaviour.
- **Analytics flags:** Session re-entry rate, quiz-reach rate, course completion (as a depth signal, not a headline metric).

------------------------------------------------------------------------

## Persona 2 — Occasional Users → "The Drifter" (v.2.0)

**Summary snapshot**
- **Name:** The Drifter. (Not "One-Time Sampler" — only 7.8% engage once; the median is 4 sessions. They return a few times but stay shallow, then fade.)
- **Teaching context:** Identical to the Returner — large classes, very limited materials, learners needing extra help. Context is not the differentiator.
- **Digital behaviour:** n = 5,091 (85% of contacts). 27% female. Mean 42 messages across 5 sessions (median 33 / 4). Modest first week (26 messages), interaction ratio 0.38.
- **Primary need:** A fast, useful answer, then out. Many never intended a curriculum.
- **Preferred flow:** Narrow and shallow — 37% start a course, 23% use the question path, 5% the toolkit. Most stick to one path and rarely go deep.
- **Steady path:** Often there isn't one. 2.2% reach a quiz; effectively none finish a course.
- **AI prompts used most:** A single onboarding pass, sometimes one course start or one question.

**Behavioral DNA** *(fills the empty box)*
- **Motivators:** Immediate, low-effort usefulness. Closure over depth.
- **Trigger hooks:** Clarity and a reason to return — a light nudge, a quick win, "pick up where you left off."
- **Chatbot design tip:** Deliver value in the opening minutes or lose them. Do not gate value behind a long path to the first quiz.
- **Dropout risk:** High and front-loaded — the loss happens before the first checkpoint, mostly in the Scale-up intake.

**Usage mapping / Analytics** *(fills the empty box)*
- **Flows:** Usually one path, and shallow — rarely past a course-start or a question.
- **Ideal module starter:** Confidence-building, short, self-contained.
- **Reward mechanism:** Return nudges, not depth rewards.
- **Analytics flags:** Week-one return rate, start-to-first-quiz drop, share who onboard but never start anything.

------------------------------------------------------------------------

## Candidate personas the two-cluster model now misses

The two clusters split users by *how much* they engage. The event-schema analysis surfaces two behavioural types that cut across that axis. Flagging for discussion, not building out here — but they are the strongest argument for a v.3 persona set.

- **The Q&A-only teacher.** 936 teachers used only the ad hoc question path and never started a course. Not funnel failures — they use the bot as a reference tool. A persona set keyed to course behaviour renders them invisible.
- **The toolkit user (new bot only).** Since the ~May 2026 bot change, 24% of teachers offered the toolkit take it up, and course-starting fell from 69% to 46%. A behaviourally distinct, growing type the current personas predate.

------------------------------------------------------------------------

## Deck integration (for your review before I touch the canonical deck)

I have not edited the live deck. Proposed, on your sign-off:
1. **Slide 31 (Power Users):** refresh the snapshot per the table, fill Behavioral DNA and Usage mapping from Persona 1 above, bump to v.2.0.
2. **Slide 32 (Occasional Users):** same, from Persona 2.
3. **Leave the three flagged metrics** (chars/msg, % registered, churn/reactivation) until their v.1.0 definitions are confirmed.
4. **Slide 27 placeholder:** fill with the "same context, different engagement" point.
5. **Optional new slide:** the two candidate personas, tied to the segmentation briefing (EGC-499).

Underlying figures reproducible from `data/nigeria/contacts_data.csv` joined to `data/nigeria/event_schema.csv`; per-cluster stat block in this session's analysis.
