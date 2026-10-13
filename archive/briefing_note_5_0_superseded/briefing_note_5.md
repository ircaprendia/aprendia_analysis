# aprendIA briefing note — #5

*Philip Blue — 3 September 2026 | **Nigeria only** — Ecuador and Niger are out of scope*
*Questions informed: Q-001, Q-002, Q-012, Q-022, Q-023, Q-024, Q-044, Q-053, Q-055, Q-070, Q-074*
*Status: Draft for review*

---

## In a nutshell

Using a novel AI method, we ran a synthesis of the recent research on aprendIA Nigeria with the quantitative data collected via the data pipeline. We took the 60 claims the research makes about teachers, checked each against what 6,206 Nigerian teachers actually did on the bot, and kept what survived. The idea was to truly model how research can support the data pipeline and how the data pipeline can support the research.

Ten things are ready to act on and six are worth testing. Ten more claims we could not check because a measurement is broken, and eight we are setting aside. The biggest finding is a group nobody is designing for: about a quarter of enrolled teachers use aprendIA a little and never get anywhere with it. Six of the ten actions are things to stop doing rather than build, which makes them cheap and hard to argue with. The team needs to decide whether fixing the first few minutes of the experience displaces retention work this quarter.

---

## Data notes

- What we looked at: 6,206 Nigerian teachers, 56,950 conversations (sessions), up to 29 August 2026.
- What the research says: 60 claims from the behavioural insight Powerpoint deck, each checked individually. A later pass over the IRC implementation research added 56 more for the record — those were not checked, and 30 are unusable. That report is itself mixed: a 341-teacher survey, classroom observations, 1,257 student assessments, and the interviews. So this is not qualitative research against numbers — both sides have numbers, and they were collected in very different ways.
- Nine of the ten actions rest on analysis we had already done **before** we looked at any qualitative claim. One rests on a test built specially to answer a claim, which is weaker evidence, and it is flagged where it appears.
- The bot changed substantially between 5 April and 18 May 2026. Any figure spanning those weeks mixes a change in teacher behaviour with a change in the product.
- Comparisons **between courses** are not safe — two known faults make it unreliable which course a teacher was actually in. Overall drop-off rates, which do not depend on knowing the course, are fine.

Two things limit how far any of this can be read.

**We can usually show what teachers do. We can rarely show why.** The deck mostly explains motives, and a message log cannot see a motive. Of the 30 motive-claims we could check, 29 let us confirm the behaviour was real. Only 12 gave us any way to test the explanation offered for it. So every "because" below means *consistent with*, not *caused by*. It is also why six of the ten actions are things to stop: you can safely stop doing something that demonstrably isn't working, without knowing why it isn't.

**The sources overlap more than they appear to.** Vaidehi confirmed on 3 September that her deck and the qualitative section of the IRC implementation report are the same interviews, analysed twice. Agreement between those two is worth nothing. The report's 341-teacher survey is a separate exercise, but it drew on the same pool of teachers. Agreement between the survey and the interviews is weak support, not a second opinion. The only real cross-check we have is what teachers *said* against what they *did*.

---

## Finding 1: A quarter of teachers try aprendIA and get nowhere

1,761 teachers — 28% of everyone enrolled — never answered a setup question, never started a course, never took a quiz. Not one of those things. But they are not inactive: they send about four messages across three conversations, against 21 messages and six conversations for everyone else. They tried it and it went nowhere.

The group is not all the same, and it would be wrong to treat it as one. 156 never sent a single message, so they are either unreachable numbers or teachers who never engaged at all. At the other end, about 156 sent 21 messages or more — one sent 186 — and those are almost certainly conversations our detection missed rather than teachers doing nothing. The finding rests on the roughly 1,450 in the middle, two-thirds of whom sent ten messages or fewer.

An earlier version of this note called this group "never adopted" and put it at 30% on three measurements that agreed. That was wrong twice over. The three figures were 28%, 32% and 20%, which is not agreement, and the third counted teachers who had already started a course. What is written above comes from reading the message log directly.

