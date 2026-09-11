# Claim tracker — qualitative claims extracted from the Airbel/BIT deck

> ## 🔒 FROZEN — 2026-09-03, by Philip
>
> This register is frozen. From this point, **no row changes silently.** Any alteration is
> recorded as a dated revision stating what changed and why — never edited in place.
>
> The freeze is what makes this design's guarantee auditable rather than asserted: every
> finding here was produced *before* any qualitative claim was matched to it, and from now on
> that ordering can be checked against a timestamped state rather than taken on trust.
>
> **Phase 7 must report the number of post-freeze revisions.** A register with three reads very
> differently from one with thirty.
>
> Pre-freeze corrections — the restatement adjudication, the register adjudication, and the
> reminder re-derivation — are all *below* this line and are part of the frozen state, not
> revisions to it.

*Written 2026-09-03. Phase 3 of the qual/quant synthesis (`methodology.md` §5, §18). One entry per **sub-claim**, not per insight.*

**Source, and the only source:** `research/aprendia_qualitative_findings_2026-08.md` — prose transcription of "aprendIA Implementation Research: Qualitative Findings — Key Learnings & Recommendations, Borno, Yobe and Adamawa States" (Behavioral Insights Team, Airbel Impact Lab, Aug 2026; analysis by Vaidehi Uberoi). 35-slide deck, 13 insights: 7 on why teachers engage, 6 on drop-off.

**No verdicts are assigned in this file, and none may be.** Predicted observables, test specifications, matched `QF` finding IDs and verdicts belong to phases 4–7. Writing any of them here would break the pre-registration ordering set out in `methodology.md` §6 and §6a. Claims were extracted without opening any quantitative source.

**Faithfulness rule (§5).** Claims are recorded as stated, not as improved. `original_text` is verbatim. Where a claim is ambiguous the ambiguity is recorded and left unresolved, because resolving it silently would mean later testing a claim the researchers did not make.

**Claim types.** `behavioural` — asserts teachers do something observable. `prevalence` — asserts how many or how often. `mechanism` — asserts why; a motivation or internal state, testable only through an observable implication. `segment` — asserts a distinguishable group of users exists.

**Standing sample limitation, stated once.** The whole study samples teachers *experienced with aprendIA* — 32 interviews, 8 FGDs, 15 KIIs, across Borno, Yobe and Adamawa. Every claim inherits it. It is repeated in `qual_limitation` only where it bites hardest: on claims about non-users, drop-off and never-adopters, which are made by people who did not drop off.

The deck's "behavioral recommendations to test" blocks are captured in section 3 at the end. They are proposed interventions, not assertions about the world, and are not claims.

---

## 1. Part 1 — why teachers engage

### Insight 1 — aprendIA is pulled into routines because it reduces the time, effort and uncertainty of lesson preparation

#### QC-001
**source:** Part 1, Insight 1, headline statement (paragraph directly under the insight title).
**claim_text:** Teachers' motivation to use aprendIA is highest when it reduces the time, effort and uncertainty of preparing and delivering lessons.
**original_text:** "Teachers are most motivated to use aprendIA when it makes their work easier by **reducing the time, effort, and uncertainty involved in preparing and delivering lessons.**"
**claim_type:** mechanism
**ambiguity:** "Most motivated" is a superlative with no stated comparison set — most motivated relative to which other uses, or relative to which other teachers, is not specified. The clause also bundles three distinct reductions (time, effort, uncertainty) without saying whether all three, or any one, is sufficient.
**qual_limitation:** Rests on self-reported motivation, which respondents are being asked to introspect on and rank.

#### QC-002
**source:** Part 1, Insight 1, sub-bullet 1.
**claim_text:** Teachers bring demanding, recurring tasks — lesson planning above all — to aprendIA, and it becomes part of their routine as a result.
**original_text:** "aprendIA is pulled into teachers' routines because it makes demanding, recurring tasks — particularly lesson planning — feel faster, easier, and more manageable."
**claim_type:** behavioural
**ambiguity:** "Particularly lesson planning" does not say whether lesson planning is the dominant task by volume or merely the most salient one in interview accounts.
**qual_limitation:**

#### QC-003
**source:** Part 1, Insight 1, sub-bullet 2, first clause.
**claim_text:** Lesson planning recurs as a trigger for the same teacher over time, so teachers return to aprendIA whenever the need arises again.
**original_text:** "Lesson planning creates a natural and recurring trigger for aprendIA use: each interaction delivers an immediate, reliable reduction in effort, reinforcing the likelihood that teachers return to the tool when the same need arises."
**claim_type:** behavioural
**ambiguity:** No period is attached to "recurring" — weekly, per-lesson, per-term are all consistent with the wording.
**qual_limitation:**

#### QC-004
**source:** Part 1, Insight 1, sub-bullet 2, second clause; reinforced by the hook-loop diagram ("The behavioral reward is not simply 'learning', it is immediate reduction in effort and uncertainty"; TRIGGER → ACTION → REWARD → RELIEF).
**claim_text:** Each successful interaction reinforces the trigger–action association, so use is self-strengthening over repeated cycles.
**original_text:** "each interaction delivers an immediate, reliable reduction in effort, reinforcing the likelihood that teachers return to the tool when the same need arises." / "The visual implication is that each cycle strengthens the association between the trigger (lesson planning) and the action (asking aprendIA), because the reward is fast and the relief is real."
**claim_type:** mechanism
**ambiguity:** "Reinforcing the likelihood" could mean use frequency rises with cumulative experience, or merely that use is sustained rather than decaying. The transcription itself marks the second sentence as a "visual implication" drawn from the diagram, not a stated finding.
**qual_limitation:** The reinforcement claim is a theoretical import — the habit-formation "hook" model — applied to the data, not something the interviews measured over time. The study is cross-sectional.

#### QC-005
**source:** Part 1, Insight 1, sub-bullet 3.
**claim_text:** Teachers use aprendIA for immediate relief from daily teaching demands rather than for longer-term professional development.
**original_text:** "Teachers' motivation to use aprendIA is rooted in immediate relief from everyday teaching demands, over the promise of longer-term professional development."
**claim_type:** mechanism
**ambiguity:** "Over" states a ranking, not an exclusion — whether professional-development motivation is weak, absent, or simply second is left open.
**qual_limitation:**

