# Qual/quant synthesis — methodology

*Drafted 2026-09-03. Plan of record for the aprendIA qualitative/quantitative synthesis. Status: **agreed, not started.** Follows the structure of `ai_led_analysis/event_schema/event_schema_validation_plan.md` — a method doc, a tracker written before testing, and a results log appended after.*

---

## 1. Purpose

Establish, claim by claim, what the qualitative research and the behavioural data each support, where they agree, where they diverge, and where neither can answer. The output is a durable register of tested claims plus a briefing note written on top of it.

The register is the asset. The briefing note is what gets read.

## 2. Framing

This is mutual triangulation, not an audit of the qualitative work. Both evidence bodies have known weaknesses and the method treats them symmetrically. The qualitative research reaches motivations, meanings and mechanisms that message logs cannot see. The behavioural data reaches the silent majority that interviews cannot reach. Neither is ground truth for the other.

Operationally this means every row of the register carries limitation fields for both sides. A row can record that a qualitative claim is scope-limited by its sample *and* that the quantitative test bearing on it is compromised by a known instrument defect. Where that is the case, the honest verdict is usually that the evidence is inconclusive, not that one side is wrong.

## 3. Scope

**Country: Nigeria only.** The qualitative research covers Borno, Yobe and Adamawa. The event schema — the richest quantitative instrument — exists only at `data/nigeria/event_schema.csv`, and there is no clustering step for Ecuador or Niger. Extending the synthesis to other countries would test Nigerian claims against a thinner instrument for no analytical gain.

**Claims in scope:** all sub-claims extracted from the Airbel/BIT qualitative deck. Implementation research claims are added in a second pass (see §4).

**Persona development — brought INTO scope 2026-09-03 (Philip), as a triage output.** Originally excluded as a downstream consumer. Reinstated because new personas beyond power/occasional would be a substantial win, and because §8a turns out to produce them as a by-product.

**Not by re-clustering.** That route is closed for now: cluster labels move across re-fits (QF-016, pilot power share 36% → 47.9% on an unchanged population), briefing #3's 35-feature recipe is lost, and the GMM fit is unreconstructable (QF-049). Building a new typology on an unstable classifier would repeat the error the register just documented. `docs/cluster_persistence_design.md` is the prerequisite, and it is not implemented.

**The route that is open: §8a's share attribution.** Step 3 asks what proportion of observed drop-off carries each mechanism's behavioural signature. **A named mechanism, a distinctive signature, and a population share is a persona** — behaviourally defined, qualitatively grounded, and testable, which is more than the k=2 labels currently offer. The six drop-off mechanisms and seven engagement insights are proto-personas already; the work is establishing which have a behavioural signature and how large each is.

**Existing candidates to test rather than invent.** `analysis/personas/persona_update_2026-07.md` names a "Q&A-only teacher" — roughly 936 teachers using aprendIA purely as a reference tool, never a funnel failure. Today's register bears on it directly: QF-059 (only 12.1% of module-starters asked a question first) and QF-005 (ad-hoc use rising 29% → 45% as course-taking falls 69% → 46%). The persona-mapping pilot also found that **none of its five contacts mapped cleanly onto a single one of Vaidehi's six buckets**, and two fitted better outside her typology entirely — which is itself evidence the six are not a complete segmentation.

**Honest limit on coverage.** Several mechanisms have no sound signature test — data-cost-constrained has none at all, since QF-027 is unreconstructable. So the persona set this produces will be partial by construction, and must say which mechanisms it could not reach rather than presenting a tidy complete typology.

**Still out of scope:** reconciling the new segments with the existing k=2 labels. That waits on cluster persistence.

## 4. Evidence bodies

Four, not two. Each has a distinct reach and a distinct failure mode.

| Body | Source | Reaches | Principal limitation |
|---|---|---|---|
| Qualitative research | `research/aprendia_qualitative_findings_2026-08.md` (transcription of the Airbel/BIT deck, Vaidehi Uberoi, Aug 2026) | Motivation, meaning, mechanism, felt experience | Sample is 32 interviews, 8 FGDs, 15 KIIs among teachers **experienced with aprendIA** — survivorship. Cannot speak for those who left. |
| Implementation research | `analysis/implementation_research/` — learning agenda (24 Aug) plus two report drafts (24 Aug, 3 Sep) | Programme-level implementation findings | Three documents, provenance and currency not yet established. Draft 2 is newer and larger but may not supersede draft 1. |
| Fellow's message analysis | `analysis/2026.01.07 Dr Chris Yaw aprendIA literacy and numeracy report and findings.docx` | Close reading of literacy and numeracy message content | Covers 21 Aug – 4 Sep 2025 only — a two-week window at pilot start, on the earliest bot generation. Narrowest currency of any source. |
| Survey findings (secondary) | `analysis/Commissioner report.docx` | Self-report findings at scale, as reported | Government-facing advocacy document to the Adamawa State Commissioner. Framing likely favourable. Figures are Week 17 / Dec 2025. Raw survey data not consulted in this pass (§17). |
| Behavioural data | `data/nigeria/` — `event_schema.csv`, `session_data.csv`, `clean_message_data.csv`, `contacts_data.csv`, classification cache | What users actually did, including the silent majority | Documented instrument defects (see §9). Cannot see motivation or meaning. |

Survey evidence enters this pass **through the Commissioner report only**, not from the raw response files. This limits what can be claimed from it: the report states findings, but its sampling, item wording and non-response are not visible, and its purpose is advocacy. Survey-derived claims therefore carry a standing `quant_limitation` noting they are secondary and unaudited. Opening the raw baseline and endline files is deferred, not ruled out (§17).

The Commissioner report also presents a direct opportunity. It states specific public figures — 642 unique teachers, over 124,000 messages, more than 10,000 sessions, usage peaks at 10–11am and 7–8pm. Re-deriving those from current data is both a check on a document already in circulation and a calibration of the behavioural instrument against a known reference point.