**What could explain it (untested):**
- The first few minutes don't deliver enough to be worth a second try.
- Setup reads like signing up for a course, and a teacher who wants one answer walks away.
- **Cost and connectivity.** Silvia's survey found 60% of teachers run out of mobile data and 51% hit poor connectivity, against only 13% citing lack of time. That points at infrastructure rather than motivation, which fits this group. The caveat is that she asked teachers who *had* adopted, so it may not describe the ones who didn't — but it is the best evidence available on why a first conversation might not happen.
- Some were enrolled without knowing, so there was never going to be a first conversation.

**How confident:** Reasonably. The group is real and we read it directly. Its edges are not — the top and bottom slices are different phenomena, and we cannot yet say which explanation dominates.

---

## Finding 2: The research describes the teachers who stayed

1,008 of 6,206 teachers are heavy users, and the research is largely a portrait of them. The teachers it reached were already unusual: of the 341 surveyed, 80% had used a phone for professional learning before aprendIA came along. And when asked, 42% said they used it weekly — against somewhere between 5% and 23% who actually did, depending on how you count a week of use.

That is worth stating carefully, because both of those are numbers. This is not a case of a qualitative impression contradicting hard data. It is two quantitative measures of the same behaviour — one collected by asking teachers, one recorded by the platform — disagreeing by a factor of between two and nine. Neither is simply wrong. They count different people by different means, so a gap is what you would expect, and reading it as error would be a mistake.

We cannot match those 341 teachers to their own records — there is no link between a phone number and a bot account — so this compares two groups of teachers rather than the same teachers twice.

**What could explain the gap (untested):**
- Who was asked — the research reached teachers the programme already knew.
- How people answer — self-reported use runs high, as it usually does.
- Both, in some proportion we cannot separate.

**How confident:** Confident about the direction, less about the size. The gap holds however we cut it, but its size moves fivefold depending on what counts as an active week, and the 16% heavy-user figure comes from a grouping that has shifted before.

---

## Finding 3: Teachers don't reject courses — they stall inside them

Of 1,052 teachers offered a course, three-quarters started one. Then 641 of them went no further, against 269 who never started at all. The teachers who stalled outnumber the teachers who refused by more than two to one. The wider pattern agrees: only 9% of teachers who start module 1 reach module 2, and 496 of 645 pilot teachers never got past the first module.

Two things limit this. Every one of those 1,052 teachers met a version of the bot that was retired in April, so we cannot say the same is true today. And 1,052 is a small slice — under a quarter of the teachers we have any record of. **Do not fund a large rewrite of module 1 until Test 4 checks whether this still holds on the current bot.**

**What could explain it (untested):**
- Module 1 saves its payoff for the end of the course, so there is nothing to come back for.
- Moving to the next module is unclear or fiddly.
- **Language** — we don't record what language a teacher is using, and someone who picks a course in one language then meets module 1 in a language they read less easily would produce exactly this pattern.
- They got what they needed in module 1 and left satisfied.

**How confident:** Reasonably. The direction is safe — we would have to be missing more than half of all progress events to overturn a 641-to-269 gap — but it describes the old bot and a fraction of teachers.

---

## Where the value came from

Worth being blunt, because it changes what we commission next.

First, a correction to how this exercise is usually described. It is not qualitative research on one side and numbers on the other. The implementation research is mostly quantitative in its own right — a 341-teacher survey, classroom observations before and after training, 1,257 student assessments. The real divide is between **what teachers and researchers report** and **what the platform records**. Both sides have numbers, and the interesting disagreements are between them.

**Almost nothing we can act on came from the reported side.** All ten actions rest on what teachers actually did on the platform. The six stop-doing-this items are all cases where the platform found nothing. No claim from the deck, and no figure from the survey, reached the action list under its own steam.

