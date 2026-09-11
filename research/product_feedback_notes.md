# Product feedback — running list for Bianca / Sheila / Jo

*Started 2026-07-03. A working collection of things found while building the event schema
that are product/bot-behaviour findings, not data-detection matters — things the product
team would want to know regardless of anything we're doing with the analytics pipeline.
Not a finished note. Compile into an actual briefing once the event schema work is done —
see `process/` for this project's briefing-note conventions.*

Each item: what we found, how we know, why it matters, who it's probably for.

---

## 1. Teacher Wellbeing may have launched without the team realising

**Found:** 2026-07-03, tracing real contact histories.
**Evidence:** Teacher Wellbeing is live in the current course menu and has real, sustained
usage — 290 real Module 1 delivery messages, 160 distinct contacts, first appearance
2026-05-01, continuing through June (243 messages in May, 47 in June). Philip was surprised
to learn it was live.
**Why it matters:** if this wasn't an intentional, tracked rollout, the team may be missing
real usage data and teacher feedback on a course that's been live for two months.
**For:** Bianca (confirm rollout status), Sheila (was this on the roadmap/communicated?).

## 2. Classroom Toolkit shows 2 of its 4 documented options

**Found:** 2026-07-03.
**Evidence:** `classroom-toolkit.md` §3 specifies the toolkit menu should offer four options
("An energy shifter," "A teacher wellbeing moment," "My Teacher Wellbeing Plan," "Save
file"). Checked real delivered menus directly — only the first two ever appear. No trace of
"My Teacher Wellbeing Plan" or "Save file" found in any live top-level Toolkit menu message.
**Why it matters:** unclear whether these two features are built but not surfaced, or never
built at all — worth knowing either way, since the spec presents them as already-defined
functionality.
**For:** Bianca.

## 3. Course menu shows 4 of its 5 documented courses

**Found:** 2026-07-03.
**Evidence:** `pathway-selection-agent.md` §2 specifies a 5-course menu including Active &
Inclusive Learning. Real delivered menus only ever show 4 (Math, Reading, Classroom
Management, Teacher Wellbeing). Confirmed with Philip: Active & Inclusive Learning and a
planned Safeguarding course are both pending, not yet launched — so this discrepancy is
expected, but it's worth noting the authored spec doesn't reflect current launch status
without a "pending" marker anywhere in the file itself.
**Why it matters:** low urgency given it's already known internally, but anyone reading
`pathway-selection-agent.md` cold would assume all 5 are live.
**For:** Bianca (low priority — doc hygiene, not a bug).

## 4. Course-selection confirmation is skipped most of the time

**Found:** 2026-07-02, tracing a real contact's full history; quantified 2026-07-03.
**Evidence:** `pathway-selection-agent.md` §2 specifies the bot should always confirm a
course pick with "Great — you've selected [course]. Let's begin!" before starting Module 1.
In practice, checked 694 contacts shown the course menu: only 132 (19%) ever receive this
confirmation. The other 81% go straight from a bare reply ("3") into Module 1 content, no
confirmation line at all.
**Why it matters:** this is a real, common deviation from the authored flow, not a rare edge
case — worth knowing whether it's an intentional shortcut in a newer flow variant, or a gap
between spec and implementation. (Also explains why this project's own `course_selected`
tracking undercounted so badly, but that's a data-side consequence, not the product finding
itself.)
**For:** Bianca.

## 5. The bot doesn't consistently enforce its own onboarding gate

**Found:** 2026-07-03, investigating why ~30% of contacts have no structured event data at
all.
**Evidence:** `onboarding-agent.md`'s "Onboarding Scope Lock" states the bot should not
answer unrelated questions or start the real onboarding questions until the user
acknowledges the intro. Real conversations show contacts getting substantive answers to
off-topic questions ("What is important of lesson plan," grammar questions, classroom-advice
requests) before ever completing — sometimes before ever starting — onboarding.
**Why it matters:** roughly 1,751 of 5,938 Nigeria contacts (29.5%) never produce a single
tracked onboarding/course/quiz/challenge/toolkit fact, and the sampled examples suggest a
meaningful share of that is the bot answering ad hoc questions instead of gating on
onboarding completion as designed. Not itself a "bug" (arguably good UX to just help the
teacher), but worth knowing this happens at scale, since it affects how much of the teacher
base ever enters a trackable pathway at all.
**For:** Bianca, Jo (does this match the intended teacher experience?).

## 6. Two onboarding script generations are both live, not one cleanly replacing the other

**Found:** 2026-07-02, reconciling onboarding fields against real data.
**Evidence:** The older `onboarding-agent.md` six-question script and current
`system_prompt.2.0.md`'s `onboard` worker both appear in real, recent data — including
`onboarding-agent.md`-only questions (student ages, main challenge, priority outcome) asked
verbatim as recently as 2026-04-30, which `system_prompt.2.0.md` assumed had been retired.
**Why it matters:** if this wasn't intentional, some fraction of teachers are getting a
different, older onboarding experience than the team believes is deployed.
**For:** Bianca.

## 7. Niger's system prompt carries unedited Nigeria-specific content, including a privacy gap

**Found:** 2026-07-01/02, auditing the knowledge-base file set.
**Evidence:** `niger_system_prompt.md` is a near-verbatim copy of the older (pre-2.0)
`system_prompt.md`, with only the language section and one file reference edited for Niger.
It retains, unedited, an entire "Nigeria-specific identity documents" list (NIN, TRCN, Voter's
Card, NHIS, Pension PIN) plus Nigeria-only terms (IPPIS, SUBEB, LGA) and a stray "for Nigeria"
skin-tone emoji instruction. Separately, `niger_local_context.md` states the bot should never
ask about personal reflections, while the inherited system prompt and
`global_pathway_instructions.md` both require two reflection prompts per module — a direct
conflict, not just an unused fossil.
**Why it matters:** this is the most serious item on this list — Niger's live privacy
guidance is built for a different country's ID system, and there's an active, unresolved
contradiction about whether reflection prompts should be asked at all.
**For:** Bianca (priority), Sheila (compliance/safeguarding implications).

## 8. `{{final_score}}` template placeholder bug (likely already resolved)

**Found:** 2026-07-02.
**Evidence:** 13 distinct contacts (Aug 2025 – Mar 2026) received a course-completion
message with an unrendered `{{final_score}}` placeholder instead of their actual score. No
occurrences found after 12 March 2026, confirmed against real completions through 23 April
2026 rendering cleanly.
**Why it matters:** worth a bug report regardless, framed as historical/likely-already-fixed
rather than an active alert — but confirms the underlying template bug was real, not a data
artifact.
**For:** Bianca.

## 9. Quiz messages sometimes leak internal slot labels to the teacher

**Found:** 2026-07-02.
**Evidence:** `system_prompt.2.0.md` §10 states: "Never include the slot name or question
type in the message shown to the user." Some real quiz messages show a literal "Question 1:"
label visible to the teacher, violating this rule.
**Why it matters:** minor UX polish issue, but a direct, named violation of the bot's own
authored rule — cheap to fix once flagged.
**For:** Bianca.

## 10. Field-naming inconsistency across Bianca's own onboarding docs

**Found:** 2026-07-01.
**Evidence:** `onboarding_profile_fields.md` and `onboarding-agent.md` call a field
`instructional_materials_tier`; `system_prompt.2.0.md`'s own state-fields table calls the
same thing `instructional_materials`.
**Why it matters:** low-stakes but worth resolving before it causes a real integration bug —
two of Bianca's own canonical files disagree on a field name.
**For:** Bianca.

## 11. Math course delivers three "deep dives" as strictly sequential core modules, not free-order

**Found:** 2026-07-02/03.
**Evidence:** Bianca's course-instruction files list "Shifting Math Mindsets," "Math Process
Skills," and "Making Math Hands-On" as Math's deep dives (meant to unlock together, any
order, after the core). Checked every real completion using these titles (93 total, not a
sample): 100% show strictly sequential delivery ("completed Module 2, unlocked Module 3"),
0% show non-linear framing. The deployed Math course behaves as fully sequential through at
least these three modules, not semi-sequential like the other three courses.
**Why it matters:** either the intended non-sequential unlock isn't actually implemented for
Math, or the documented structure doesn't match what's deployed — worth Bianca confirming
which is true, since it affects how "deep dive" as a concept applies to this course.
**For:** Bianca.