**Framework documents, not evidence.** `analysis/implementation_research/2026 Implementation Research Learning Agenda.docx` and `analysis/GRIP Research & Learning Agenda_Draft 2.docx` set research priorities rather than reporting findings. GRIP is the multi-country parent framework covering Bangladesh, DRC and Nigeria. Neither yields claims for the register. Both are used for keying claims to existing research priorities alongside `research/aprendIA_research_questions.md`.

**Sequencing.** Extract and test the qualitative deck's claims first — 13 insights with discrete, well-formed sub-claims and quotes attached. Add the fellow's report and the implementation research second, after establishing which implementation report draft is current. Survey findings are matched to claims as they arise, not extracted as a separate claim set.

## 5. Claim extraction

**Granularity: sub-claim, not insight.** Each of the 13 insights bundles three to five sub-claims, and these routinely differ in testability within a single insight. Insight 1 mixes a behavioural claim about lesson planning as a recurring trigger (testable against session data) with a motivational claim about immediate relief outweighing longer-term professional development (testable only through an observable implication). A single verdict per insight would average across that difference. Expected yield is roughly 40 to 50 claims.

**Identifiers.** `QC-nnn`, assigned in source order and never reused. Each claim records its source location precisely — insight number, sub-bullet position, and slide or page — so it can be walked back to the original.

**Faithfulness.** Claims are extracted as stated, not as improved. Where a claim is ambiguous, the ambiguity is recorded in the row rather than resolved by interpretation, because resolving it silently would mean testing a claim the researchers did not make.

## 6. Pre-registration protocol

The tracker is written and saved before any analysis runs. This is the guard against fitting the test to the desired answer, and it matters more here than in a literature review because original analysis makes it trivial to run several variations and report the most flattering.

For each claim, the tracker records — before querying — the predicted observable, the test specification, what result would count as support, what result would count as refutation, and what pattern would indicate the claim is untestable with available data.

Results are appended to a separate file after running. The file boundary is the mechanism: a result cannot be written into a field that was supposed to be filled beforehand.

Where a first test returns ambiguously, any follow-up is logged as a second, separately identified test against the same claim. Tests are never replaced or overwritten. A claim resolved on its third test is visibly a claim resolved on its third test.

## 6a. Findings-first protocol

The principal guard against fitting analysis to claims is ordering: quantitative findings are generated **before** any claim is matched to them, and independently of the claim set.

**Step one — refresh.** Every existing quantitative analysis in the corpus is re-run against current data and its finding restated with current numbers. The corpus is stale by between two and eleven months: briefing notes run to July 2026, the Commissioner report cites December 2025 figures, and `data/nigeria/` was refreshed 31 August 2026. Refreshing therefore serves two purposes at once — it produces findings blind to the claims they will later be matched against, and it corrects staleness that would otherwise be inherited into every verdict.

Sources for the refresh: the eight data notes and four briefing notes in `data_products/`, the generation scripts at `analysis/briefing_notes/briefing_note_1.R` and `_2.R` and `outputs/brief_03_charts.R`, the event-schema check scripts at `ai_led_analysis/event_schema/checks/`, and the dashboard aggregates. Where an analysis exists only as prose with no surviving script, it is reconstructed and the reconstruction noted as such.

**Step one-b — pending registry questions.** Alongside the refresh, open quantitative questions from `research/aprendIA_research_questions.md` are answered and their findings added to the same register. These are the strongest evidence the method can produce: written before the qualitative research landed, motivated by product need rather than by any claim, and therefore blind to the claims they will later be matched against in a way that a purpose-built test can never be.

Selection is by **feasibility and registry priority only, never by expected bearing on the claim set.** Choosing which pending questions to run on the basis of which claims they would help settle would reintroduce exactly the risk this section exists to prevent. The screen is mechanical:

- routes to Data or Event schema alone — no outreach component;
- not gated on a product or definitional decision (this excludes Q-002, where the disengagement metric is unsettled);
- not blocked on another unresolved question (this excludes Q-004, which waits on Q-001);
- answerable from data currently on disk.

**Screen result, 2026-09-03: 23 in, 47 out**, from **70** open questions — not the 47 originally assumed here, which undercounted by missing Themes 8–10 added in the August restructure. The estimate of 20–25 survivors held despite the wrong denominator. Exclusions ran: routing (needs outreach) 30, data unavailable 11, blocked on another question 5, gated on a product decision 1. The registry's open backlog is disproportionately made of questions needing teachers asked rather than data queried. Full list with reasons in `manifest.md` §B. If the surviving set exceeds what can be run, it is worked in registry priority order and the cut-off is declared in the register — never truncated silently.

This step also discharges registry backlog that has value independent of the synthesis, and feeds the next Confluence mirror sync.

**Step two — register.** Refreshed findings and pending-question findings are written to `findings_register.md` with stable identifiers (`QF-nnn`), each carrying the finding statement, the current number, the prior number where one existed, its origin (`refresh` or `registry`, with the Q-ID where applicable), provenance, and the script that produces it. This register is complete before claim matching begins.

Both sources sit in one register deliberately. Once a finding is stated, its evidentiary weight comes from having preceded the match, not from which stream produced it.

**Step three — match.** Claims are matched to finding IDs. Crucially, "no finding bears on this claim" is a recorded outcome, not a prompt to go looking. Matching is recorded in the claim tracker as a list of `QF` references.

**Step four — bespoke tests, quarantined.** Only claims left unmatched at step three authorise a new, purpose-built test. These carry a distinct evidentiary class in the register, and the summary reports the split — how many verdicts rest on refreshed findings versus purpose-built tests — so a reader can weigh or discount the latter. Bespoke tests follow the stricter protocol in §6: specification committed before running, one test per claim, and any second test recorded separately with its justification.

