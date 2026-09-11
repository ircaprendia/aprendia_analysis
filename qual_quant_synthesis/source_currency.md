# Phase 1 — source currency

*2026-09-03. Which implementation research document is current, and what it actually contains. Companion to `methodology.md` §4, which this revises.*

---

## Which draft is current

**`Aprendia Implementation Research Report(1).docx` (3 Sep 2026) supersedes `Aprendia Implementation Research Report.docx` (24 Aug 2026).** The `(1)` suffix is a download artefact, not a copy marker — the two files differ.

Evidence: identical section skeleton; draft 2 runs 10,747 words against draft 1's 9,346 (+15%); draft 2 adds a named author line draft 1 lacks — **Silvia Diazgranados, Edward Ishaku, Hira Sidiqui, Emma Kane**. The 1,401 added words are a set of numbered findings-and-implications passages plus classroom-observation detail, appended to an otherwise unchanged document.

**Use draft 2. Draft 1 is superseded and should not be cited.**

## What the report actually is

Substantially more than a qualitative report, and more than `methodology.md` §4 assumed. It is a mixed-methods implementation study with four data streams:

| Stream | Sample | Notes |
|---|---|---|
| Educator survey | **n = 341** | 92% teachers, 6% head teachers, 2% SSOs. 58% women. Borno 44%, Adamawa 35%, Yobe 21%. All in formal schools. |
| Classroom observation | pre-training and one month post | Three domains. Descriptive pre-post, no counterfactual. |
| Student assessment | **n = 1,257** | Adapted EGRA/EGMA, SEL, wellbeing. Cronbach's alpha reported per measure. |
| Qualitative | counts still `XXX` | FGDs, individual interviews, KIIs with SSOs, school leaders, system actors. |
| Platform analytics | all active users | Explicitly a *different* population from the research cohort — the report says so. |

This materially improves the survey evidence's standing. `methodology.md` §4 recorded survey findings as reaching us only through the Commissioner report — "secondary and unaudited", advocacy-framed. That is wrong. The survey is a 341-respondent instrument with reported internal consistency, and the report states its own limits carefully.

## The independence problem — CONFIRMED 2026-09-03

**Vaidehi Uberoi confirms the BIT deck and the implementation research's qualitative component are the same dataset.** Her assessment, given on request — not a documentary check, but she analysed the data and is the best available authority. Treat as settled.

**Consequence: agreement between the BIT deck and the implementation report's qualitative findings carries no additional evidential weight.** It is one dataset analysed twice. Any row in the register that cites both as support is double-counting and must be corrected.

### The three levels of independence now in play

This is the structure the synthesis actually has, and it is worth stating precisely because two of the three look like triangulation and are not.

| Relationship | Which sources | What agreement is worth |
|---|---|---|
| **Same data, different analysis** | BIT deck ↔ implementation report's qualitative section | **Nothing.** Not corroboration. |
| **Same people, different instrument** | The report's educator survey (n=341), classroom observations, and qualitative component — all drawn from **one research cohort** | **Weak corroboration.** Different instruments genuinely see different things, but sample-selection effects and respondent-level biases (courtesy, recall, self-presentation) are shared and do not cancel. |
| **Different population, different instrument** | Behavioural data ↔ any of the above | **Genuine triangulation** — and the only genuine triangulation available. |

The report itself states that its research cohort contributes the survey, the observation and the qualitative data. So within the implementation research, **everything except the platform analytics is one cohort**. The behavioural data is the only independent reading in the entire evidence base.

That cohort is also, by the report's own account, unusually well placed: nearly 80% had used mobile phones for professional learning, 72% messaging apps for teaching, ~90% confident with digital tools. Combined with the BIT sample being teachers *experienced with aprendIA*, the qualitative and survey evidence describes a narrow, favourable slice — against behavioural data covering roughly 6,000 users.

**This raises rather than lowers the value of the `both_true` verdict.** Divergence between the self-report side and the behavioural side is now the expected case, not an anomaly, because they describe different populations. Coding such divergence as "the qual is wrong" would be a category error.