#### QC-006
**source:** Part 1, Insight 1, supporting quotes 2 and 3.
**claim_text:** aprendIA substantially shortens the time teachers spend on lesson planning.
**original_text:** "Before, when writing lesson plan it took me too much time to finish, but now I am given direction and instructions by aprendIA." / "Something that will take me 30 minutes to complete can now be completed in less than 10 minutes by aprendia."
**claim_type:** prevalence
**ambiguity:** The 30-to-10-minute figure is one teacher's recalled estimate for one unnamed task. Whether the deck advances it as typical or as illustrative is not stated. Typed `prevalence` because it asserts a magnitude, though it is a magnitude of time rather than of people.
**qual_limitation:** Single respondent, retrospective self-estimate of both the before and after durations, with no measurement of either.

#### QC-007
**source:** Part 1, Insight 1, supporting quote 1.
**claim_text:** Teachers substitute aprendIA for other lesson-preparation resources, specifically textbooks.
**original_text:** "It reduces my workload because I do not look for textbooks for support any longer."
**claim_type:** behavioural
**ambiguity:** Substitution ("no longer") versus supplementation is asserted by a single respondent about their own practice; the deck does not generalise it.
**qual_limitation:** Single respondent. Substitution away from a non-digital resource is outside the reach of any message-log instrument.

---

### Insight 2 — aprendIA gives teachers a private, judgment-free space to ask questions

#### QC-008
**source:** Part 1, Insight 2, headline statement.
**claim_text:** aprendIA gives teachers a private, judgment-free space for questions they would be uncomfortable putting to colleagues or supervisors.
**original_text:** "aprendIA is giving teachers a **private, judgment-free space to ask questions** they may feel uncomfortable asking colleagues or supervisors."
**claim_type:** mechanism
**ambiguity:**
**qual_limitation:** Felt judgment and felt privacy are internal states. Only their consequences can be observed anywhere outside interviews.

#### QC-009
**source:** Part 1, Insight 2, sub-bullet 1.
**claim_text:** Removing the audience lets teachers seek help earlier — before their uncertainty shows up in the classroom.
**original_text:** "By removing the audience from help-seeking, aprendIA allows teachers to address uncertainty without risking professional judgment, making it easier to seek support before that uncertainty becomes visible in the classroom."
**claim_type:** mechanism
**ambiguity:** "Before that uncertainty becomes visible in the classroom" implies a timing claim — help is sought pre-emptively rather than reactively — which sits in tension with QC-003 and with Insight 5's account of help sought in the moment of difficulty. Not resolved here.
**qual_limitation:**

#### QC-010
**source:** Part 1, Insight 2, sub-bullet 2.
**claim_text:** aprendIA lowers the social cost of admitting ignorance, which is a distinct benefit from simply being available.
**original_text:** "aprendIA may reduce the social cost of admitting \"I do not know\" — a different value from simple availability."
**claim_type:** mechanism
**ambiguity:** Hedged in the source ("may"). The claim also asserts a separation between two constructs — reduced social cost and availability — without saying how they would be told apart.
**qual_limitation:**

#### QC-011
**source:** Part 1, Insight 2, sub-bullet 3.
**claim_text:** Private, low-risk support strengthens teachers' self-efficacy, shifting aprendIA's value from task ease to felt capability.
**original_text:** "This private, low-risk support appears to strengthen self-efficacy, shifting the value of aprendIA from simply making tasks easier to helping teachers feel more capable and confident in their own teaching."
**claim_type:** mechanism
**ambiguity:** "Shifting" implies change over time, but the study is cross-sectional; whether this is a within-teacher trajectory or a difference between teachers is not stated. Overlaps substantially with Insight 7 (QC-030, QC-031).
**qual_limitation:** Self-efficacy is not measured with any instrument here; it is inferred from interview accounts.

#### QC-012
**source:** Part 1, Insight 2, supporting quote 3.
**claim_text:** Teachers use aprendIA in place of approaching a head teacher or supervisor in person.
**original_text:** "So, I don't always have to go to the Head Teacher. I can interact with aprendIA instead, and still get my problems solved without having to leave my work or seek help in person."
**claim_type:** behavioural
**ambiguity:** "Don't always" is partial substitution, not replacement. Note the direct tension with Part 2 Insight 1's fallback claim (QC-047), where the head teacher substitutes for aprendIA in the opposite direction.
**qual_limitation:** Both sides of this substitution are offline behaviour.

---

### Insight 3 — teachers may postpone structured courses because their benefits feel distant, while chat delivers an immediate reward

#### QC-013
**source:** Part 1, Insight 3, headline statement.
**claim_text:** Teachers postpone structured courses because they demand effort upfront for benefits that feel distant.
**original_text:** "Teachers may postpone structured courses because they perceive them as **requiring effort upfront**, while the benefits feel distant and less immediate."
**claim_type:** mechanism
**ambiguity:** "Postpone" is not "abandon". The claim is about deferral, which implies eventual return, but the deck does not say whether deferred courses are ever resumed.
**qual_limitation:** Hedged ("may"). Interviewees are engaged users, so those who never started a course at all are under-represented among them.

#### QC-014
**source:** Part 1, Insight 3, sub-bullet 1.
**claim_text:** Chat use is prompted by immediate teaching problems, whereas course use requires teachers to invest time upfront.
**original_text:** "Chat use is naturally prompted by immediate teaching challenges, while structured courses require teachers to invest time and effort upfront for benefits that are less immediate and less certain."
**claim_type:** behavioural
**ambiguity:**
**qual_limitation:**

#### QC-015
**source:** Part 1, Insight 3, sub-bullet 2.
**claim_text:** Chat is a pull behaviour with an immediate reward; a course is a push behaviour with a deferred one.
**original_text:** "The chat function is a **pull behavior**: a teacher encounters a problem and immediately obtains a reward. A course is a **push behavior**: teachers must initiate an activity now for benefits that may emerge later."
**claim_type:** mechanism
**ambiguity:** This is a conceptual restatement of QC-014 in behavioural-science vocabulary rather than an additional empirical assertion. Recorded separately because it is stated as its own bullet, but a reader should not count it as independent evidence.
**qual_limitation:**

