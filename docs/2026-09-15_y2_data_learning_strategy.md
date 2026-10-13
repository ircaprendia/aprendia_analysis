# aprendIA Y2 — Data & Learning Strategy

*Draft. Fernanda Melchor language review incorporated; her fixes are marked `(F: ...)` in one clause, not restated in full.*

**This is a strategy for our capacity to see teachers accurately — not currently a claim that the product works for them. Those are different questions. We're scoped to the first, though we want to inform the second.**

## Objective

Strengthen what we already have. Data & Learning should be something product and implementation rely on: the same lines of work, held at a steady pace, understood outside the data team, ending in recommendations and findings. Always tied to the Learning Agenda.

## Where we've come from

Y1 built infrastructure the role wasn't asked to build, at the cost of the cadence it was asked to hold. The event schema is the clearest case: the February ToR called it an engineering job, not this role's. By September it was "the backbone of the workstream" — it now produces the funnel, the segmentation features, and the per-teacher record the last three briefings rest on. The dashboard followed the same arc: built, rebuilt as v2, extended to every country, past its March milestone.

Everything with a deadline paid for that depth. Fortnightly data notes were the one standing commitment in the ToR, and ran irregular all year. Onboarding research, due May, is only reaching a working dataset now, in September — it needed a from-scratch episode model, detector, and extraction pipeline nobody planned for. Cross-context comparison, due August, didn't happen — the year's effort went to Nigeria, the one live deployment. Personas were updated but not activated: v2 is a document people cite, not a tool anyone decides with.

This wasn't scattered underperformance. It was one trade-off, made consistently, in the same direction, on every deadline — not deliberately. That's what Y2 has to design around, not apologise for.

**Verdict:** the trade-off wasn't fully justified. Y2 needs a mechanism — not another resolution — to hold the calendar the way the plan assumed it would. The infrastructure was still the right call; see below.

## The mechanics

Y1 started from zero — no database, no sense of usage. We built the tools to see how people use aprendIA (the Data Pipeline repo, feeding the v1 dashboard).

That means four databases, not one: messages, sessions, contacts, and — new this year — the event schema. 28,460 events, 4,454 contacts, 21 event types. It's what the last three briefings' funnel and segmentation figures actually rest on.

We have a questions repository — one place to queue, add, and track questions.

We have three data-product formats, unevenly held: briefings roughly on rhythm, distilled drops without the named-decision discipline proposed below, and fortnightly notes the one that actually lapsed.

We tried algorithmic classification first — keyword-matching to label sessions, detect course starts, register answers — and it made a lot of mistakes. That's why we moved to LLM judgment calls instead. The onboarding_schema pipeline is the working result: an episode model, a ledger so nothing gets reprocessed, stratified sampling so a partial run stays representative, and versioned prompts with their own changelog (v1.2 known-episode, v1.1 zero-match). It's processed several hundred episodes against a backlog of several thousand, and it has already caught and fixed its own mistakes mid-run.

Also built this year: a three-repo split (what runs, what's being decided, what's finished); a public GitHub portal (`ircaprendia/data_pipeline`); a session classifier; and a Claude Code environment with its own conventions — a questions registry, a decision log, versioned prompts, and a reusable launch template for agent batches. That last one is genuinely new, not a faster version of the old algorithms: a method for turning a question into a batch of AI research assistants.

## Where we plan to go

We have a clean, well-shaped data architecture with real potential. Agentic workflows now let us combine R with judgment calls — instead of matching every phrase to guess a gender answer, we ask an agent to judge it.

We can use that for classification, or run as a lab: me as PI, agents as research assistants. For "why do people drop out of courses," we send agents to read the messages, test hypotheses, and report back, rather than hunting for one perfect algorithm.

Next for Y2: engagement_schema — how contacts actually use courses, the lesson-plan builder, "solve a challenge," and the toolkit, with the same nuance onboarding needed (started vs. completed, repeated, genuinely given up vs. the data just ending). It's the same method pointed at the next question, which is the point of making it a standard.

One open choice: a tightly-controlled swarm (fast, needs a taxonomy already) or a small autonomous pilot to find the taxonomy first, then scale with the controlled version. This year's own prompt history (v0.1 to v1.2, each version driven by what a pilot found) argues for the combination, in that order.

**A gap worth naming, not smoothing over:** the verdict above says infrastructure-over-cadence wasn't fully justified. Engagement_schema is another infrastructure build, at real cost, against the same backlog problem. This document doesn't yet show why that's different from the pattern just called out — or admit it isn't, and say what changes as a result. Worth resolving before this goes to review.

One more honest dependency: this needs a PI's time — to design each taxonomy, and to review what agents find, safeguarding included. Agentic data science cuts the hand-coding, not the need for the person. Direct link to staffing, below.

## Lines of work

### 1. Method upgrades

Make the onboarding_schema pattern the default for any new schema, not a one-off: episode model, ledger, stratified sampling, versioned prompts, dated bug tracking. Engagement_schema is next.

