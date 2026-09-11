# Event schema — upgrade candidates

*Opened 2026-09-09. Companion to `event_schema_design.md` §2a (the "revisit if this becomes a
live question" scope decisions from 2026-07-02) — this is that revisit. Not a build plan;
a judged backlog. Nothing here is started.*

## Admission criteria

Two, not one. A candidate needs to satisfy at least one:

1. **Journey visibility** — lets us see where a contact sits in, or how they moved through,
   their path through the product.
2. **Risk/compliance** — detects something that matters regardless of journey stage (safety,
   escalation), even if it never feeds an engagement number.

**Judged on usefulness and feasibility, not on whether R can do it cheaply.** A candidate that
needs an LLM call per contact is not worse than a candidate that's a free regex — it's a
different cost, weighed against what the answer is worth. Ease of R automation is not a
criterion and should not silently become one.

Every candidate below is tied to a specific open research question where one exists
(`research/aprendIA_research_questions.md`), so nothing is proposed on interest alone.

---

## Journey-visibility candidates

### `pathway_menu_sent` — revive, redesigned
**Detects:** the bot presenting the Learn a skill / Solve a challenge / Classroom Toolkit choice.
**Evidence:** dropped 2026-07-02 (`event_schema_design.md` §2a) for having "four incompatible
message shapes." Confirmed still true and worse: 5,806 sends across 2,354 contacts, ≥677
distinct wordings, recurring (~2.5×/contact) rather than the spec's claimed once-per-contact.
**Feasible:** yes, cheaply — match on the three stable emoji+label anchors (📘/🔧/🧰), not the
sentence. Verified the anchors survive the wording variance in a real sample; the surrounding
prose doesn't.
**Version-pinned — checked, not assumed.** First appearance **2026-05-01**, exactly at the
old course|question → course|challenge|toolkit bot-generation transition. Does not exist
before that at all; this is a different menu structure, not a rewording. Monthly volume
collapses May→August (2,182→233) but that tracks new-contact volume over the same months
(600→86) almost exactly — a tapering pilot, not a dying anchor. **September checked directly, 2026-09-09: anchor confirmed stable post-v4.** Read all 8
September sends (all postdate Bianca's 31 Aug v4 release). Every one keeps the 📘/🔧/🧰
three-anchor structure — surrounding wording varies as much as ever, but the anchor held
across the version bump. Does not apply retroactively to whatever the pre-2026-05-01
generation used (a structurally different course|question menu, not a wording variant of
this one) — this detector's `valid_from` is 2026-05-01, full stop.

**New wrinkle found in the same check: a second menu shape.** 2 of the 8 September sends carry
a fourth option — "4. ↩️ Resume – Pick up where you left off" — under a "Main Menu:" header,
distinct from the onboarding-completion framing the other six use. Not in Bianca's KB spec at
all. Means a bare-number reply ("2") is ambiguous without knowing which menu variant preceded
it — the literal-match half of `pathway_selected` needs to condition on which shape fired,
not just parse the digit.

**Sub-menu contamination, checked directly — real, and changes what should be built.**
`classroom-toolkit-agent-conditions.md` documents that this same menu re-fires whenever a
teacher types "Menu" from inside any sub-flow. Checked both directions:
- **False-positive collision:** 10 of 7,413 course sub-menu sends also trip the pathway
  anchor — a small, real precision issue (likely the same "summary message names every
  option" pattern already documented once in `course_start`'s own postmortem).
- **Recurrence source:** only 13.8% of pathway-menu sends are preceded by a teacher typing
  something menu-like. The other ~86% are something else — most plausibly bot-initiated
  re-engagement broadcasts ("Welcome back!" wording already seen) or automatic post-flow
  returns, not deliberate navigation. 212 sends have no identifiable prior incoming message
  at all — the closest thing to a genuine "just arrived" moment.

**Consequence: the raw anchor conflates three different events, and only one of them is the
signal `stated_intent` actually wants.** True first-time entry, explicit navigation, and
re-engagement redisplay all trip the same anchor. Fix is scoping, not harder detection: take
the *first* pathway-menu send per contact (or the one immediately following onboarding
completion) as the entry-intent event; treat every later recurrence as a separate thing
(navigation/re-engagement), not folded into the same count.
**Serves:** Q-054.
**Verdict:** build, dated from 2026-05-01, with a drift check attached from day one — not an
unqualified "build now."

### `pathway_selected`
**Detects:** which of the three the teacher actually chose.
**Evidence:** same source. Real replies split cleanly into two kinds — literal (`"2"`, `"Learn
a Skill"`) and bypass (a stated need with no menu reference at all, eg "I need a lesson plan
for JSS one class in basic science").
**Feasible:** hybrid. Literal replies: cheap R match. Bypass replies: no menu signal exists to
match against — this *is* the `stated_intent` problem below, not a separate detector.
**Serves:** Q-054 directly ("do lighter options retain teachers better than course-starting").
**Verdict:** build the literal half now; the bypass half is `stated_intent`, not extra work.

### `stated_intent`
**Detects:** what a contact actually came for, from their first substantive message,
independent of whether they engaged with a menu at all.
**Evidence:** the bypass replies above, plus a recurring pattern across every conversation
pilot so far: course-seeking, immediate classroom problem, toolkit/routine request,
translation, self-marking/exam content (P2's JAMB pattern, months long), personal/non-teaching
chat (P1, P3), and pure reference Q&A with no follow-through (P5 — already a named, sized
candidate persona, "Q&A-only teacher," ~936 teachers, in an earlier July note).
**Feasible:** LLM only — this is semantic classification of free text, not a fixed string
anywhere. Cost is bounded by *contacts*, not messages (~4,445–6,211 in Nigeria), which makes
one classification per contact's opening exchange tractable, not a per-message cost.
**Serves:** Q-054; also the Sheila/Vaidehi persona-nuance ask (working_log, 2026-09-07/08) —
this is close to the actual field that ask was reaching for.
**Verdict:** build. Highest-value item on this list; also the most expensive.

### `challenge_category`
**Detects:** which of four categories a Solve-a-Challenge request falls into — behavior/noise,
attention/engagement, planning/activities, student wellbeing/support.
**Evidence:** `quick-help-agent.md`'s one-clarifier question, asked only when the initial
request is vague, uses exactly these four values verbatim.
**Feasible:** cheap R when the clarifier fires. **Real ceiling, not a bug to fix:** when the
teacher's first message is already specific, the bot classifies internally (it uses this same
taxonomy for its own course-suggestion mapping) but that classification never appears in the
message text — unrecoverable from outside without an LLM read of the original request.
**Serves:** no single named Q; texture on Q-054 and general "what problems do teachers bring"
product understanding.
**Verdict:** build the clarifier-triggered cases now (free); treat full coverage as needing
`stated_intent`'s LLM pass, not a second detector.

### Challenge → course-suggestion → uptake
**Detects:** whether a teacher who got a Solve-a-Challenge answer, then was offered a course
suggestion, actually started that course.
**Evidence:** `quick-help-agent.md` §2 — after every challenge answer, the bot presents exactly
two actions, "Suggest a course" and "Back." `product_feedback_notes.md` already names a "Solve
a Challenge conversion gap" without a measured size.
**Feasible:** cheap. `course_start` is already exhaustively validated; this only needs a small
new anchor for the suggestion offer itself, then a join on contact + time window. Not new
detection work, a new *linkage*.
**Serves:** Q-054, and directly closes the named-but-unsized product-feedback item.
**Verdict:** build now — the cheapest, highest-confidence item here.

### `toolkit_branch` — fix via entry question, not delivered content
**Detects:** energizer vs wellbeing, at the point of entry rather than after the fact.
**Evidence:** `classroom-toolkit-agent-conditions.md` gives each branch a distinct, fixed
opening question — Energizers: "What do you need from your class?" / "When will you use it?";
Wellbeing: "What would help you most?" / "Where are you right now?" The existing
content-based classifier is stuck at 78% unresolved (`event_schema_validation_plan.md`).
**Feasible:** likely cheap, **not yet verified** — these entry questions haven't been checked
against real messages for the same kind of wording drift the pathway menu showed. Verify
before trusting; don't assume spec text equals sent text again.
**Serves:** same retention question `toolkit_content_delivered`/Q-054 already serve; this is a
precision/recall fix to existing work, not a new capability.
**Verdict:** worth the fifteen minutes to check drift before building — real fix if it holds.

### Re-onboarding reason — checked, not buildable as a detector
**Detects (would detect):** why a contact re-onboarded (seen in both P1 and P2).
**Evidence:** checked `system_prompt.2.0.md` for a trigger template — none exists. Re-onboarding
overwrites fields on the back end; there's no scripted prompt that starts it, so there's no
fixed thing to anchor on.
**Feasible:** no, not as a scalable detector. Answering "why" requires reading the surrounding
conversation contact-by-contact — closer to a research question than an event type.
**Serves:** loosely, Q-043/Q-038 (onboarding friction), but not cleanly.
**Verdict:** do not build a detector. Leave as a question a targeted conversation read can
answer for specific contacts, not something to instrument at scale.

---

## Risk/compliance candidates

### `safeguarding_disclosure_flagged`
**Detects:** a teacher raising a safeguarding or sensitive-welfare issue, in themselves or a
student, whether or not the bot recognises and escalates it.
**Evidence:** `Q-063` (Open, Soon, **High** effort) in `research/aprendIA_research_questions.md`
is exactly this question, already flagged as needing event-schema work that doesn't exist.
Not hypothetical — `analysis/personas/course_pilot/P3.txt` already contains a real disclosure
(the "friend beat" item), pulled out and handled separately during that read, with no
systematic detector behind it.
**Feasible:** yes, but the hardest thing on this list, and it should stay hard rather than get
cut down to fit a template. Regex/keyword matching is actively dangerous here — the P3
disclosure contains no obvious keyword, which is exactly the failure mode that matters most
(a missed real disclosure, not a false alarm). Needs an LLM classifier tuned for recall over
precision, and a human-review step on anything flagged, not an automated pass-through.
**Serves:** Q-063, directly and by name.
**Verdict:** build, but treat as its own project with its own review process — not a line item
alongside the journey markers. Highest stakes on this list; also the one that most needs
Philip's judgement on process (who reviews a flag, what happens next), not just detection.

---

## What's deliberately not here

Translation requests and self-marking/exam-content generation are real, recurring patterns
(P1, P2, P3) but are subsumed by `stated_intent` above, not separate event types — they're
answers to the same underlying question ("what did this contact come here for"), not distinct
mechanisms needing their own detectors.