#### QC-016
**source:** Part 1, Insight 3, sub-bullet 3.
**claim_text:** Low course completion does not indicate low motivation to improve; the product's behavioural proposition may itself be wrong.
**original_text:** "This suggests low course completion should not automatically be interpreted as low motivation to improve. The behavioral proposition may simply be wrong: aprendIA is asking teachers to switch from \"help me solve today's problem\" to \"invest effort today to become better tomorrow.\""
**claim_type:** mechanism
**ambiguity:** This is an interpretive rule about how to read a metric, not an assertion about teacher behaviour. It presupposes that course completion is in fact low — an unstated prevalence claim carried along inside it.
**qual_limitation:**

#### QC-017
**source:** Part 1, Insight 3, supporting quotes 1 and 2.
**claim_text:** Teachers start courses and do not complete them.
**original_text:** "I did not complete the courses, so it is hard now to tell you my most interested courses." / "I have not completed the courses for me to evaluate myself."
**claim_type:** prevalence
**ambiguity:** Neither quote distinguishes "started and abandoned" from "never started". "The courses" plural could mean all of them or the ones attempted.
**qual_limitation:** Two respondents, quoted to illustrate rather than to quantify. If non-completion is this visible among *engaged* interviewees, the standing survivorship limitation cuts the opposite way from usual here — it makes the claim conservative rather than inflated.

---

### Insight 4 — mental models shape engagement before content is even explored

#### QC-018
**source:** Part 1, Insight 4, headline statement.
**claim_text:** Teachers dismiss a course on the basis of its title, before exploring its content, when the title seems irrelevant to their context.
**original_text:** "Mental models shape engagement before content is even explored. Teachers may **dismiss a course based on its title** if it seems irrelevant to their context, even when the content could address their needs."
**claim_type:** behavioural
**ambiguity:** Dismissal on the basis of a title is asserted, but what a teacher actually sees at the point of choice — a bare label, a label plus description, a menu — is not specified anywhere in the deck.
**qual_limitation:**

#### QC-019
**source:** Part 1, Insight 4, sub-bullet 1.
**claim_text:** A subset of teachers reads a course label through a narrow or inaccurate mental model and concludes the course is not for them.
**original_text:** "Some teachers interpret a course label through a narrow or inaccurate mental model, and conclude \"this is not for me\" even when the underlying content addresses challenges they already face."
**claim_type:** segment
**ambiguity:** "Some" is unquantified. Whether this subset is identifiable by any characteristic other than the belief itself is not stated.
**qual_limitation:**

#### QC-020
**source:** Part 1, Insight 4, sub-bullet 2; supporting quote 1.
**claim_text:** Teachers read "safeguarding" as physical school security, and judge it irrelevant where security personnel are already present.
**original_text:** "**Safeguarding** is interpreted as physical security rather than protecting learners from harm — teachers who see safeguarding primarily through the lens of school security perceive little personal relevance when security personnel are already present." / "I'm least interested in safeguarding because the school has security personnel."
**claim_type:** mechanism
**ambiguity:**
**qual_limitation:** Single supporting quote for a named-course claim.

#### QC-021
**source:** Part 1, Insight 4, sub-bullet 3; supporting quote 2.
**claim_text:** Teachers frame wellbeing as a personal responsibility rather than a professional need.
**original_text:** "**Wellbeing** is framed as an individual responsibility rather than a professional need." / "I am least interested with teachers' wellbeing because I take personal care of my wellbeing."
**claim_type:** mechanism
**ambiguity:**
**qual_limitation:** Single supporting quote.

#### QC-022
**source:** Part 1, Insight 4, sub-bullet 4; supporting quote 3.
**claim_text:** Teachers see SEL as incompatible with a difficult environment rather than as valuable because of it.
**original_text:** "**SEL** (social-emotional learning) is perceived as incompatible with a difficult environment rather than potentially valuable because of it." / "I am least interested in social emotional learning because of the environment we are."
**claim_type:** mechanism
**ambiguity:** The quote does not itself state incompatibility — "because of the environment we are" is elliptical and the direction of the reasoning is supplied by the analyst.
**qual_limitation:** Single supporting quote, and it is the weakest of the three. Note also the recorded codebook drift: what the product calls "Classroom management" is substantively SEL/Healing Classroom, so course-label claims here may not map cleanly onto product labels.

#### QC-023
**source:** Part 1, Insight 4, sub-bullet 5.
**claim_text:** The barrier operates at the point of interpreting the framing, so teachers opt out of the label rather than the content.
**original_text:** "The behavioral barrier occurs at the point of interpretation: \"What I think this course is about\" determines \"whether I think it is for me.\" Teachers may be opting out of the framing, not the content — narrow mental models make highly relevant topics feel irrelevant before engagement begins."
**claim_type:** mechanism
**ambiguity:** Separating a rejection of framing from a rejection of content requires knowing what the teacher would have done under a different label — a counterfactual the study does not observe.
**qual_limitation:**

---

### Insight 5 — classroom-management challenges create a learning loop from advice to observable evidence

#### QC-024
**source:** Part 1, Insight 5, headline statement and the arrow diagram ("Immediate classroom challenge → Seek guidance → Try a concrete strategy → Observe learner response → Reinforce new practice & future use of aprendIA").
**claim_text:** Classroom-management problems produce a loop in which teachers seek advice, apply it, observe the result, and are reinforced both in the practice and in returning to aprendIA.
**original_text:** "Classroom-management challenges create a powerful learning loop: **teachers face an immediate problem, apply aprendIA's advice, and see the classroom response in real time**, turning guidance into observable evidence that reinforces both practice change and continued use."
**claim_type:** mechanism
**ambiguity:** The loop asserts four linked steps at once. Which link is being claimed most strongly — the seeking, the applying, the observing, or the reinforcement — is not separable from the wording.
**qual_limitation:** Three of the four steps happen in a classroom, not in the product. Only "seek guidance" leaves any digital trace.

#### QC-025
**source:** Part 1, Insight 5, sub-bullet 1.
**claim_text:** aprendIA creates a pause between a difficult classroom moment and the teacher's response, enabling more deliberate self-regulation.
**original_text:** "aprendIA may be creating space between a difficult moment and a response, enabling more deliberate self-regulation and learner management — aprendIA is seen to give teachers an alternative to responding automatically in stressful or difficult classroom moments."
**claim_type:** mechanism
**ambiguity:** Hedged twice ("may be", "is seen to"). Whether the pause happens in the moment — teacher consults mid-lesson — or between lessons is not specified, and the two have very different implications.
**qual_limitation:**