**Finding 1 is the reverse — the platform alone.** The research never surfaced the teachers who try aprendIA and get nowhere, because those are not the teachers it spoke to.

**The two sides genuinely needed each other in three places**, and they are the strongest results here. Finding 2 needs both by definition: you need the survey's 42% and the platform's 5–23% to see the gap, and the interviews to understand who was being described. Finding 3 is a different shape — the research said teachers dismiss courses on the title, and the platform showed they don't, they stall inside them. The persona corrections work the same way.

So the research earned its place **as a source of claims we could test, and as something worth studying in its own right** — not as a source of answers. That is real value. Without those 60 claims there is nothing to check and no Finding 2. But it is not what commissioning research usually promises, and it sharpens the point about sampling: if the job is to generate testable claims about all teachers, studying the ones the programme already knows is the wrong design.

---

## What the personas look like now

**Teachers who try it and get nowhere** is the strongest new persona and the first one beyond heavy and occasional users. About a quarter of everyone enrolled, and invisible in every engagement figure we publish.

**The question-only teacher** holds up. Only 12% of teachers who start a module asked a question first, so asking questions and taking courses are separate habits, not a funnel. We are not repeating the earlier headcount for this group, which was calculated on a grouping that has since changed.

**Teachers who use it because they were told to** is supported by how differently groups respond to nudges, but we cannot yet say how many. Test 1 settles that.

Two need correcting in opposite directions. **Teachers who use it less because they have learned what they needed** does not hold up across the whole population — if that were happening we would see individual teachers tapering as they got better at using it, and we don't. That rules it out as the general explanation, not for any particular teacher, and nothing in our data records whether a conversation actually helped. **Teachers held back by the cost of data** is not weak, it is unmeasured: we don't record how much data a message costs, so there is nothing to test.

---

## Ten things ready to act on

**1. About a quarter of teachers try aprendIA and get nowhere.** They send around four messages across three conversations and never complete a single thing — no setup question answered, no course started, no quiz taken. And they are not counted anywhere. Our measure of teachers leaving only registers someone who went quiet and then came back, so a teacher who never began and never returned appears in no figure at all. We do still send them messages inviting them to resume a conversation that never happened. **Count them.** The edges of the group are fuzzy: 156 sent nothing at all, and about 156 more sent so much that we are probably just failing to detect what they did.

**2. Teachers say they use aprendIA between two and nine times more than they actually do.** 42% told the survey they used it weekly. Between 5% and 23% actually did, depending on how strictly you count a week of use. **Stop using survey answers as a measure of engagement**, and pick the next research sample from what teachers do rather than from who the programme already knows. The caveat: we cannot link a phone number to a bot account, so this compares two groups of teachers rather than the same teachers twice.

**3. Teachers don't reject courses. They stall inside them.** Of those offered a course, 641 started and went no further, against 269 who never started at all — more than two stallers for every refuser. The research had suggested teachers were put off by what the courses were called; that does not hold. **So the work is in module 1 and the step to module 2.** But every teacher in this comparison used a bot we retired in April, they are under a quarter of all teachers, and we have never checked whether language is the problem.

**4. When a nudge is sent barely matters. What it says matters four times more.** Timing moves response by about two percentage points across a two-month range, which is no better than chance. Wording moves it by eight — from 3% to 12% depending on the campaign. **So stop tuning the schedule and start writing better nudges.** The wording comparison is not an experiment, though: those campaigns also differed in date, hour and who received them, so it tells us where to run a test rather than giving us the answer.

**5. Use collapses twice a year and does not recover on its own.** Weekly active teachers fall to 36 and to 72 at the two low points. **Stop counting those dips as people leaving, and try a deliberate start-of-term restart.** We cannot say the school calendar causes this: we hold no location data, and there is an equally good explanation in our own behaviour — we sent no campaign at all for 39 days across one of the dips.

