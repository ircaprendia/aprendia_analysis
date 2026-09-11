# aprendIA questions repository — Confluence Database build package

*v2, synced 2026-08-31. Handoff for claude.ai (Atlassian connector). Builds the redesigned questions repository as a Confluence Database with multiple views, plus a landing page — the Notion-database-style structure Philip wants, confirmed available on the IRC Confluence instance as of Aug 2026.*

**What changed since v1 (2026-08-25):** UIDs padded to consistent 3-digit format (A-001, not A-01); the 10 "Could ask (Later)" questions folded into their real themes instead of sitting in an orphan 11th theme (Q-042 is the one genuine exception, mapped to Theme 1 as closest fit); A-001 and A-014 corrected against a fresh Aug 2026 data audit (A-014 was stale by a factor of ~4); A-002 and A-007 flagged as unverified rather than left standing unquestioned; landing page fully wordsmithed — reordered, emoji'd, and every theme rebalanced to argue both what's known and what's genuinely at stake in what's still open, not just list open questions as an afterthought.

---

## Instructions for claude.ai

**0. Preliminary check, before building anything — report back, don't act on it.** There may be two different pages in play, and we don't know if they're the same: (a) a page titled "Questions repository," referenced as "1.1.1" under a parent page/section "1.1 Evidence Layer," and (b) page ID 1570340868, "aprendIA — Product ↔ Data Questions Repository" (the known read-only mirror from a prior cycle). Look up both. Report: are they the same page, or two different pages? What does each currently contain? Do not edit, comment on, or restructure either one -- this step is informational only.

**1. This is a TEST build, not the real thing yet.** Build everything below on a new, clearly-marked throwaway page -- title it "TEST — aprendIA Questions Repository (DELETE ME)" -- sitting somewhere in the aprendIA space that is NOT linked into any navigation or parent structure, and specifically NOT at "1.1.1 Questions repository" or at page 1570340868. Do not touch either of those two pages in this pass. Once Philip has reviewed this test page, moving the finished version into the real location (1.1.1, or wherever it turns out to belong once the check above is answered) is a separate, deliberate follow-up step -- do not do it automatically as a continuation of this one.

2. Create a new **Confluence Database**, named "aprendIA Questions Repository (TEST)," linked from the test page above.
3. Set up these columns (types noted):
   - **UID** (text) — permanent identifier, e.g. Q-053, A-001
   - **Question** (text)
   - **Theme** (select, single) — one of the 10 theme values used in the CSV below (no 11th "Later" theme — Later is a Status, not a Theme)
   - **Status** (select, single) — Known / Open / Partial / Later
   - **Needs Team** (checkbox) — true if the UID carries a ★ in the source document
   - **Live Now** (checkbox) — true only for the 4 UIDs actively moving this cycle
   - **Method** (select, multi) — Data / Classification / Event schema / Ad hoc / Outreach / Research / Product
   - **Summary** (text, long) — the one-line "what we know" or "what we're asking" content
   - **Source** (text) — briefing/data-note/drop reference, populated only for Known rows
   - **Last Verified** (date) — the date this row's figures were last checked against real data, populated only for Known rows. This is the structural fix for staleness (see A-014 below, which was wrong by a factor of ~4 before this audit): rather than writing a one-off hedge into the prose each time something might be stale, the database tracks it as data.
4. Import the CSV below as the database's rows.
5. Create these views:
   - **By Theme** — table view, grouped by Theme, sorted by UID within each group
   - **Right now** — table view, filtered to Live Now = true
   - **Needs the team** — table view, filtered to Needs Team = true
   - **What we know** — table view, filtered to Status = Known, grouped by Theme
   - **By method** — table view, grouped by Method
   - **Needs re-verification** — table view, filtered to Status = Known AND Last Verified more than 6 months before today. This view will need its filter date nudged forward periodically (Confluence Databases may not support a rolling "today minus 6 months" filter natively — if not, use a fixed cutoff date and update it each learning-cycle refresh).
