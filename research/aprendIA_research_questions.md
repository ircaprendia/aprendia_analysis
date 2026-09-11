# aprendIA research questions — learning agenda
*Philip Blue — April 2026, restructured August 2026*
*Living document — updated each memo cycle*

---

## How to use this document

This is a **learning agenda**, not a project tracker: for each theme, what we already know (one line, with a source), and what we're still asking (one line, with the method that would answer it). If you want the detailed sprint-planning view — status, priority, difficulty, dependency — that's preserved in full in the [Appendix](#appendix-full-planning-detail) at the bottom; nothing has been deleted, just moved out of the way of a first read.

**Method tags** (one primary, optional secondary per question):
- **Data** — R / Claude Code on existing programme datasets
- **Classification** — LLM session-type classifier output
- **Event schema** — the per-teacher behavioural record (course starts, quizzes, completions, onboarding, challenges)
- **Ad hoc** — a one-off manual query or sample review
- **Outreach** — asking teachers or SSOs directly (phone calls, UX interviews, FGDs, KIIs)
- **Research** — a formal study or causal-identification design
- **Product** — answered by dev/Bianca, or a team/strategy decision (not a data question)

**UID convention:** Q-numbers are permanent. When fully answered, the prefix changes from Q to A (e.g. Q-012 → A-012). When a question is answered, the answer-link records the briefing or distilled drop where the answer lives (Box `02_aprendIA briefing notes` / the drops), not only a memo name — see [Sources and answer-links](#sources-and-answer-links).

**★** marks a question that needs the team (a call, a decision, a focus group) — not answerable from data alone.

---

## Right now

What's actually moving this cycle, across all themes:

- **Q-053 ★** — why teachers who start a course don't complete it. Philip-led interviews, logistics drafted (`analysis/aprendia_noncompletion_ux_research_logistics_2026-07.md`); two hypotheses to test come pre-supplied by the Aug 2026 Airbel qualitative research (see cross-reference below).
- **Q-056 ★** — how SSOs understand and use aprendIA. August focus groups, guide drafted (EGC-501).
- **Q-060** — are Niger teachers on the Nigeria bot by mistake. Per-number match pending — run `scripts/niger_phone_crosscheck.R` in RStudio.
- **Q-051** — the course-path funnel. Data side built (Briefing #4); feeds directly into Q-053.

*(This list is a judgement call on what's live, not an automated status — update it by hand each cycle rather than trying to keep it in sync with every theme below.)*

---

## What we know

Grouped by theme. Full quantitative detail and the original chronological list are in [Sources and answer-links](#sources-and-answer-links).

### Engagement and retention
- **A-001** — There are two stable user types. Original (Oct 2025, n≈568): power users ~20% (389 msgs, 28.6 sessions), occasional ~80% (72 msgs, 6.6 sessions). **Re-checked 2026-08-31 against the full current dataset (n=6,206): power users now 16.2% (287 msgs, 27.2 sessions), occasional 83.8% (42 msgs, 5.2 sessions).** Same basic shape, but every number has moved — cite the current figures, not the 2025 ones. *Data note 2025.10.27, updated 2026-08-31*
- **A-002** — User type sets session rhythm from Week 1 and it persists (power ~4 sessions/week, occasional ~2/week). *Data note 2025.10.27* — **⚠ flagged 2026-08-31: not re-verified against current data.** A quick proxy check gave very different numbers, but the methodology didn't clearly match the original definition, so treat this as unconfirmed rather than corrected — needs the original session-rate script re-run properly, not a new number asserted here.
- **A-004** — 89% of sessions are user-initiated overall, but this fell to 75–80% once reminders ramped up after Week 9; bot-started sessions are far more often unanswered. *Data note 2025.11.20*
- **A-007** — Day-1 churn: 26% Pilot, 42% Scale-up — comparable to Duolingo's ~45% despite no push notifications or streaks. *Memo 01* — **⚠ flagged 2026-08-31: not re-verified.** Two quick proxy definitions gave inconsistent results (one even reversed the Pilot/Scale-up direction), likely because neither matches the original churn definition exactly. Needs the original regression re-run on current data before citing externally, not corrected here on a guess.
- **A-008** — Returning after Day 1 is predicted by Day-1 session count and being a female teacher; the effect fades as scale-up rollout progressed. *Memo 01*
- **A-009** — The retention decline is a Scale-up phenomenon, not programme-wide; Pilot retention stayed flat across rollout. *Memo 01*
- **A-011** — Scale-up engages differently from Pilot from Week 1 onward, and the gap never closes. *Memo 02*

### What teachers are doing in the bot
- **A-010** — Session-type mix mapped across 32,681 classified sessions: sustained variety in Pilot; a Scale-up burst in Weeks 1–10, then dominated by unanswered bot outreach. *Memo 02*
- **A-012** — Classroom management draws the most course-linked sessions (56.5%), but Reading sustains deeper module progression. *Drop 02*

### Onboarding and orientation
- **A-014** — Dec 2025: 94% of power users had started in the programme's first three weeks — but that was before Scale-up existed, so of course nearly all power users were early joiners at the time. Re-checked against the Aug 2026 refresh (n=6,206): only 24.8% of *current* power users started in weeks 1-3. The original claim is stale by a factor of ~4 and should not be cited as a current fact. *Data note 2025.12.04, corrected 2026-08-31* New finding, same refresh: the underlying gap the original claim was pointing at is still real — Pilot teachers become power users at 47.9%, versus 12.6% for Scale-up (nearly 4x), up from the ~35%/~7% cited in Brief 03 as more time has let more Scale-up users mature. Feeds directly into Q-050.

### Content and pedagogy
- **A-005** — Module completion declines sharply after module 1 in every course (Classroom 9%, Reading 10%, Maths 16% in the full scale-up dataset). *Data note 2025.12.04 / Drop 02*
- **A-006** — Teachers say they value classroom management, lesson planning, practical guidance, and just-in-time answers most. *Endline survey*

### Prediction and early intervention
- **A-003** — Reminder wording changes response dramatically (7.8%–100%), but a high open rate doesn't mean high engagement — some high-response reminders produce very short sessions. *Data note 2025.11.20*
- **A-013** — Reminders precede 15.6% of module-progression sessions — a real retention nudge for power users — but 18.7% of occasional-user interactions are unanswered outreach (noise for that group). *Memo 02*
- **A-045/046/047** — The two-cluster (power/occasional) typology is robust: six independent clustering methods converge on k=2, and it holds across Pilot and Scale-up when compared on a like-for-like time window. *Brief 03, 2026-05*

---

## What we're asking

Grouped by theme. Each line: question — method — one-line status.

### Theme 1 — Engagement and retention
*What drives sustained engagement, and when and why do teachers disengage?*

- **Q-001** (Partial) — Did pilot teachers complete content before leaving, or drop early? — **Data.** Funnel evidence points to drop-out, not completion; a direct per-user tabulation would close it.
- **Q-002** (Partial) — What's the right disengagement metric, and when does it happen? — **Product, then Data.** ~30% of occasional users lost after Day 1; a 14-day churn threshold is in use but not finalised.
- **Q-003 ★** (Open) — Is aprendIA a finite PD course or an ongoing mentor? — **Product.** Strategic call that determines which success metrics apply.
- **Q-004** (Open) — Should we try to re-engage pilot users, and with what offer? — **Data**, once Q-001 resolves.
- **Q-011** (Partial) — Do power and occasional users have different needs, or just different volumes? — **Data + Outreach.** Question types look similar; what stops occasional users deepening is unknown.
- **Q-012** (Partial) — Was the Week 16–17 decline structural or seasonal? — **Data.** Both clusters declined proportionally; a school-calendar overlay would help separate the two. *(The Aug 2026 qualitative research's routine-anchored-use finding gives this a candidate mechanism — see cross-reference below.)*
- **Q-013** (Partial) — Does engagement intensity decline even among active users? — **Data.** Scale-up frequency fell 4.2→2.1 sessions/week over the first month; occasional users plateau rather than churn.
- **Q-040** (Open) — Is retention driven by in-bot mechanics or outside support (SSOs, peers)? — **Data + Outreach.** Data can show correlation; full answer needs FGDs/KIIs.
- **Q-044** (Open) — How does usage track the school calendar (term, exams, holidays)? — **Data.** Needs Nigerian calendar dates overlaid on weekly counts.
- **Q-049** (Open) — When did response latency start affecting engagement, and by how much? — **Data.** Needs an onset date from engineering to anchor a before/after comparison.
- **Q-029** (Later) — Do teachers who re-engage after a gap behave differently the second time? — **Data.** Session-sequence analysis at user level.
- **Q-042** (Later, loose fit) — How does teacher perception of aprendIA change over time? — **Research.** Needs longitudinal user research; doesn't map cleanly to any theme, kept here as the closest fit rather than left orphaned.

### Theme 2 — What teachers are doing in the bot
*What are teachers actually doing in sessions, and what does demand look like?*

- **Q-006** (Partial) — What's the full distribution of session types, cross-tabbed by user type/week/subject? — **Data.** Overall distribution known; full cross-tab not yet run.
- **Q-007** (Partial) — What do teachers ask about most, and in which subjects? — **Data.** Broad categories known from Memo 02; full cross-tab pending.
- **Q-009** (Partial) — What's inside the "general question" catch-all (52% of question sessions)? — **Ad hoc.** First subtypes surfaced in Briefing #2; still needs classifying at scale.
- **Q-010** (Open) — Is the Classroom course's 41–44% restart rate friction (no persistent memory) or genuine re-engagement? — **Data.** Needs a restart-sequence analysis.
- **Q-041** (Open) — Do teachers ask a question then get inspired to start a course, or start with a course first? — **Data.** Answerable via session sequencing once classified data is available.

### Theme 3 — Onboarding and orientation
*Does offline orientation cause better engagement, or is it a proxy for something else?*

- **Q-014** (Open) — Can we reliably identify orientation-exposed users? — **Data.** Needs CommCare registration linkage; unlocks Q-015/016.
- **Q-015** (Open, high effort) — Is the orientation effect on becoming a power user causal, or a proxy for motivation/facilitator quality? — **Data**, needs Q-014 plus a causal design.
- **Q-016** (Open) — Do oriented and non-oriented users look different in their first 10 minutes / first week? — **Data**, needs Q-014.
- **Q-017** (Open, high effort) — Does WhatsApp group membership explain part of the orientation effect? — **Data.** Needs group-membership data not currently held.
- **Q-043** (Open, high effort) — Do onboarding challenges come from the bot (online) or from orientation/facilitator quality (offline)? — **Outreach.** Needs Q-014 plus FGDs/KIIs with SSOs and facilitators.
- **Q-048** (Open) — What distinguishes the ~27% of intensive users who came from Scale-up despite no IRC-direct onboarding? — **Data.** Profile analysis ready to run now, no dependency.
- **Q-050** (Open, high effort) — Why is the eventual power-user share so much higher in Pilot than Scale-up, and which lever explains it? — **Data + Outreach.** Data can scope it; the full answer needs Round 2 FGDs/KIIs.
- **Q-031** (Later) — Does facilitator quality moderate the orientation effect? — **Data.** Needs facilitator-level data.

### Theme 4 — Content and pedagogy
*Is aprendIA delivering content that teachers need and can use?*

- **Q-008** (Open, high effort) — What stops teachers going from module 1 to module 2 — navigation, difficulty, time, or perceived value? — **Data + Outreach.** The ~90% funnel collapse is well established; the "why" needs 5–8 interviews. *(Advanced by Briefing #4; the Aug 2026 qualitative research's push/pull and anticipated-effort findings give this two live hypotheses — see cross-reference below.)*
- **Q-018** (Partial) — Has teacher confidence changed, and does it vary by context/engagement? — **Data.** One survey timepoint shows gains; not yet linked to individual usage intensity.
- **Q-019** (Open) — Are there topics the bot handles badly? — **Ad hoc / Classification.** Needs fallback/failure coding in the session classifier.
- **Q-037** (Open) — Are quizzes the right length/difficulty? — **Data.** Needs quiz-level interaction data not yet tagged.
- **Q-038** (Open) — Does the lack of visible progress tracking contribute to drop-off after module 1? — **Data + Outreach.** Partial answer possible now from session sequencing; full answer needs 5–8 user calls.
- **Q-032** (Later) — Does module completion correlate with confidence gains? — **Data.** Needs individual-level survey–usage linkage.
- **Q-033** (Later) — Are teachers using the bot differently across the pedagogical topic areas? — **Data.** Session × topic cross-tab.
- **Q-039** (Later) — What navigation patterns emerge in non-modular bot usage, and do they cluster into meaningful types? — **Data.** Needs new bot data with non-modular navigation; current data pre-dates the redesign and can't answer this.

### Theme 5 — Prediction and early intervention
*Can we use early behavioural signals to predict outcomes and time interventions?*

- **Q-020** (Partial) — Can Day-1/Week-1 behaviour predict a power user? — **Data.** Yes, with high ranking accuracy from Day 1 (AUC 0.85) rising through Week 1 (AUC 0.945); binary accuracy plateaus around Week 8. An unexplained Week-7 dip needs investigating.
- **Q-021** (Partial) — Does clustering on the first 2–4 weeks reproduce the full-history typology? — **Data.** Reproducible with increasing confidence over time; full cross-tab not yet published.
- **Q-022** (Open) — What's the optimal inactivity gap before sending a reminder? — **Data.** Timestamp data in hand; analysis not yet run.
- **Q-023** (Open) — Does reminder effectiveness differ by user type? — **Data.** Response rates known overall, not yet split by cluster.
- **Q-024** (Open) — What time of day/week works best for reminders? — **Data.** Data available; a prior draft was pulled because figures didn't verify against the dashboard — needs re-running directly on `clean_message_data`.
- **Q-005** (Open) — If Week 2 behaviour predicts long-term type, what should trigger early intervention? — **Data**, downstream of Q-021.
- **Q-025** (Open, high effort) — Do particular session-type sequences predict sustained engagement? — **Data.** Session types are defined; sequences not yet analysed.
- **Q-026** (Open, high effort) — Can we build an early-warning model for disengagement? — **Data.** Needs Q-002 settled plus persisted session-level data.
- **Q-030** (Later) — Does session type in Week 1 predict long-term cluster membership? — **Data.** Builds on Q-021.

### Theme 6 — Product quality
*How well does the bot perform conversationally and pedagogically?*

- **Q-027** (Open, high effort) — Can we evaluate bot response quality and tone at scale? — **Product/pipeline.** Would need a Claude-API evaluation pipeline; targeted for later in 2026, not started.
- **Q-034** (Later) — Does bot response quality vary by session type? — **Data.** Depends on Q-027.
- **Q-035** (Later) — Are there sessions where the bot talks too much relative to the user? — **Data.** Interaction ratio data available (median 0.48), not yet characterised.

### Theme 7 — Cross-context comparisons
*What is universal about aprendIA's performance, and what is context-specific?*

- **Q-028** (Open, high effort) — Do Nigeria's patterns hold in Ecuador? — **Data.** Ecuador data exists; the comparison hasn't been run yet.
- **Q-064** (Open) — Does the Nigeria analytical framework transfer to Niger? — **Data + Event schema.** Niger currently only appears via the wrong-bot check (Q-060); its own performance is unexamined.
- **Q-065** (Open) — Does engagement or comprehension differ by language? — **Classification + Outreach.** Engagement is answerable from data now; comprehension needs teacher input.
- **Q-036** (Later) — Does the two-cluster user typology hold across contexts? — **Data.** Needs Ecuador data.

### Theme 8 — The 2026 reframe: event schema, the product pivot, and SSOs
*Added 2026-07-29, reconciling the event-schema build, briefing #4 (bot-generation reframe), and the SSO / mentorship / 1-on-1 work.*

- **Q-051** (Partial) — Where exactly do teachers drop in the course path, and why do so few reach the first quiz? — **Event schema + Outreach.** Of 2,583 starters, 15.3% reach a quiz, with the loss concentrated before the first quiz in Scale-up. The "why" is Q-053.
- **Q-052** (Open, high effort) — Why does Scale-up convert ~4× worse than Pilot before the first quiz? — **Event schema + Outreach.** Confirmed compositional, not a recency artefact; mechanism needs outreach.
- **Q-053 ★** (Open) — Why do teachers who start a course not complete it — too long, too hard, or off-target? — **Outreach.** The agreed priority: Philip-led 1-on-1 calls with starters who stopped, plus a few completers. Logistics drafted (`analysis/aprendia_noncompletion_ux_research_logistics_2026-07.md`). *(See cross-reference below — two hypotheses to test come pre-supplied.)*
- **Q-054** (Open) — Do lighter options (ad-hoc help, toolkit) retain teachers better than starting a course? — **Event schema + Data.** Course-starting fell 69→46% under the new bot; lighter options absorbed most of that shift.
- **Q-055 ★** (Open) — Is course completion still the right headline metric, given the pivot to lighter help? — **Product.** Team/strategy decision, not a data question.
- **Q-056 ★** (Open) — How do SSOs understand and use aprendIA — as users themselves, or only facilitators? — **Outreach.** August focus groups (EGC-501, guide drafted).
- **Q-057** (Open) — Should aprendIA have an SSO-specific tier? — **Product + Research.** Depends on Q-056; re-dated to mid-September.
- **Q-058** (Open, high effort) — Are teachers using aprendIA as a 24/7 mentor in place of SSOs/head teachers, and is that good or concerning? — **Outreach + Data.** One of the more strategic open questions; raised by Silvanus Justice.
- **Q-059** (Open) — If aprendIA offers credentials, what would we need to capture to stand behind them? — **Product + Event schema.** Parked for the program-model discussion; current completion tracking is a floor, not audit-grade.
- **Q-060** (Partial) — Are Niger teachers enrolled on the Nigeria bot by mistake? — **Data.** 103 Nigeria-bot users (1.7%) carry Niger phone numbers; per-number match pending (`scripts/niger_phone_crosscheck.R`, run in RStudio).

### Theme 9 — Outcomes, equity, safety, and value
*Added 2026-07-29. The questions the message logs can't answer on their own — impact, equity, safeguarding, cost.*

- **Q-061 ★** (Open, high effort) — Does aprendIA improve teaching practice or student learning? — **Research + Outreach.** The ultimate MEAL question; needs new data (observation, or the Ecuador RIES pre/post linkage) — usage data alone can't answer it.
- **Q-062** (Open) — Do reach, engagement, retention and outcomes differ by gender? — **Data.** Data is in hand; disaggregation hasn't been run yet. Scale-up reached only 22% women vs Pilot's 42%.
- **Q-063** (Open, high effort) — How often do teachers raise safeguarding issues, and does the bot escalate appropriately? — **Event schema/Classification + Product.** Needs a safeguarding-disclosure detector; coordinate with safeguarding leads.
- **Q-066** (Open) — What is aprendIA's cost per active user / per outcome? — **Product.** Programme/finance-owned; tracked here so it's a deliberate omission, not an accidental one.

### Theme 10 — Method, interpretation, and fairness
*Added 2026-07-29. Second-order questions about the trustworthiness and meaning of the answers, not new data pulls.*

- **Q-067** (Open) — How badly does survivorship bias skew our findings — what don't we see about teachers who barely engaged or never started? — **Data + Research.** A standing caveat on the whole registry, not a one-off. *(Directly echoed by the Aug 2026 qualitative research's own admitted sampling gap — see cross-reference below.)*
- **Q-068** (Open) — How much of "engagement" is teacher demand vs. the bot's own reminder cadence? — **Data.** A-004 shows initiation share fell once reminders ramped up.
- **Q-069** (Open) — Which "churn" is a satisfied exit versus a lost user? — **Classification + Outreach.** Briefing #3 flagged the occasional cluster isn't monolithic; lumping it risks calling a success a failure.
- **Q-070** (Open, high effort) — What's the causal uplift of a reminder versus organic return? — **Research.** Needs a randomised holdout; Q-022/023 are correlational only.
- **Q-074** (Open) ★ — Did engagement fall when the daily reminder campaign was retired? — **Data.** A natural experiment: the daily "Hi again!" campaign ran 171 days (14 Oct 2025 – 5 Apr 2026, 5,947 sends) and was retired on 5 Apr 2026, replaced by eight short-run broadcasts. The cessation already happened and the data exists. Cheaper route to Q-070's question; confounded by the ~May 2026 bot cutover.
- **Q-071** (Open) — Did teachers choose lighter options, or were they steered there by the menu redesign? — **Product + Data.** Briefing #4 shows the shift but not its cause.
- **Q-072** (Open) — Could acting on the early-identification model entrench inequity (e.g. under-serving women)? — **Data + Product.** Gated on Q-020; a fairness audit is needed before any differentiated treatment.
- **Q-073** (Open, high effort) — Is engagement contagious within a school or WhatsApp group? — **Data.** Needs school/group identifiers not currently held.

*(Folded 2026-08-31: the 10 "Could ask (Later)" questions previously listed separately have been distributed into their proper themes above, each marked "Later" — so every question maps to a theme rather than sitting in an orphan bucket. Full field-level detail for each is still in the [Appendix](#appendix-full-planning-detail). Q-042 is the one genuine exception — it doesn't fit any theme cleanly and was placed in Theme 1 as the closest fit rather than left homeless.)*

---

## Cross-reference: the August 2026 qualitative research

The Airbel Behavioral Insights Team's implementation research (32 interviews, 8 FGDs, 15 KIIs, Borno/Yobe/Adamawa — see `research/aprendia_qualitative_findings_2026-08.md`) bears directly on several questions above:

- **Q-053, Q-008** — the research's "push vs. pull" and "anticipated effort" insights are ready-made hypotheses to test in the planned interviews, rather than starting from an open "why did you stop?"
- **Q-040** — the research's findings on peer/supervisor social reinforcement and on aprendIA being framed as "IRC's tool" vs. "my tool" speak to this directly.
- **Q-069** — the research's "reduced use from confidence vs. from fading extrinsic motivation" insight is a qualitative version of this split (though see the caveat in that document about a duplicated diagram).
- **Q-012, Q-044** — the research's "routine-anchored use" insight gives a candidate mechanism for the calendar-driven patterns these questions are trying to isolate quantitatively.
- **Q-014** — the research's "hidden non-adoption" population (never-onboarded, falls back to head teacher) is a qualitative account of a population this question is trying to isolate in the data.
- **Q-067** — the research names its own sampling gap (over-represents engaged teachers) as a live limitation, echoing this question's standing caveat.

---

## Sources and answer-links

*Where answered questions were closed, with the naming reconciliation between this registry and the Box artefacts. The nine "data notes" (Oct 2025 – Feb 2026) were superseded by the dashboard plus briefing notes from March 2026; their individual Box links are in the "aprendIA data hub — summary index" note (Box: 06 AprendIA / 01 data notes).*

| Source (current name) | Older name here | Date | Box link | Answers / advances |
|---|---|---|---|---|
| Briefing #1 — why teachers don't return after Day 1 | Memo 01 | 2026 | rescue.box.com/s/m2a93ohx4q2zqr43hkzjpn7zueg948qd | A-007, A-008, A-009 |
| Briefing #2 — what teachers are doing | Memo 02 | 13 Apr 2026 | rescue.box.com/s/orgpyypbc0gwzap4j8j5n35jsq2yt856 | A-010, A-011, A-012, A-013; advances Q-006/007/009/041 |
| Briefing #3 — do we trust the cluster typology | Brief 03 | 6 May 2026 | rescue.box.com/s/0qd99lq77ry1l4dq7k4gd8xsdyheexoc | A-045, A-046, A-047, Q-020, Q-021 |
| Briefing #4 — the event schema / bot-generation reframe | — | Jul 2026 | rescue.box.com/s/m079zzqfe82xox9ce7k1qqvd3hhuf3t5 | Theme 8 (Q-051–060); advances Q-008 |
| Data notes 1–9 | Data note (date) | Oct 2025 – Feb 2026 | see hub summary index | A-001–A-006, A-011–A-014 (various) |
| aprendIA implementation research — qualitative findings | — | Aug 2026 | `research/aprendia_qualitative_findings_2026-08.md` (Box link pending) | Cross-references above; not yet tied to specific Q-numbers as A-numbers |

---

## Appendix: full planning detail

*The original sprint-tracking view — Status, Priority, Difficulty, Dependency, full free-text Method, and Notes for every question, plus the complete Answered-questions archive in its original chronological order. This is Philip's own planning layer; the team should not need to read past this line. Kept in full so nothing from the pre-August-2026 version of this document is lost.*

### Original Answered-questions archive (chronological, not by theme)

| UID | Question | What we know | Source |
|---|---|---|---|
| A-001 | Are there distinct user types by engagement level? | Two stable clusters. Original (Oct 2025, n≈568): power ~20% (389 msgs, 28.6 sessions), occasional ~80% (72 msgs, 6.6 sessions). **Updated 2026-08-31** against the full current dataset (n=6,206): power 16.2% (287 msgs, 27.2 sessions), occasional 83.8% (42 msgs, 5.2 sessions). Typology first identified via k-means; shape holds, magnitudes have drifted. | Data note 2025.10.27, updated 2026-08-31 |
| A-002 | How predictable are session gaps by user type? | User type dominates. Power users ~4 sessions/week, occasional users ~2 sessions/week. Rhythm set in Week 1 and persists. | Data note 2025.10.27 |
| A-003 | How effective are different reminder message types overall? | Standard greeting ("Hi again! 👋 Ready to pick up where you left off?"): sent 645 times, 7.8% response rate, avg 10.5 messages when responded. Technical issue message: 42%. Emoji prompt: ~100% response but short sessions. High open rate ≠ high engagement. | Data note 2025.11.20 |
| A-004 | Who initiates sessions — users or the bot? | 89% user-initiated overall — but this masks a shift. Weeks 1–8: 96–99% user-initiated. After Week 9 when reminders ramped up: 75–80% user-initiated. Bot-started sessions far more likely to be unanswered ("dud"). | Data note 2025.11.20 |
| A-005 | Do teachers complete modules once they start? | Progressive decline across all courses. Pilot data (Weeks 1–15): mod2 started ~25% as often as mod1. Full dataset including scale-up: Classroom 9.1%, Reading 9.8%, Maths 16.4% — lower figures reflect scale-up's lower module engagement overall. | Data note 2025.12.04 · Drop 02 |
| A-006 | What do teachers say they value most about aprendIA? | Classroom management, lesson planning, practical guidance, just-in-time answers. From Adamawa endline survey open responses. | Endline survey |
| A-007 | What is the Day 1 churn rate, and how does it compare to benchmarks? | 26% Pilot, 42% Scale-up. Comparable to Duolingo (~45%) despite no push notifications or streaks. | Memo 01 |
| A-008 | What predicts whether a teacher returns after Day 1? | Day 1 session count (OR 1.34 per session), female teacher (OR 1.32). Each day later in scale-up rollout: OR 0.934 per day — declining retention as scale-up expanded. Flat and non-significant in pilot. | Memo 01 |
| A-009 | Is retention decline a scale-up phenomenon or programme-wide? | Scale-up only. Pilot retention flat across rollout (OR 1.01, p=0.133). Most plausible mechanism: onboarding intensity diluted as scale-up grew. Cannot cleanly separate from timing effect without registration data. | Memo 01 |
| A-010 | What are teachers doing in their sessions, and how does this vary over time? | Distribution established across 32,681 classified sessions. Pilot: sustained activity across types over 30+ weeks. Scale-up: concentrated burst Weeks 1–10, then dominated by unanswered bot outreach (64.8% of sessions by Week 9). | Memo 02 |
| A-011 | Does the scale-up use the bot differently from the pilot? | Yes — gap starts at Week 1 and never closes. Scale-up module progression: 1-in-9 sessions vs pilot 1-in-5. Lesson requests spike at 13.4% (Week 3) then fade to near-zero by Week 9. | Memo 02 |
| A-012 | What courses do teachers choose, and does selection predict engagement depth? | Classroom 56.5% of course-linked sessions but Reading generates more sustained module progression. Classroom restart rate 41–44% vs Reading 24%, Maths 15–30%. | Drop 02 |
| A-013 | What is the overall picture on reminder effectiveness by channel and type? | Reminders precede 15.6% of module progression sessions — effective for power users. 18.7% of occasional user interactions are unanswered outreach. Reminders are a retention nudge for power users and noise for occasional users. | Memo 02 |
| A-014 | Do teachers who joined in the first three weeks disproportionately become power users? | **Superseded 2026-08-31.** Dec 2025 claim: yes, 94% of power users started in Weeks 1-3 (Cohort 1) — but Scale-up didn't exist yet, so nearly all power users were necessarily early joiners at the time. Re-checked against the Aug 2026 data refresh (n=6,206): only 24.8% of current power users started in weeks 1-3. The 94% figure describes a since-vanished population, not the current one. | Data note 2025.12.04, corrected 2026-08-31 |
| A-045 | Are pilot and scale-up users comparable enough to cluster together, or does combining them produce a misleading typology? | Yes — comparable when Pilot is capped at 16 weeks to match Scale-up history. Six independent clustering methods converge on the same k=2 solution on the like-for-like dataset. Silhouette 0.38; adding k=3 drops the score 60% while reducing within-cluster variance only 9.5%. | Brief 03 (2026-05) |
| A-046 | Does hierarchical clustering reproduce the k-means two-cluster solution? | Yes. Five of six methods independently select k=2. Hierarchical clustering (Ward linkage) produces the same two-cluster structure with similar membership proportions. | Brief 03 (2026-05) |
| A-047 | Is the k-means two-cluster solution stable and well-separated? | Yes. Silhouette score 0.38 at k=2. Adding k=3 drops silhouette 60% while reducing within-cluster variance only 9.5%. Solution consistent across random seeds. | Brief 03 (2026-05) |

### Original definitions (Status / Priority / Difficulty / Dependency / Sprint-ready)

**Status:** Answered · Partial · Open
**Priority:** Now · Soon · Later
**Difficulty:** Low (descriptive, data in hand, ~1–2 days) · Medium (modelling, dataset linking, or sequence work — sprint-scale) · High (new data, CommCare linkage, LLM pipeline, or causal identification — multi-sprint)
**Dependency:** What must exist or happen before this question is answerable. "None" means work can start immediately.
**Sprint-ready questions** are Now or Soon priority, Low or Medium difficulty, and have no dependency.

### Original full themed tables (Status, Priority, Difficulty, Dependency, Method, Notes)

#### Theme 1: Engagement and retention

| UID | Question | Status | Priority | Difficulty | Dependency | Method | Notes |
|---|---|---|---|---|---|---|---|
| Q-001 | Did pilot teachers complete content before leaving, or did they drop out early? | Partial | Now | Low | None | Existing data (contacts_data module start flags). No user research. Claude Code for tabulation. | Module start flags in `contacts_data`. Drop 02 funnel (~90% mod1→mod2 collapse) strongly implies drop-out not completion — but a direct tabulation of last module reached per user would close this. |
| Q-002 | What is the right way to measure disengagement, and at what point do teachers typically disengage? | Partial | Now | Medium | Needs product decision to anchor metric | Product decision first; then existing data. No user research. | Active engagement window proposed but not finalised. ~30% of occasional users lost after Day 1. 14-day churn threshold in current data. Metric choice gates Q-025 and Q-026. |
| Q-003 | Is aprendIA a finite professional development product or a lifetime companion — or more precisely, a professional development tool or a pedagogical mentor? | Open | Now | Low | None | Strategic team discussion — not a data question. No user research or Claude Code needed. | Strategic product decision, not a data question. Must be resolved before disengagement metrics can be locked. Determines success metrics and the right engagement model. Reframed at 2026-05-04 team session as "professional development vs. mentorship" — team proposed working backwards from this question to identify which specific research questions test whether the bot is meeting its purpose. |
| Q-004 | Should we attempt to re-engage pilot users, and if so, what would we offer? | Open | Soon | Low | Q-001 | Existing data once Q-001 resolved. No user research. | Depends on whether pilot teachers left after completing or before. If they completed, re-engagement offer looks very different. |
| Q-011 | Do power users and occasional users have fundamentally different needs, or just different usage volumes? | Partial | Soon | Medium | Needs classified session data at user level | Existing classified session data (once persisted). User research needed to identify mechanism. Claude Code for data side. | Current evidence: similar question types, different frequency. Mechanism keeping occasional users from deepening engagement is unknown. |
| Q-012 | Was the Week 16–17 usage decline structural or seasonal, and is the pattern now stabilising? | Partial | Soon | Low | None | Existing data plus Nigerian school calendar overlay. No user research. Claude Code. | Both clusters declined proportionally. School calendar overlay would help distinguish. Related to Q-044. |
| Q-013 | Does engagement intensity decline over time even among active users? | Partial | Soon | Low | None | Existing data. No user research. Claude Code. | Scale-up frequency declining 4.2 → 2.1 sessions/week over first 4 weeks. Stabilisation vs disengagement unresolved. Drop 2026-05-11: Scale-up Occasional users plateau at ~1.1 sessions/week by Week 4 and stay there — they stall, they don't churn. |
| Q-040 | What motivates retention — is it factors inside the bot (e.g. badges, streaks) or outside it (e.g. SSO encouragement, facilitator support, peer groups)? | Open | Soon | High | None for framing; partial data-side signal possible | Existing data can surface correlations (e.g. orientation-exposed users retain better). Full answer needs user research (FGDs, KIIs). No Claude Code pipeline needed beyond descriptive analysis. | Raised in 2026-05-04 team session. Interaction data can show correlations but cannot attribute mechanism to inside vs. outside factors without user research or a natural experiment. Data-side can scope the question; full answer needs user research design. |
| Q-044 | What patterns do we see in teacher interactions by school calendar period (term start, exam weeks, holidays) — are interactions increasing, steady, or declining? | Open | Now | Low | None | Existing data plus Nigerian school calendar dates (likely obtainable externally). No user research. Claude Code. | Raised in 2026-05-04 team session. Calendar overlay on weekly interaction counts. Nigerian school calendar dates needed. Extends Q-012 by providing a structured seasonal framework rather than ad hoc decline investigation. |
| Q-049 | When did response latency begin affecting both cohorts, and what is its measurable impact on engagement rates? | Open | Soon | Medium | Needs latency onset date from engineering | Existing message data (time_sent, last_updated fields). Latency onset date from engineering needed to anchor before/after analysis. No user research. Claude Code — latency calculation from message-level timestamps. | Raised by Emma Kane following Brief 03. Teachers in 2025 (Pilot) did not experience latency issues; any Pilot teachers still active in 2026 do. Emma reports 45-second response times currently active. Data-side question: identify onset date from interaction patterns and quantify the engagement effect. Resolving this is important before citing either cohort's engagement figures as a product baseline. Related to Q-013. |

**Sprint-ready:** Q-001, Q-012, Q-013, Q-044

#### Theme 2: What teachers are doing in the bot

| UID | Question | Status | Priority | Difficulty | Dependency | Method | Notes |
|---|---|---|---|---|---|---|---|
| Q-006 | What proportion of sessions fall into each session type — full distribution and cross-tabulation? | Partial | Now | Low | Needs classified session data persisted to dataset | Existing classified session data once persisted. No user research. Claude Code. | Overall distribution established across 32,681 sessions (Memo 02). Full cross-tab by user type, week, and subject not yet run. |
| Q-007 | What types of questions do teachers ask most, and in which subject areas? | Partial | Now | Low | Needs classified session data persisted to dataset | Existing classified session data once persisted. No user research. Claude Code. | Subject taxonomy and high-level categories available from Memo 02. Full cross-tab by user type, subject, and week not yet run. |
| Q-009 | What are teachers actually asking in the "general question" catch-all (52.3% of question sessions)? | Partial | Now | Medium | None | Manual structured sample review of existing message data. No user research. Claude Code or LLM pipeline to classify at scale once categories are defined. | 1,483 sessions unclassified. Briefing #2 (Apr 2026) surfaced first subtypes of lesson/content requests — 53.5% general content, 38.7% lesson plans, 3.4% schemes of work, 3.1% materials — but the broad catch-all still needs classifying at scale to close this. |
| Q-010 | Is the Classroom restart rate (41–44%) caused by the absent persistent memory layer, or genuine re-engagement? | Open | Now | Medium | None | Existing data, session restart sequence analysis. No user research. Claude Code. | Session restart sequence analysis. If teachers who restart had significant gaps beforehand, it is likely re-entry not friction. Directly relevant to the persistent memory design decision. |
| Q-041 | Are teachers coming to the bot to ask a question and then inspired to take a course, or starting with a course first? | Open | Now | Low | Needs classified session data persisted | Existing classified session data once persisted. No user research. Claude Code — session sequencing analysis. | Raised in 2026-05-04 team session. Answerable via session sequencing: does a question session immediately precede a teacher's first module session? Directly relevant to UX design and onboarding content decisions. |

**Sprint-ready:** Q-006, Q-007 (Low difficulty, data dependency only — not a blocker if classified data is persisted); Q-009, Q-010 (Medium, no dependency); Q-041 (Low, same dependency as Q-006/Q-007)

#### Theme 3: Onboarding and orientation

| UID | Question | Status | Priority | Difficulty | Dependency | Method | Notes |
|---|---|---|---|---|---|---|---|
| Q-014 | Can we reliably identify orientation-exposed users in the data? | Open | Now | Medium | Needs CommCare registration linkage | CommCare registration linkage. May need field support to obtain registration lists. No user research. | Registration lists available as rough proxy. Cleaner options proposed for future cohorts. Prerequisite for Q-015 and Q-016 — resolving this unlocks two other Now questions. |
| Q-015 | Is the orientation effect on power user conversion causal, or a proxy for motivation, facilitator quality, or support groups? | Open | Now | High | Q-014 | Registration linkage (Q-014) + causal identification strategy (regression discontinuity or matched comparison). No user research for data side. Claude Code for analysis. | 38% of registered users became power users vs 22% unregistered. Causal identification strategy designed but not yet run. Cannot proceed without orientation flag. |
| Q-016 | What do the first 10 minutes and first 7 days look like for oriented vs non-oriented users? | Open | Now | Medium | Q-014 | Registration linkage (Q-014) + existing message data. No user research. Claude Code. | Behavioural signal approach designed; downstream outcomes defined (7-day return rate, modules in W1–2, confusion signals). Analysis not yet run. |
| Q-017 | Does WhatsApp group membership explain part of the orientation effect, independent of orientation content? | Open | Soon | High | Needs WhatsApp group membership data | WhatsApp group membership data (not currently in hand) + existing message data. No user research needed if data obtained. | Flagged as a confound. Groups provide ongoing peer support separate from orientation content. Would need group membership data not currently in hand. |
| Q-043 | How do we know whether onboarding challenges stem from online actions (bot UX, content) vs. offline actions (orientation quality, facilitator support)? | Open | Soon | High | Q-014 | Registration linkage (Q-014) + facilitator records or field investigation. User research (FGDs with SSOs and facilitators). | Raised in 2026-05-04 team session. Offline actions leave no direct trace in interaction data. Closest proxy: compare onboarding behaviour for users with vs. without registration data. Full answer requires facilitator records or field investigation. Related to Q-015 and Q-017. |
| Q-048 | What characterises the ~27% of GMM-1 (Intensive) users who are from the scale-up cohort — what distinguishes them from other scale-up users? | Open | Soon | Medium | None | Existing data — profile analysis of the 29 scale-up GMM-1 users against remaining scale-up users (registration data, orientation exposure, cohort week, message-week behaviour). No user research. Claude Code. Registration linkage would strengthen but is not a blocker. | Raised by Emma Kane following Brief 03. GMM-1 is 73% Pilot, but 29 scale-up users reached the same intensity without IRC-direct onboarding, WhatsApp support groups, or personalised follow-up. Profile analysis can start immediately — sprint-ready. Related to Q-015, Q-017, Q-043. |
| Q-050 | Why is the eventual Power-user share among Pilot Week 1 teachers so much higher than among Scale-up Week 1 teachers — and which lever (recruitment, registration process, training intensity, timing) is dominant? | Open | Now | High | Q-014 for data side; Round 2 implementation research for full answer | Registration linkage (Q-014) for data-side scoping. Full answer needs user research: FGDs and KIIs with SSO-trained teachers in Round 2, with deliberate sampling across trajectory types once sufficient history accumulates. Cannot be answered from interaction data alone. | Surfaced by drop 2026-05-11. Pilot ~35% eventual Power users vs Scale-up ~7%. Within each cluster, retention is near-identical — the gap is compositional. Most likely explanation is that IRC-direct Pilot onboarding converted more teachers into Power users at the outset; SSO-led Scale-up onboarding did not. Round 2 implementation research is the primary window to investigate this. Related to Q-040, Q-043, Q-048. |

**Sprint-ready:** Q-014 is the priority unlock for this entire theme. Q-043 cannot move without it. Q-048 has no data dependency — profile analysis of the 29 scale-up GMM-1 users can start immediately.

#### Theme 4: Content and pedagogy

| UID | Question | Status | Priority | Difficulty | Dependency | Method | Notes |
|---|---|---|---|---|---|---|---|
| Q-008 | What prevents teachers from progressing from mod1 to mod2? Is it navigation, content difficulty, time pressure, or perceived value? | Open | Now | High | None for data-side; user research for full answer | Existing data for data-side (post-mod1 session sequence analysis). User research (5–8 interviews) for full answer. Claude Code for data side. | The funnel collapse is consistent (~90%) and severe. Data can establish when and who drops; post-mod1 session sequence analysis is a partial signal. Full answer requires user research. With the shift to non-modular navigation, reframes as: how far into structured content do teachers go, and what predicts depth vs shallow engagement? |
| Q-018 | Has teacher confidence changed, and does this vary by context and engagement level? | Partial | Soon | Medium | Needs individual-level survey–usage linkage | Individual-level survey–usage linkage (CommCare + message data). No new user research if linkage is available. | Matched pairs (n=224, Adamawa): improvements in student engagement, adapting lessons, classroom management. One context, one time point. Not yet linked to usage intensity at individual level. |
| Q-019 | Are there topics teachers ask about that the bot cannot address well? | Open | Soon | Medium | Needs classified session data persisted | Existing classified session data + failure/fallback coding in session classifier. No user research initially. Claude Code or LLM pipeline for classification. | Content gap concept flagged. Requires fallback or failure coding in session classifier. Q-009 resolution helps here. Urgency increases with shift to non-modular navigation. |
| Q-037 | Are the quizzes the right length and difficulty? Do completion or drop-off patterns within quizzes suggest they are a barrier to progression? | Open | Soon | Medium | Needs quiz-level interaction data | Quiz-level interaction data (not currently in hand — needs tagging in message data). No user research. Claude Code once data is available. | Quizzes flagged as a potential friction point. Would need message-level data tagged to quiz interactions. Not currently in hand. |
| Q-038 | Does the absence of visible progress tracking contribute to post-mod1 drop-off, and does this vary by user background? | Open | Soon | Medium | Partial data-side answer possible; full answer needs user research | Existing data for partial answer (session sequence analysis — do teachers revisit content they have already seen?). User research (5–8 user calls) for full answer. | Mackenzie and Philip flagged: teachers may not know where they left off or how far they've come. Session sequence analysis can establish whether teachers return to content already seen; full answer requires user calls before acting on. |

**Sprint-ready:** Q-008 data-side work has no dependency but only gives a partial answer. Q-018 and Q-019 need prerequisites. Q-037 needs quiz-level data not yet in hand. Q-038 partial data-side work is possible now.

#### Theme 5: Prediction and early intervention

| UID | Question | Status | Priority | Difficulty | Dependency | Method | Notes |
|---|---|---|---|---|---|---|---|
| Q-020 | Can Day 1 / Week 1 behaviour reliably predict whether someone becomes a power user? | Partial | Now | Medium | None | Existing data. No user research. Claude Code — logistic regression or random forest on early behavioural features; AUC and kappa by time window. | Brief 03: Day 1 AUC = 0.852, Week 1 AUC = 0.945. Ranking ability high from Day 1; binary accuracy (kappa) plateaus around Week 8. Asymmetry: 99% accurate for Occasional by Week 4, only 58% for Power users. Week 7 kappa dip unexplained — investigate. |
| Q-021 | Does limiting clustering to the first 2 or 4 weeks reproduce the full-history user typology? | Partial | Now | Medium | None | Existing data. No user research. Claude Code — re-run k-means on Weeks 1, 2, 4; compare membership via cross-tab and kappa; logistic regression with early-window variables. | Brief 03 early identification analysis shows the typology is reproducible with increasing confidence over time. Full cross-tab of early vs. full-history cluster membership not yet published. Week 7 dip in kappa needs investigation. |
| Q-022 | What is the optimal number of inactivity days before sending a reminder? | Open | Now | Low | None | Existing timestamp data. No user research. Claude Code — analysis of whether gap length at point of send predicts re-engagement rate. | Gap patterns by user type known. No analysis of whether gap length at point of send predicts re-engagement. Timestamp data in hand. |
| Q-023 | Does reminder effectiveness differ by user type (power vs occasional)? | Open | Now | Low | None | Existing data. No user research. Claude Code — disaggregate reminder response rates by cluster_label. | Response rates known overall; not disaggregated by cluster. Occasional users may need earlier or different prompting. Data in hand. |
| Q-024 | What time of day and day of week is optimal for sending reminders? | Open | Now | Low | None | Existing timestamp data (time_sent field in message data). No user research. Claude Code — hour and day-of-week breakdown by cluster and cohort. | Timestamp data available. No analysis done. Note: a time-of-day analysis was drafted for drop 2026-05-11 but removed because figures could not be verified from dashboard data — analysis needs to run directly on clean_message_data. |
| Q-005 | If Week 2 behaviour predicts long-term cluster membership, what signals should trigger early intervention? | Open | Soon | Medium | Q-021 | Existing data once Q-021 resolved. No user research. Claude Code — predictor variable analysis downstream of early clustering. | Downstream of Q-021. If early clustering replicates, the predictor variables become the intervention targets. |
| Q-025 | Are particular sequences of session types predictive of sustained engagement? | Open | Soon | High | Needs classified session data persisted | Existing classified session data once persisted. No user research. Claude Code — sequence analysis (e.g. module progression → question asking → lesson request as a deepening signal). | Session types defined; sequences not yet analysed. |
| Q-026 | Can we build an early warning model for disengagement? | Open | Soon | High | Q-002 + classified session data | Existing data once Q-002 resolved and session data persisted. No user research. Claude Code — logistic regression or survival model on Week 1–2 features. | Depends on settling Q-002 (disengagement metric) and having session-level classified data available. |

**Sprint-ready:** Q-022, Q-023, Q-024 (Low difficulty, no dependency); Q-020, Q-021 (Medium, no dependency)

#### Theme 6: Product quality

| UID | Question | Status | Priority | Difficulty | Dependency | Method | Notes |
|---|---|---|---|---|---|---|---|
| Q-027 | Can we evaluate bot response quality and tone at scale? | Open | Soon | High | None | Claude API automated evaluation pipeline. No direct user research. Significant Claude Code pipeline required. | Automated evaluation via Claude API proposed. Targeted for June 2026. No analysis done yet. |

**Sprint-ready:** None this sprint. Targeted June 2026.

#### Theme 7: Cross-context comparisons

| UID | Question | Status | Priority | Difficulty | Dependency | Method | Notes |
|---|---|---|---|---|---|---|---|
| Q-028 | How does Nigeria compare to Ecuador — do core patterns hold across contexts? | Open | Later | High | Needs Ecuador data maturity confirmation | Existing Nigeria framework applied to Ecuador (Alma) data. No user research. Claude Code. | Ecuador (Alma) data exists. Comparative framework not yet applied. Targeted August 2026. |
| Q-064 | How is aprendIA performing in Niger, and does the Nigeria analytical framework transfer? | Open | Soon | Medium | Needs Niger data maturity | **[Data / Event schema]** Apply the Nigeria funnel/engagement framework to Niger data. | Niger currently appears only as the wrong-bot check (Q-060); its own performance is unexamined. Parallels Q-028. |
| Q-065 | Does engagement or comprehension differ by language, and is the localisation adequate? | Open | Soon | Medium | None for engagement; outreach for comprehension | **[Classification + Outreach]** Engagement by language from the data; comprehension/adequacy needs teacher input. | Bot runs in multiple languages (Hausa; Arabic for Niger; localisation round 2 in the Jira board). No question tracks whether it works equally well across them. |

**Sprint-ready:** Q-064, Q-065 (engagement side answerable from data in hand).

#### Theme 8: The 2026 reframe — event schema, the product pivot, and SSOs

*Added 2026-07-29, reconciling the event-schema build, briefing #4 (bot-generation reframe), and the SSO / mentorship / 1-on-1 work. Reconciliation note: this recent work also advances existing questions — Q-008 (funnel now measured), Q-020/Q-021 (early-ID now has the event schema), Q-050 (Pilot vs Scale-up conversion), and it retracts the "onboarding depth predicts retention" signal as a generation artefact (see Q-014 theme). Update those rows next cycle.*

| UID | Question | Status | Priority | Difficulty | Dependency | Method | Notes |
|---|---|---|---|---|---|---|---|
| Q-051 | Within the course path, where exactly do teachers drop, and why do so few starters reach the first quiz? | Partial | Now | Medium | None (data); outreach for "why" | **[Event schema + Outreach]** Funnel over the event schema; the "why" needs teacher calls (Q-053). | Briefing #4: of 2,583 course-starters, 15.3% reach a quiz; the loss sits before the first quiz and concentrates in Scale-up. Advances Q-008. |
| Q-052 | Why does the Scale-up intake convert ~4× worse than Pilot before the first quiz, tenure aside? | Open | Now | High | None (data scoped); mechanism needs outreach | **[Event schema + Outreach]** Data scopes it; mechanism (onboarding intensity, SSO support) needs outreach/research. | Briefing #4: Pilot 35.9% reach-a-quiz vs Scale-up 8.6%, survives a tenure control — compositional, not recency. Related Q-050. |
| Q-053 | Why do teachers who start a course not complete it — too long, too hard, or off-target? | Open | Now | Medium | None | **[Outreach + Event schema]** 1-on-1 calls with a subset of starters who stopped (+ a few completers). | THE agreed priority from the briefing-#4 thread — Philip-led, with MacKenzie/Shelby and the Nigeria team. Data can't answer "why". Raised by MacKenzie and Shelby. |
| Q-054 | Do the lighter options (ad-hoc help, toolkit) retain teachers better than course-starting does? | Open | Soon | Medium | None | **[Event schema + Data]** Retention cut of lighter-option vs course users. | Briefing #4: course-starting fell 69→46% under the new bot; ad-hoc/toolkit absorbed most of it. Tests whether the pivot "works". |
| Q-055 | Is course completion still the right headline success metric? | Open | Now | Low | Q-003 | **[Product]** Team/strategy decision, not a data question. | Completion is a 54-person behaviour; the product has pivoted to lighter help. Extends Q-003. Surfaced across the briefing-#4 replies. |
| Q-056 | How do SSOs understand, present, and use aprendIA — and do they see themselves as users or only facilitators? | Open | Now | Medium | August focus groups | **[Outreach]** SSO focus groups (EGC-501; guide drafted 2026-07-29). | From the 2 July design session. Feeds the SSO-tier hypothesis (Q-057). |
| Q-057 | Should aprendIA have an SSO-specific experience or tier? | Open | Soon | Medium | Q-056 | **[Product + Research]** Hypothesis brief (EGC-502), after the focus-group findings. | Re-dated to mid-Sept; depends on Q-056. Risks: adoption, maintenance, MoE/SUBEB/SAME buy-in. |
| Q-058 | Are teachers using aprendIA as a 24/7 mentor in place of SSOs / head teachers — and is that a concern or a feature? | Open | Soon | High | None (signal); outreach for meaning | **[Outreach + Data]** What does good mentorship via the bot look like, and how would we see it in the data? | Raised by Silvanus Justice (briefing-#4 thread). One of the more strategic open questions. |
| Q-059 | If aprendIA is to offer credentials, what must we capture to stand behind them? | Open | Later | Medium | None | **[Product + Event schema]** For the program-model discussion. | Event schema records completion as a floor (60–63% course-tagged), not an audit-grade per-teacher record. Parked, raised in the briefing-#4 reply. |
| Q-060 | Are Niger teachers enrolled on the Nigeria bot by mistake? | Partial | Soon | Low | Jo's phone list | **[Data]** Jo's Niger phone list × bot users. | Aggregate signal: 103 Nigeria-bot users carry Niger phone numbers (1.7%); 0 Niger-bot users carry Nigeria numbers. Per-number match pending (`scripts/niger_phone_crosscheck.R`, run in RStudio). |

**Sprint-ready:** Q-051 (data side), Q-060 (once Jo's list is run). Q-053 and Q-056 are Now but Outreach-gated (calls / August focus groups). Q-055 is a team decision, not a sprint task.

#### Theme 9: Outcomes, equity, safety, and value

*Added 2026-07-29. The questions the message logs can't answer on their own — impact, equity, safeguarding, cost. Kept visible precisely because they need data we don't yet hold, which is what makes them easy to omit.*

| UID | Question | Status | Priority | Difficulty | Dependency | Method | Notes |
|---|---|---|---|---|---|---|---|
| Q-061 | Does aprendIA improve teaching practice or student learning — and how would we measure it? | Open | Now | High | Needs new data (classroom observation or pre/post linkage) | **[Research + Outreach]** Usage data alone can't show outcomes; needs observation or a pre/post assessment linkage. | The ultimate MEAL question. Current evidence is self-reported confidence only (Q-018). Nearest tractable route: the Ecuador "Aulas que Sanan" / RIES pre-post join, if a teacher identifier reconciles to aprendIA users. |
| Q-062 | How do reach, engagement, retention, and outcomes differ by gender — are we serving women teachers equitably? | Open | Now | Medium | None (data in hand) | **[Data]** Disaggregate the funnel, retention, and engagement by event-level gender. | Signal flagged but unowned: Scale-up reached 22% women vs Pilot 42%; female teachers 1.32× to return (A-008). Use event-level gender, not the binary flag (briefing #4). |
| Q-063 | How often do teachers raise safeguarding or sensitive issues, and does the bot recognise and escalate them appropriately? | Open | Soon | High | Needs safeguarding-event detection | **[Event schema / Classification + Product]** Flag sensitive disclosures in message data; check against the escalation pathway. | A safeguarding course, escalation pathways (Nigeria) and red-teaming exist, but no data question tracks real disclosures or whether escalation works. Coordinate with the safeguarding leads. |
| Q-066 | What is aprendIA's cost per active user and per meaningful outcome (value-for-money)? | Open | Later | Medium | Needs cost data from programme/finance | **[Product]** Join cost data to active-user and outcome counts. | Funder-facing; largely programme's to own. Tracked here so the omission is deliberate, not accidental. |

**Sprint-ready:** Q-062 (Data, in hand). Q-061 is Now but gated on new outcome data; Q-063 needs a detection build; Q-066 is programme-owned.

#### Theme 10: Method, interpretation, and fairness

*Added 2026-07-29. Second-order questions — about the trustworthiness and meaning of the answers, not new data pulls. They are what stop the registry over-claiming. Several are standing health-checks rather than sprint tasks.*

| UID | Question | Status | Priority | Difficulty | Dependency | Method | Notes |
|---|---|---|---|---|---|---|---|
| Q-067 | How badly does survivorship bias skew our engagement findings — what do we systematically not see about teachers who barely engaged or never started? | Open | Soon | Medium | None | **[Data + Research]** Characterise the low-trace population; bound the bias on key findings. | Almost everything we know is conditioned on teachers who left a trail. A standing caveat on the whole registry, not a one-off. |
| Q-068 | How much of "engagement" is teacher demand versus the bot's own outreach cadence? | Open | Soon | Medium | None | **[Data]** Separate user- from bot-initiated activity across the metrics. | Reflexivity: reminders generate the sessions we then analyse. A-004 shows initiation flipped when reminders ramped up. Risks inflating our read of success. |
| Q-069 | Which "churn" is a satisfied exit (got what they came for) versus a lost user (wanted more, didn't get it)? | Open | Now | Medium | None (signal); outreach to confirm | **[Classification + Outreach]** Split the occasional cluster via session-ending patterns; confirm by asking. | Briefing #3 flagged the occasional cluster isn't monolithic. Lumping them calls a success a failure, and reframes what "good" means. Sharper than Q-055. |
| Q-070 | What is the causal uplift of a reminder, versus teachers who would have returned anyway? | Open | Soon | High | Needs a holdout / experiment | **[Research]** Randomised holdout on reminder sends; measure incremental return. | Q-022/023 are correlational. Without a counterfactual we may be crediting organic returns to reminders. |
| Q-074 | Did engagement fall when the daily reminder campaign was retired on 5 Apr 2026? | Open | Now | Low | None — data already held | **[Data]** Interrupted time series on engagement either side of 5 Apr 2026, comparing teachers who had been receiving the daily campaign against those who had not. | A natural experiment nobody has run. The programme-compliance-framed drop-off mechanism (BIT Part 2, insight 5) predicts disengagement follows cessation of external prompting — this is the cessation. Retrospective and free, unlike Q-070's holdout. **Confound:** the ~May 2026 bot cutover sits roughly a month later, so effects must be separated from the generation change. Surfaced at phase 4 of the qual/quant synthesis, 2026-09-03. |
| Q-071 | Did teachers choose the lighter options, or were they steered by the menu redesign? | Open | Soon | Medium | Needs product-history / rollout detail | **[Product + Data]** Combine the bot's design history with the timing of the shift. | Briefing #4 shows the shift but not its cause. Preference vs design-artefact changes what the pivot means. Related Q-054. |
| Q-072 | If we act on the early-identification model, does it entrench inequity — e.g. under-serving women or slower-starting teachers? | Open | Now | Medium | Q-020 | **[Data + Product]** Fairness audit of the model's errors across gender, cohort, language before any differentiated treatment. | We are proposing to treat "occasional" users differently. If disadvantaged groups read as "occasional" early, differentiation could under-serve exactly whom we want to reach. Interacts with Q-062. |
| Q-073 | Is engagement contagious within a school or WhatsApp group — do teachers influence each other's use? | Open | Later | High | Needs school / group IDs | **[Data]** Peer-effect analysis once school or group identifiers are available. | Q-017 treats groups as an orientation confound; this asks whether they are a mechanism. Group membership data not currently in hand. |

**Sprint-ready:** Q-069 (signal available now). Q-067, Q-068 are Soon health-checks; Q-070 needs an experiment; Q-072 is gated on Q-020; Q-073 needs group IDs.

#### Could ask (Later) — full detail

Not sprint candidates. Revisit once higher-priority work is complete.

| UID | Question | Theme | Method | What it needs |
|---|---|---|---|---|
| Q-029 | Do teachers who re-engage after a gap behave differently the second time? | Engagement | Existing classified session data at user level. No user research. Claude Code. | Session-sequence analysis; classified session data at user level |
| Q-030 | Does session type in Week 1 predict long-term cluster membership? | Prediction | Existing classified session data once persisted. No user research. Claude Code. | Classified session data persisted; builds on Q-021 |
| Q-031 | Does facilitator quality moderate the orientation effect? | Onboarding | Facilitator-level data + registration linkage. May need field data collection. | Facilitator-level data; school or group IDs |
| Q-032 | Does module completion correlate with confidence gains? | Content | Individual-level survey–usage linkage. No new user research if linkage available. | Individual-level survey–usage linkage |
| Q-033 | Are teachers using the bot differently across the five pedagogical topic areas? | Content | Existing classified session data once persisted. No user research. Claude Code. | Classified session data; session × topic cross-tab |
| Q-034 | Does bot response quality vary by session type? | Quality | Q-027 pipeline + existing classified session data. | Q-027 completion + classified session data |
| Q-035 | Are there sessions where the bot talks too much relative to the user? | Quality | Existing data (interaction ratio available). No user research. Claude Code. Low difficulty — could move up if useful. | Interaction ratio data available (median 0.48); low-ratio sessions not yet characterised. |
| Q-036 | Does the two-cluster user typology hold across contexts? | Cross-context | Ecuador data + existing Nigeria clustering framework. Claude Code. | Ecuador data + Q-028 |
| Q-039 | What navigation patterns emerge in non-modular bot usage, and do they cluster into meaningful types? | Content / behaviour | New bot data with non-modular navigation. Claude Code once data available. | New bot data with non-modular navigation. Current data is pre-redesign and cannot answer this. |
| Q-042 | How do teachers perceive aprendIA over time — does their relationship with the bot change from first contact to end of collection period? | Teacher experience | Longitudinal user research; ideally individual-level survey linkage at two or more time points. | Longitudinal user research. Raised in 2026-05-04 team session. Could complement Q-018 if survey is linked to usage intensity. |