**What this does not solve.** Refreshing inherited analyses reproduces the question selection those analyses were built around — largely retention, funnels and session behaviour. Adding the pending registry questions widens that selection considerably but does not make it neutral: the registry is still a record of what the product team thought to ask. The qualitative claims are substantially about motivation and experience, so a fraction will fall outside the register by construction. The protocol quarantines and counts that fraction rather than eliminating it.

Nor is blinding complete in the strict sense: the qualitative transcription and the existing synthesis draft have already been read, so the claim set is not being approached cold. The ordering discipline still constrains what can be done with the data, but it should not be described as blinding.

**Ordering note.** Claim extraction (§5) and the findings refresh are independent and may run in either order or in parallel, provided both complete before matching begins. Neither may be revised after matching starts without the revision being recorded.

**Session separation.** Building the findings register and extracting the claim set must happen in **separate working sessions**. Held in one context, the independence is nominal rather than real — findings would be selected and framed with the claims in view. The manifest committed at the end of phase 1 (§18) is the second guard: it converts phase 2 from a selection task into an execution task, which is what makes the separation robust to the fact that no reader of this project is genuinely blind by the time work starts.

## 7. Test design

Each test is a runnable analysis producing a reproducible artefact, not a citation to an existing conclusion.

Where an existing briefing note or data note already answers a claim directly, the row cites it and no new analysis is run. Where it does not — which will be the majority — a test script is written to `tests/`, run, and its output saved alongside. The row references the script path and the specific output, so any verdict can be re-derived by rerunning one file.

A test specification states the dataset, the filter, the unit of analysis, the computation, and the output form. Unit of analysis needs stating explicitly because the qualitative claims are about teachers while much of the behavioural data is at session, message or event grain, and the crosswalk between them is where errors enter.

Before writing test specs against any dataset, run `glimpse()` and confirm actual column names and types, per the project convention. Do not assume schema.

**Multiple comparisons.** Most tests are descriptive rather than inferential, which limits the concern. Where a test makes a comparative or significance claim, the row flags it, and the count of inferential tests run is reported in the register's summary so readers can weigh the results accordingly.

## 8. Verdict taxonomy

Five labels, one per claim. The fixed set is what makes the register countable and comparable.

| Verdict | Meaning |
|---|---|
| `supported` | The claim predicted something observable and the data shows it. |
| `refuted` | The prediction was clear and the data contradicts it. |
| `partial` | Supported in part, or supported only via an observable implication rather than the mechanism itself. The scope limit is named in the row. |
| `untestable` | No available data can bear on the claim. Not a mark against the claim — a statement about instrument reach. |
| `both_true` | Qualitative and quantitative findings appear to conflict but are measuring different constructs or different populations. Both stand. |

Worked examples, drawn from the deck:

*Insight 1 — lesson planning is a recurring trigger for use.* Directly testable. Do lesson-planning sessions recur for the same teacher over time? Session classification answers it. Resolves to `supported` or `refuted`.

*Insight 1 — motivation is rooted in immediate relief rather than the promise of longer-term development.* Motivation is not observable in message logs. The observable implication is that ad hoc chat should outcompete structured course engagement. If the implication holds, the verdict is `partial`, with the row stating that the implication was tested and the mechanism was not.

*Insight 2 — aprendIA offers a private, judgment-free space for questions teachers would not ask a colleague.* Felt judgment cannot be observed in logs. Verdict `untestable`. The row records that the claim rests on qualitative evidence alone, which is information the product team needs when weighting it.

*A prevalence conflict.* Suppose the qualitative research reports heavy reliance and substantial time savings while the behavioural data shows low median sessions per user and high churn. Coding this `refuted` would be wrong. The interviewees were selected as experienced users, so they are the survivors, and among survivors the tool may genuinely deliver what they describe. The apparent contradiction is a sampling-frame artefact. Verdict `both_true`, with the mechanism of the divergence stated.

The `both_true` category exists because without it, the register would systematically mark the qualitative research wrong in precisely the places where it is sound and the samples simply differ.

## 8a. Testing mechanism claims

*Added 2026-09-03, **after** claim extraction (phase 3) and **after** the phase 2 manifest was committed. Recorded as such so the ordering is auditable. It is a general procedure for a whole claim type, fixed before any test runs, not a test tailored to a particular claim — but the reader should judge that, so the sequence is stated rather than buried.*

Claim extraction returned **40 mechanism claims of 60**. Treating all 40 as `untestable` would be accurate under a narrow reading and useless in practice. A mechanism claim smuggles in a factual presupposition, and the presupposition is ours to check. Three steps, in order.

**Step 1 — the explanandum check.** Does the phenomenon the mechanism explains actually occur, and at what magnitude? This is fully testable and requires no access to anyone's internal state. If the deck says teachers return because lesson planning is a recurring trigger, and the data shows they do not return, the mechanism is explaining a non-event and the row resolves `refuted` on the presupposition. Run this first on every mechanism claim; it is cheap and sometimes decisive.

**Step 2 — the signature test.** Does the mechanism imply an observable pattern that rival mechanisms do not? Where it does, test it; the verdict is `partial`, with the row stating that the implication was tested and the mechanism was not.

The six drop-off mechanisms (Part 2) are the strongest case in the deck, because they are explicitly competing explanations of one phenomenon and leave different traces:

| Mechanism | Predicted behavioural signature |
|---|---|
| Never-onboarded | Near-zero activity from the outset; adoption threshold never crossed |
| Data-cost-constrained | Sessions truncating mid-flow; drop-off tracking data-purchase cycles |
| Routine-anchored | Drop-off clustering at term breaks and exam periods; resumption at term start |
| Effort-averse | Abandonment at the point of first effort, before any benefit is experienced |
| Programme-compliance-framed | Disengagement following cessation of reminders or SSO contact |
| Confidence-graduated | Declining frequency **without** declining success — shorter sessions, not more failed ones |

