# Calibration checks against the implementation research report

Phase 2 of the qual/quant synthesis, batch: calibration. Covers manifest items C-102 to C-105.

These are not claims about teacher experience. They are public figures about reach and use, stated in a document already in circulation, and re-deriving them serves two purposes at once — it checks the report, and it calibrates our behavioural instrument against an independent reference point.

**Data.** `data/nigeria/` at the 31 August 2026 refresh; latest message 2026-08-31 20:51, last complete implementation week 54 (21–28 August 2026). The report's figures come from a dashboard extract on 18 August 2026, so ours run roughly ten days later.

**Script.** `ai_led_analysis/qual_quant_synthesis/refresh/calibration_checks.R`.

**Definitions carried through from the pipeline.** A session is a run of messages separated by less than 90 minutes of inactivity (`session_timeout` in `config/nigeria_config.R`). An *active* session is one in which the user sent at least one message, which excludes bot-initiated outreach that drew no reply. The dashboard truncates to complete implementation weeks. These three choices govern every number below and none of them is neutral — see TMP-CAL-03.

---

## TMP-CAL-01 — Platform reach

**report_claim.** "At the time of the dashboard extract on August 18th, 2026, 5,971 users had accessed aprendIA." Restated in the conclusions as "aprendIA had reached 5,971 users by August 2026."

**our_value.** 6,008 Nigeria contacts with at least one interactive session on or before 18 August 2026. At the 31 August refresh the same definition gives 6,041, which is the `total_users` scalar sitting in `data/nigeria/dashboard_scalars.rds`. The wider contact file, `data/nigeria/contacts_data.csv`, holds 6,206 rows — every Nigeria contact the bot has ever recorded, including those whose only traffic was outbound. The event schema covers 4,445 distinct contacts, because it only carries contacts with detected events.

**verdict.** Reproduces. The gap between their 5,971 and our 6,008 is 37 contacts, or 0.6%, and is explained by the dashboard displaying whatever the last pipeline run produced rather than a live count — the deployed figure on 18 August was necessarily built from a data refresh some days earlier.

**population_note.** Four different numbers are all called "users" in the vicinity of this claim, and they differ by 1,761 contacts from smallest to largest. 6,206 is every Nigeria contact on record. 6,041 is contacts who ever replied at least once, which is what the dashboard reports and what the report quotes. 4,445 is contacts carrying at least one detected schema event, which is an artefact of detector coverage and should never be quoted as reach. 341 is the implementation research cohort, and is not a subset we can identify in the platform data. The report is careful about this distinction and says so explicitly; the risk of conflation sits with downstream readers, not with the report.

**sensitivity.** Dropping the interactive-session requirement moves the figure from 6,041 to 6,206, up 2.7%. Extending to all three countries adds 254 Ecuador and 139 Niger contacts, giving 6,599 — the report is Nigeria-only and correctly does not do this.

**provenance.** `data/nigeria/contacts_data.csv`, `data/nigeria/clean_message_data.csv`, `data/nigeria/event_schema.csv`, `data/contacts_data.csv`, `data/nigeria/dashboard_scalars.rds`.

---

## TMP-CAL-02 — Sessions per active user per week

**report_claim.** "Among active users, the platform recorded an average of 1.7 sessions per user per week during the most recent four-week period, representing a 6% increase relative to the preceding four weeks."

**our_value.** 1.73 sessions per active user per week over implementation weeks 51–54 (31 July to 28 August 2026), using the dashboard's own method. Rounded, 1.7. The preceding four weeks (47–50, 3–31 July) give 1.56.

**verdict.** Reproduces on the level. Differs on the change. The 6% increase is an artefact of rounding: the dashboard rounds each four-week average to one decimal place and then differences the rounded values, so 1.73 and 1.56 become 1.7 and 1.6, and 1.7 against 1.6 reads as +6%. Differencing the unrounded values gives +11%. Pooling at user-week level rather than averaging cell means gives 1.725 recent against 1.734 preceding, a change of −0.5%. The direction of the reported change is not stable under a reasonable alternative weighting, so no change should be claimed at all.

**population_note.** Both figures describe the platform population, not the 341-educator cohort. The denominator is users active in a given week, which shrinks as engagement falls, so the metric conditions on survival.