#### QC-026
**source:** Part 1, Insight 5, sub-bullet 2; supporting quotes 1 and 2.
**claim_text:** aprendIA's advice is concrete enough to act on, and teachers report applying specific named strategies such as clapping routines and energisers.
**original_text:** "Advice is concrete enough to translate into action: teachers describe applying specific strategies, such as clapping routines and energizers, rather than simply receiving general information." / "aprendIA told me that I should clap once and say if you hear me clap two and three. When I implemented this strategy, my learners kept quiet."
**claim_type:** behavioural
**ambiguity:** "Teachers describe applying" is a report of application, not observed application. The deck does not distinguish the two.
**qual_limitation:** Self-reported classroom practice, unobserved.

#### QC-027
**source:** Part 1, Insight 5, sub-bullet 3.
**claim_text:** When a strategy visibly works, teachers' confidence in the new behaviour strengthens and the perceived value of returning to aprendIA rises.
**original_text:** "Visible success reinforces both the practice and the tool: when a strategy appears to work, teachers receive experiential evidence that strengthens confidence in the new behavior and increases the perceived value of returning to aprendIA for future challenges."
**claim_type:** mechanism
**ambiguity:** "Increases the perceived value of returning" is about perception, not about returning. Whether return behaviour actually follows is left implicit.
**qual_limitation:** Success is defined by the teacher's own account of the classroom response.

---

### Insight 6 — adoption is socially reinforced: peers enable access, supervisors endorse use

#### QC-028
**source:** Part 1, Insight 6, headline statement.
**claim_text:** aprendIA adoption is socially reinforced, with peers enabling access and supervisors endorsing use.
**original_text:** "aprendIA **adoption is socially reinforced:** peers enable access, while supervisors endorse use."
**claim_type:** mechanism
**ambiguity:** "Adoption" here could mean first adoption or continued use; the two sub-bullets below describe different phases.
**qual_limitation:**

#### QC-029
**source:** Part 1, Insight 6, sub-bullet 1; supporting quotes 1 and 2.
**claim_text:** Teachers share phones and hotspots with colleagues, so some teachers access aprendIA through another teacher's device or connection.
**original_text:** "**Peers act as informal access infrastructure:** teachers are seen to share phones and hotspots, helping colleagues overcome device and data constraints and lowering practical barriers to use." / "Those who are out of data... use pair to pair support through sharing of hotspots." / "Some teachers share their phones with those who don't have Android phones."
**claim_type:** behavioural
**ambiguity:** Hotspot sharing and handset sharing are conflated in one bullet but are materially different — sharing a hotspot leaves each teacher on their own account, sharing a handset means one account carries two teachers' activity. The deck does not separate them.
**qual_limitation:**

#### QC-030
**source:** Part 1, Insight 6, sub-bullet 2; supporting quote 3.
**claim_text:** Supervisor encouragement signals that using aprendIA is professionally valued, and prompts teachers to engage.
**original_text:** "**Supervisors create a powerful social norm:** encouragement from supervisors is often seen as a signal that using aprendIA is valued and professionally relevant, prompting teachers to engage." / "The encouragement and the explanation given by our supervisor, because he said it will help me improve my teaching and learning profession. That always prompted me to use aprendIA."
**claim_type:** mechanism
**ambiguity:** "Often" is unquantified. Note the tension with Part 2 Insight 5 (QC-053), which casts externally prompted use as a weakness rather than a driver — the same behaviour is read positively here and negatively there.
**qual_limitation:** KII respondents include supervisors and stakeholders, who have an interest in their own encouragement mattering.

#### QC-031
**source:** Part 1, Insight 6, sub-bullet 3.
**claim_text:** Peer help and supervisor endorsement enable use without teachers feeling monitored, preserving the autonomy that makes aprendIA valuable.
**original_text:** "**Support appears more powerful than surveillance:** peer assistance and supervisor endorsement enable and normalise use without making teachers feel monitored, preserving the autonomy and psychological safety that make aprendIA valuable."
**claim_type:** mechanism
**ambiguity:** "More powerful than surveillance" implies a comparison with a surveillance condition that was not observed — no arm of the study involved monitored use.
**qual_limitation:**

---

### Insight 7 — positive experiences build confidence in teaching abilities, not just in the tool

#### QC-032
**source:** Part 1, Insight 7, headline statement and sub-bullet 1.
**claim_text:** When aprendIA's guidance works in practice, teachers gain evidence of their own capability, which builds confidence in their teaching and encourages continued use.
**original_text:** "Positive experiences with aprendIA build **teachers' confidence in their own teaching abilities** and encourage them to keep using the platform." / "**Success turns reassurance into self-efficacy:** when aprendIA's guidance works in practice, teachers gain evidence that they can handle teaching challenges successfully."
**claim_type:** mechanism
**ambiguity:** Two consequences are bundled — confidence in one's teaching, and continued platform use — and the deck does not say whether the second depends on the first.
**qual_limitation:** Restates QC-011 and QC-027 in different words; the three should not be counted as independent evidence for the same mechanism.

#### QC-033
**source:** Part 1, Insight 7, sub-bullet 2.
**claim_text:** The value teachers take from aprendIA changes over time, from task ease to felt professional capability.
**original_text:** "**The psychological reward deepens over time:** the value is seen to shift from \"this makes my work easier\" to \"this makes me feel more capable and confident as a teacher.\""
**claim_type:** mechanism
**ambiguity:** "Over time" is asserted from a single cross-sectional round. Whether this is a within-teacher change or a contrast between longer- and shorter-tenured teachers is not stated.
**qual_limitation:** No longitudinal component in the study design; the trajectory is inferred from retrospective accounts.

