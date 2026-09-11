# aprendIA personas — what's in this folder

Two separate rounds of work, three files. Both rounds describe the same population two different ways: **who they are behaviourally** (the ML clusters) and **why they behave that way** (Vaidehi Uberoi's qualitative research). Unifying the two is an open, ongoing exercise — see "Where this is going," below.

## Files

**`persona_update_2026-07.md`** — the quantitative persona refresh (EGC-498). Confirms the two-cluster ML model (`04_cluster.R`) still holds at current scale (6,015 contacts, up from 618), refreshes the product deck's snapshot numbers, and names the two clusters for the first time:
- **Power Users → "The Committed Returner"** (15% of contacts) — sustained, structured support they return to; 75% start a course, but only 5.8% ever finish one.
- **Occasional Users → "The Drifter"** (85% of contacts) — a fast, useful answer then out; 37% start a course, ~0% finish one.

Also flags two **candidate v3 personas** the two-cluster model misses entirely: the "Q&A-only teacher" (936 contacts who only ever use ad hoc questions, never a course — not a funnel failure, a different use case) and the "toolkit user" (a growing type since the ~May 2026 bot change).

**`deck_edits_slide_by_slide.md`** — the resulting edit instructions for the live product deck (`docs/aprendIA Product Deck 2025-2026.pdf`, slides 31-32), including the narrative "story" write-ups for each persona used on the deck itself. Downstream of `persona_update_2026-07.md`, not new analysis.

**`pilot_stories_2026-09.md`** — the newer, qualitative-unification pilot (2026-09-02). Different question: can an AI agent read a teacher's *entire* message history and reconstruct their journey well enough to place them within **Vaidehi Uberoi's qualitative typology** (`research/aprendia_qualitative_findings_2026-08.md`)? Five contacts (a quiz-flagged completer, two power users at different volumes, two occasional users) were each read in full by an agent, written up as a five-sentence story under strict anti-invention and de-identification constraints, and cross-checked against their own event-schema record.

## What "Vaidehi's typology" actually is

Worth being precise about, since it gets shorthanded loosely elsewhere: there's no formally named persona catalog in her deck. What exists is 13 behavioural insights in two parts — **7 on why teachers engage** (routine/effort-relief loop, private judgment-free space, chat-as-pull vs course-as-push, mental-model dismissal of course titles, advice→observable-evidence loop, social reinforcement, confidence built through success) and **6 on why they drop off** (never-onboarded, data-cost-constrained, routine-anchored, effort-averse, program-compliance-framed, confidence-graduated reduction). The six drop-off mechanisms are what "Vaidehi's personas" has meant in conversation so far — but they're drop-off mechanisms specifically, not full personas; a real persona would need both halves.

## What the pilot found

- **Full-history reading works better than a narrow tail-window read** for judging things like "resolved vs unresolved" — it catches gradual trajectories a last-few-messages read would miss.
- **Individual-level labelling is genuinely hard.** None of the five contacts mapped cleanly onto a single Vaidehi drop-off bucket. Two didn't fit the six drop-off mechanisms at all — they were still using the bot heavily, just never for the course, which is a Part 1 (pull vs push) story, not a Part 2 (drop-off) one.
- **Verification against the event schema caught a real, incidental finding**, not just confirmed the stories: two contacts flagged `ever_completed_quiz = 1` showed no actual course-quiz activity in either the messages or the structured event data — a genuine construct-validity problem with that metric, independent evidence for Q-055 in the questions repository (is course completion the right headline metric).
- **One item required a safeguarding judgement call**, handled correctly by the escape-hatch design (excluded from the narrative, flagged separately, routed to the team rather than decided alone).
- **The event schema under-counts real activity across the board** — every one of the five stories showed the bulk of actual engagement (general-assistant use, translation, lesson planning) has no corresponding event type. Expected, given what the schema is designed to capture, but worth keeping in view.

## Where this is going

Still open, as of 2026-09-02:
1. **Individual labelling vs aggregate signal.** Given the ambiguity above, the next decision is whether to keep trying to label individual teachers, or to run this across a larger sample and look for a reliable *distribution* even where single cases stay ambiguous.
2. **Mapping to the "why engage" half.** Feasible in principle using the same full-history reads, but expected to be sparser — several of the seven engagement insights (private space, social reinforcement, confidence) depend on the teacher explicitly saying something revealing, which most short transcripts won't contain. Not yet tried.
3. **The Sankey visualisation** — qualitative bucket → ML cluster flow — parked until the classification approach above is settled.

See `working_log.md` (2026-09-01/02 entries) for the full method, guardrails, and decision history, and `TODO_work.md` ("Unify aprendIA personas...") for current status.