**Pros:** proven, not theoretical — hundreds of episodes processed, and it already caught and fixed its own bug mid-run. Turns data-quality issues into a dated tracker instead of anecdote.

**Challenges:** not cheap — one ~300-item batch this year used a large share of a session's compute against a backlog in the thousands. Still needs a person to design each taxonomy before agents can run.

### 2. Cadence

A clear rhythm we can hold, each output tied to a decision. The published cadence names what we stop producing — a commitment, not an intention.

**Pros:** the one line that directly answers Y1's failure — undeclared overcommitment. A stop-list is externally checkable; "we'll try harder" isn't.

**Challenges:** writing a stop-list is easy; holding it means declining a country lead's request in practice. Risks becoming another unread artifact, like personas v2, without a standing review moment.

### 3. Divulgation

More of the year goes into making the work understood outside the data team. If reading a number needs one of us on the call, it isn't finished.

**Pros:** resets "done" from produced to understood — the actual point of a learning agenda. Cuts the bus-factor risk of numbers only we can interpret.

**Challenges:** time-competitive with production, and Y1 shows which side wins by default. No standard yet for what "understood" means in practice.

#### 3a. Briefing Notes

Consistent cadence, with the behavioural-insight component included.

**Pros:** pairs a cadence with a named UX role, turning the principle into one concrete deliverable.

**Challenges:** depends on a person not yet onboarded, at ~20%, unconfirmed. This is the exact commitment Y1 already made and couldn't hold.

#### 3b. Distilled Drops

Goes through the behavioural insights specialist, comes out as a recommendation addressed to Implementation or Product, with the decision it informs named on it.

**Pros:** naming the decision is the fix for the personas failure — a drop with no named decision has visibly failed, not quietly sat unused.

**Challenges:** same staffing dependency as Briefing Notes. No stated loop confirming whether the named decision actually got made.

### 4. User Personas as a tool

v2 is a document we cite. v3 has to be something the team decides with — who never activates (registers, never sends a first real message), who drifts (uses it a while, then stops without leaving) — usable by someone outside the analysis. *(F: glossed "activates"/"drifts" — same undefined-shorthand problem as "engagement" elsewhere.)*

**Pros:** correctly diagnoses the failure as a document problem, not a content problem. Builds on the validated two-cluster segmentation model.

**Challenges:** "usable by someone outside the analysis" means becoming a dashboard segment or decision rule — a build task, competing with Tooling for the same engineering time.

### 5. Cross-collaboration with research

A standing line through the year, not a hand-off at the end.

**Pros:** answers a real gap — 79 of 101 corpus analyses in the qual/quant synthesis couldn't be reproduced against their own data. *(F: replaced "reproducibility and sequencing issues" with the actual fraction.)*

**Challenges:** the vaguest line here — no cadence, owner, or artifact named yet. Risks being the least resourced simply for being the least concrete.

### 6. Tooling, automation and visualisation

Outward: surfaces teams can use without us — dashboard v3, a country-facing view with readable denominators, saved views for monthly questions, definitions visible where the number lives. Test: a country lead answers their own question at eleven at night, no call.

Inward: stop assembling by hand. Automate the recurring pulls, turn a question answered once into a reusable query, run raw-to-usable on a schedule with checks, template the recurring outputs. Alerts replace looking.

**Pros:** the "eleven at night" test is genuinely checkable, unlike most aspirations here. The inward agenda targets the actual root cause — hand-building infrastructure instead of holding cadence.

**Challenges:** the most engineering-heavy line, and the most likely to repeat the Y1 pattern on its own. Dashboard v3 also depends on unresolved measurement questions, not just an engineering lift — plainly: **we don't currently know what share of teachers who start a course finish one, and haven't been able to say so reliably for months.** *(F: replaced "outcome proxies that were cut" with the actual unknown.)*

### 7. Agentic data science as standard

Document the PI/research-assistant model already running: ledger-based batching, stratified sampling, versioned prompts with a changelog, dated bug classification. Open question: default to a tightly-controlled swarm, or pilot first to find the taxonomy, then scale — the second, based on this year's own prompt history.

**Pros:** not a proposal — documentation of something already working at real volume, with demonstrated self-correction.

**Challenges:** cost scales with population size, and still needs a PI — reviewing output, safeguarding included, isn't optional. Staffing question, not just a tooling one.

## A decision this strategy has to make

**Are we staffing this at 50%?** Nine-plus lines of work, several depending on an unconfirmed second person at ~20%, assume a capacity level this document doesn't state. The Cadence line's own logic — name what we stop — has to apply to this list too: at a given FTE, what gets less attention so the rest can hold rhythm? The September ToR's three resourcing scenarios are the natural anchor; this draft doesn't say which one it assumes.

## Open questions carried into review

- Whether engagement_schema is actually different from the Y1 trade-off just called unjustified, or whether we're making the same call and should say so.
- The staffing/FTE assumption behind the whole plan.
- Relative weighting across the lines of work — currently flat, with nothing cut to make room.
- Whether Cross-collaboration with research gets a cadence and owner before review.