#### QC-034
**source:** Part 1, Insight 7, sub-bullet 3; supporting quotes.
**claim_text:** Teachers are emotionally attached to aprendIA, reacting strongly to the prospect of losing it, which indicates it functions as a trusted source of reassurance rather than only a task tool.
**original_text:** "**Emotional attachment signals embedded value:** teachers' strong reactions to imagining aprendIA unavailable suggest it is becoming a trusted source of professional reassurance, not simply a task-completion tool." / "Before confuses me, but now it is my best friend."
**claim_type:** mechanism
**ambiguity:** The reaction was elicited by a hypothetical removal question, so the strength of reaction is partly a property of the interview prompt.
**qual_limitation:** This claim is the one most exposed to the standing survivorship limitation. Emotional attachment is being reported by the teachers who stayed; by construction no one who left could express it.

---

## 2. Part 2 — underlying factors causing drop-off and low engagement

*Standing note for this whole section: these are claims about teachers who did not adopt or who disengaged, made by a sample of teachers experienced with aprendIA plus stakeholders (SSOs, MoE officials) speaking about others. The evidence is second-hand on precisely the population the claims are about.*

### Insight 1 — some apparent "drop-off" is actually failure to ever cross the adoption threshold

#### QC-035
**source:** Part 2, Insight 1, headline statement.
**claim_text:** Part of what is measured as drop-off is not drop-off at all, but teachers who never crossed the adoption threshold.
**original_text:** "Some apparent \"drop-off\" is actually **failure to ever cross the adoption threshold.**"
**claim_type:** segment
**ambiguity:** "Adoption threshold" is not defined anywhere in the deck — one successful interaction, one session, repeated use, and independent use are all consistent with the phrase.
**qual_limitation:** Direct survivorship exposure: never-adopters are described by third parties, not interviewed.

#### QC-036
**source:** Part 2, Insight 1, sub-bullet 1.
**claim_text:** Some teachers are enrolled as users but were never onboarded, and so never develop the capability or confidence to use aprendIA independently.
**original_text:** "Some teachers are enrolled as users but seem to have never been onboarded, and hence never develop the capability or confidence to use aprendIA independently."
**claim_type:** segment
**ambiguity:** "Never been onboarded" conflates two things the deck does not separate: never having gone through the bot's onboarding flow, and never having received human orientation or training.
**qual_limitation:** Hedged ("seem to"). Reported about others, not by the people concerned.

#### QC-037
**source:** Part 2, Insight 1, sub-bullet 2; supporting quotes 1.
**claim_text:** Limited Android or WhatsApp confidence prevents some teachers from using aprendIA independently, so they never have a first successful interaction.
**original_text:** "**Digital capability blocks the first win:** limited Android or WhatsApp confidence prevents some teachers from successfully using aprendIA independently." / "I tried using it but couldn't," "I don't know how to use it," "My inability to use android phone well."
**claim_type:** mechanism
**ambiguity:** Device access and device confidence are run together — "inability to use android phone well" is a skill claim, but Insight 6 of Part 1 describes teachers who do not own an Android phone at all.
**qual_limitation:**

#### QC-038
**source:** Part 2, Insight 1, sub-bullet 2, second sentence; pathway diagram.
**claim_text:** Without a successful first interaction, teachers never experience the benefit that would reinforce continued engagement, and non-use persists.
**original_text:** "Without a successful first interaction, they never experience the immediate benefits that could reinforce continued engagement." / "Low digital confidence → unsuccessful first use of aprendIA → no immediate experienced value → fallback to familiar support (head teachers) → persistent non-use of aprendIA."
**claim_type:** mechanism
**ambiguity:** "Successful first interaction" is undefined in observable terms, as with QC-035.
**qual_limitation:**

#### QC-039
**source:** Part 2, Insight 1, sub-bullet 3; supporting quote 2 (SSO).
**claim_text:** Because these teachers fall back on colleagues and head teachers, their needs are still met and their non-adoption is mistaken for low usage.
**original_text:** "**Fallback options hide non-adoption:** because these teachers can fall back on familiar sources of support, such as colleagues or head teachers, their needs continue to be met, making this \"hidden non-adoption\" easy to mistake for low usage." / "Some teachers do not even know how to use WhatsApp. They fell back on the head teacher, so their needs are being met and its not a problem" — SSO
**claim_type:** mechanism
**ambiguity:** "Their needs continue to be met" is asserted, not established — the SSO's judgment that "its not a problem" is a stakeholder assessment, not a measured outcome.
**qual_limitation:** Single KII respondent (an SSO) speaking about teachers who were not themselves interviewed. Runs opposite to QC-012, where aprendIA substitutes for the head teacher.

---

### Insight 2 — repeated data costs introduce friction every time a teacher decides whether to engage

#### QC-040
**source:** Part 2, Insight 2, headline statement.
**claim_text:** Data costs impose friction at every decision to engage with aprendIA, not only at first use.
**original_text:** "Repeated **data costs introduce friction** every time a teacher decides whether to engage with aprendIA."
**claim_type:** mechanism
**ambiguity:**
**qual_limitation:**

#### QC-041
**source:** Part 2, Insight 2, sub-bullet 1; pathway diagram; supporting quotes 1 and 2.
**claim_text:** When data is scarce, teachers weigh the value of support against a cost they bear personally, and even motivated teachers postpone or abandon use as a result.
**original_text:** "**Every use carries a fresh trade-off:** when data is scarce, teachers must weigh the immediate value of seeking support against a personally borne cost, making even motivated users postpone or abandon use." / "Securing sufficient financial support to meet personal needs and cover the cost of data for teaching resources is difficult."
**claim_type:** mechanism
**ambiguity:** "Postpone or abandon" spans a temporary delay and a permanent exit, which have entirely different signatures in any usage record.
**qual_limitation:**

#### QC-042
**source:** Part 2, Insight 2, sub-bullet 2.
**claim_text:** Unlike a one-time onboarding barrier, data cost recurs at every interaction and so disrupts the formation of consistent usage habits.
**original_text:** "**The friction repeats rather than disappears after adoption:** unlike a one-time onboarding barrier, data costs resurface with every interaction, disrupting the formation of consistent usage habits."
**claim_type:** mechanism
**ambiguity:** Directly contradicts nothing in the deck, but sits awkwardly with Part 1 Insight 1's habit-formation loop, which describes habits forming reliably. Whether the two describe different teachers or the same teachers is not addressed.
**qual_limitation:**