**Step 3 — share attribution.** Where several mechanisms compete over one phenomenon, report what proportion of observed cases carries each signature, and how much carries none. The unexplained share is a finding in its own right and must be reported, not absorbed.

### Limits, to be stated in the briefing note rather than left for a reader to infer

**Equifinality.** Several mechanisms can produce the same signature. Drop-off at a term break is consistent with routine-anchoring *and* with compliance-framing, if SSO prompting also pauses at term break. A matching signature yields "consistent with", never "caused by". Where signatures are not separable, say so and do not pick.

**Absence refutes more strongly than presence confirms.** If no drop-off clusters at term boundaries, routine-anchoring is refuted for this population — a clean result. If it does cluster, one candidate among several has been corroborated. This asymmetry should be stated explicitly.

**Population-level only.** We can report what share of drop-off looks routine-anchored. We cannot say why any individual teacher left. No row may be written as though we can.

**Not all 40 are rescued.** Claims asserting a purely internal state with no distinctive trace — Insight 2's private, judgment-free space is the clearest — have no explanandum we can observe and no separable signature. Those remain `untestable`, and that remains a statement about instrument reach, not about the claim.

### Where these tests sit in the evidentiary hierarchy

Signature tests are derived from claims, so most are **bespoke tests** under §6a step 4 and carry that lower evidentiary class, counted separately in the register summary.

Some, however, were already independently motivated and sit in the phase 2 manifest, selected blind: Q-044 (how usage tracks the school calendar) *is* the routine-anchoring signature test, and Q-012 (whether the Week 16–17 decline was structural or seasonal) bears on it directly. Where a signature test is answerable from a blind finding, the row cites the `QF` id and keeps the higher evidentiary class. Where it needs a purpose-built test, it is flagged as bespoke. The register must distinguish the two, because that distinction is the whole basis on which a sceptical reader is invited to weigh the result.

### Triangulating the drop-off six — two readings, not three

The implementation research surveyed the same mechanisms: **60%** ran out of mobile data, **51%** poor connectivity, **36%** electricity, **13%** lack of time, **44.9%** frequent technical difficulty.

An earlier version of this section called that a three-way triangulation — qual says the mechanism exists, survey says how many report it, behavioural data says how many show its signature. **That was wrong, and the correction matters.**

Vaidehi Uberoi confirmed on 2026-09-03 that the BIT deck and the implementation report's qualitative component are **the same dataset**. And the report states that its research cohort supplies the survey, the classroom observations *and* the qualitative data. So the qualitative and survey readings are **the same people, through different instruments** — not two independent sources. Sample-selection effects and respondent-level biases are shared and do not cancel.

There are therefore **two readings, not three**: a self-report reading from one narrow cohort, and a behavioural reading from the whole population. The behavioural data is the only independent source in the entire evidence base.

The cohort is narrow in a specific and consequential direction: teachers *experienced with aprendIA* (BIT sampling), of whom nearly 80% had already used phones for professional learning and ~90% were confident with digital tools (report §Participants). Roughly 341 people, against behavioural data covering some 6,000.

**Practical consequence for the register.** Divergence between the self-report side and the behavioural side is the **expected** case, not an anomaly — the two describe different populations. It should usually resolve `both_true` with the population difference named, not `refuted`. A row citing both the BIT deck and the report's qualitative section as support is double-counting and must be corrected.

## 9. Confidence and limitation flags

Alongside the verdict, each row carries a confidence level (`high` / `medium` / `low`) and two limitation fields.

`qual_limitation` records where the claim's own evidential basis is narrow — survivorship, small sub-sample, single state, reliance on a single respondent type.

`quant_limitation` records where the test's instrument is known to be shaky. The standing list to check against, with defect IDs from `ai_led_analysis/event_schema/event_schema_validation_results.md` (2026-09-03 entry) where one exists:

- **QI-2 / quiz construct invalidity.** The `ever_completed_quiz` flag conflates in-course quiz completion with any quiz-shaped exchange, including teachers self-marking pasted-in external exam questions. The three-way enum has no bucket for teacher-supplied assessment content, so it distributes such cases by an irrelevant feature. Evidenced twice in the persona pilot and twice again in the 2026-09-03 resolution batch.
- **OB-1 / materials tier under-count.** "Some" is the bot's button label for `some_teaching_aids` but the prompt doc treats it as an ambiguous fragment and nulls it. 103 identical inputs split 64 resolved / 39 null — the only inconsistent hash of 355 in the cache. Materials tier is a segmentation variable, so any disaggregation by it is affected.
- **OB-2 / inflated onboarding counts.** 303 rows (1.1% of the schema) carry an event type and a contact but no session, message or value. Onboarding event counts and any completion rate computed from them are over-stated by roughly a percent.
- **RM-1 / `started_with_reminder` over-captures.** Of 6,951 reminder-flagged sessions in `session_data.csv`, the 1,023 sent outside the daily 15:00 campaign show a 92–96% response rate — these are bot messages inside live conversations, not dormancy reminders. Pooling them roughly doubles apparent reminder performance. Distorted Q-022, Q-023 and Q-024 before it was caught. Found 2026-09-03 (phase 2, `findings/registry_now.md`).
  **That correction was itself wrong, and is withdrawn** (2026-09-03, `refresh/reminder_recompute.R`). It claimed the 15:00 campaign carries "*aprendIA* has been updated" rather than "Hi again!". **This was a timezone error.** `session_start` in `session_data.csv` is UTC; `hour_num` in the message data is Lagos (UTC+1) — verified at offset exactly 1 across all 56,950 sessions. Two different campaigns are both called "15:00": **15:00 Lagos** carries "Hi again!" (5,886 of 5,947 sends); **15:00 UTC**, which is 16:00 Lagos, carries "*aprendIA* has been updated" (1,633 sends). The data-note batch computed its hour from `session_start` (UTC); the registry batch used `hour_num` (Lagos) and was therefore **already on the right campaign**. Re-keying would have made things worse.
