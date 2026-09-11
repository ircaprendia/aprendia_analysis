# aprendIA implementation research — cross-referenced synthesis
*Prepared by Philip Blue, August 2026, for the September workshop with Silvia Diazgranados Ferrans and Vaidehi Uberoi. Maps existing evidence onto the 12-category Implementation Research Learning Agenda (`analysis/2026 Implementation Research Learning Agenda.docx`), the IRB-approved frame Emma Kane asked the three of us to populate.*

Sources cited by short name below:
- **Draft Report** — `analysis/Aprendia Implementation Research Report.docx` (the draft implementation research report — survey n=341, classroom observation, EGRA/EGMA/SEL child assessment n=1,257)
- **Registry** — `research/aprendIA_research_questions.md` (Q-UIDs and A-UIDs as cited)
- **Qual findings** — `research/aprendia_qualitative_findings_2026-08.md` (Airbel Behavioral Insights: 32 interviews, 8 FGDs, 15 KIIs)
- **Briefing: bot-generation** — `analysis/briefing_notes/briefing_note_bot_generation_DRAFT.md`
- **Briefing: course funnel** — `analysis/briefing_notes/briefing_note_course_funnel_v1_annotated.md`
- **Action plan** — `analysis/aprendia_briefing4_action_plan_2026-08.md`
- **Product feedback** — `research/product_feedback_notes.md` (16 numbered items)
- **Working log** — `working_log.md`
- **Briefing #1–#4 (final)** — finalized versions of all four briefing notes, retrieved from Box via claude.ai and converted to markdown 24 Aug 2026 (`Briefing #1` = "why teachers don't come back after Day 1", `#2` = "what are teachers actually doing", `#3` = "do we trust the cluster typology", `#4` = "the event schema and what it lets us see" — #4 is the finalized version of Briefing: bot-generation above, and matches it closely)
- **Data notes 1–9** — the nine historical data notes, 2025-10-10 through 2026-02-16, also retrieved from Box 24 Aug 2026

*Addendum note: the four finalized briefing notes matched the local drafts already used in this synthesis closely enough that no correction was needed to Deliverable 1 above. The nine data notes add earlier, more granular detail feeding several categories — folded in below rather than reworking the whole document.*

---

## Deliverable 1 — Cross-referenced synthesis by category

### 1. Reach & Coverage — well covered on numbers, thin on pathway comparison

**What we know:**
- Platform reach is broad: 5,971 unique users had accessed aprendIA as of the 18 Aug 2026 dashboard extract, a substantially wider population than the 341-educator implementation research (IR) cohort surveyed (source: Draft Report, "Results — aprendIA Reach and Platform Engagement"). The two populations overlap but are not the same — the Draft Report is explicit that platform data describes reach, not the IR sample.
- IR cohort demographics: 92% teachers, 6% head teachers, 2% SSOs; 58% women, 42% men; 44% Borno, 35% Adamawa, 21% Yobe; all in formal schools (Draft Report, Participants).
- Awareness pathway: SSOs are the dominant channel (57.2% of teachers first learned of aprendIA this way), then formal training (22.0%), then school leadership (16.9%) — peer/social channels register near zero as an *awareness* source (Draft Report, "aprendIA Access, Awareness and Use").
- A-08 (Registry): being a female teacher predicts Day-1 return (OR 1.32); Q-062 (Registry, open) flags that Scale-up reached only 22% women vs. Pilot's 42% at the platform level.

**Tension worth flagging, not silently reconciled:** the IR survey sample is 58% women, but the platform-wide event data (briefing: bot-generation) shows women reach a quiz at 17.4% vs. men's 10.7% — women appear both over-represented in the *surveyed* cohort and more likely to convert once they engage, while Q-062 flags under-reach of women at the Scale-up intake level. These are three different slices (survey sample composition, quiz-conversion rate, cohort-level reach) that are easy to conflate into one "gender" story; they are not the same finding and should not be merged in the workshop presentation.

**Gap:** the learning agenda's specific question — "how do non-IRC-pathway users differ from IRC-enrolled users" — is not answered anywhere in current material. The 5,971 vs. 341 gap is exactly this population, and nothing here characterises it.

---