## 12. A cross-file inconsistency in Classroom Management's deep-dive unlock logic

**Found:** 2026-07-01, auditing the knowledge base.
**Evidence:** `deep_dive_engagement_inclusion_learning.md` states `unlock_requires:
HC_M3_RPS` (ie it unlocks only after a specific other deep dive), contradicting the Course
Instruction file's claim that Classroom Management/Healing Classrooms' two deep dives unlock
together after Module 2.
**Why it matters:** a genuine internal contradiction in the source-of-truth files, not
something we're inferring from data — worth Bianca resolving which is correct.
**For:** Bianca.

## 13. "Priority outcome" (Q5) validation logic references a question that no longer exists

**Found:** 2026-07-02.
**Evidence:** `onboarding-agent.md`'s hidden validation-rules block still references a "Q5
Priority outcome" question that doesn't appear anywhere in the actual scripted onboarding
text.
**Why it matters:** direct evidence a question was cut without fully cleaning up the
validation logic behind it — low risk on its own, but a sign of accumulating doc/logic drift
worth a cleanup pass.
**For:** Bianca.

## 14. Solve a Challenge: real conversion gap between choosing it and getting a full answer

**Found:** 2026-07-03.
**Evidence:** At the pathway menu, Solve a Challenge is actually the *most* chosen option
(370 replies, vs 341 for Learn a Skill and 210 for Classroom Toolkit) — not a niche feature.
But only ~232 contacts (63%) go on to receive a message matching the genuine structured
action-plan format ("I hear you:" / "Do this now:" / etc.).
**Why it matters:** this isn't a data-detection artifact — over a third of teachers who
choose this pathway don't appear to get the intended structured output. Worth product
investigating what happens to the other ~37% (drop off, ask something out of scope, hit
another gate) — flagged, not chased further in this work per Philip's call to leave it for
now.
**For:** Sheila, Jo.