**sensitivity.** Weekly values across implementation weeks 45 to 54 run 1.84, 1.79, 1.87, 1.78, 1.75, 1.42, 1.63, 1.75, 1.83, 1.75. The metric has been flat near 1.7 for ten weeks and the four-week comparison is picking up the single low week (50) landing in the earlier window. Alternative windows: last 28 calendar days rather than four implementation weeks gives 1.71; the 28 days ending on the report's own extract date of 18 August gives 1.60; weeks 50–53 give 1.62 on the dashboard method. The plausible range is 1.6 to 1.8.

**The context the figure omits.** Weekly active users fell from 719 in week 45 to 80 in week 54, a decline of 89%. Sessions per surviving active user held at roughly 1.7 throughout. The report reads the stability of 1.7 as evidence that "reach translated into ongoing engagement"; the same data show a stable intensity among a rapidly shrinking base. The metric cannot distinguish the two, because a metric conditioned on being active this week cannot fall when users stop being active. This is the most consequential thing in the batch after TMP-CAL-04. We cannot say engagement was sustained. What we can say is that among those still active in any given week, the number of visits per week did not change.

**provenance.** `data/nigeria/session_data.csv`, `data/nigeria/dashboard_scalars.rds`, method replicated from `scripts/nigeria/05_dashboard.R` sections 1 and 3.

---

## TMP-CAL-03 — Self-reported against observed frequency of use

**report_claim.** "More than four in ten teachers (42.2%) reported using AprendIA at least weekly, including 25.0% who used it several times per week. A further 43.8% used it two to three times during the previous four weeks... Only 1.6% reported not using it at all." Base: 341 educators surveyed in Borno, Adamawa and Yobe.

**our_value.** Computed for the four implementation weeks 43–46 (5 June to 3 July 2026), which is the window closest to the likely endline survey period — classroom observations ran in May and June, and the endline survey followed. Denominator is the 1,392 users with at least one active session in that window, the most favourable base available.

| Category | Report (self-report, n=341) | Observed (n=1,392) |
|---|---|---|
| At least weekly, strict — active in all four weeks | 42.2% | 4.5% |
| At least weekly, loose — four or more sessions in the window | 42.2% | 23.1% |
| Several times per week — eight or more sessions | 25.0% | 6.2% |
| Two or three times in the window | 43.8% | 35.6% |
| Once only | not reported | 41.3% |
| Not at all | 1.6% | 0% by construction |

**verdict.** Differs, substantially and in one direction, on the weekly categories. Reproduces approximately on the middle category.

The two-or-three-times category is close: 43.8% reported against 35.6% observed, a gap of 8.2 points. The weekly categories are not close. Under the loose reading, where four sessions in four weeks counts as weekly, observed use is 23.1% against 42.2% reported — self-report is 1.8 times observed. Under the strict reading, where the user must appear in each of the four weeks, observed use is 4.5% — self-report is 9.4 times observed. "Several times per week" is 25.0% reported against 6.2% observed, a factor of 4.

**population_note.** This is the check where population difference matters most, and it cuts against a naive reading in both directions. The report's 341 are trained, enrolled, School-Support-Officer-supported educators; the platform population of 6,041 includes anyone who found the bot. A trained cohort should out-engage the general population, so the honest comparison is between the report's figure and the *upper end* of what our data can produce — which is the 1,392-user active-in-window denominator used above, not the whole platform. Even against that favourable base the self-reported weekly rate is roughly double the observed rate. Against the broader base of users active anywhere in the preceding sixteen weeks (2,976), 53.2% did nothing at all in the June window, against 1.6% self-reporting no use.

We cannot identify the 341 in the platform data — there is no state field, no training-cohort flag, and no link between survey respondent and `contact_id`. So this is not a matched comparison and must not be presented as one.

**sensitivity.** The result is robust to the window but sensitive to the denominator and to the definition of "weekly". Across five consecutive four-week windows, the share of window-active users with four or more sessions runs 21.9% (weeks 35–38), 21.3% (39–42), 23.1% (43–46), 17.2% (47–50), 12.3% (51–54). No window reaches 42.2%. The strict weekly share never exceeds 4.5%. Widening the denominator beyond window-active users drives the observed figure down sharply — for the most recent window it falls from 12.3% to 2.5% on a twelve-week-active base and to 1.0% on all ever-active contacts. Restricting to the Pilot cohort, which is closer in character to a trained group, raises the recent-window figure from 11.2% (Scale-up, n=447) to 22.0% (Pilot, n=50), which narrows the gap but does not close it and rests on fifty users.