#### QC-043
**source:** Part 2, Insight 2, sub-bullet 3; supporting quote 3.
**claim_text:** Perceived data cost discourages engagement independently of actual cost, evidenced by widespread demand for offline access despite some teachers reporting low data consumption.
**original_text:** "**Perceived (and real) cost challenges may matter as much as actual cost:** widespread demand for offline access, despite some teachers reporting low data consumption, suggests that the salience of paying for data itself may discourage engagement." / "There should be offline videos and documents. It'll be easier for us to use them."
**claim_type:** prevalence
**ambiguity:** "Widespread" is unquantified, and demand for offline access is being read as evidence of cost salience rather than of, say, network unreliability. The alternative reading is not addressed. Typed `prevalence` because "widespread" is the load-bearing word; the surrounding claim is mechanism.
**qual_limitation:** Double-hedged ("may matter", "suggests", "may discourage").

---

### Insight 3 — use is anchored to teaching routines, so engagement weakens when those routines disappear

#### QC-044
**source:** Part 2, Insight 3, headline statement.
**claim_text:** aprendIA use is anchored to teaching routines, so engagement weakens when those routines stop.
**original_text:** "aprendIA use is **anchored to teaching routines**, so engagement naturally weakens when those routines disappear."
**claim_type:** behavioural
**ambiguity:**
**qual_limitation:**

#### QC-045
**source:** Part 2, Insight 3, sub-bullet 1; supporting quotes.
**claim_text:** Use falls during holidays, examination periods, mid-term breaks and periods of reduced attendance, because the behavioural cues disappear.
**original_text:** "**Holidays and seasons disrupt use:** teachers often use aprendIA around lesson preparation and classroom challenges. During holidays, examination periods, mid-term breaks, or periods of reduced attendance, those behavioral cues disappear." / "I used it two weeks ago before I went on mid-term break." / "I don't use it when I go to the farm."
**claim_type:** behavioural
**ambiguity:** Four distinct calendar conditions are bundled, and the second quote adds a fifth (agricultural work) that is not in the bullet. They need not behave alike.
**qual_limitation:**

#### QC-046
**source:** Part 2, Insight 3, sub-bullet 2.
**claim_text:** Lesson planning and classroom challenges are the cues that prompt use, so use stops when those cues pause.
**original_text:** "**Teaching routines cue engagement:** lesson planning and classroom challenges naturally prompt aprendIA use; when these routines pause, the trigger to engage disappears with them."
**claim_type:** mechanism
**ambiguity:** Restates QC-044 and QC-003 from the cue side. Not an independent assertion.
**qual_limitation:**

#### QC-047
**source:** Part 2, Insight 3, sub-bullet 3.
**claim_text:** Retention metrics that ignore the school calendar misclassify predictable pauses in need as teacher disengagement.
**original_text:** "**Usage should be interpreted in context:** retention metrics that ignore the school calendar risk misclassifying predictable pauses in need as teacher disengagement."
**claim_type:** mechanism
**ambiguity:** A methodological instruction rather than a claim about teachers. Its empirical content is the presupposition that a material share of measured disengagement is calendar-driven, which is not stated as a magnitude.
**qual_limitation:**

#### QC-048
**source:** Part 2, Insight 3, pathway diagram, final step.
**claim_text:** When routines resume, use does not automatically resume with them and may need to be reinforced.
**original_text:** "Teaching routine disappears → cue to use disappears → usage falls → routine resumes → usage may need to be reinforced for it to return."
**claim_type:** behavioural
**ambiguity:** Sits in tension with QC-044, which frames the pause as a natural consequence of routine and implies return with routine. Whether return is automatic or needs prompting is left open by "may".
**qual_limitation:** Drawn from a diagram, with no supporting quote attached.

---

### Insight 4 — anticipated effort can prevent teachers from ever experiencing the time savings that would motivate use

#### QC-049
**source:** Part 2, Insight 4, headline statement.
**claim_text:** Anticipated effort stops teachers from experiencing the time savings that would motivate continued use.
**original_text:** "**Anticipated effort** can prevent teachers from experiencing the very time savings that would motivate continued use."
**claim_type:** mechanism
**ambiguity:**
**qual_limitation:** The teachers described here are largely non-users; the sample is of users.

#### QC-050
**source:** Part 2, Insight 4, sub-bullet 1; supporting quote 1.
**claim_text:** Busy teachers perceive aprendIA as another task, weighing the effort of learning the tool, formulating a question and interpreting the response.
**original_text:** "aprendIA for some is perceived as another task: some busy teachers are seen to focus on the immediate effort of learning the tool, formulating a question, and interpreting the response, before they have experienced its benefits." / "I don't get time to use aprendIA because of heavy workload."
**claim_type:** mechanism
**ambiguity:** Three separate effort components are named — learning, formulating, interpreting — with no indication of which dominates. The deck's own research-gaps section (§4, gap 2) concedes this is exactly what is not known.
**qual_limitation:** "Are seen to" — reported observation of others.

#### QC-051
**source:** Part 2, Insight 4, sub-bullet 2; supporting quote 2 (SSO).
**claim_text:** For some teachers the expected effort now outweighs an unexperienced future benefit, so they postpone or avoid first use.
**original_text:** "**Perceived effort outweighs an inexperienced benefit:** the promise that aprendIA will save time is less compelling for such teachers than the effort teachers expect to incur now, leading some to postpone or avoid first use." / "See it as extra work instead of a tool that can support them." — SSO
**claim_type:** mechanism
**ambiguity:** "Postpone or avoid first use" again spans delay and permanent non-use.
**qual_limitation:** The supporting evidence is a single SSO's characterisation of teachers, not a teacher's own account.

#### QC-052
**source:** Part 2, Insight 4, sub-bullet 3; pathway diagram.
**claim_text:** Without an early successful experience the "extra work" perception persists, and teachers never discover the time savings.
**original_text:** "**Early non-use can reinforce the wrong mental model:** without an early successful experience, such teachers never discover the time savings, allowing the perception of aprendIA as \"additional work\" to persist." / "Anticipated effort of using aprendIA → delayed use → no experienced time-saving → \"extra work\" perception persists → disengagement continues."
**claim_type:** mechanism
**ambiguity:** Near-identical in structure to QC-038 (Part 2 Insight 1), which routes the same "no first win → persistent non-use" chain through digital capability rather than anticipated effort. The two insights propose different causes for the same observable pattern and the deck does not distinguish them.
**qual_limitation:**