6. Create the landing page (full content below) as the TEST page itself, or a child of it, with the "Right now" and "By Theme" views embedded where marked.
7. Do not delete, restructure, comment on, or edit anything else already in the aprendIA Confluence space -- this pass only creates new, unlinked test content per step 1 above.

---

## Landing page content

```markdown
# aprendIA Questions Repository

*What we know about aprendIA and its users so far, what we're still finding out. How each answer was reached and how each question will be answered.*

This is a living research agenda for the aprendIA programme. Every claim on this page traces back to a specific dataset, briefing, or conversation with teachers. Every open question carries the method that would answer it. If something here is wrong, has moved on, or needs some nuance, that's useful to know — please comment on the row, don't just work around it. Your comments will be taken into account.

## 🚀 Start here

- **What's moving right now** → [EMBED: "Right now" view]
- **Everything we know, by theme** → [themes list below]
- **How an answer gets from a dataset to this page** → [LINK: Sources and answer-links page]
- **The underlying data** → [LINK: aprendIA data hub (Box)] · [LINK: the data pipeline, github.com/ircaprendia/data_pipeline] · [LINK: the live dashboard]

## 🗂️ The themes

**1. 🔄 Engagement and retention.** We know the basics well: aprendIA sorts users into two durable types — power users (16%, hundreds of messages) and occasional users (84%, a few dozen), re-confirmed against the Aug 2026 data (A-001). This rhythm sets in Week 1 and persists (A-002, last verified Oct 2025), and Day-1 churn (26% Pilot, 42% Scale-up — A-007, last verified March 2026) compares favourably to Duolingo's ~45%. Returning after Day 1 tracks with Day-1 session count and being a woman teacher (A-008) — though that effect fades as Scale-up expanded (A-009). None of that tells us what to actually do differently, though, and three open questions are why: we don't know whether pilot teachers who declined had finished what they came for or simply gave up (Q-001), so any re-engagement offer is still a guess at what they'd want; we don't have an agreed definition of "disengaged," which is quietly blocking two other analyses further down this registry (Q-025, Q-026); and the team still hasn't settled whether aprendIA is meant to be a finite course or an ongoing mentor (Q-003) — a call that would resolve several of the others at once, because right now everyone's implicitly assuming a different answer.

**2. 💬 What teachers are doing in the bot.** Classroom management draws the most course-linked sessions by far, but Reading is where teachers actually go deeper — more sustained module progression per teacher who starts it (A-012). Across 32,681 classified sessions, Pilot usage stays varied for months while Scale-up bursts hard in the first ten weeks then fades into bot outreach nobody answers (A-010). What that leaves genuinely unresolved matters for content strategy: the "general question" catch-all still swallows over half of all question-sessions with no clean breakdown (Q-009), meaning we're currently blind to what might be the single largest category of real teacher demand. And we don't know whether teachers ask a question and get pulled into a course, or the reverse (Q-041) — which decides whether chat should be deliberately designed as an on-ramp into structured learning, or left alone as its own thing.

**3. 🤝 Onboarding and orientation.** An early (Dec 2025) finding here — that 94% of power users joined in the programme's first three weeks — turned out to be an artefact of timing: rechecked against the Aug 2026 data, only 24.8% of current power users started that early (A-014). What hasn't changed is the underlying gap it was trying to explain: Pilot teachers still become power users at nearly four times the rate of Scale-up teachers (47.9% vs 12.6%, current data), and we genuinely don't know why. Is it the orientation itself, or does orientation just correlate with a more motivated intake in the first place (Q-014, Q-015)? That distinction matters enormously for what to actually invest in — training infrastructure, or something about who gets recruited — and right now we can't tell them apart because we don't cleanly hold registration data. This is the theme with the most unlocking to do: resolving Q-014 alone would open three others (Q-015, Q-016, Q-043).

**4. 📚 Content and pedagogy.** Module completion drops sharply after module 1 in every course (Classroom 9%, Reading 10%, Maths 16% — A-005), and teachers say what they value most is classroom management, lesson planning, and just-in-time answers (A-006). But that completion figure alone can't tell us whether to fix the courses or rethink them entirely — and that's exactly why Q-008 (what actually stops teachers at module 1: navigation, difficulty, timing, or just not being what they wanted) is the question the whole team has converged on as the priority. Two hypotheses are already on the table from the August qualitative research, so the planned teacher interviews (Q-053) aren't starting from zero — but until they run, every content decision downstream of this theme is still a bet, not a plan.

**5. 🔮 Prediction and early intervention.** One of the best-evidenced themes on the "known" side: Day-1 behaviour alone predicts eventual power-user status with real accuracy, rising to near-certainty by the end of Week 1, and that typology has been validated six different ways (A-045/046/047). But knowing who will become a power user isn't the same as knowing what to do about it — and that's the live half of this theme. Right now nobody has actually tested whether a reminder timed to the right gap changes anything, whether power and occasional users need different reminder strategies at all, or even what time of day performs best — three questions (Q-022, Q-023, Q-024) sitting entirely on data already in hand, unrun. Answering them would turn a strong predictive model into an actual intervention; right now it's a working diagnosis with no treatment plan behind it.

**6. 🛠️ Product quality.** Honestly: we don't know yet, and that's worth sitting with rather than glossing over — every other theme in this registry describes *what* teachers do, but none of it tells us whether the bot's actual responses are any good. This is the thinnest theme in the whole registry: a single open question about whether we can evaluate bot response quality and tone at scale (Q-027), which needs a dedicated evaluation pipeline that hasn't been built. Until it exists, every explanation offered elsewhere for why teachers drop off or stay — content, timing, onboarding — is implicitly assuming response quality isn't the hidden variable. It might be.

**7. 🌍 Cross-context comparisons.** Everything in Themes 1–6 is a Nigeria finding, built and validated on Nigeria data — and every question in this theme is open, because nobody has yet tested how far any of it travels. Do Nigeria's patterns hold in Ecuador (Q-028)? Does the Nigeria framework even make sense applied to Niger (Q-064), where the bot's own configuration has known gaps? Does engagement — or comprehension, which is a different and harder question — hold up across languages (Q-065)? The risk of leaving these open isn't neutral: every recommendation this registry makes could be silently assumed to generalise when it doesn't, or dismissed as Nigeria-specific when it would actually transfer. Ecuador data exists and the comparison is buildable now; Niger's own performance hasn't been looked at at all yet, beyond checking whether its users are even on the right bot.

**8. ⚡ The 2026 reframe — event schema, the product pivot, and SSOs.** The newest and most active theme, built around a genuine mid-year discovery: the bot changed generation in May 2026, and course-starting fell from 69% to 46% of teachers as lighter, on-demand help absorbed most of that shift (Briefing #4). We now know precisely where the course funnel breaks — 85% of starters never reach the first quiz, concentrated in the Scale-up intake (Q-051) — but not why, and that gap is exactly what the planned teacher interviews (Q-053) are for; until they happen, we can't tell whether to fix the course, shorten it, or let the pivot toward lighter help keep happening on its own. The same live-fieldwork logic applies to the theme's other open thread: whether SSOs should be treated as users of aprendIA in their own right, not just facilitators of others' use (Q-056) — the August focus groups are running now, and the answer decides whether an SSO-specific product tier is worth building at all (Q-057).

**9. ⚖️ Outcomes, equity, safety, and value.** Nothing in this theme has a data-log answer, by design — these are the questions message logs genuinely can't settle alone: does aprendIA change teaching practice or student learning (Q-061), are we reaching women teachers equitably (Q-062 — Scale-up currently reaches only 22% versus Pilot's 42%), and does the bot recognise and escalate safeguarding disclosures appropriately (Q-063)? Leaving them open isn't a gap so much as an honest limit of what usage data can prove — but leaving them *unasked* would be different, and worse: this is exactly the kind of theme a purely data-driven registry quietly lets drop, because nothing here can be answered by querying a database. Keeping them visible is a deliberate choice to hold the programme to its actual mission, not just its engagement metrics.

**10. 🧠 Method, interpretation, and fairness.** This theme doesn't ask for new data — it asks whether the answers everywhere else in this registry can actually be trusted. The standing one worth carrying into every other theme: almost everything we know is conditioned on teachers who left a trail, so we systematically under-see the ones who barely engaged or never started (Q-067) — which means every "what teachers do" finding above is quietly a finding about *engaged* teachers, not teachers in general. The other live question is whether "churn" is being read fairly at all (Q-069): a teacher who got what they needed and left satisfied looks identical, in the data, to one who wanted more and didn't get it. Until that split is tested, every retention number in this registry is arguably measuring two different outcomes as if they were one.

---

## 📖 How to read a row

Every question carries a **method** — how it would be (or was) answered:

| Method | | What it means |
|---|---|---|
| Data | 📊 | R / Claude Code on existing programme datasets |
| Classification | 🏷️ | Output of the LLM session-type classifier |
| Event schema | 🧩 | The per-teacher behavioural record — course starts, quizzes, completions, onboarding, challenges |
| Ad hoc | 🔍 | A one-off manual query or sample review |
| Outreach | 📞 | Asking teachers or SSOs directly — calls, interviews, focus groups |
| Research | 🔬 | A formal study or causal-identification design |
| Product | 🚧 | A dev or team/strategy decision, not a data question |

A **★** means the question needs the team — a call, a decision, a focus group — not something data alone can settle.

When a question is fully answered, its ID changes from Q- to A- (eg, Q-012 → A-012), and the row records exactly where that answer came from.

---

*Pushed to their own linked pages rather than included here, to keep this a front door rather than a data dump:*
- *The qualitative-research cross-reference (how the Aug 2026 Airbel findings bear on specific questions)*
- *Sources and answer-links (the reference table connecting Box artefacts to A-numbers/Q-numbers)*
```