**Four reasons the gap is not simply an error, in descending order of likely contribution.** First, the unit differs. Our session closes after 90 minutes of inactivity, so a teacher who consults the bot three times across an evening records one session and would reasonably report three uses. Second, our session requires the user to send a message. A teacher who opens WhatsApp and reads a lesson has used aprendIA by any ordinary meaning and is invisible to us. Third, the survey base is a trained cohort we cannot isolate, so part of the gap is real selection. Fourth, self-report of a supported intervention, collected by the implementing side, carries recall and social-desirability pressure in the upward direction. The first two mean our number is a floor. The fourth means theirs is a ceiling. The truth sits between, and the width of that interval is unknown.

**What would settle it.** Matching survey respondents to `contact_id` via phone number, which the endline survey file may support. That is a PII operation on `data/Nigeria_AprendIA_endline_survey (Responses) - extended.xlsx` and has not been attempted here. It requires explicit authorisation and a handling plan before anyone opens the file. With a match, the comparison becomes exact: the same 341 people, self-reported against observed, on the same four weeks.

**provenance.** `data/nigeria/session_data.csv`; report text at `analysis/implementation_research/Aprendia Implementation Research Report(1).docx`.

---

## TMP-CAL-04 — Commissioner report public figures

**report_claim.** 642 unique teachers, 124,000+ messages, 10,000+ sessions, activity peaking 10–11am and 7–8pm. Week 17, December 2025.

**our_value.** At implementation week 17 or earlier: 642 distinct contacts and 124,450 messages, both exact. Sessions: 8,416 total, of which 7,394 had a user reply. Modal hours for inbound messages, in West Africa Time: 11am (4,244 messages), 12 noon (3,776), 10am (3,775), then 8pm (3,711) and 7pm (3,616).

**verdict.** Three of four reproduce; the session count differs. The teacher count and message count are exact. The bimodal daily pattern reproduces — a late-morning peak and an early-evening peak, with the morning peak the larger. The "10,000+ sessions" figure does not reproduce under the current 90-minute session rule, which gives 8,416. The most likely explanation is a shorter inactivity threshold in the version used at the time; a 60-minute rule would split more sessions. This is a definitional difference, not an error by either side, but the published figure overstates by roughly 19% against the current definition.

**population_note.** All figures describe the Nigeria pilot platform population at week 17, a single cohort of 642, and are not comparable to any later figure — the platform now holds 6,041 ever-active contacts and 56,950 sessions.

**sensitivity.** Requiring a user reply drops the session count from 8,416 to 7,394. Hour attribution assumes `time_corrected` is stored as UTC on the CSV round-trip and converts to UTC+1; the peak bins are broad enough that an hour of error would not change the finding.

**provenance.** `data/nigeria/clean_message_data.csv`, `data/nigeria/session_data.csv`. Manifest notes this item is also discharged by refreshing C-30 and C-08; the values here should be reconciled with that batch rather than duplicated.

---

## Summary

Reach reproduces to within 0.6%. Sessions per active user per week reproduces exactly on the level and fails on the direction of change, which is a rounding artefact and reverses sign under an equally reasonable weighting. The self-reported frequency of use exceeds observed frequency by a factor between 1.8 and 9 depending on how "weekly" is read, and no four-week window in the data reaches the reported 42.2%. Three of the four Commissioner figures reproduce exactly; the session count is 19% below the published figure under the current session rule.

The single most useful output is the self-report gap in TMP-CAL-03, and its most useful property is its direction. Both plausible mechanisms on our side — the 90-minute session rule and the requirement that the user speak — bias our number downward, and the main mechanism on theirs biases upward. That the middle category ("two or three times") nearly reproduces while the weekly category does not suggests the divergence is concentrated among respondents claiming the highest frequency, which is where social-desirability pressure is strongest and where a session-based instrument undercounts most.