---

### Insight 5 — aprendIA is framed as a programme requirement rather than a personally useful tool

#### QC-053
**source:** Part 2, Insight 5, headline statement.
**claim_text:** Teachers mentally frame aprendIA as a programme requirement rather than a personally useful teaching tool, so their engagement depends on external prompts.
**original_text:** "aprendIA is **mentally framed by teachers as a program requirement** rather than a personally useful teaching tool, so engagement becomes dependent on external prompts."
**claim_type:** mechanism
**ambiguity:** Stated without a quantifier, so it reads as applying to teachers generally, while sub-bullet 1 below restricts it to "teachers who associate aprendIA primarily with IRC". The scope of the claim differs between the headline and the bullet.
**qual_limitation:** The only supporting evidence is one MoE key-informant quote.

#### QC-054
**source:** Part 2, Insight 5, sub-bullet 1; supporting quote (MoE).
**claim_text:** Teachers who associate aprendIA primarily with IRC treat use as something the programme expects of them rather than as a choice.
**original_text:** "**When aprendIA is perceived as \"IRC's tool,\" engagement remains externally driven rather than personally owned:** teachers who associate aprendIA primarily with IRC may interpret use as something the program expects of them, rather than a tool they choose because it helps them teach." / "Many teachers still see aprendia as an IRC activity, not as a tool that can support or improve their teaching and learning process." — MoE
**claim_type:** segment
**ambiguity:** "Many teachers" in the quote is unquantified, and it is a ministry official's estimate of teacher beliefs rather than teachers' own statements.
**qual_limitation:** Single KII, and an institutional respondent rather than a user.

#### QC-055
**source:** Part 2, Insight 5, sub-bullet 2; pathway diagram.
**claim_text:** Training, reminders and supervisor encouragement trigger engagement, but use weakens once those external cues stop.
**original_text:** "**External prompts sustain use without building ownership:** training, reminders, and supervisor encouragement may trigger engagement, but use can weaken once these external cues disappear." / "aprendIA framed as \"IRC's tool\" → external motivation → reliance on program prompts → prompts fade → engagement declines."
**claim_type:** behavioural
**ambiguity:** Directly opposed in valence to QC-030, where supervisor encouragement is a driver of engagement. Whether the deck means these as compatible (prompts work but do not build ownership) or as a genuine tension is not addressed.
**qual_limitation:**

#### QC-056
**source:** Part 2, Insight 5, sub-bullet 3.
**claim_text:** Sustained engagement requires teachers' perceived ownership to shift from "IRC wants me to use this" to "this helps me teach".
**original_text:** "**Sustained engagement requires a shift in perceived ownership:** aprendIA needs to move from \"something IRC wants me to use\" to \"a tool that helps me solve my teaching challenges.\""
**claim_type:** mechanism
**ambiguity:** Phrased as a requirement, which makes it a design prescription rather than a finding. It is closer in kind to the recommendation blocks in section 3 than to the claims around it.
**qual_limitation:**

---

### Insight 6 — reduced use may reflect growing confidence rather than declining engagement

#### QC-057
**source:** Part 2, Insight 6, headline statement.
**claim_text:** Some reduction in use reflects teachers' growing confidence and professional judgment rather than disengagement.
**original_text:** "As teachers become **more confident, using aprendIA less often may sometimes reflect greater professional judgment** rather than declining engagement."
**claim_type:** segment
**ambiguity:** Triple-hedged ("may sometimes"). No indication of what share of reduced use this accounts for, and no stated way to tell a confident reducer from a disengaged one.
**qual_limitation:** Typed `segment` because the claim's force is that a distinguishable group exists within the reducing population.

#### QC-058
**source:** Part 2, Insight 6, sub-bullet 1; supporting quotes.
**claim_text:** Teachers choose not to use aprendIA when they already understand a topic or feel equipped to handle it independently, so need declines as confidence grows.
**original_text:** "**Need naturally declines as confidence grows:** teachers are seen to choose not to use aprendIA when they already understand a topic or feel equipped to handle the task independently." / "I don't need help with this anymore, I feed confident." / "When I did not feel the need for additional support I dont use it."
**claim_type:** mechanism
**ambiguity:** Topic-level non-use ("this topic") and overall reduction in use are different things, and the bullet slides between them.
**qual_limitation:**

#### QC-059
**source:** Part 2, Insight 6, sub-bullet 2.
**claim_text:** Selective use indicates teachers exercising agency rather than becoming dependent on the tool.
**original_text:** "**Selective use can reflect stronger professional judgment:** choosing when aprendIA adds value and when it does not suggests teachers may be exercising agency rather than becoming dependent on the tool."
**claim_type:** mechanism
**ambiguity:** "Selective use" is not defined against any baseline of what non-selective use would look like.
**qual_limitation:**

#### QC-060
**source:** Part 2, Insight 6, sub-bullet 3.
**claim_text:** Reduced reliance on aprendIA can itself be a successful outcome — capability built — rather than attrition.
**original_text:** "**Some see reduced reliance itself to be a positive outcome:** if previous interactions have built knowledge and confidence, reduced use can represent successful capability-building rather than attrition."
**claim_type:** mechanism
**ambiguity:** "Some see" attributes this to unnamed respondents, so it records a stakeholder opinion about how to value an outcome rather than an assertion about what is happening. It is a normative claim wearing empirical clothing.
**qual_limitation:** The deck's own transcription flags that this insight carries Insight 5's pathway diagram verbatim — a suspected copy-paste artefact — so the mechanism this insight proposes has no diagram of its own in the source.

---

## 3. Behavioural recommendations to test — not claims

The deck attaches a "behavioral recommendations to test" block to eleven of its thirteen insights (Part 1 Insight 7 and Part 2 Insight 6 have none). These are proposed product interventions, not assertions about the world, and they carry no `QC` identifier and no verdict. They are recorded here because they are the deck's principal ask of the product team and because several later phases may want to key findings to them.

**Part 1, Insight 1.** Embed professional-development content into moments of active problem solving, surfacing short learning tips inside the problems teachers are already solving. Design around recurring "moments of need", making high-frequency tasks ("Plan tomorrow's lesson", "Explain this topic", "Help me teach this concept") prominent one-tap entry points.