## 15. Classroom Toolkit has the same drop-off pattern as Solve a Challenge, plus a second, unformatted wellbeing-support path

**Found:** 2026-07-03, while re-checking `toolkit_content_delivered` after the contact_id
repair.
**Evidence:** Of 191 contacts who genuinely pick Classroom Toolkit (bot replies with the real
welcome message), 82 (43%) never receive actual content. Almost all of these interrupt the
flow with an unrelated live classroom question (a lesson plan, a definition, a scheme of
work) right after the welcome message or the wellbeing sub-menu, and the bot answers that
question instead of returning them to the toolkit flow — the same behaviour already flagged
for Solve a Challenge (#14), so this looks like a general pattern in how mid-menu interruptions
are handled, not a toolkit-specific issue. Separately, one contact received real breathing-
exercise guidance after describing feeling "aggressive" with pupils — clearly a wellbeing-
support response, but delivered ad hoc in reply to detected distress, in a different format
(no Title:/Steps:/Notice: structure) and outside the Classroom Toolkit menu entirely.
**Why it matters:** the menu-interruption pattern recurring across two independent pathways
suggests it's a general conversation-flow behaviour worth product attention, not two separate
bugs. The ad-hoc wellbeing-support path is currently uninstrumented — the bot appears to have
two distinct ways of offering wellbeing content (menu-driven and formatted vs. contextual and
free-form) and only the first shows up in any analytics.
**For:** Bianca (confirm the ad-hoc distress-response behaviour is intentional and whether it
should be tagged/loggable), Sheila (the recurring interruption pattern across pathways).

## 16. Bot-emitted structured events would give a clean progress funnel — and likely without added latency

**Found:** 2026-07-22, working out the ceiling of chat-log reconstruction.
**The limit:** the event schema reconstructs progress by pattern-matching the bot's messages, and that tops out at broad strokes. We can report course- and cohort-level trends and the overall funnel shape, but we **cannot** match a specific module start to its completion, attach quiz pass/fail to a specific module, or reconstruct a clean per-step sequence — because the bot generates most messages fresh per teacher (no fixed marker for many steps), module-number attribution is unreliable (`module_complete` carries even a course tag only ~60% of the time), and session ordering is messy. This is the "actuals over archaeology" ceiling in `event_schema_design.md`.
**The proposal:** the clean per-step funnel (mod-1 start / quiz delivered / quiz passed / mod-1 complete / mod-2 start …) is reachable — but by having the bot **emit its own structured events at source** (with module/quiz IDs), not by reconstructing them from chat.
**Why the latency worry is probably misplaced:** the standing assumption is that instrumentation would slow aprendIA for the user (latency is real negative feedback — the last thing we want). But the slow version — the bot making an extra *live LLM call* to classify events — is not what's needed. The bot **already computes** the state ("this is Module 1's quiz, answer correct, module now complete") in order to generate its reply; emitting it is writing down existing knowledge, **fire-and-forget to a queue/stream, off the response path**. Done async, that adds no perceptible user latency. Server-side telemetry also never touches the user's low-bandwidth connection — the latency teachers feel is LLM generation + the WhatsApp round-trip, not logging.
**The payoff:** a clean per-step funnel chat reconstruction can never give, **and** the retirement of most of the fragile reconstruction we maintain (LLM resolution, detector upkeep, drift monitoring, the tagging caveats). Same infrastructure story as Databricks. Generalises item 15's "uninstrumented ad-hoc path" point.
**For:** Bianca — the framing to settle is *"we don't want the bot to classify events live; we want it to write down state it already has, asynchronously — does that add any user latency in our stack?"* Three architecture questions decide it: (1) is the bot serverless / short-lived functions? (2) is there already an async write path, or would one need building? (3) is anything on the response path already blocking on a DB write?

---

## Open, not yet product-worthy (watching, not reporting yet)

- Roughly 30% of Nigeria contacts (1,751 of 5,938) never produce a single tracked
  onboarding/course/quiz/challenge/toolkit event — mostly explained by item 5 above
  (ad hoc Q&A without completing onboarding), not itself a separate new finding, but the
  scale is worth knowing when this list gets turned into a briefing.

---

## 2026-09-03 — `started_with_reminder` over-captures (for Bianca)

Found during the qual/quant synthesis phase-2 registry batch
(`ai_led_analysis/qual_quant_synthesis/findings/registry_now.md`).

`started_with_reminder` in `session_data.csv` flags 6,951 sessions. The 1,023 of those sent
**outside** the daily 15:00 campaign show a **92–96% response rate** — far above anything a
dormancy reminder achieves. These are bot messages sent inside live conversations, not
reminders to inactive users. The flag is conflating two different things.

**Effect:** pooling them roughly doubles apparent reminder performance. It distorted three
registry questions (Q-022 optimal reminder gap, Q-023 effectiveness by user type, Q-024 timing)
before it was caught, and it would flatter any reminder figure quoted from this field.

**Ask:** can the flag distinguish a campaign-sent reminder to a dormant user from a bot message
within an active exchange? Until it does, any reminder analysis has to restrict to the 15:00
campaign by hand, which is a workaround rather than a fix.

**Related product finding, worth knowing separately:** within the campaign — the only clean
comparison — reminder response runs from **18.6%** at gaps under three days to **10.8%** at
45–60 days. A 7.8-point spread across two months. The dramatic-looking figure (78.7% at under a
day falling to 12.5%) is a selection artefact of the over-capture above. **There is no optimal
reminder gap to find**, which closes a question the team has asked repeatedly.

## 2026-09-03 — Unrendered template payload delivered to teachers (for Bianca)

Found during the qual/quant synthesis phase-2 data-note reconstruction
(`ai_led_analysis/qual_quant_synthesis/findings/refresh_data_notes.md`).

**Fifteen sessions open with a raw, unrendered template payload sent to the teacher** — literally
`{"template_name":"aprendia_reminder"...}` as message text, rather than the rendered reminder.

Small in volume but it is a teacher-facing failure, not a data artefact: those fifteen people
received JSON from what is meant to be a supportive coaching bot. Worth finding the send path
that skipped rendering, since the count is a floor — it is what survived into the message log
for Nigeria only.

## 2026-09-03 — Correction to the reminder-campaign identification above

The RM-1 note earlier today said reminder analysis should restrict to the daily 15:00 campaign.
That is right in principle but the opener used to identify the campaign is wrong: the 15:00
campaign carries **"*aprendIA* has been updated"**, not "Hi again!". Keying on "Hi again!"
excludes 5,925 of 5,947 such sends.

So the reminder question is **not yet settled**. The finding that there is no optimal reminder
gap is provisional until the campaign is correctly identified and the gradient re-derived.
Flagging so nobody acts on the earlier note as though it were final.

## 2026-09-03 (superseding the two notes above) — the reminder flag, correctly diagnosed

**Withdraw the correction in the previous note.** It said the 15:00 campaign carries "*aprendIA* has been updated" rather than "Hi again!". That was a **timezone error**: `session_start` is UTC, `hour_num` is Lagos (UTC+1), verified at offset exactly 1 across all 56,950 sessions. Two campaigns are both called "15:00" — 15:00 Lagos is "Hi again!" (5,886 sends), 15:00 UTC (16:00 Lagos) is "*aprendIA* has been updated" (1,633 sends).

### The real defect, and it is larger than first reported

`functions/session_classification.R:67` builds `started_with_reminder` as a regex over `all_messages` — **the whole transcript, not the opening message** — matching only pre-May-2026 copy (`hi again|ready to pick up where you left off|welcome back|i was having some technical issues`).

- **Over-captures 999 of 6,951 flagged sessions.** 946 are *user-started* sessions where the bot happened to say "welcome back" mid-exchange; their 100% response rate is arithmetic, not performance. 53 are in-conversation technical apologies.
- **Under-captures 10,480 sends.** Nine bot-broadcast campaigns exist totalling 16,432 sends; the flag catches 5,952. **Every post-cutover nudge is invisible to it.**

**Any figure built on this flag understates reminder volume by roughly two thirds and overstates response.** Two published findings have already been withdrawn because of it — a "Thursday 29.9% to Saturday 18.1%" weekday effect that is null on the genuine campaign (p=0.56), and a 24.2% pooled reminder response rate.

**Two asks for Bianca:**
1. Can the flag key on the **opening** message rather than the whole transcript, and be updated for post-May-2026 copy?
2. **Is a campaign or broadcast ID available from Telerivet?** There is none in the pipeline. Campaign attribution is currently done by inspecting opener text, which works but is a judgement call made from message content alone. An ID would settle it properly.

### The product finding underneath

Reminder **copy** moves response far more than reminder **timing** does. Across the nine campaigns response runs from 3.4% ("*Solve a Challenge* works best", n=1,288) to 11.7% ("Hi again!", n=5,947) — an 8.3-point spread. Timing moves it 2.0 points across a two-month gap range, at p=0.80.

Confounded — the campaigns differ in date, audience and hour as well as wording — so this is **a hypothesis worth an A/B test, not a finding**. But it is the largest signal in the reminder data and it sits in the variable the team most directly controls.
