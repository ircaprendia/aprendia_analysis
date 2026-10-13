# The episode model — treating onboarding and courses as discrete, bounded attempts

*Opened 2026-09-11, from Philip's observation that a Garmin logs each run as a discrete event with a start and an end. **Status: design note, nothing built.** Written to capture the idea while it is fresh, not as a plan of record.*

---

## The idea

**Stop modelling onboarding and courses as states a contact is in. Model them as episodes a contact has.**

A Garmin activity is a bounded thing. It has a type, a start, an end, a set of metrics computed over that interval, and a completion status. It does not claim the athlete *is* a runner. It claims that on this date, for this duration, a run happened. Two runs on one day are two runs, never merged into a daily total that loses both.

Everything we currently record about onboarding and courses is the opposite shape. `profile_complete` is a property of a person. `course_selected_legacy` is a boolean about a person. The fourteen `_modx_start` flags, now retired, were booleans about a person. All of them answer "what is this contact like" when the question we actually need is "what happened, and how many times".

## Why this is the right shape, and why it arrived from outside

This same conclusion was reached twice today, from two unrelated directions, before the analogy was offered.

Building the onboarding funnel, generation could not sit on the contact: 465 contacts (12.5% of those asked any generation-exclusive question) received questions from *both* the six-question and five-question sets, and 302 were asked the complete five-question set after having been in the six-question era. Generation had to move onto the occasion. A per-contact field could not express it.

Reviewing the course funnel, the fix was a scope change "from one-row-per-contact-per-course to per-occurrence events with a first/repeat flag". Same move, different subsystem.

The Garmin framing names what those two fixes have in common. That it came from a run rather than from the data is mild evidence it is a real abstraction and not a local patch.

## What an episode is

One row per bounded attempt. Proposed shape, to be argued with rather than accepted:

| Field | Note |
|---|---|
| `episode_id` | Surrogate key |
| `contact_id` | |
| `episode_type` | Closed list: `onboarding`, `course`, `question`, `toolkit` |
| `episode_subtype` | Eg, which course. Null where not applicable |
| `started_at`, `ended_at` | `ended_at` nullable — see open episodes below |
| `boundary_method` | **How** the start and end were determined. Non-negotiable, see below |
| `bot_generation` | The firmware analogue. Recorded per episode, not per contact |
| `occurrence_num`, `is_first` | First attempt or a repeat |
| `outcome` | `completed`, `abandoned`, `interrupted`, `refused`, `open` |
| `furthest_stage` | Ordinal — how far this attempt got |
| `n_messages`, `n_teacher_messages`, `elapsed` | Metrics over the interval |
| `derivation_version` | Which detector build produced this row |

`episode_type` being a closed list is deliberate. A Garmin activity is a run or a ride, never "some exercise". The moment the list grows a catch-all, the category absorbs everything — which is exactly what happened to session classification, where "General engagement" now holds 17,267 of 57,084 sessions (30.2%) and swallows 29–30% of unambiguous questions.

## Where the analogy holds, and where it breaks

**It holds on structure.** Type, bounds, metrics, outcome, repeatability, ordering. All transfer directly.

**It breaks on the start button, and that is the whole difficulty.** A Garmin gets its boundaries free, from an explicit human action. We have no such signal and must infer every boundary from message text. So an episode is a *claim* about extent, not an observation of it, and the claim can be wrong in ways a Garmin activity cannot.

Three consequences follow, and each needs a deliberate answer rather than a default.

**Every episode must record how its boundary was determined.** That is what `boundary_method` is for. An onboarding episode bounded by the scripted "Ready to begin?" prompt and the pathway menu is a strong claim; one bounded by a 24-hour inactivity timeout is a weak one. Collapsing those into the same `ended_at` column with no provenance would repeat the error the field reliability survey exists to correct.

**Open and abandoned are different, and neither is missing data.** A Garmin run is always finished, because you stopped it. An aprendIA episode may be genuinely ongoing, or abandoned with no signal at all. `outcome = open` and `outcome = abandoned` must be distinguishable, and the timeout that separates them is a declared choice, stated on the field, not buried in a script.

**Episodes can overlap, unlike Garmin activities.** You cannot run and swim at once. A teacher can be three modules into a course and ask an unrelated question. So overlap is legitimate and must be permitted and recorded, rather than forced into a single timeline.

One more discipline the analogy demands: **a Garmin activity summary is always recomputable from the underlying samples.** The episode table must never be hand-edited, and must always be derivable from the event stream.

## How this relates to the event schema

**It does not replace it. It is the missing layer above it.**

A Garmin FIT file holds per-second samples *and* an activity summary. Both. The summary is the samples with boundaries and aggregation applied. Our event schema is the sample stream — one fact per row, a question asked, an answer given, a module delivered. What has never existed is the bounded aggregation with a start, an end and an outcome.

That reframing matters practically, because it means none of the event-schema work is discarded. The two-tier architecture, the content-addressed cache, prompt versioning, the audit table that is never collapsed — all of it stays, and episodes are built on top. It also explains why the funnel has been so hard to state honestly: we have been trying to compute an activity summary directly from sensor samples, without ever defining where one activity stops and the next begins.