- **RM-2 / `started_with_reminder` is unusable for reminder analysis — the defect is larger than RM-1 stated.** `functions/session_classification.R:67` builds the flag as a regex over `all_messages` — the entire transcript, not the opening message — matching only pre-May-2026 copy (`hi again|ready to pick up where you left off|welcome back|i was having some technical issues`).
  - **Over-capture: 999 of 6,951 flagged sessions are not reminders.** 946 are *user-started* sessions where the bot said "welcome back" mid-exchange, so their 100% response rate is arithmetic, not performance; 53 are in-conversation technical apologies.
  - **Under-capture: 10,480 sends missed.** Nine bot-broadcast campaigns exist, totalling 16,432 sends. The flag catches 5,952 — every post-cutover nudge is invisible to it.
  - **Any figure built on this flag understates reminder volume by roughly two thirds and overstates response.** Identify broadcasts by opener text on `start_direction == "Outgoing"` instead. There is **no campaign identifier in the pipeline**; one carried through from Telerivet would settle campaign attribution properly and is worth requesting.
- **ST-1 / the session definition changed and most session-grain history is not comparable.** `config/nigeria_config.R` sets `session_timeout <- 5399.99` (90 minutes); the data notes were computed on a 10-minute boundary. Sessions to Week 13 are 7,027 now against 8,514 published — a 17.5% shortfall on a message corpus that reproduces to within **0.2%**. This single change accounts for five of thirteen failed or partial data-note reconstructions. Session-grain figures should be **re-baselined from the current definition, not compared with the notes.** Contact-grain and message-grain figures are unaffected and reproduce cleanly.
- **CH-2 / the `churned` flag censors permanent leavers.** It fires only where a 14-day gap is *followed by a return*, so teachers who left and never came back are not counted as churned. **Any survival or retention figure built on it flatters retention**, and a Kaplan–Meier fit on it produces zero events before day 21. Found 2026-09-03 (`findings/refresh_data_notes.md`).
- **CF-1 / the per-course funnel returns a fifth course** — "Active/inclusive", 0 starters, 19 quiz interactions. `course_funnel.R` standalone and `06_check_output.R` disagree on how many courses exist. No per-course figure is safe until this is settled.
- **CS-1 / `course_selected` and `which_course` disagree irreconcilably.** 1,036 of 1,085 explicit selections read as Reading, while 68.2% of course-context sessions read as Classroom. One field does not mean what its name says. **Any course-choice figure is unsafe until this is resolved**, and it is not the same defect as CF-1 — CF-1 is a funnel-construction problem, this is a field-semantics problem. Found 2026-09-03 (phase 2, `findings/refresh_drops.md`, DR-07).
- **Pooled course-funnel figures mix populations with very different behaviour.** The mod1→mod2 collapse reproduces exactly when pooled, but Pilot teachers convert at 26–38% against the pooled 9–16%. Any claim that a funnel drop is "universal" needs checking against the cohort split before it is made.
- **SI-1 / `session_id` is NOT globally unique.** It is a **per-contact index** — 279 distinct values across 56,950 sessions. **Every join must use `contact_id + session_id`.** A join on `session_id` alone silently produces a many-to-many explosion. Found 2026-09-03 (phase 6). Any prior analysis joining on `session_id` alone is suspect and should be checked.
- **SC-1 / the session classifier leaves 79.4% of sessions with a blank `subtype`.** Any analysis filtering on subtype is working from a fifth of the corpus, and the missingness has not been characterised. Found 2026-09-03 (phase 6, QC-026).
- **CS-1 extension / `select_course` cannot supply a menu-exposure base.** `functions/data_cleaning.R` builds it as `str_starts(message, "Course Selection")` with **no direction filter**, and the phrase is the teacher's own button-press echo — it fires 1,061 times Incoming against 5 Outgoing. It marks *selection*, never *exposure*. Use `given_options` for exposure, noting that flag's own limitation (it marks a general offer point, not the course menu).
- **Detector-classifier temporal mismatch.** Three of the four toolkit/wellbeing/energizer delivery detectors first fire in May 2026, while 79.3% of classified problem-bringing sessions predate 1 May. **Instruments that barely overlap in time cannot be cross-tabulated**, and doing so produces a rate that looks meaningful and is not. This sank QC-026.
- **Event-schema recall is unconfirmed**, and at least one active contact carries zero event rows (persona pilot, story 5). Untested until the phase 0 diagnosis.
- **Gender is missing for 44.5% of contacts, and the missingness is not random** — reporting runs from 93.2% among Pilot power users to 49.2% among Scale-up occasional users, and non-reporters convert at 6.5% of starters to quiz against 15–18% for those who report. Any gender-disaggregated figure describes the reporting subset, which is the engaged subset. Stated verdicts on equity should be withheld on this basis, not qualified.
- **The bot cutover around May 2026** splits the behavioural series, so respondents interviewed in August may be describing a different product.
- **Course starts are recorded without completions**, and session boundary definitions are a modelling choice.
- **No geographic identifier exists in the behavioural data** — no school, LGA, ward or state field (manifest §D, 2026-09-03). The qualitative research is stratified across Borno, Adamawa and Yobe and reports findings by state. **We cannot cut the behavioural data the same way.** Any claim whose content is geographically specific is therefore unmatchable on this axis, and cannot be verified or refuted by state. This is a structural limit on the synthesis, not a gap to be filled during it.
- **No language field exists in the pipeline**, despite the bot operating in more than one language. The CommCare registration export carries one but cannot currently be joined.
- **No phone-to-`contact_id` bridge is available**, which blocks six registry questions and the whole of Theme 3. Building it is a one-off script and is the single highest-value unblocking action identified.

