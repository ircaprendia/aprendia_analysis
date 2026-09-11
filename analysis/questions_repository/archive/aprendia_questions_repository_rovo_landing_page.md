# Instructions for Rovo

Please create a landing page in this space called "aprendIA Questions Repository (TEST)" (or add this as the main content on the database's own page — whichever fits how this space is structured), using the content below. The database this content refers to is at page ID **1640267777**.

Where you see `[EMBED: ...]`, replace it with an actual live view of that database, filtered/grouped as described. Where you see `[LINK: ...]`, leave it as a placeholder link for now (I'll fill in the real URLs later) unless you can resolve it yourself.

Also add a second view, grouped by Theme, somewhere below the content — showing all rows organized under their ten theme headings.

---

# aprendIA Questions Repository

*What we know about aprendIA and its users so far, what we're still finding out. How each answer was reached and how each question will be answered.*

This is a living research agenda for the aprendIA programme. Every claim on this page traces back to a specific dataset, briefing, or conversation with teachers. Every open question carries the method that would answer it. If something here is wrong, has moved on, or needs some nuance, that's useful to know — please comment on the row, don't just work around it. Your comments will be taken into account.

## 🚀 Start here

- **What's moving right now** → [EMBED: view of the database filtered to Live Now = Yes]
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