### 2. Dosage, Usage & Engagement Patterns — the best-covered category, and the one with the sharpest self-report/behavioural-data tension

**What we know:**
- Two stable engagement types: power users (~20%, ~389 messages, 28.6 sessions) and occasional users (~80%, ~72 messages, 6.6 sessions) — A-01, validated by six independent clustering methods converging on k=2 (A-045/046/047, Registry).
- Platform-level: 1.7 sessions/active-user/week over the most recent four-week window, a 6% increase on the prior four weeks (Draft Report).
- Survey self-report: 42.2% report using aprendIA weekly or more, a further 43.8% two-to-three times in four weeks — 86.0% report at least two uses in four weeks, and only 1.6% report no use at all (Draft Report).
- Bot-generation briefing: the May 2026 menu change (course / solve-a-challenge / toolkit, replacing course / question) shifted behaviour sharply — course-starting fell from 69% to 46% of exposed teachers, with ad-hoc help absorbing nearly all of the shift (30%→46%) and the toolkit adding 13% (Briefing: bot-generation, Finding 2).
- Course funnel: of 2,583 course-starters, 394 (15.3%) reach a quiz, 240 complete a module, and 54 (2.1%) complete a whole course — the loss is concentrated before the first quiz (85% of starters) and is a Scale-up-specific phenomenon (Pilot 35.9% quiz-reach vs. Scale-up 8.5%, surviving a tenure control) (Briefing: course funnel; Briefing: bot-generation, Finding 3).

**Tension worth flagging:** the survey's 86%-used-at-least-twice-in-four-weeks figure sits in real tension with the platform's own typology, where 80% of the full user base falls into the low-volume "occasional" cluster (~72 lifetime messages) and only 54 people, out of thousands, ever finish a course. Both can be true — a self-selected, actively-onboarded survey cohort (n=341, formally trained) is not the same population as the platform's full user base (n=5,971, many never onboarded per Category 6 below) — but the workshop should not let the rosier self-report figure stand in for the platform-wide behavioural picture, or vice versa. This is the clearest instance of the survivorship-bias caveat the Registry already carries as a standing item (Q-067).

**Reinforcement:** Qual findings' "routine-anchored use" insight (use tracks teaching routines; holidays/exams/breaks cause predictable dips) gives a candidate mechanism for the Registry's open Q-012/Q-044 (calendar-driven usage patterns) — qualitative and quantitative sources point the same direction here without yet being formally tested together.

---

### 3. Quality & Fidelity of Implementation — thin on formal measurement, but rich informal evidence the bot doesn't reliably deliver as designed

**What we know:** No dedicated classroom-observation-linked fidelity analysis exists yet in the Draft Report (the TCO table exists but is not yet cross-tabbed against aprendIA dosage — see Category 7). But a substantial body of product-feedback findings documents fidelity gaps between the bot's authored design and what's actually delivered:
- Course-selection confirmation ("Great — you've selected X") is specified as always occurring but only fires 19% of the time; 81% of teachers go straight from a menu tap into content with no confirmation (Product feedback, item 4).
- The onboarding gate is meant to block off-topic answers until onboarding completes, but real conversations show the bot answering substantive off-topic questions before or instead of onboarding — a meaningful share of the 29.5% of contacts with zero tracked events likely reflects this (Product feedback, item 5).
- Solve-a-Challenge and Classroom Toolkit both show large post-selection drop-off before the structured output is delivered (37% and 43% respectively), largely because the bot answers an unrelated live question instead of returning the teacher to the structured flow — the same underlying behaviour recurring across two independent pathways (Product feedback, items 14–15).

**Reinforcement:** this is exactly the learning agenda's own question — "in what ways is aprendIA adapted or used for unintended purposes?" — and the qual research's Insight (drop-off) that teachers dismiss course framing by title, plus the bot's own tendency to answer off-script, together suggest fidelity drift is bidirectional: teachers steer around the designed flow, and the bot accommodates rather than redirects.

---

### 4. Educator Experience, Motivation, Usability & Wellbeing — well covered, with a headline tension for the workshop to open on