**6. There is no evidence that reduced use should be counted as success.** One of the research's six explanations for falling engagement is that teachers have learned what they needed and no longer require the bot. Across the pilot cohort it does not hold: weekly active teachers fall to 7 of 645 by week 55, which is a cohort leaving rather than one settling at a lower level of need, and only 6.5% ever completed a course, so for most the learning that reading depends on never took place. **So don't reach for graduation to explain falling engagement.** This rules it out as the general pattern. It says nothing about any individual teacher, and cannot — nothing in the data records whether a conversation actually helped.

**7. Asking questions has overtaken taking courses.** Course-taking fell from 69% of teachers to 46%, while asking questions rose from 29% to 45%. **Treat question-answering as a product in its own right, with its own quality standard — not as a route into courses.** The measurement spans the period when the bot itself changed, so we cannot separate what teachers wanted from what the product started offering.

**8. Lesson planning is not the main thing teachers want.** It is 17% of what they ask for, behind a 34% bucket of general questions we have never categorised. **Don't build the roadmap around lesson planning until we know what is in that bucket.** Four-fifths of all conversations are uncategorised, so this is a description of the fifth we have labelled.

**9. Nudges work best on the teachers who need them least.** Heavy users respond at 14%, occasional users at 10%. **Stop expecting broadcast messages to bring back teachers who have gone quiet** — either target them differently or budget for nudges as maintenance rather than recovery. This is partly circular: responding to nudges is part of what makes someone a heavy user in the first place.

**10. Teachers come to aprendIA at 10am and at 8pm, and twice as often on a Tuesday as a Saturday.** **Send things when teachers are actually there.** This tells us when they show up, not when we should send — the sending half of the analysis didn't survive checking.

Rows 2, 4, 5, 6, 8 and 9 are things to stop. That is the cheaper half of the list, and the half we can defend without knowing why.

---

## Six things worth testing

| # | The question | How |
|---|---|---|
| 1 | Did engagement fall when we stopped the daily nudge on 5 April? | Compare teachers who had been getting it against those who hadn't, week by week. **The comparison has to stop before 27 April**, when the new bot features appear — three weeks, not four. Data already in hand |
| 2 | Are conversations cut short because teachers run out of data? Half of all conversations end abruptly, and three-quarters of first ones do | Offer some newly enrolled teachers a low-data mode and compare. A teacher who got what they wanted looks identical in our data to one who ran out of credit, so the trial itself has to be what tells them apart |
| 3 | Does the wording of a nudge change who responds? Response ran from 3% to 12% across campaigns | Send two or three versions on the same day, same hour, same teachers |
| 4 | Does the module-1 problem still exist on the current bot? | Give some teachers a shorter module 1 with the payoff up front, from 18 May onwards |
| 5 | Can teachers who got nowhere be brought in? | **First check the messages actually arrived** — we don't record delivery. Then try three things: a guided first conversation, a data allowance, a simpler opening |
| 6 | Does use restart at the beginning of term without a nudge? | At the next term boundary, message some dormant teachers and not others. Term dates differ by state and we hold no state data, so the timing will be blurred |

Test 1 is the cheapest and tells us the most. It already happened; we just have to look.

---

## What we cannot answer, and what would fix it

Ten claims failed for want of a measurement, not for want of evidence. "We checked and there's nothing there" and "we couldn't check" are different statements and should not be blurred.

| What we can't answer | What would fix it |
|---|---|
| Whether data cost drives teachers away | Record how much data each message uses |
| Whether three of the seven courses are ever offered | Extend course detection to all seven |
| Whether other teachers or supervisors influence use | Link phone numbers to bot accounts; get supervisor visit records |
| Whether teachers who bring a problem get a usable answer | Extend the detection back over the same period as the categoriser |
| What teachers actually ask about | Re-run the categoriser across all conversations, not a fifth |
| Any comparison between courses | Fix the two known course faults |
| Real retention rates | Our "left the platform" flag only counts teachers who came back, so it flatters every figure. Two files also disagree by 1,281 teachers |
| Whether a conversation helped | Record something at the end of a conversation about whether it worked |
| Anything by gender or location | Link phone numbers to accounts; until then, don't publish equity figures at all |
| Which campaign a message belongs to | Carry the campaign ID through from Telerivet |