## Original flag, as raised before confirmation

**The BIT qualitative deck may not be an independent evidence body. It may be an analysis of this study's own qualitative component.**

The overlap is close. Both cover Borno, Yobe and Adamawa. Both comprise FGDs, individual interviews, and KIIs with SSOs and system actors. The BIT deck states 32 interviews, 8 FGDs, 15 KIIs; the implementation report leaves all three counts as `XXX`.

If they are the same fieldwork, then agreement between the BIT deck and the implementation report is **not triangulation** — it is one dataset analysed twice, and treating convergence between them as corroboration would overstate the evidence. The synthesis would be double-counting.

**Action: confirm with Silvia Diazgranados or Emma Kane before the second-pass extraction (phase 8).** Until confirmed, treat the two as *presumptively the same qualitative data* and do not count their agreement as independent support.

## Report claims that overlap the behavioural data

The report makes quantitative claims that can be checked directly against `data/nigeria/`. These are candidates for the findings register, and the check runs both ways — it validates our instrument against theirs.

- **"aprendIA had reached 5,971 users by August 2026."** The 2026-09-03 event-schema build holds 4,454 contacts, but that counts only contacts carrying events. `contacts_data.csv` is the right comparison.
- **"Active users averaging 1.7 sessions per week during the most recent four-week period."** Directly computable.
- **"42.2% reported using aprendIA at least weekly; 43.8% used it two or three times."** Self-report against observed session frequency — the sharpest available test of the self-report/behaviour gap.
- **"82% reported having used it"; "92% had heard of aprendIA."**

## Report findings that overlap the BIT deck's claims

Recorded here for phase 4 matching, not as verdicts. Note the independence caveat above applies to all of them.

- Lesson preparation is the most commonly reported primary use, followed by solving classroom challenges — parallels BIT Insight 1.
- Teachers value just-in-time help with concrete problems over structured professional learning — parallels BIT Insight 1's relief-over-development claim.
- Barriers are infrastructural, not motivational: **60%** ran out of mobile data, **51%** poor connectivity, **36%** electricity, **44.9%** frequent technical difficulty — against only **13%** citing lack of time. Parallels BIT drop-off insight 2 (data-cost-constrained) and cuts against effort-aversion readings.
- Onboarding works when received but coverage is partial: **57%** received training; **55.7%** agreed they used aprendIA because instructed to. Parallels BIT drop-off insight 5 (programme-compliance-framed).

## Limitations the report states about itself

Worth carrying into `quant_limitation` and `qual_limitation` fields, because the report is more candid than most:

- **Classroom observation is descriptive pre-post with no counterfactual.** The report says explicitly it should not be read as causal. Movement was overwhelmingly Needs Improvement → Developing (65.2% → 51.2% needing improvement), with very few reaching Good to Excellent.
- **Several SEL measures have weak internal consistency** — emotional attribution α = .59, hostile attribution α = .54, conflict-resolution disengagement α = .49, problem solving α = .59, aggression α = .46. The literacy and numeracy composites are strong by contrast (both α = .98).
- **The sample was already digitally ready** — nearly 80% had used mobile phones for professional learning, 72% messaging apps to discuss teaching, ~90% confident with digital tools. This compounds the BIT deck's survivorship problem rather than offsetting it: both bodies describe teachers unusually well placed to adopt the tool.
- **Platform analytics describe a wider population than the research cohort.** The report is explicit that the two must not be conflated. Any figure quoted from the report needs checking for which population it refers to.

## Still incomplete in draft 2

Placeholders survive: `XXX` formal schools, `XXX` FGDs, `XXX` individual interviews, `XXX` KIIs, plus `INSERT FIGURE` and `INSERT TABLE` markers. The qualitative sample sizes in particular are unresolved — which is the same gap that leaves the independence question open.

---

# Phase 8 source assessment — 2026-09-03