**What we know:**
- Survey: 81.2% satisfied overall, 76.8% found guidance relevant, 76.8% found responses practical, 76.3% trusted accuracy — but 44.9% report frequently experiencing technical/usability difficulties (Draft Report).
- Access barriers: mobile data (60%), connectivity (51%), electricity (36%) far outweigh time (13%) or delayed messages (10%) as reported constraints (Draft Report).
- Qual findings give the mechanism behind two of these numbers directly: aprendIA as a "private, judgment-free space" to admit not knowing something (Insight 2) explains the high trust/relevance figures; the "data costs recur every use, not just at onboarding" insight explains why data/connectivity dominate the barrier list even among teachers who are otherwise positive.

**Tension worth flagging as the workshop's opening frame:** self-reported experience is uniformly strong (75–96% agreement across nearly every dimension in the survey — see also Category 7 and 8), yet the platform's own behavioural record shows the large majority of users as low-volume and course completion as a 54-person behaviour. The gap between "how good this feels to the people who report on it" and "how much most users actually do with it" is the single most important cross-source tension in this synthesis, and is likely to recur across Categories 4, 7, and 8 below — worth naming once, explicitly, rather than three separate times.

---

### 5. UX and Behavioral Design — the qualitative research is the primary source; the Draft Report doesn't reach this granularity

**What we know:** all 13 insights in the Qual findings document sit substantially in this category — the trigger/action/reward/relief hook loop (Insight 1); the "check my thinking" judgment-free framing (Insight 2); course titles being dismissed on mental-model grounds before content is seen (Insight 4); the classroom-management observe-and-reinforce loop (Insight 5); data-cost friction recurring every session (drop-off Insight 2); anticipated-effort blocking discovery of real time savings (drop-off Insight 4). Product feedback items 4, 8, 9, 14, and 15 (missing confirmations, an unrendered `{{final_score}}` placeholder bug, leaked internal slot labels, and the two flow-interruption patterns) are concrete instances of exactly the "confusing or failed interaction" recovery behaviour the learning agenda asks about — though what's documented is teachers being *derailed* by the bot answering an unrelated question mid-flow, not a clean retry-and-recover pattern. The learning agenda's own question here — "how do users recover from confusing or failed interactions" — is not really answered; what exists documents the *failure* mode, not the recovery.

**Gap:** no source yet addresses "how do educators experience personalized or adaptive content" directly, despite personalisation being a stated design pillar of aprendIA (Draft Report, Theory of Change) — the qual research documents perceived helpfulness broadly but not specifically whether teachers notice or value personalisation as such.

---

### 6. Training & Onboarding Experience — well covered, with a genuine, unreconciled contradiction between two sources

**What we know:**
- Survey: of the 57% who report receiving training, experiences are very positive (88.6% felt prepared, 89.2% found purpose/expectations clear, 86.6% found duration appropriate and felt confident afterward, 77.8% discovered additional uses later) — but 55.7% agreed they used aprendIA "because they had been instructed to" (Draft Report).
- Event-schema evidence: onboarding reaches 86% of contacts but is not enforced — 21% of course-starters (552 of 2,583) never onboarded at all, and almost none of them complete anything (2 of 552) (Briefing: bot-generation, Finding 5).