Verified sound as of the 2026-09-03 build, and therefore *not* limitations: backfilled course tags on completions now agree with message topic 196/196 (100%, up from 91.6% in July, after BF-2). Sources for these are `data_products/00_data_hub.md` (known quirks), `research/aprendia_codebook_v1.md`, and `ai_led_analysis/event_schema/event_schema_lessons.md`.

A row where both limitation fields are populated should not carry `high` confidence.

## 10. Multi-rater verdict assignment

Verdicts are assigned independently by three raters working from the same claim set, the same test specifications and the same outputs. Raters do not see each other's assignments.

Disagreement is the signal, not noise to be smoothed. Where all three agree, the verdict stands. Where two agree and one dissents, the majority verdict stands and the dissent is recorded in the row. Where three raters split across three labels, the row escalates for human adjudication rather than resolving by any automatic rule.

Agreement is reported two ways: raw agreement rate, and Fleiss' kappa across the five categories. This gives the register a stated reliability figure rather than an implied one, and it improves on the current standard in `event_schema_validation_results.md`, which logs its measurements as first-pass and single-rater.

Rater diversity is structured, not random. Random variation between raters is noise. Where a challenge pass is wanted on the finished draft, it uses distinct analytical lenses — the existing critic agents cover local grounding, data-quality scepticism, and causal-chain scrutiny respectively.

## 11. Provenance

Provenance is per-row, not a parallel document, so it cannot drift out of sync with the register.

Every row cites its qualitative source precisely — insight number, sub-bullet, slide or page — and its quantitative source precisely — script path and output file, or the existing briefing note and date where one is cited instead. Anyone challenging a verdict can walk straight back to both originals and rerun the analysis.

`docs/aprendia_source_map.md` is the standing index of what exists and where, across both the repo and the Dropbox deliverables folder. It is the entry point for locating sources, not a substitute for per-row citation.

## 12. Outputs

**The register** — living, in this folder, version-controlled. One row per claim with verdict, confidence, both limitation fields, rater agreement, and provenance.

**Briefing note #5** — written on top of the finished register, following `process/how_to_write_a_briefing_note.md`, promoted to the Dropbox data-products folder when finished. Draft currently at `analysis/briefing_notes/briefing_note_5_qual_quant_synthesis_DRAFT.md`.

**The provenance structure** — realised as the citation fields within the register plus the `tests/` script and output directory, per §11.

Claims are keyed to Q-IDs in `research/aprendIA_research_questions.md` where a corresponding question exists, so the register feeds the existing registry rather than establishing a competing taxonomy. The same applies to the 12 learning-agenda categories used in `analysis/aprendia_learning_agenda_synthesis_2026-08.md`.

## 12a. The deliverable is a triage, not a verdict table

*Added 2026-09-03 (Philip). This supersedes the vaguer "draft briefing note #5 from the finished register" in §18 phase 9, and it changes what phases 4–7 are for.*

**The synthesis says: taken together, the numbers and the qualitative research give us X insights ready to act on, Y worth testing, and a short account of what we are setting aside.** It is a decision document for a UX designer and a product manager. It is not an audit, and it is not a verdict table.

The verdicts from §8 remain necessary — they are the **evidence layer**. But they do not determine the output. A `supported` verdict is not automatically actionable, and an `untestable` claim may still be worth acting on if the qualitative evidence is strong and the cost of being wrong is low.

### The extra test: actionability requires a lever

A finding reaches the act bucket only if **the evidence holds *and* there is something the team can change.** A well-supported claim with no product lever is interesting and useless. This is a separate judgement from the verdict, and it is the one that makes the document usable rather than merely correct.

### Four buckets

**1. Act.** Evidence holds, there is a lever, and the direction is clear enough to move on now. Each entry states the insight, the number behind it, the lever, and the limitation in the same breath. *Includes stopping things* — "there is no optimal reminder gap, at p=0.80, so stop tuning it" is an action.