56 claims extracted, QC-061 to QC-116, in `claim_tracker_phase8.csv`. Survey 19, Chris Yaw 18, student assessment 12, classroom observation 7.

**The type distribution inverts the first pass.** Prevalence 36, behavioural 12, mechanism 5, segment 3 — against the BIT deck's 40 mechanism of 60. **These sources state magnitudes; the deck stated reasons.** So most of this pass is testable in the ordinary way and §8a's mechanism machinery barely applies. That is the most useful structural fact to come out of phase 8.

## The Chris Yaw report should not be used as evidence

The two-week window (21 Aug – 4 Sep 2025, entirely pre-transition) was the limitation we anticipated. **It is not the worst one.**

The document reports **no sample size, no sampling frame, no denominator and no coder reliability anywhere.** Nothing in it can be recomputed. Its internal numbers do not reconcile:

- literacy percentages sum to **85%** across five categories that do not match the ten themes in its own table;
- the numeracy prose ranks Operations above Local Materials while its table gives **43 against 47**.

**QC-077 is the clearest overreach** — "teachers demonstrated increased ability to design learner-centered literacy lessons", asserted from a fortnight of message text with no baseline and no observation.

**Treatment: context only.** Its 18 claims stay in the register so the source is visible and accounted for, but none may carry a verdict as evidence. This is a documentation failure rather than a fieldwork one — the underlying reading may have been sound, and cannot be checked.

## An internal contradiction the implementation report does not address

Flagged at QC-086. The Participants section defines the cohort as educators **who received aprendIA training**, yet only **57%** of respondents report having received training.

Either the cohort definition or the figure is wrong. **This matters beyond the arithmetic**: the cohort definition is precisely what makes the survey, the observations and the qualitative component *one sample*. If it does not hold, the same-people-different-instruments reading in the table above is itself uncertain — and that reading is load-bearing for how much weight their agreement can carry.

**Worth raising with Silvia Diazgranados or Emma Kane alongside the sessions-per-active-user question.**

## Student assessments — sound instruments, wrong design for this purpose

**Reliability is not the problem, and on the core measures it is a strength.** Literacy and numeracy composites reach **α = .98** — the most reliable instruments anywhere in this evidence base, better than anything on the teacher side.

Two constraints, in ascending order of seriousness.

**A floor effect.** 42.0% score zero on EGRA and 97.7% on reading comprehension, so the composite cannot rank the bottom four-tenths of children. The report concedes this and asks for easier items. Usable as a description of a starting point, not as an instrument capable of detecting change.

**Weak SEL scales.** **QC-112 must not be carried forward** — its headline gender difference in hostile attribution (44.5% against 40.1%) rests on a four-item scale at α = .54, with a standard deviation near 32 and no test reported. QC-110 and QC-111 carry the same warning. Empathy (.87), executive functioning (.94) and Kiddy-KINDL (.77) are sound.

**The overriding limit is design, not reliability: baseline only, no follow-up.** Nothing in these twelve claims can speak to aprendIA's effect. They belong in the register as context about the population, not as evidence about the product.

## Three survey claims bearing on the first pass

Named without checking any data. All three are **the same cohort through a different instrument**, so none can corroborate or refute — they are instrument divergence.

- **QC-084** — only **13%** cite lack of time as a barrier, against 60% mobile data and 51% connectivity. Cuts hard against QC-050's effort-aversion mechanism.
- **QC-094** — **40.5%** never receive teaching-related WhatsApp from their SSO, against QC-030's supervisor-encouragement driver and QC-082's finding that the SSO was the awareness route for 57.2%.
- **QC-095** — **74.3%** feel very well prepared in SEL, against QC-022, where teachers dismiss SEL as incompatible with their environment.

**23 of 56 phase-8 claims duplicate a first-pass claim.** The heaviest are QC-084 against QC-040/041/043/050 and QC-089 (55.7% used because instructed) against QC-053–056. These are the survey putting numbers on mechanisms the deck asserted **from the same cohort**. They must not be counted as corroboration.