**Contradiction to flag, not reconcile:** earlier Registry evidence (A-14: 94% of power users started in the programme's first three weeks, the cohort most likely to have received orientation) was read as onboarding/orientation mattering for who becomes a power user. The more recent, generation-corrected event-schema analysis directly contradicts this: once the two onboarding-script generations are separated, the apparent onboarding-depth-predicts-engagement gradient collapses (old script: power users complete 83% of onboarding vs. 71% for occasional — new script: 72% vs. 76%, flat or reversed) (Briefing: bot-generation, Finding 5). The earlier finding was a generation artefact, not a real onboarding-depth signal. This should be stated plainly in the workshop, not smoothed over — it means the intuitive "better onboarding → better retention" story the team has been working from needs to be set aside pending a cleaner test.

**Reinforcement:** the qual research's "hidden non-adoption" insight (drop-off Insight 1 — never successfully onboarded, falls back to head teacher, looks like low usage rather than non-adoption) gives a plausible account of at least part of the 552 never-onboarded course-starters and the 29.5% of contacts with zero tracked events (Product feedback, item 5).

---

### 7. Mechanisms of Change: Teaching Practice — strong self-report, but the report's own core question is not yet answered even in draft

**What we know:**
- Survey: every practice dimension shows >75% agreement of positive influence — classroom-behaviour management (77.7%), engaging teaching strategies (77.2%), lesson preparation (77.1%), adapting for mixed ability levels (77.4%); overall mean influence 3.87/5 (Draft Report).
- Teacher Classroom Observation (TCO) baseline-to-endline data exists (time on task 23.4→25.6 minutes; teaching-practice score 0.99→1.23; classroom-management score 1.19→1.30; n=250 baseline, 242 endline) but the Draft Report's "Teacher Instructional Practices" subsection is an empty placeholder — the correlation between aprendIA dosage and these observed changes has not yet been run or written up.
- Qual findings' classroom-management feedback-loop insight (Insight 5 — try a strategy, observe the classroom respond in real time, trust deepens) offers a plausible mechanism for why teachers self-report high influence specifically on classroom management, one of the strongest categories in both the survey and the TCO gains.

**Gap, stated plainly:** the learning agenda's own question for this category — "does aprendIA usage correlate with depth of instructional practice change?" — is not answered by any source reviewed, including the Draft Report itself, which has the TCO data in hand but has not yet linked it to usage intensity. This is a near-term analysis opportunity, not a missing data problem.

---

### 8. Student Engagement & Early Learning Signals — the sharpest tension in the whole body of evidence

**What we know:**
- Teacher-perceived student outcomes are very high: 94.5% agree students were engaged, 93.8% participated actively, 95.0% showed confidence; 88.2% perceived literacy improvement, 86.5% perceived numeracy improvement (Draft Report).
- Directly measured child baseline outcomes are very low: mean overall EGRA score 9.8% (42.0% of 1,257 children scored zero across the whole assessment); mean overall EGMA score 12.2% (42.2% scored zero); reading comprehension mean 1.0% with 97.7% scoring zero (Draft Report, Table X and surrounding text).
- SEL and wellbeing sit in between: relatively strong empathy (83.9%) and prosocial conflict-resolution (85.2%) scores, but notable hostile-attribution bias (42.3%) and comparatively low physical (1.28/4) and emotional (1.40/4) wellbeing domains, against stronger family-relationship and self-esteem domains (2.81, 2.69) (Draft Report).

**Tension to flag prominently, without over-reading it:** the gap between near-universal teacher-perceived improvement and extremely low measured child skill levels is stark, but the Draft Report is explicit these are *baseline* child measures, not yet compared to an aprendIA-exposed endline — so this is not evidence that aprendIA isn't working, and it should not be presented as such. It is evidence that teacher perception and directly measured student skill are two very different instruments answering two very different questions, and the learning agenda's phrase "directional evidence... prior to the full impact evaluation" is the right frame: this baseline sets the floor these children are starting from, which is itself an important and sobering finding independent of aprendIA.

---

### 9. Implementation Enablers, Constraints & Context — reasonably well covered on access; some Nigeria-specific system risk sits outside this report's scope

**What we know:**
- Access barriers (data, connectivity, electricity — see Category 4) are the dominant constraint category, well ahead of time or message delays (Draft Report).
- Teacher stressors: learner misbehaviour (34% report much/extreme stress), salary (32%), class size (24%), materials (24%), infrastructure (24%), workload (22%) (Draft Report) — this context plausibly explains why Classroom Management is by far the most-started course (1,800 starts vs. 752 Reading, 681 Maths) despite converting worst (Briefing: bot-generation, Finding 3): the demand reflects a real, reported daily pressure, even where the course format isn't landing.
- Qual findings' data-cost-friction insight (drop-off Insight 2) gives the behavioural mechanism connecting the access-barrier statistics to actual disengagement, rather than leaving them as a static barrier list.

**Note on scope:** the Niger-system-prompt privacy gap (Product feedback, item 7 — Niger's live bot carries unedited Nigeria-specific ID-document guidance, plus a direct contradiction on whether reflection prompts should be asked) is a real, serious finding, but it concerns a different country's deployment and is out of scope for this Nigeria implementation research report — flagged here only so it isn't accidentally folded into this synthesis.

---

### 10. Theory of Change Validation — the category that most needs the workshop's attention, because the evidence suggests a live divergence from the stated ToC

**What we know:** aprendIA's stated Theory of Change (Draft Report, "Theory of change") proposes teachers gain sustained, personalized support that improves instructional practice, which in turn improves student outcomes — and describes teachers using aprendIA "to obtain on-demand support" *and* "to engage in structured, self-directed professional learning" as two complementary, apparently co-equal, mechanisms.

**The divergence:** the empirical pattern from the bot-generation briefing shows these two mechanisms are not co-equal in practice, and the balance between them has shifted materially. Under the current bot generation, course-starting (the "structured professional learning" arm) sits at 46%, roughly level with ad-hoc help (46%), and full course completion is now a 54-person behaviour against thousands of users. The product itself has already pivoted toward the on-demand-help mechanism, whether deliberately or not (this is explicitly named as unresolved in the Action plan, workstream 6). This matters for Theory of Change validation because the stated theory foregrounds structured learning as the vehicle for lasting practice change, while the actual, currently-dominant mechanism is closer to one-off, in-the-moment problem-solving — a genuinely different causal story, for which the mechanism-to-practice-change link (Category 7) is even less well evidenced than for the course pathway.

**What's confirmed vs. what needs revision, stated separately per the learning agenda's own framing:**
- *Confirmed:* awareness and initial access assumptions (92% aware, 82% used, high trust/relevance figures) — the earliest links in the ToC chain hold.
- *Under real question:* the assumption that sustained engagement predominantly flows through structured courses; the assumption that onboarding depth builds the retention it was expected to (Category 6 contradiction above); whether engagement (of either kind) is translating into observed (not just self-reported) practice change (Category 7 gap).
- *Not yet testable:* the practice-to-student-outcome link (Category 8), since only baseline child data exists.

---

### 11. Value for Money — essentially unanswered

No source reviewed contains cost data. The Draft Report's own "Cost and value for money" section is an empty placeholder. The Registry carries this as Q-066, explicitly marked programme/finance-owned and tracked "so the omission is deliberate, not accidental" rather than as work in progress. Nothing in this synthesis changes that status — this category should be presented to the workshop as genuinely open, not thin-but-progressing.

---

### 12. Scale-up & Sustainability — essentially unanswered, with two relevant efforts in flight but not yet returned

The Draft Report's "Scale and sustainability" section is likewise an empty placeholder. The closest live work is the August 2026 SSO focus groups (Registry Q-056, Action plan workstream 4 — EGC-501/502) probing whether SSOs see themselves as users or only facilitators, feeding a possible SSO-specific tier decision (Q-057), and the open question of whether aprendIA is functioning as a 24/7 mentor substitute for SSOs or head teachers (Q-058, raised by Silvanus Justice). Neither has returned findings as of this synthesis. This category should be presented as "in progress, results expected via the SSO focus groups," not as unaddressed.

---

## Addendum — what the full data note and briefing note archive adds

Folded in after reading all nine historical data notes (Oct 2025–Feb 2026) and the four finalized briefing notes. Organised by what changes, not by source, since most of this deepens rather than contradicts Deliverable 1.

**Category 2 (Dosage/Usage/Engagement) gains a specific, actionable mechanism the earlier synthesis didn't have.** A regression in Data note 2026-02-16 found user type (power vs. occasional) is by far the dominant predictor of the gap between a teacher's sessions — power users return roughly 2.85 days sooner than the occasional-user baseline of ~3.9 days — and that almost nothing else (programme maturity, total sessions, tenure) moves this much. This gives the Registry's open Q-022/Q-023 (optimal reminder timing, whether effectiveness differs by user type) a concrete starting hypothesis: time reminders to each type's typical return window (roughly day 4-5 for occasional users) rather than a single fixed schedule. This is more specific than anything in the Draft Report or the Registry's own notes on those questions.

**Independent, seven-months-earlier convergence with the qualitative research's "routine-anchored use" insight.** Data note 2026-01-29, written from pure usage-pattern observation with no interview data, concluded "usage follows the rhythm of teaching practice... teachers stopped using aprendIA when they stopped teaching, and resumed when teaching resumed" — describing the Pilot cohort's post-Christmas rebound. This is the same claim the Aug 2026 Airbel qualitative research makes independently, from interviews, seven months later (drop-off Insight 3). Two different methods, on two different cohorts, at two different times, reaching the same conclusion is a stronger form of evidence than either source alone — worth stating plainly as a confirmed finding in the workshop, not a hypothesis still to test.

**The onboarding/registration-engagement correlation firmed up over time rather than being contradicted.** Data note 2025-10-27 (n=157 matched registrations) found 30% of registered users became power users vs. 18% unregistered; Data note 2025-12-04, with more data accumulated, refined this to 38% vs. 22% (the figures A-08/A-14 in the Registry cite). This is the same finding measured twice at different maturity, not two conflicting findings — flagged here only so the workshop doesn't need to reconcile it as a discrepancy. It is, however, the same finding the later event-schema analysis (Category 6 above) shows was likely confounded by bot-generation and cohort effects rather than a clean onboarding-depth signal — so the early data notes' optimism about "registration matters" and the mature event-schema correction sit in real, chronological tension, not the two data-note figures against each other.

**A "first-day critical moment" framing recurs across four separate data notes** (2025-10-20, 2025-10-27, 2025-12-17, 2026-02-16) well before Briefing #1 formalized it with the Duolingo benchmark and the logistic regression in March 2026 — Day 1 session depth as the single most consistent, repeatedly-rediscovered signal in this entire body of work, across nearly every method applied to it (data notes, briefing regression, event-schema early-identification model). This is arguably the single most robust finding in the whole archive, by virtue of surviving the most independent re-derivations.

**The "Other" question catch-all (Registry Q-009) was flagged as early as Data note 2025-12-17** ("this is our largest question category but poorly defined... are they off-topic? Personal? Technical issues?"), eight months before Briefing #2's first subtype breakdown. Not a new finding, but useful context for the workshop: this has been a known, named gap for most of the programme's life, not a recent discovery.

**Nothing in the data notes speaks to Categories 8, 11, or 12** (Student Engagement/Early Learning Signals, Value for Money, Scale-up & Sustainability) — consistent with Deliverable 1's finding that these remain the thinnest categories regardless of source.

**Correction — the three distilled drops (drop_01, drop_02, drop_2026-05-11) were missed from the addendum above** (read only during today's Dropbox tidy-up, after this synthesis was first written) and add three things not otherwise captured:

- **A concrete bot-architecture gap for Category 3/5 (Fidelity/UX):** drop_01 notes the bot has no persistent memory layer — of either the user or their context — so a teacher can tell it contradictory things across sessions with no flag or correction; 38 users had taken onboarding three or more times as a direct symptom. This is a specific, named technical gap that Categories 3 and 5 above didn't have a concrete example for beyond the product-feedback items already cited.
- **Response latency (Registry Q-049) belongs in Category 4 (Usability) and wasn't mentioned above.** Drop_2026-05-11 records that teachers were experiencing ~45-second response times as of May 2026, affecting Pilot teachers still active in 2026 as well as all of Scale-up, with an unknown onset date — likely depressing every engagement metric in this synthesis to some unquantified degree. Given Category 4's own tension (Draft Report's 44.9% "frequent technical/usability difficulties" figure), latency is a plausible partial explanation worth naming alongside data/connectivity/electricity as an access-and-usability barrier.
- **A direct, already-partly-answered link to the qualitative research for Category 6/10:** drop_2026-05-11 explicitly recommended that "Round 2 implementation research" be structured around "who eventually becomes a Power user, and why," with deliberate sampling across trajectory types — written three months before the Aug 2026 Airbel qualitative research was conducted. Worth confirming with Silvia/Vaidehi whether that research was in fact shaped by this recommendation, since if so, it closes a loop this synthesis should name explicitly rather than treating the two as independent.

---

## Deliverable 2 — Questions-repository design recommendation

**Recommendation: keep the questions repository and the 12-category learning agenda deliberately separate, connected by a periodic crosswalk document (this synthesis is the first instance of it) rather than merging or restructuring either one to match the other.**

**Why, grounded in what Deliverable 1 found:** the mismatch between the two structures is not superficial — it reflects a genuine difference in what each instrument is for. Three concrete findings from Deliverable 1 show this:

1. **Category 8 (Student Engagement & Early Learning Signals) has no home in the Registry at all.** The Registry is built entirely around educator-side engagement and platform behaviour; it has never needed to track EGRA/EGMA/SEL child-assessment methodology, because that work sits with a different instrument (the Draft Report's own measures) with its own psychometrics (Cronbach's alphas, scale validation) that a lightweight Q&A tracker was never designed to carry.
2. **Categories 11 and 12 (Value for Money, Scale-up) are single, sparse Registry entries (Q-066, Q-057/058)**, not because the Registry is incomplete, but because these are genuinely different kinds of work — cost accounting and policy/institutional engagement — that the Nigeria data team does not own and largely cannot resource from inside the Registry's normal method set (Data / Event schema / Outreach / Classification).
3. **Conversely, a single Registry theme (Theme 8, the 2026 reframe) maps across four learning-agenda categories at once** (Dosage/Engagement, UX/Behavioral Design, Training & Onboarding, Theory of Change) — because the Registry is organised around one team's live analytical thread (the event-schema build and its consequences), not around a pre-specified evaluation framework.

Forcing a merge would degrade both: contorting the Registry to carry categories it has no analytical purchase on (child assessment, cost) would clutter the one thing the August 2026 restructure just fixed — its usability as the data team's own working tool. Conversely, replacing the learning agenda's IRB-approved, funder-facing structure with the Registry's bottom-up themes would break its actual job, which is to demonstrate to an external/institutional audience that the approved research questions are being answered in the approved frame.

**What this means practically for the August 2026 restructure:** it survives unchanged. The lightweight front section (what we know / what we're asking, by theme) and the appendix (detailed sprint-tracking) remain the right shape for the Registry's actual users — the data team, sprint-to-sprint. This synthesis document is a new, separate artifact type: a periodic translation exercise run once per major research cycle (not every sprint), not a live-synced view of the Registry.

**The trade-off, stated explicitly:** this costs real, recurring effort — someone has to redo this crosswalk by hand each cycle, and there is no tooling to keep it automatically current, unlike the Registry's own themes which update as work happens. It also creates a real risk that the two documents drift apart between crosswalk exercises, and that different audiences default to whichever structure is in front of them (the data team to the Registry, leadership to the learning agenda) without noticing when a finding in one has moved on from what's reflected in the other. The gain is that neither document is compromised in service of the other — the Registry stays a genuinely useful sprint tool, and the learning agenda stays a genuinely credible IRB-facing evaluation frame — at the cost of needing a human to periodically stand in the gap between them, which is what this document is.

---

## Key assumptions
- Treated the Draft Report's placeholder sections (Cost/Value for Money, Scale-up/Sustainability, Teacher Instructional Practices) as evidence of "not yet analysed," not "found nothing" — these are explicitly unfinished in the source document, not null results.
- Treated the qualitative research (32 interviews/8 FGDs/15 KIIs) and the Draft Report's own qualitative component (referenced but not yet detailed with participant counts, marked "XXX" as placeholders in the draft) as likely overlapping or the same underlying fieldwork rather than two independent qualitative studies — this should be confirmed with Silvia/Vaidehi before the workshop, since if they are in fact two separate qualitative efforts, several "reinforcement" claims above would need re-checking against the correct source.
- Assumed "learning notes" for this exercise meant `working_log.md` and `research/product_feedback_notes.md`, since no other candidate file matched that description — worth confirming this captures what you meant.

## Brief rationale
- Organised Deliverable 1 by category rather than by source, per the task's explicit instruction, even where this meant splitting a single source (e.g. the bot-generation briefing) across several categories — this makes the document usable as a per-category reference during the workshop, rather than requiring readers to mentally re-sort by topic.
- Led with tensions rather than burying them, on the view that a synthesis whose job is to prevent duplicated or contradictory framing across three people's independent work is more useful if it surfaces disagreement clearly, even where (as in Category 8) the tension turns out to have an innocent explanation once examined.
- Recommended keeping the two structures separate in Deliverable 2 rather than proposing a merged taxonomy, because the strongest evidence from Deliverable 1 (the Category 8/11/12 gaps and the Theme 8 four-way mapping) pointed to a structural mismatch rooted in different purposes, not a fixable naming inconsistency — a merge would have papered over that rather than resolved it.