**2. Test.** Plausible, consequential, and we know how we would find out. Each entry states the hypothesis, why it matters, and the test design in one or two sentences. The reminder-copy effect (8.3 points against timing's 2.0, but confounded) is the model case — it names an experiment, not a result.

**3. Blocked — kept to one line each.** Claims we could not test because an instrument is broken, not because the claim is weak. **This bucket exists so the distinction survives**: "we tested it and found nothing" and "we could not test it" are different statements and collapsing them wastes the whole method. One line per item, pointing at the evidence-base note for detail. The clearest case is the data-cost-constrained drop-off mechanism — 60% of surveyed teachers cite running out of mobile data, and the only register row measuring session truncation (QF-027) is not reconstructable.

**4. Discard — brief.** Tested, nothing behind it, or untestable and not worth pursuing. Named so a reader knows it was considered, without dwelling.

### What does not go in this document

Instrument defects, reproducibility failures, and the state of the historical corpus go in a **separate, shorter note** for Philip and Sheila. Today's work generated a great deal of that material — eight logged defects, 79 of 101 analyses without a surviving script, two published findings withdrawn — and folding it into the synthesis would bury it *and* make the synthesis unreadable for its actual audience.

Two documents, two audiences. The synthesis answers "what should we do about teachers"; the evidence-base note answers "what can we currently trust, and what needs fixing".

### Consequence for phases 4–7

Matching, bespoke testing and multi-rater verdicts remain as specified. They are now explicitly **instrumental** — they establish which claims survive contact with the data, which is the input to triage. Nobody should mistake the verdict table for the product.

Phase 9 becomes: triage the verdicted claims into the four buckets, then write the note from the triage.

## 13. Folder structure

```
ai_led_analysis/qual_quant_synthesis/
  methodology.md          this document
  findings_register.md    refreshed quant findings (QF-nnn); complete BEFORE matching
  claim_tracker.md        one row per claim (QC-nnn); written BEFORE testing
  claim_results.md        verdicts and evidence; appended AFTER testing
  refresh/                scripts re-running the existing analysis corpus
  tests/                  bespoke test scripts, plus saved outputs
```

`refresh/` and `tests/` are kept separate deliberately. The distinction between a refreshed pre-existing analysis and a purpose-built test is the evidentiary distinction the register reports on, and keeping it in the folder structure makes it hard to blur.

Located here rather than in `analysis/` because `analysis/` is gitignored and the register is a durable asset that needs version history. The work also fits this folder's remit — multi-rater LLM verdict assignment is an AI-led analysis subsystem.

## 14. Division of labour

Test scripts are written and run directly with `Rscript`, with review of scripts and outputs rather than execution. This departs from the standing division in which R steps are run in RStudio, and is proposed because 40 to 50 test specifications cannot practically be handed over one at a time. Assumption pending explicit confirmation — see §17.

## 15. PII handling

Message-level data contains teacher conversation text. Aggregate analysis is unrestricted. Message text may inform a verdict and may be quoted within the register, which stays in the repo.

Anything promoted to the briefing note or to the Dropbox deliverables folder paraphrases rather than quotes verbatim, unless specifically cleared. The external raw-data path remains out of bounds. Assumption pending explicit confirmation — see §17.

## 16. Risks to the method

**Fishing.** Original analysis makes it easy to find a test that fits. Principally mitigated by the findings-first ordering in §6a: findings generated before matching cannot have been tuned to the claim they end up serving. Residual risk concentrates in the bespoke tests authorised at step four, which is why those are counted and reported separately rather than blended into the register. A secondary residual risk is that a bespoke test specification is itself written after informal exploration of the data; where that happens it is recorded in the row.

**Claim extraction as interpretation.** Splitting insights into sub-claims is an analytical act, and a hostile reader could argue the split was chosen to make claims easier to refute. Mitigated by extracting faithfully (§5) and by keeping the original text quoted in each row.

**Instrument asymmetry.** The behavioural data is far more granular than the qualitative sample, which can make the quantitative side look more authoritative simply by having more decimal places. The limitation fields exist to counteract this and should be filled with the same rigour on both sides.

**Currency.** Fieldwork was August 2026 and the bot generation changed around May 2026. Some qualitative claims may describe a product that no longer exists. This needs pinning before any claim is treated as a description of the current product.

**Untestable is not failure.** If `untestable` rows are read as weak findings, the register will have made the qualitative research look thin when it is in fact reaching things the behavioural data cannot. The briefing note should state this explicitly rather than relying on the reader to infer it.

## 17. Assumptions

- Running test scripts directly via `Rscript` is acceptable, with review at the script and output level rather than execution (§14).
- The PII rule in §15 — quotation permitted in the repo register, paraphrase in promoted outputs — is acceptable as a standing rule applied without per-instance checking.
- Implementation research draft currency will be established before its claims enter the register; until then only the BIT deck's claims are extracted.
- Raw survey response files are **not** opened in this pass. Survey evidence enters only via the Commissioner report, and carries a standing limitation flag accordingly (§4). This is a deferral, and reopening it is the obvious first extension if survey-derived claims prove load-bearing.

## 18. Phases

0. **Event schema — refresh, diagnose, fix.** Prerequisite to everything else; the findings register cannot be built on an instrument that is both 19 days stale and known-defective.
   - *Refresh — **DONE 2026-09-03**.* Full 01→06 pass against the 31 Aug data. Build: 28,460 events / 4,454 contacts (from 28,114 / 4,400). All eight held fixes landed; BF-2 verified at 196/196 backfill topic agreement. Four new defects found and logged (OB-1, OB-2, QI-2, LC-1) in `event_schema_validation_results.md` — **logged, not fixed**. The diagnose and fix steps below remain outstanding.
   - *Refresh procedure, for the next pass.* Run the full `00_run_guide.md` pass (01→06) against current data. **Refresh precedes diagnosis** because the run guide's fix log records eight fixes — DD-1, QF-1, QI-1, BF-1, CH-1, CM-4, CM-3, BF-2 — as applied and verified in memory but not yet in a built pass. Diagnosing the 12 Aug build would produce a defect list partly obsolete before it was written. The next build is materially different, not merely newer.
   - *Operational notes.* Step 01 overwrites `event_schema_audit.csv` immediately, and stopping before 05 leaves the on-disk schema half-built — run 01→06 as one working session, pausing at 03/04 for the manual resolution. Back up the 12 Aug `event_schema.csv` and audit first: they are the reference for the validation tracker's counts, briefing #4, and the persona pilot's cross-checks. The LLM cache is content-addressed, so step 04 resolves only new candidates, not the 14,322 existing LLM-derived events.
   - *Then diagnose.* Extend the `analysis/personas/pilot_stories_2026-09.md` method — full conversation read against event record — to 20–30 contacts spanning the engagement distribution, **against the fresh build**. This is the recall check `event_schema_validation_plan.md` specifies and precision sampling cannot provide. Five contacts surfaced four defects; the scaled pass scopes what remains after the eight fixes land.
   - *Priority check.* Story #5 (zero event rows, including no onboarding, for a contact with four genuine sessions) is tested first. If it generalises, it is a recall fault affecting every event-schema denominator, not a single-detector gap.
   - *Then fix what survives.* The `ever_completed_quiz` flag is the leading candidate. Two of five pilot stories show it conflating in-course quiz completion with any quiz-shaped exchange, one traced to a teacher self-marking pasted-in JAMB exam questions. Note the fix log holds QCG-1/2 (quiz-versus-resource) deliberately, on the grounds that the LLM `interaction_type` job arbitrates once a pass runs — so the refresh may resolve part of this. It is unlikely to resolve the JAMB case, since self-marked exam questions are genuinely quiz-shaped and a quiz-versus-resource test will not separate them from in-course quizzes. This is construct invalidity, distinct from the ~75% precision already logged in `event_schema_validation_results.md`.
   - *Out of scope.* The full 21-type validation programme. Fix what the diagnosis surfaces; leave the programme as its own track, or it absorbs this project.

   **Instrument routing note.** The pilot's story #4 records that lesson-planning interactions have no event type. This does not require a new detector: the session classifier already covers them as `Lesson/Content request` with a `Lesson plan` subtype. Claims about lesson planning — including Insight 1, the deck's flagship claim — route to the classification layer, not the event schema. Building a new detector to serve a specific qualitative claim would reintroduce the §6a risk in a different form; routing to an instrument built for other reasons does not.

1. Establish which implementation research draft is current. Confirm what the Commissioner report's survey findings rest on. **Ends by committing a manifest** — the exact list of analyses to refresh and the exact registry questions surviving the §6a screen, with exclusions and reasons. Phase 2 executes against this manifest rather than selecting as it goes; removing the selection removes the main route by which knowledge of the claim set could contaminate the findings.
2. **Build the findings register** — re-run the existing quantitative corpus against current data, and answer the pending registry questions surviving the §6a screen. Both streams write to `findings_register.md`. Independent of the claim set. This is the long phase; running the registry questions roughly doubles it, and it must complete before matching rather than running alongside it, or the freeze-before-match guarantee is lost.
3. **Extract** — sub-claims from the BIT deck into `claim_tracker.md` with source citations and original text. May run in parallel with phase 2.
4. **Match** — claims to `QF` finding IDs. Record unmatched claims explicitly. Both registers frozen before this begins.
5. Write specifications for bespoke tests covering unmatched claims only. Nothing runs during this phase.
6. Run bespoke tests, write outputs to `tests/`, append evidence to `claim_results.md`.
7. Multi-rater verdict assignment; compute agreement; escalate three-way splits.
8. Add the fellow's report and implementation research claims as a second pass.
9. Draft briefing note #5 from the finished register.
10. Challenge pass with structured critic lenses; revise.

---

# Pilot findings — 2026-09-04 (14 independent conversation readings)

*Fourteen readers, one teacher each, none able to see another's work, none told what to look for. Brief at `analysis/personas/course_pilot_brief.md`; stories at `analysis/personas/course_pilot/` (gitignored). Sample script `refresh/pilot_sample.R`, seed 74.*

**This is a proof of concept for two capabilities**: doing qualitative analysis inside the message log, and producing pre-reads for interviewers. It also answered the module-1 question, which the aggregates could not.

## The product finding

**The bot loses state. Eleven of fourteen teachers.** Six of the eight who started a course after 18 May 2026 — so this is the **current** product, not a legacy artefact. Teachers who return are re-onboarded from the welcome message, re-served consent notices, routed back into modules they have finished, or served the identical content they stopped at. They keep returning, which reads as blocked rather than disengaged.

**Course routing is unreliable at selection.** Teachers end up in courses they did not choose — one confirmed wellbeing and was started on classroom management in the next message; one was switched from maths to reading because she used the word "reading" in an answer; one had "Ok" rejected mid-selection and picked something else from the menu. The wellbeing course is advertised using the reading course's description.

**Teachers read the product as a numbered menu; the course asks for prose.** Reflection prompts are answered with bare digits. One teacher's engaged episodes both end on the only two composition prompts he received; his average message is 4.3 characters against 111 received. Another had five consecutive numeric answers rejected before typing the option in words.

**Three teachers show no state loss and left courses deliberately** — a reference-desk user who completed module 1 and its quiz cleanly then chose otherwise, a Hausa–Arabic translation user, and a 518-message power user who spent three months on debate coaching. Two more are unmet-need cases: school leadership training (does not exist) and blended/flipped pedagogy (not covered). **Counting these as course drop-off misreads them**, and two are among the heaviest users in the sample.

## New instrument defects

- **AQ-1 — `asked_question` is inverted.** 13,991 of 15,354 silent bot-outreach sessions (91.1%) are flagged TRUE; 29,448 sessions containing incoming messages are FALSE. Top session type for TRUE is "Bot outreach (unanswered)". Eight readers flagged it independently.
- **WC-1 — `which_course` is wrong.** 5,869 of 33,827 sessions (17.4%) record a course where the teacher sent nothing; it appears to keyword-match the bot's own text. Eleven of fourteen readers flagged it; three independently reported it naming "Reading" for sessions that were entirely Classroom Management. **Unusable.**
- **SE-1 — the "Service Error" status is a five-month logging fault, now resolved, and a live trap.** Incoming messages carrying it: 0.4% in Aug 2025, 50% in Oct, **100% in Nov, Dec and Jan**, 90% in Feb, 0.6% from Mar 2026. Overall **108,221 of 215,104 incoming messages — 50.4%**. Any filter on `status == "Received"` silently drops five months including January's 60,145 messages.
- **CD-1 — `contacts_data` is stale for some contacts.** 212 of 6,211 (3.4%) record fewer sessions than the live session table; median shortfall 8, maximum 104.
- Also observed: `course_selected`/`select_course` at zero despite real selections; `completed_quiz` TRUE with no quiz in the record; `course_start` events missing where the message log shows a selection; `grade_level_reported` firing with a null value.

## Identity

One contact shows gender, student ages and a personal name all changing across the history — possibly a shared handset. The behavioural insight deck claims teachers share phones (QC-029). If that is common, `contact_id` is not a teacher and every per-teacher figure in this project carries an unknown error.

## What this evidence cannot say

Fourteen teachers chosen for range, not representativeness, all of whom started a course. No proportions. Silent on teachers who never started.