Linking phone numbers to bot accounts is the single highest-value fix. It is a one-off piece of work and it unlocks four of the rows above.

---

## What we are setting aside

Eight things, briefly, so it is clear they were considered. Four can never be answered from a message log — what aprendIA saves a teacher outside the app, and several claims about how teachers feel that leave no trace, including the deck's claim that aprendIA gives teachers a place to ask without being judged. Two we checked and found nothing: use does not track the data-purchase cycle, and the day of the week a nudge goes out makes no difference. The Chris Yaw report cannot support any conclusion — it reports no sample size, no idea how many messages it looked at, and no check on its own coding. The student assessments are good instruments used for the wrong thing here: they were taken once, at the start, so they say where children began and nothing about what aprendIA did.

---

## The question this raises

**Do we spend on getting teachers started, or on keeping the ones who already are?**

One reading: the first few minutes are the problem. A quarter of teachers get nowhere, retention messaging reaches them and cannot work, and fixing the opening pays back more than anything further down.

The other: the product doesn't hold people once it has them. Only 9% get from module 1 to module 2, so bringing in more teachers just feeds a leak.

The evidence does not settle it. **What we can say is that the first reading is measured on everybody, and the second is measured on a bot that no longer exists.**

A second question sits underneath. Course-taking fell from 69% to 46% while asking questions rose from 29% to 45%, and only 12% of teachers who start a module asked a question first. If those are two separate habits rather than one funnel, then course completion measures a shrinking minority of what teachers use aprendIA for. That is a product decision, not a data question.

---

## What we still need to answer

| Question | What is needed |
|---|---|
| Did engagement fall when the daily nudge stopped? | Test 1, three-week comparison. Data already held |
| What should we count as a teacher leaving? | Separate "never started" from "left", then fix the flag so it counts teachers who never came back |
| Does the module-1 problem hold on the current bot? | Test 4, once the two course faults are fixed |
| Are the twice-yearly dips the school calendar, the product, or our own messaging? | Location data, then term dates. Test 1 tests one of the three |
| Do nudges actually bring teachers back, or would they have returned anyway? | A proper trial with a held-back group. Action 9 cannot answer this |

---

## What follows

- **Product:** Count teachers who never started separately from teachers who left, because a quarter of everyone enrolled has done nothing and is currently filed under "left".
- **Product:** Treat the first few minutes as the hardest problem in the product, because the teachers in that group send four messages and stop.
- **Product:** Treat question-answering as a product with its own quality bar, because it now accounts for as much use as courses do.
- **Product:** Hold off on rewriting module 1 until Test 4 reports, because every teacher in the study that found the problem was using a bot we retired in April.
- **Programme:** Stop tuning nudge timing and start testing nudge wording, because timing moves response two points and wording moves it eight.
- **Programme:** Stop quoting survey answers as a measure of engagement, because teachers report two to nine times the use we can see, and we asked an unusually engaged group.

---

## Revision note

This note was checked against its underlying analysis by three reviewers before release. An earlier Finding 1 said 30% of teachers "never adopted", based on 1,761 teachers with no recorded activity. All three challenged it, and reading the message log directly showed those teachers do use aprendIA — about four messages each — but never get anywhere with it. Finding 1 was rewritten.

Five smaller corrections followed: we checked 60 claims, not 116; Test 1's comparison shortens to three weeks; Test 5 gains a delivery check first; language is added as a possible explanation for the module-1 problem; and the claim that the twice-yearly dips are the school calendar is withdrawn in favour of naming the alternatives. A "Where the value came from" section was added, which is less flattering to the qualitative side than the rest of this note. Problems with our own measurements are covered in a separate note.