**Part 1, Insight 2.** Make privacy explicit at the moment of asking. Create a judgment-free "check my thinking" pathway ("Am I explaining this correctly?", "Check my lesson before I teach it"). Turn reassurance into self-efficacy by prompting the teacher to make the final judgment.

**Part 1, Insight 3.** Turn courses from push into pull by surfacing short modules in response to problems teachers are already raising. Break courses into 5–10 minute completable wins with visible progress. Bring the reward forward ("1 skill completed", "Try this in your next lesson", "Did it work?").

**Part 1, Insight 4.** Reframe modules around teachers' lived problems rather than abstract concepts — safeguarding becomes "How to discipline learners without hitting or causing harm"; SEL becomes "Managing noise, conflict and difficult behavior in the classroom"; teacher wellbeing becomes "Managing stress when teaching becomes overwhelming".

**Part 1, Insight 5.** Design for the moment of difficulty, with one immediately actionable response first. Follow up on recommended strategies ("Did you try this strategy? What happened?"). Build a "what works for my class" toolkit of saved strategies.

**Part 1, Insight 6.** Formalise peer support through buddy or peer-learning features. Equip supervisors with lightweight prompts to encourage rather than monitor. Make peer success visible.

**Part 2, Insight 1.** Engineer a guaranteed first win through hands-on, task-based onboarding. Provide assisted pathways for low-confidence users. Detect and re-engage "never-started" users, distinguishing them from registered teachers who have interacted.

**Part 2, Insight 2.** Remove the cost at the point of use — zero-rated access for the first few months, small data allocations, low-data modes. Make low data use visible. Preserve access when connectivity is constrained.

**Part 2, Insight 3.** Align engagement with the school calendar. Design a return-to-routine trigger ("Planning your first lesson back?"). Measure active use against expected need, building seasonality into engagement metrics.

**Part 2, Insight 4.** Build an immediate first win for first-time users through one familiar high-effort task. Reduce the effort of asking with one-tap prompts. Make the time saving visible after task completion.

**Part 2, Insight 5.** Shift ownership to the teacher by minimising IRC branding and personalising around "your classroom, your challenges, your progress". Anchor use to teachers' goals ("What would make teaching easier today?") rather than programme asks. Build identity through personalisation.

---

## 4. Source material not extracted as claims

Recorded so the omission is visible rather than silent.

**Part 4 — research gaps and proposed next steps.** The deck's three stated gaps are claims about the study's own coverage, not about teachers: that the sample over-represents engaged teachers, that the point of friction in the user journey is unknown, and that the research captures what teachers say rather than what they do. They function as limitations and as a next-phase proposal. Gap 1 is the source of the standing survivorship limitation applied throughout this tracker.

**Part 5 — cross-references to the questions registry.** Written by the transcriber, not by the deck. Not extracted, and not consulted for claim content.

**The Part 2 Insight 6 pathway diagram.** Repeats Insight 5's diagram verbatim. The transcription flags it as a probable copy-paste artefact in the original. No claim extracted from it; the anomaly is recorded at QC-060.

---

# Restatement adjudication — Philip, 2026-09-03

The extraction flagged four sets as possible restatements. Adjudicated before the freeze.

**Rule: cross-reference, never merge.** A claim asserted three times across three insights is evidence about what the researchers thought mattered, and merging would erase that. But three rows resolving the same way on the same evidence must not read as three independent confirmations. So each row keeps its identity and names its siblings, and **phase 7 must count a cross-referenced set once when tallying verdicts, not once per row.**

## QC-011 — stands alone

Not a restatement. QC-011 asserts a **step-change to a different and more valuable kind of impact** — a concentration of value, not a shift along one dimension. QC-027 and QC-032 assert a *mechanism for how the thing works*. Different assertions; keep separate with no sibling link.

## QC-027 ↔ QC-032 — cross-referenced

The same mechanism stated in two insights. Neither merged. **Count once in phase 7.**

## QC-014 ↔ QC-015 — cross-referenced

The same claim in pull/push vocabulary. **Count once in phase 7.**

## QC-044 ↔ QC-046 — KEPT SEPARATE, and deliberately

Superficially similar; behaviourally distinct, and the distinction is testable.

- **QC-044** is a **general state**: I am teaching at the moment, therefore I need aprendIA. Predicted signature — sustained baseline use through term, falling in holidays.
- **QC-046** is a **specific trigger**: a particular upcoming activity prompting a particular behaviour. Predicted signature — spiky use clustered before identifiable events.

Merging them would destroy a test we can actually run. Both feed §8a's routine-anchoring signature work, but they predict *different shapes*, and separating those shapes is informative about which mechanism is operating.

## QC-038 ↔ QC-052 — cross-referenced, with the distinction recorded

Substantially similar chain (no first win → persistent non-use), different framing:

- **QC-038** — building a *positive* experience. Predicts the quality of the first encounter matters.
- **QC-052** — removing a *negative* from classroom preparation. Predicts use concentrated at pain points.

Partially separable, more weakly than QC-044/046. Cross-referenced rather than merged so testing can attempt the split. **Count once in phase 7 unless the split succeeds.**

## Claim status of QC-004, QC-048, QC-056 — all three are claims

The extraction queried whether these were assertions about the world. They are.

- **QC-004** — a self-reinforcing cycle promotes use. A claim. `qual_limitation`: drawn from a diagram with no supporting quote, and it **imports an external habit-formation model onto cross-sectional data** — the model is the deck's interpretive frame, not a finding from the interviews.
- **QC-048** — routine alone is insufficient without a reminder or other trigger. A claim. `qual_limitation`: diagram-sourced, no supporting quote.
- **QC-056** — **record the presupposition, not the prescription.** Grammatically this is a design recommendation ("aprendIA needs to move from 'something IRC wants me to use' to..."). It presupposes that teachers *currently* experience aprendIA as an obligation, and that presupposition is the claim: testable, and identical to the programme-compliance-framed drop-off mechanism. Consistent with §8a — a mechanism claim smuggles in a factual presupposition, and the presupposition is ours to check.

## Consequence for the register

No claim is removed. The tracker still holds 60 rows. Three cross-referenced sets (QC-027/032, QC-014/015, QC-038/052) must be tallied as **three**, not six, when phase 7 reports verdict counts. QC-044 and QC-046 are counted separately and tested separately.