---

## CSV — all rows

```csv
UID,Question,Theme,Status,Needs Team,Live Now,Method,Summary,Source,Last Verified
A-001,Are there distinct user types by engagement level?,Engagement and retention,Known,FALSE,FALSE,Data,"Power users 16.2% (287 msgs, 27.2 sessions); occasional users 83.8% (42 msgs, 5.2 sessions). Same shape as the original 2025 finding, magnitudes updated.",Data note 2025.10.27; updated 2026-08-31,2026-08-31
A-002,How predictable are session gaps by user type?,Engagement and retention,Known,FALSE,FALSE,Data,"User type sets session rhythm from Week 1 and persists (power ~4/week, occasional ~2/week).",Data note 2025.10.27,2025-10-27
A-004,Who initiates sessions -- users or the bot?,Engagement and retention,Known,FALSE,FALSE,Data,"89% of sessions are user-initiated overall, but fell to 75-80% once reminders ramped up after Week 9; bot-started sessions are far more often unanswered.",Data note 2025.11.20,2025-11-20
A-007,What is the Day 1 churn rate and how does it compare to benchmarks?,Engagement and retention,Known,FALSE,FALSE,Data,"Day-1 churn: 26% Pilot, 42% Scale-up -- comparable to Duolingo's ~45%.",Memo 01,2026-03-03
A-008,What predicts whether a teacher returns after Day 1?,Engagement and retention,Known,FALSE,FALSE,Data,"Predicted by Day-1 session count and being a female teacher; the effect fades as scale-up rollout progressed.",Memo 01,2026-03-03
A-009,Is retention decline a scale-up phenomenon or programme-wide?,Engagement and retention,Known,FALSE,FALSE,Data,"The retention decline is a Scale-up phenomenon, not programme-wide; Pilot retention stayed flat across rollout.",Memo 01,2026-03-03
A-011,Does the scale-up use the bot differently from the pilot?,Engagement and retention,Known,FALSE,FALSE,Data,"Scale-up engages differently from Pilot from Week 1 onward, and the gap never closes.",Memo 02,2026-04-13
A-010,What are teachers doing in their sessions and how does this vary over time?,What teachers are doing in the bot,Known,FALSE,FALSE,Data,"Session-type mix mapped across 32,681 classified sessions: sustained variety in Pilot; a Scale-up burst in Weeks 1-10, then dominated by unanswered bot outreach.",Memo 02,2026-04-13
A-012,What courses do teachers choose and does selection predict engagement depth?,What teachers are doing in the bot,Known,FALSE,FALSE,Data,"Classroom management draws the most course-linked sessions (56.5%), but Reading sustains deeper module progression.",Drop 02,2026-04-13
A-014,Do teachers who joined early disproportionately become power users?,Onboarding and orientation,Known,FALSE,FALSE,Data,"SUPERSEDED 2026-08-31: original claim (94% of power users from weeks 1-3) was measured before Scale-up existed. Current data: only 24.8% of power users started that early. Underlying gap still real: Pilot converts to power-user status at 47.9% vs Scale-up's 12.6% (up from ~35%/~7% in Brief 03).",Data note 2025.12.04; corrected 2026-08-31,2026-08-31
A-005,Do teachers complete modules once they start?,Content and pedagogy,Known,FALSE,FALSE,Data,"Module completion declines sharply after module 1 in every course (Classroom 9%, Reading 10%, Maths 16% in the full scale-up dataset).",Data note 2025.12.04 / Drop 02,2025-12-04
A-006,What do teachers say they value most about aprendIA?,Content and pedagogy,Known,FALSE,FALSE,Data,"Classroom management, lesson planning, practical guidance, just-in-time answers.",Endline survey,
A-003,How effective are different reminder message types overall?,Prediction and early intervention,Known,FALSE,FALSE,Data,"Reminder wording changes response dramatically (7.8%-100%), but a high open rate doesn't mean high engagement.",Data note 2025.11.20,2025-11-20
A-013,What is the overall picture on reminder effectiveness by channel and type?,Prediction and early intervention,Known,FALSE,FALSE,Data,"Reminders precede 15.6% of module-progression sessions (a retention nudge for power users), but 18.7% of occasional-user interactions are unanswered outreach (noise for that group).",Memo 02,2026-04-13
A-045/046/047,Is the two-cluster typology robust and stable?,Prediction and early intervention,Known,FALSE,FALSE,Data,"Six independent clustering methods converge on k=2, and it holds across Pilot and Scale-up on a like-for-like time window.","Brief 03, 2026-05",2026-05-06
Q-001,"Did pilot teachers complete content before leaving, or drop early?",Engagement and retention,Partial,FALSE,FALSE,Data,"Funnel evidence points to drop-out, not completion; a direct per-user tabulation would close it.",,
Q-002,What's the right disengagement metric and when does it happen?,Engagement and retention,Partial,FALSE,FALSE,"Product, then Data","~30% of occasional users lost after Day 1; a 14-day churn threshold is in use but not finalised.",,
Q-003,Is aprendIA a finite PD course or an ongoing mentor?,Engagement and retention,Open,TRUE,FALSE,Product,Strategic call that determines which success metrics apply.,,
Q-004,Should we try to re-engage pilot users and with what offer?,Engagement and retention,Open,FALSE,FALSE,Data,Once Q-001 resolves.,,
Q-011,"Do power and occasional users have different needs, or just different volumes?",Engagement and retention,Partial,FALSE,FALSE,Data + Outreach,"Question types look similar; what stops occasional users deepening is unknown.",,
Q-012,Was the Week 16-17 decline structural or seasonal?,Engagement and retention,Partial,FALSE,FALSE,Data,"Both clusters declined proportionally; a school-calendar overlay would help separate the two.",,
Q-013,Does engagement intensity decline even among active users?,Engagement and retention,Partial,FALSE,FALSE,Data,"Scale-up frequency fell 4.2 to 2.1 sessions/week over the first month; occasional users plateau rather than churn.",,
Q-040,Is retention driven by in-bot mechanics or outside support?,Engagement and retention,Open,FALSE,FALSE,Data + Outreach,"Data can show correlation; full answer needs FGDs/KIIs.",,
Q-044,How does usage track the school calendar?,Engagement and retention,Open,FALSE,FALSE,Data,Needs Nigerian calendar dates overlaid on weekly counts.,,
Q-049,When did response latency start affecting engagement and by how much?,Engagement and retention,Open,FALSE,FALSE,Data,Needs an onset date from engineering to anchor a before/after comparison.,,
Q-029,Do teachers who re-engage after a gap behave differently the second time?,Engagement and retention,Later,FALSE,FALSE,Data,Session-sequence analysis at user level.,,
Q-042,How does teacher perception of aprendIA change over time?,Engagement and retention,Later,FALSE,FALSE,Research,"Needs longitudinal user research. Doesn't map cleanly to any theme -- placed here as closest fit, flagged as the one genuine exception.",,
Q-006,"What's the full distribution of session types, cross-tabbed?",What teachers are doing in the bot,Partial,FALSE,FALSE,Data,Overall distribution known; full cross-tab not yet run.,,
Q-007,"What do teachers ask about most, and in which subjects?",What teachers are doing in the bot,Partial,FALSE,FALSE,Data,Broad categories known from Memo 02; full cross-tab pending.,,
Q-009,"What's inside the ""general question"" catch-all?",What teachers are doing in the bot,Partial,FALSE,FALSE,Ad hoc,First subtypes surfaced in Briefing #2; still needs classifying at scale.,,
Q-010,Is the Classroom restart rate friction or genuine re-engagement?,What teachers are doing in the bot,Open,FALSE,FALSE,Data,Needs a restart-sequence analysis.,,
Q-041,Do teachers ask a question then start a course or start with a course first?,What teachers are doing in the bot,Open,FALSE,FALSE,Data,Answerable via session sequencing once classified data is available.,,
Q-014,Can we reliably identify orientation-exposed users?,Onboarding and orientation,Open,FALSE,FALSE,Data,Needs CommCare registration linkage; unlocks Q-015/016.,,
Q-015,Is the orientation effect causal or a proxy for motivation/facilitator quality?,Onboarding and orientation,Open,FALSE,FALSE,Data,Needs Q-014 plus a causal design.,,
Q-016,Do oriented and non-oriented users look different early on?,Onboarding and orientation,Open,FALSE,FALSE,Data,Needs Q-014.,,
Q-017,Does WhatsApp group membership explain part of the orientation effect?,Onboarding and orientation,Open,FALSE,FALSE,Data,Needs group-membership data not currently held.,,
Q-043,Do onboarding challenges come from the bot or from offline factors?,Onboarding and orientation,Open,FALSE,FALSE,Outreach,Needs Q-014 plus FGDs/KIIs with SSOs and facilitators.,,
Q-048,What distinguishes the intensive Scale-up users?,Onboarding and orientation,Open,FALSE,FALSE,Data,"Profile analysis ready to run now, no dependency.",,
Q-050,Why is the eventual power-user share so much higher in Pilot than Scale-up?,Onboarding and orientation,Open,FALSE,FALSE,Data + Outreach,Data can scope it; the full answer needs Round 2 FGDs/KIIs. See A-014 for the current 47.9%/12.6% figures.,,
Q-031,Does facilitator quality moderate the orientation effect?,Onboarding and orientation,Later,FALSE,FALSE,Data,Needs facilitator-level data.,,
Q-008,What stops teachers going from module 1 to module 2?,Content and pedagogy,Open,FALSE,FALSE,Data + Outreach,"The ~90% funnel collapse is well established; the ""why"" needs 5-8 interviews.",,
Q-018,Has teacher confidence changed and does it vary by context/engagement?,Content and pedagogy,Partial,FALSE,FALSE,Data,One survey timepoint shows gains; not yet linked to individual usage intensity.,,
Q-019,Are there topics the bot handles badly?,Content and pedagogy,Open,FALSE,FALSE,Ad hoc / Classification,Needs fallback/failure coding in the session classifier.,,
Q-037,Are quizzes the right length and difficulty?,Content and pedagogy,Open,FALSE,FALSE,Data,Needs quiz-level interaction data not yet tagged.,,
Q-038,Does the lack of visible progress tracking contribute to drop-off?,Content and pedagogy,Open,FALSE,FALSE,Data + Outreach,Partial answer possible now from session sequencing; full answer needs 5-8 user calls.,,
Q-032,Does module completion correlate with confidence gains?,Content and pedagogy,Later,FALSE,FALSE,Data,Needs individual-level survey-usage linkage.,,
Q-033,Are teachers using the bot differently across pedagogical topic areas?,Content and pedagogy,Later,FALSE,FALSE,Data,Session x topic cross-tab.,,
Q-039,What navigation patterns emerge in non-modular bot usage?,Content and pedagogy,Later,FALSE,FALSE,Data,Needs new bot data with non-modular navigation; current data pre-dates the redesign.,,
Q-020,Can Day-1/Week-1 behaviour predict a power user?,Prediction and early intervention,Partial,FALSE,FALSE,Data,"High ranking accuracy from Day 1 (AUC 0.85) rising through Week 1 (AUC 0.945); binary accuracy plateaus around Week 8.",,
Q-021,Does clustering on the first 2-4 weeks reproduce the full-history typology?,Prediction and early intervention,Partial,FALSE,FALSE,Data,Reproducible with increasing confidence over time; full cross-tab not yet published.,,
Q-022,What's the optimal inactivity gap before sending a reminder?,Prediction and early intervention,Open,FALSE,FALSE,Data,Timestamp data in hand; analysis not yet run.,,
Q-023,Does reminder effectiveness differ by user type?,Prediction and early intervention,Open,FALSE,FALSE,Data,Response rates known overall; not yet split by cluster.,,
Q-024,What time of day/week works best for reminders?,Prediction and early intervention,Open,FALSE,FALSE,Data,Needs re-running directly on clean_message_data.,,
Q-005,What should trigger early intervention?,Prediction and early intervention,Open,FALSE,FALSE,Data,Downstream of Q-021.,,
Q-025,Do particular session-type sequences predict sustained engagement?,Prediction and early intervention,Open,FALSE,FALSE,Data,Session types are defined; sequences not yet analysed.,,
Q-026,Can we build an early-warning model for disengagement?,Prediction and early intervention,Open,FALSE,FALSE,Data,Needs Q-002 settled plus persisted session-level data.,,
Q-030,Does session type in Week 1 predict long-term cluster membership?,Prediction and early intervention,Later,FALSE,FALSE,Data,Builds on Q-021.,,
Q-027,Can we evaluate bot response quality and tone at scale?,Product quality,Open,FALSE,FALSE,Product/pipeline,Would need a Claude-API evaluation pipeline; not started.,,
Q-034,Does bot response quality vary by session type?,Product quality,Later,FALSE,FALSE,Data,Depends on Q-027.,,
Q-035,Are there sessions where the bot talks too much relative to the user?,Product quality,Later,FALSE,FALSE,Data,"Interaction ratio data available (median 0.48), not yet characterised.",,
Q-028,Do Nigeria's patterns hold in Ecuador?,Cross-context comparisons,Open,FALSE,FALSE,Data,Ecuador data exists; the comparison hasn't been run yet.,,
Q-064,Does the Nigeria analytical framework transfer to Niger?,Cross-context comparisons,Open,FALSE,FALSE,Data + Event schema,Niger's own performance is unexamined.,,
Q-065,Does engagement or comprehension differ by language?,Cross-context comparisons,Open,FALSE,FALSE,Classification + Outreach,Engagement is answerable from data now; comprehension needs teacher input.,,
Q-036,Does the two-cluster typology hold across contexts?,Cross-context comparisons,Later,FALSE,FALSE,Data,Needs Ecuador data.,,
Q-051,Where exactly do teachers drop in the course path?,The 2026 reframe,Partial,FALSE,TRUE,Event schema + Outreach,"Of 2,583 starters, 15.3% reach a quiz; loss concentrated before the first quiz in Scale-up. Feeds Q-053.",,
Q-052,Why does Scale-up convert ~4x worse than Pilot before the first quiz?,The 2026 reframe,Open,FALSE,FALSE,Event schema + Outreach,"Confirmed compositional, not a recency artefact; mechanism needs outreach.",,
Q-053,Why do teachers who start a course not complete it?,The 2026 reframe,Open,TRUE,TRUE,Outreach,Agreed priority -- Philip-led 1-on-1 calls with starters who stopped plus a few completers.,,
Q-054,Do lighter options retain teachers better than starting a course?,The 2026 reframe,Open,FALSE,FALSE,Event schema + Data,"Course-starting fell 69 to 46% under the new bot; lighter options absorbed most of that shift.",,
Q-055,Is course completion still the right headline metric?,The 2026 reframe,Open,TRUE,FALSE,Product,"Team/strategy decision, not a data question.",,
Q-056,How do SSOs understand and use aprendIA?,The 2026 reframe,Open,TRUE,TRUE,Outreach,August focus groups (EGC-501; guide drafted).,,
Q-057,Should aprendIA have an SSO-specific tier?,The 2026 reframe,Open,FALSE,FALSE,Product + Research,Depends on Q-056; re-dated to mid-September.,,
Q-058,Are teachers using aprendIA as a 24/7 mentor in place of SSOs?,The 2026 reframe,Open,FALSE,FALSE,Outreach + Data,One of the more strategic open questions.,,
Q-059,What must we capture to stand behind aprendIA credentials?,The 2026 reframe,Open,FALSE,FALSE,Product + Event schema,Parked for the program-model discussion.,,
Q-060,Are Niger teachers enrolled on the Nigeria bot by mistake?,The 2026 reframe,Partial,FALSE,TRUE,Data,103 Nigeria-bot users carry Niger phone numbers; per-number match pending.,,
Q-061,Does aprendIA improve teaching practice or student learning?,"Outcomes, equity, safety, value",Open,TRUE,FALSE,Research + Outreach,The ultimate MEAL question; needs new data.,,
Q-062,Do reach/engagement/outcomes differ by gender?,"Outcomes, equity, safety, value",Open,FALSE,FALSE,Data,Data is in hand; disaggregation hasn't been run yet.,,
Q-063,Do teachers raise safeguarding issues and does the bot escalate?,"Outcomes, equity, safety, value",Open,FALSE,FALSE,Event schema/Classification + Product,Needs a safeguarding-disclosure detector.,,
Q-066,What is aprendIA's cost per active user/outcome?,"Outcomes, equity, safety, value",Open,FALSE,FALSE,Product,Programme/finance-owned; tracked deliberately.,,
Q-067,How badly does survivorship bias skew our findings?,"Method, interpretation, fairness",Open,FALSE,FALSE,Data + Research,A standing caveat on the whole registry.,,
Q-068,How much of ""engagement"" is demand vs. reminder cadence?,"Method, interpretation, fairness",Open,FALSE,FALSE,Data,A-004 shows initiation share fell once reminders ramped up.,,
Q-069,Which ""churn"" is a satisfied exit versus a lost user?,"Method, interpretation, fairness",Open,FALSE,FALSE,Classification + Outreach,The occasional cluster isn't monolithic.,,
Q-070,What's the causal uplift of a reminder versus organic return?,"Method, interpretation, fairness",Open,FALSE,FALSE,Research,Needs a randomised holdout.,,
Q-071,Did teachers choose lighter options or were they steered there?,"Method, interpretation, fairness",Open,FALSE,FALSE,Product + Data,Briefing #4 shows the shift but not its cause.,,
Q-072,Could the early-identification model entrench inequity?,"Method, interpretation, fairness",Open,FALSE,FALSE,Data + Product,Gated on Q-020.,,
Q-073,Is engagement contagious within a school or WhatsApp group?,"Method, interpretation, fairness",Open,FALSE,FALSE,Data,Needs school/group identifiers.,,
```