## What it fixes, concretely

**Rates acquire real denominators.** The current course funnel reads 1,833 contacts starting Classroom Management, 122 module completions, 4 course completions. Those numerators and denominators are not the same kind of thing — contacts against events. Under an episode model it becomes *N course attempts, of which M completed*, and the rate means something.

**The Module-1 reset bug becomes measurable instead of corrupting.** 638 of 1,834 contacts (34.8%) saw the Classroom Management opening more than once, one of them 36 times. Against a boolean flag that is invisible contamination. Against episodes it is simply a count of attempts — a reportable finding rather than a caveat on someone else's number.

**Re-onboarding stops being an anomaly and becomes a row.** 675 of 3,682 contacts (18.3%) were asked the gender question on two or more separate occasions, one of them eight times. A per-contact profile forces a choice about which occasion counts; an episode table just records four onboarding episodes.

**The occasion-versus-message trap closes by construction.** Method fault 13 — a count of messages is not a count of occasions — bit three times in one briefing draft. On the gender question alone there are 5,091 ask *messages* against 4,593 distinct *occasions* at a 24-hour threshold, a 10.8% inflation. If the unit of the table is the episode, the wrong unit is no longer available to count.

**Withdrawn figures become computable.** The G1 profile-completion rate of 38.9% was withdrawn because it judged 2,400 contacts against a six-question set when at least 302 of them were later asked a different five-question set. Per-episode completion, each judged against its own generation's question set, is well defined where the per-contact version was not.

**Repeat behaviour becomes a question we can ask.** Are second attempts more likely to complete than first ones? Does re-onboarding help or simply churn? Both are unanswerable now and straightforward under episodes.

## The Garmin disciplines worth stealing verbatim

Every activity has a type from a closed list, with no catch-all.

Every activity records the device and firmware it was captured on. Our analogue is the bot generation, recorded per episode, because contacts span generations.

"Stopped early" is a first-class outcome, not a missing value. Most episodes will be abandonments, and they carry the information we most need.

Two activities on one day are two activities. Never merged.

The summary is always derivable from the samples, never entered by hand.

## Naming

`session` is already taken in this codebase — a message grouping with a 90-minute timeout — so it cannot be reused. `activity` collides conceptually with "active users", which is load-bearing on the dashboard and already a live source of confusion.

**Recommend `episode`**, with `episode_type` values `onboarding`, `course`, `question`, `toolkit`. `attempt` is a decent alternative and carries the right connotation of something bounded that may fail and may be repeated; it reads slightly awkwardly for `question` and `toolkit`.

## What to decide before building anything

Five things, none of them technical, all of them choices that will be silently defaulted if not made explicitly.

What ends an episode when nothing ends it — the timeout, and whether it differs by type. Onboarding abandonment within an hour is plausible; a course abandoned after two weeks is a different judgement.

Whether a re-onboarding is a new episode or the continuation of a failed one. The 24-hour threshold used in today's analysis was a working choice, not a considered one.

Whether overlapping episodes of different types are permitted, or whether one is suspended while another runs.

Whether an episode's boundary may be revised when a detector improves, and if so how the previous version stays inspectable. The event schema's answer — never collapse the audit table — probably transfers.

And the scope question: onboarding first, or onboarding and courses together. Onboarding alone is the tractable case, because its boundaries are scripted gate prompts rather than personalised content, and it is where the evidence already sits.

## Progress note (2026-09-14)

`episode_start` (onboarding only) is built and validated: `onboarding_schema/checks/episode_start_detection.R`. Fixed-string match on the bot's own scripted opener, classified into `confirmed` / `unconfirmed` / `wrong_match_boilerplate` / `not_new_episode` after several rounds of direct message-log validation (not just code review). Precision is high and specifically checked; recall is known-incomplete — the opener's lead-in sentence appears to be dynamically woven into whatever the teacher was just discussing (topic-specific segues into the same underlying question set), which a fixed-string approach structurally cannot fully catch. The retry-vs-restart boundary (open decision #2 above) has an empirical answer for onboarding specifically: a 60-minute gap cleanly separates same-episode retries from genuine restarts, checked against the actual gap distribution rather than assumed.

**`episode_ended` — not yet built, captured here so the idea isn't lost.** Two candidate definitions, in order of cost:
1. **Implicit** — an episode ends the moment the *next* episode_start fires for that contact. Free once `episode_start` exists; needs no new detection work.
2. **Explicit** — a fixed-string match on the bot's own completion message (sent once all questions are answered), the same detection approach as start, requiring its own precision/recall validation pass.
Likely worth having both: (1) as the default/fallback, (2) as a stronger `boundary_method` when it fires. Decide once onboarding-episode work resumes.

## Relationship to work already in flight

The onboarding schema spec, not yet written, should be drafted *as* an episode table rather than as a per-contact profile with a repeat counter bolted on. That is a change of starting point, not a change of plan — the two-table design already sketched (long events, derived wide view) is the same idea arrived at less generally.

The course funnel rebuild inherits this wholesale, and it is the reason that rebuild was described as needing a scope change rather than a detector fix.
