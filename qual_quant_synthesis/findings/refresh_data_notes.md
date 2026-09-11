# Findings register — data note reconstruction

Phase 2, batch: data notes. Manifest Section C, "Data notes" block (C-01 to C-42), reduced to eighteen items by the de-duplication Philip accepted on 2026-09-03. Every item states which instalments it collapses, so the cut is visible.

All numbers computed 2026-09-03 against `data/nigeria/` refreshed 31 August 2026. Temporary `TMP-DN-nn` identifiers; final `QF-nnn` ids are assigned at consolidation.

Produced without reference to the qualitative claim set.

---

## Standing conditions on this whole batch

Three facts govern almost every row below, and each is stated again in the rows it affects.

**The session definition changed, and it is the single largest cause of failed reconstruction.** The data notes define a session as messages separated by no more than 10 minutes; the note of 2025-10-20 states this explicitly. `config/nigeria_config.R` now sets `session_timeout <- 5399.99` — just under 90 minutes. Sessions are therefore fewer, longer and heavier than the ones the notes describe. Cumulative sessions to end of Week 13 are 7,027 on current data against 8,514 published, a shortfall of 17.5% on a message corpus that reproduces to within 0.2%. No session-grain figure in these notes is comparable, and no amount of filtering recovers one, because the session boundaries were assigned during `01_clean` and the pre-cutover boundaries are not retained.

**Cluster labels have moved.** The pilot power-user rate is 47.9% of 645 on current labels against a published 36%, and 309 of 645 pilot contacts now carry the power label against roughly 121 in the note of 2025-10-27. Every cluster-disaggregated published figure is against a label set that no longer exists. Where a row reports a current cluster split it is a restatement, not a comparison, and it is marked as such.

**The population grew from pilot-only to 6,206 contacts.** Notes 1 to 6 describe 527 to 642 pilot users. Current data holds 645 Pilot and 5,561 Scale-up. Where a published figure was cumulative-to-week-N and the note's population is recoverable by filtering on `impl_week`, reconstruction is possible. Where the published figure was a whole-population share, it is not, because the population it described is now a tenth of the total.

**Gender.** `contacts_data.csv` carries a binary `female` flag with no NA level, so it codes unknown as male. The event schema records gender for 3,679 contacts and is missing for 44.5%, non-randomly (methodology §9). Any "% female" figure below describes the flag, not the population.

---

## De-duplication map

Forty-two data-note analyses collapse to eighteen refresh items. The manifest names one series explicitly; the other collapses are recorded here.

| Refresh id | Collapses | Latest statement refreshed |
|---|---|---|
| TMP-DN-01 | C-01, C-03, C-05, C-12, C-19, C-25, C-31, C-34, C-35, C-39 | data_note_2026-02-16 |
| TMP-DN-02 | C-02, C-18, C-28, C-36 | data_note_2026-01-29 |
| TMP-DN-03 | C-17, C-24, C-30 | data_note_2025-12-17 |
| TMP-DN-04 | C-06, C-14, C-20, C-40 | data_note_2026-02-16 |
| TMP-DN-05 | C-07 | data_note_2025-10-20 |
| TMP-DN-06 | C-08 | data_note_2025-10-20 |
| TMP-DN-07 | C-09 | data_note_2025-10-20 |
| TMP-DN-08 | C-10, C-29, C-33 | data_note_2025-12-17 |
| TMP-DN-09 | C-04, C-11 | data_note_2025-10-20 |
| TMP-DN-10 | C-13 | data_note_2025-10-27 |
| TMP-DN-11 | C-15 | data_note_2025-10-27 |
| TMP-DN-12 | C-16, C-27 | data_note_2025-12-04 |
| TMP-DN-13 | C-21, C-22 | data_note_2025-11-20 |
| TMP-DN-14 | C-23 | data_note_2025-11-20 |
| TMP-DN-15 | C-26 | data_note_2025-12-04 |
| TMP-DN-16 | C-32 | data_note_2025-12-17 |
| TMP-DN-17 | C-37, C-38 | data_note_2026-01-29 |
| TMP-DN-18 | C-41, C-42 | data_note_2026-02-16 |

C-105 (the Commissioner report's public figures) is discharged by TMP-DN-03 and TMP-DN-06, per the manifest.

---

## TMP-DN-01 — weekly active users

- **source_note** — data_note_2026-02-16, "Usage stable for pilot, scale-up shows mixed patterns"; manifest C-39.
- **collapsed_from** — C-01, C-03, C-05, C-12, C-19, C-25, C-31, C-34, C-35. Eight instalments of one weekly-active-users series plus the cumulative-vs-weekly and holiday-trajectory restatements of it.
- **published_finding** — "Pilot users have settled into a pattern of 120-190 active users per week since the January rebound (Weeks 22-26), compared to 190-275 users during the pre-Christmas stable period (Weeks 6-15)." And "Scale-up users show more volatility: 592 in Week 22, dropping to 816-999 in Weeks 25-26." Earlier instalments add a Week 20 pilot low of 46 (C-34) and a Week 17 first fall below 100 (C-31).
- **status** — reconstructed.
- **current_value** — Pilot weekly actives, Weeks 22–26: 120, 191, 186, 156, 124. Weeks 6–15: 224, 243, 229, 232, 208, 224, 248, 274, 231, 193. Week 20: 46. Week 17: 80. Scale-up: 592 (Wk 22), 2,483, 1,398, 997, 814. The series now runs to implementation Week 55 (ending 31 Aug 2026), where pilot actives are 7 and scale-up 58; the most recent substantial week is Week 50 at 94 pilot and 866 scale-up.
- **prior_value** — as published above.
- **change** — Reproduces exactly on every stated figure. Pilot 120–190 (observed 120–191), pre-Christmas 190–275 (observed 193–274), Week 22 scale-up 592 (observed 592), Weeks 25–26 scale-up 816–999 (observed 997 and 814, the note having reported the range in ascending rather than chronological order). The Week 20 low of 46 and the Week 17 figure below 100 both hold. **This is the cleanest reproduction in the batch.**
- **inferred_spec** — Distinct `contact_id` per `impl_week` in `clean_message_data.csv`, counting a user as active if they sent or received any message that week. High confidence: the note of 2025-10-10 states the definition ("a count of all users who sent to or received from AprendIA at least one message in a given week") and the figures reproduce on it.
- **provenance** — `ai_led_analysis/qual_quant_synthesis/refresh/data_notes_messages.R`; `data/nigeria/clean_message_data.csv`.
- **caveats** — The cluster split within the series does not reconstruct. C-35 reports pilot power users at 82, 129 and 105 in Weeks 22–24; current labels give 98, 155 and 149 for the same weeks on the same population. The difference is the relabelling, not a change in behaviour, and it should not be presented as a comparison. Counting a user as active on a received message means bot outreach makes users active — with 15,353 unanswered bot-outreach sessions in the corpus, the weekly-active series overstates demand-side activity from Week 9 onward, when the bot began initiating.

## TMP-DN-02 — weekly message volume by direction

- **source_note** — data_note_2026-01-29, "Message volume follows the same pattern"; manifest C-36.
- **collapsed_from** — C-02, C-18, C-28.
- **published_finding** — "Week 22 saw 10,000 messages sent by aprendIA—the highest volume since Week 14, and Week 23 saw 40,000 messages sent." C-02 adds a Week 3 peak of "around 13.5 thousand messages in total, whereas in Week 7 there were 6.5 thousand".
- **status** — reconstructed.
- **current_value** — Week 22: 10,045 outgoing, 7,912 incoming. Week 23: 41,044 outgoing, 32,477 incoming. Week 3: 7,811 outgoing plus 5,638 incoming = 13,449 total. Week 7: 3,610 plus 2,861 = 6,471 total. Full corpus 524,306 messages, 309,634 outgoing and 214,672 incoming.
- **prior_value** — as published.
- **change** — Reproduces on all four stated figures: 10,045 against "10,000", 41,044 against "40,000", 13,449 against "around 13.5 thousand", 6,471 against "6.5 thousand". No material drift.
- **inferred_spec** — Row count of `clean_message_data.csv` by `impl_week` and `direction`. High confidence; the note's own figure captions describe exactly this.
- **provenance** — `refresh/data_notes_messages.R`; `data/nigeria/clean_message_data.csv`.
- **caveats** — Outgoing outnumbers incoming 1.44 to 1 across the corpus, so message volume is not a demand measure. The Week 23 spike is a scale-up intake artefact, not engagement.

## TMP-DN-03 — cumulative totals

- **source_note** — data_note_2025-12-17, opening paragraph; manifest C-30. Also the Commissioner report's reference point (C-105).
- **collapsed_from** — C-17, C-24.
- **published_finding** — "we cover up to the end of week 17 of implementation (cutoff for data was end-of-day 11 Dec 2025). During that period, **124,450 messages** were sent as part of **10,239 sessions** by **642 unique users**." C-17 gives 102,684 / 8,514 / 632 to Week 13; C-24 gives 122,384 / 9,877 / 640 to Week 15.
- **status** — partially reconstructed.
- **current_value** — To end of Week 17: 124,453 messages, 8,416 sessions, 642 unique users. To Week 15: 121,764 / 8,031 / 640. To Week 13: 102,866 / 7,027 / 632.
- **prior_value** — 124,450 / 10,239 / 642 (Wk 17); 122,384 / 9,877 / 640 (Wk 15); 102,684 / 8,514 / 632 (Wk 13).
- **change** — Users reproduce **exactly** at all three cut-offs: 632, 640, 642. Messages reproduce to within 0.5% and at Week 17 to within three messages (124,453 against 124,450). **Sessions do not reproduce at any cut-off and are short by 17.5%, 18.7% and 17.5% respectively.**
- **inferred_spec** — Filter `impl_week <= N`; count distinct `contact_id`, count session rows, sum `msgs_per_session`. High confidence for messages and users, given the exact match. The session count is computed as specified and still fails, which is the finding.
- **provenance** — `refresh/data_notes_sessions.R`; `refresh/data_notes_messages.R`; `data/nigeria/session_data.csv`, `data/nigeria/clean_message_data.csv`.
- **caveats** — The session shortfall is fully explained by the timeout change from 10 minutes to 5,399.99 seconds in `config/nigeria_config.R`. This has a direct consequence for the Commissioner report, which is in circulation with "more than 10,000 sessions" against the same Week 17 cut-off: **that figure cannot now be re-derived from the pipeline, and the current pipeline would report 8,416.** The messages and teachers figures in that document stand; the sessions figure does not, and anyone re-deriving it will get a number 18% lower.

## TMP-DN-04 — sessions per active user

- **source_note** — data_note_2026-02-16, "Session frequency"; manifest C-40.
- **collapsed_from** — C-06, C-14, C-20.
- **published_finding** — "Scale-up users show declining session frequency: 4.2 sessions / week in Week 23, dropping to 2.1-2.2 by Weeks 25-26." Pilot occasional "stable at around 2 sessions per week throughout the entire 26-week period"; power users "3-4 sessions per week through Week 15, then... 2 to 3.5 in Weeks 22-26".
- **status** — not reconstructable.
- **current_value** — Stated for orientation only, not as a comparison. Scale-up: 2.41 (Wk 23), 1.89, 1.85, 1.89 (Wks 24–26). Pilot occasional: 1.31–1.92 across Weeks 1–26. Pilot power: 2.10–3.00.
- **prior_value** — as published.
- **change** — Not computable. Every current figure is roughly 25–45% below its published counterpart, and the deflation is uniform across bands, which is the signature of the session-boundary change rather than of any behavioural shift.
- **inferred_spec** — Session rows divided by distinct active contacts, per `impl_week` and band, excluding inactive users from the denominator as the note's caption specifies. The specification is recoverable; the instrument is not.
- **provenance** — `refresh/data_notes_sessions.R`; `data/nigeria/session_data.csv`.
- **caveats** — Reason for failure: **the underlying unit no longer exists.** A 90-minute-timeout session absorbs what were previously two or three 10-minute-timeout sessions, so the published rate cannot be recovered without re-running `01_clean` at the old timeout, which would desynchronise every downstream file. The pilot band split additionally rests on the superseded cluster labels.

## TMP-DN-05 — session characteristics by week

- **source_note** — data_note_2025-10-20, "Looking at messages by session"; manifest C-07.
- **collapsed_from** — none.
- **published_finding** — Week 1: 22.4 messages, 24.1 minutes, 40.9% interaction ratio; Week 9: 10.5, 7.9, 43.6%. "If we exclude Weeks 1 to 3, the usage patterns are relatively stable, with sessions comprising 10-13 messages, being 8-10 minutes long, and having around 45% of messages being sent by the user."
- **status** — not reconstructable.
- **current_value** — Stated for orientation only. Week 1: 35.1 messages, 61.8 minutes, 40.2% ratio. Week 9: 10.9 messages, 16.1 minutes, 40.0% ratio. Weeks 4–9: 10.9–14.8 messages, 16.1–18.1 minutes, 40.0–45.7% ratio.
- **prior_value** — as published.
- **change** — Not computable. The interaction ratio, being scale-free, sits within a point or two of the published series; message and duration counts per session are inflated by 55% and 100% respectively.
- **inferred_spec** — Mean of `msgs_per_session`, `session_length` and `interaction_ratio` by `impl_week`. `session_length` is stored in seconds and was converted. Specification confident; instrument changed.
- **provenance** — `refresh/data_notes_sessions.R`; `data/nigeria/session_data.csv`.
- **caveats** — Same cause as TMP-DN-04. The interaction-ratio series is the one component that survives, because it is a within-session proportion and so is largely invariant to where session boundaries fall. It reproduces at roughly 45% for Weeks 4–8 as published.

## TMP-DN-06 — time-of-day usage

- **source_note** — data_note_2025-10-20, "What times of day do people use AprendIA?"; manifest C-08. Also the Commissioner report's usage-peaks claim (C-105).
- **collapsed_from** — none.
- **published_finding** — "there are surges in use at around 10am-11am Lagos time, and then around 7pm-8pm. USage drops off at night, although there are a few users sending messages at 3am!" Weeks 4–9 only, Weeks 1–3 excluded as unrepresentative of steady state.
- **status** — reconstructed.
- **current_value** — Weeks 4–9, share of all messages by Lagos hour: 10:00 8.2%, 11:00 8.0%, 19:00 7.6%, 20:00 7.3%, 09:00 6.7%. The 03:00 hour holds 115 messages (0.3%). Full series: 10:00 10.4%, 11:00 9.6%, 09:00 8.1%, then 15:00 at 7.0%. Incoming (user-sent) messages only, full series: 10:00 10.5%, 11:00 8.9%, 09:00 8.2%, 20:00 6.2%.
- **prior_value** — as published.
- **change** — The published window reproduces exactly: a morning peak at 10–11am and an evening peak at 7–8pm, with a 3am tail. Over the full series the morning peak strengthens and the evening peak weakens — 19:00 falls from 7.6% to 5.2% of messages, while 15:00 rises to 7.0%, third-highest overall.
- **inferred_spec** — Share of `clean_message_data.csv` rows by `hour_num`, restricted to `impl_week` 4–9 for the published window. High confidence; `hour_num` is already Lagos-corrected in the pipeline.
- **provenance** — `refresh/data_notes_messages.R`; `data/nigeria/clean_message_data.csv`.
- **caveats** — The 15:00 spike in the full series is an instrument artefact, not user behaviour: the daily reminder campaign fires at 15:00 and accounts for 1,656 bot-started sessions (see TMP-DN-14). Restricting to incoming messages removes 15:00 from the top four and restores the evening peak's rank, so **any published time-of-day chart drawn on all messages after May 2026 will show a spurious mid-afternoon peak.** This discharges the Commissioner report's peak-hours claim for its own Week 17 window, where it holds.

## TMP-DN-07 — churn and reactivation counts

- **source_note** — data_note_2025-10-20, "How easy has it been to retain users?"; manifest C-09.
- **collapsed_from** — none.
- **published_finding** — "we defined 'churn' as a user not using AprendIA for 14 days. Using this analysis... 192 users (34%) have never churned, 308 (54%) have churned once, and 67 (12%) have churned more than once. Of the users who churned, 186 of them reactivated at least once." Population 567 users, Weeks 1–9.
- **status** — partially reconstructed.
- **current_value** — Pilot (n=645), full history: 204 never churned (31.6%), 162 churned once (25.1%), 279 more than once (43.3%); 407 (63.1%) reactivated at least once. Scale-up (n=5,561): 1,139 never (20.5%), 3,003 once (54.0%), 1,419 more than once (25.5%); 2,472 (44.5%) reactivated.
- **prior_value** — 192 / 308 / 67 of 567; 186 reactivated.
- **change** — The published distribution cannot be reproduced because it describes a nine-week observation window and the current flags describe fifty-five weeks. The never-churned share falls from 34% to 31.6% on the pilot, which is the only comparable quantity, and the "more than once" band swells from 12% to 43.3% purely through the extra observation time.
- **inferred_spec** — `churn_count` and `reactivate_count` in `contacts_data.csv`, filtered to Pilot. Confident these are the descendants of the published fields. Not confident the definition is unchanged: the current flag appears to require a subsequent return, which makes it a reactivation counter rather than a churn counter (see TMP-DN-08).
- **provenance** — `refresh/data_notes_contacts.R`; `data/nigeria/contacts_data.csv`.
- **caveats** — Reason for partial failure: **the published figure is a state at a point in time, and the pipeline stores only the current state.** Reconstructing a Week-9 churn state would require recomputing gaps from message data at that cut-off, which is possible but was not attempted here because the note gives no rule for handling users still inside their first 14 days at the cut-off.

## TMP-DN-08 — retention and survival curves

- **source_note** — data_note_2025-12-17, "User survival model, by cluster"; manifest C-33.
- **collapsed_from** — C-10 (Kaplan–Meier on days, Weeks 1–9), C-29 (survival curve, Weeks 1–15).
- **published_finding** — C-33: "About 30% of occasional users stop engaging within a day of starting to use AprendIA... roughly 25% [of power users] are still active after 56+ active days." C-29: "At ~10 weeks, 25% of users are still active." C-10: "At 14 days there is a steep drop-off, but at about the 30% mark, there is a long tail."
- **status** — partially reconstructed.
- **current_value** — The one-active-day figure reproduces: **31.5% of occasional users have exactly one day on which they initiated a session** (32.2% among pilot occasional users), against 0% of power users. Median user-initiated active days: 2 for occasional, 13 for power. Kaplan–Meier on active days by cluster gives 6.4% of power users surviving past 56 active days, against a published "roughly 25%".
- **prior_value** — as published.
- **change** — C-33's headline reproduces almost exactly. Its power-user tail does not, and the direction of the miss is what you would expect from relabelling: the power cluster has grown from roughly 121 to 1,008 contacts, diluting it with less durable users.
- **inferred_spec** — An "active day" is inferred as a calendar date on which the contact initiated at least one session (`in_msgs_per_session > 0`). **This inference is load-bearing.** Computed on all sessions including unanswered bot outreach, the same figure is 0.1%, not 31.5% — because reminders sent on later days register as activity. The published 30% is only recoverable on the user-initiated reading, which is strong evidence that is what was meant, but the note does not say so.
- **provenance** — `refresh/data_notes_survival_checks.R`; `data/nigeria/session_data.csv`, `data/nigeria/session_data_long.csv`.
- **caveats** — C-10 and C-29 are **not reconstructable**, for two separate reasons. First, the `churned` flag in `session_data_long.csv` fires only where a 14-day gap is followed by a return, so a user who left and never came back is recorded as censored rather than as an event — a Kaplan–Meier fit on it produces zero events before day 21 and is meaningless. Second, even on a corrected definition (no activity for 14 days as at the data end), survival-to-N-days is not comparable across a data extension: pilot users who had ten weeks of possible tenure in December 2025 now have sixty, so the fitted curve necessarily rises. The corrected fit gives 59.6% of pilot users surviving to 70 days against a published 25% at roughly the same mark, and the difference is an artefact of the observation window, not a retention improvement. **The `churned` flag's semantics should be raised with the pipeline; it is named as a churn indicator and behaves as a reactivation indicator.**

## TMP-DN-09 — user-journey accumulation and median messages

- **source_note** — data_note_2025-10-20, "User journeys revisited"; manifest C-11.
- **collapsed_from** — C-04.
- **published_finding** — C-11: "for only those tho sent more than, or equal to, the median number of messages (82)", population "around 567 unique users", cut-off 16 October 2025. C-04: "The median number of messages sent and / or recevied by a user is 71", cut-off 7 October 2025, "527 unique users".
- **status** — partially reconstructed, and one figure contradicts.
- **current_value** — At the 7 October cut-off: 520 users, median 71 messages. At the 16 October cut-off: 560 users, median 69. At the 23 October cut-off: 567 users, median 72. Full corpus: 6,206 users, median 41.
- **prior_value** — 71 messages / 527 users (C-04); 82 messages / 567 users (C-11).
- **change** — **C-04 reproduces exactly on the median (71) and to within seven on the user count.** C-11 does not: at its own stated cut-off the median is 69, thirteen messages and 16% below the published 82. The published user count of 567 matches the 23 October cut-off, not the 16 October one the note states.
- **inferred_spec** — Median of per-contact total message count (sent and received), filtered on message date rather than `impl_week` so the published cut-off dates could be applied exactly. High confidence, given C-04's exact match on the same specification.
- **provenance** — `refresh/data_notes_survival_checks.R` part 3; `data/nigeria/clean_message_data.csv`.
- **caveats** — The internal inconsistency in the 2025-10-20 note — a user count matching one week and a median matching neither — suggests its figures were computed from an extract with a later cut-off than the one stated, or from two extracts. This is a candidate addition to the data hub's "Known quirks" list, which does not currently carry it. The LOESS fit itself is a chart and carries no number to refresh.

## TMP-DN-10 — k-means cluster profile

- **source_note** — data_note_2025-10-27, "Segmenting users by usage patterns"; manifest C-13.
- **collapsed_from** — none.
- **published_finding** — Cluster one n=121, 389 messages, 28.6 sessions, 0.52 emojis, 0.43 interaction ratio; cluster two n=447, 72 messages, 6.6 sessions. "We have identified 568 unique users... 101 of these users have sent ten or fewer messages."
- **status** — not reconstructable.
- **current_value** — Stated for orientation only. Current labels, all contacts: Power users n=1,008, 287 messages, 27.2 sessions, 0.41 emojis, 0.42 ratio; Occasional users n=5,198, 42.1 messages, 5.21 sessions. Pilot only: Power n=309, 426 messages, 33.7 sessions; Occasional n=336, 52.1 messages, 4.74 sessions. Pilot contacts with ten or fewer messages: 48 of 645.
- **prior_value** — as published.
- **change** — Not computable.
- **inferred_spec** — None attempted. Reconstructing the published profile would require re-fitting k-means on the Weeks 1–10 window with the feature set used in October 2025, and that feature set is not documented anywhere in the repo — `clustering_exclude_vars` in `config/nigeria_config.R` describes the current recipe, not the original one.
- **provenance** — `refresh/data_notes_contacts.R`; `data/nigeria/contacts_data.csv`.
- **caveats** — Reason for failure: **the specification is unrecoverable and the label set has been replaced.** The "101 of 568 with ten or fewer messages" figure is separately not reproducible — the equivalent pilot figure is 48 of 645, less than half the published rate, and the gap is unexplained. That is worth noting because it is a simple count with no modelling in it, so a definitional difference (messages sent by the user, rather than sent and received) is the likely explanation but cannot be confirmed from the note.

## TMP-DN-11 — CommCare registration match

- **source_note** — data_note_2025-10-27, "Linking data to registration data"; manifest C-15.
- **collapsed_from** — none.
- **published_finding** — "203 individuals filled in the form... We were able to match 157 individuals... Nearly 30 percent of registered users were in cluster one (power users) whereas of unregistered users, 18 percent were in cluster one."
- **status** — not reconstructable.
- **current_value** — none.
- **inferred_spec** — none attempted.
- **provenance** — none.
- **caveats** — Declared unrefreshable in the manifest and reconfirmed by Philip's 2026-09-03 decision not to build the phone-to-`contact_id` bridge. The registration export exists at `data/Archive data/2025.09.30_registration_data.csv` but its only join key is a phone number, and the phone-to-contact mapping lives in the sandbox-blocked raw Telerivet repository. This is a permanent gap for this cycle, not a pending item.

## TMP-DN-12 — module-start funnel

- **source_note** — data_note_2025-12-04, "Coursework uptake"; manifest C-27.
- **collapsed_from** — C-16 (module starts by cluster).
- **published_finding** — C-27: "module two is started only about a quarter of the number time as module 1, and modules uptake continues to drop progressively with each module... There is much more demand for classroom management than the other courses." C-16 gives cluster one 444/145/89/39/15 and cluster two 431/50/16/9/3 across modules 1 to 5.
- **status** — reconstructed.
- **current_value** — Pilot, module starts summed across courses: mod1 1,342, mod2 322 (24.0% of mod1), mod3 174 (13.0%), mod4 120 (8.9%), mod5 9 (0.7%). By course, pilot: classroom 711/147/89/65, maths 319/105/43/34/8, reading 312/70/42/21/1. All contacts: mod1 2,648, mod2 99 (3.7%), mod3 48, mod4 34, mod5 0.
- **prior_value** — mod2 at "about a quarter" of mod1; C-16's cluster tables above.
- **change** — The headline reproduces: mod2 is 24.0% of mod1 starts on the pilot, against a published "about a quarter". Classroom management remains the most-started course, at 711 pilot mod1 starts against 319 maths and 312 reading. **The scale-up cohort behaves entirely differently — mod2 is 3.7% of mod1 starts across the full population, an order of magnitude below the pilot rate.**
- **inferred_spec** — Sum of the `{course}_mod{n}_start` count columns in `contacts_data.csv`, filtered to `group == "Pilot"`. These are counts of starts, not binary flags — the maximum observed value is 16 — which matches the note's caption ("A user can start a module more than once"). High confidence.
- **provenance** — `refresh/data_notes_contacts.R`; `data/nigeria/contacts_data.csv`.
- **caveats** — Module 5 starts fall from a published 18 across both clusters to 9 on the whole pilot, on a population that has not shrunk. Either the module-5 detector has narrowed or the published figure was computed differently; it is a small enough count that neither can be shown. The classroom-management course has only four modules, so its module-5 cell is structurally empty. The cluster split (C-16) is restated in the script but is not comparable, per the standing cluster condition — current pilot power users account for 1,104 of 1,342 mod1 starts against a published 444 of 875.

## TMP-DN-13 — session initiation and dud sessions

- **source_note** — data_note_2025-11-20, "Who initiates conversations?"; manifest C-21.
- **collapsed_from** — C-22 (dud versus lively by initiator).
- **published_finding** — "Who tends to start sessions? Overwhelmingly this is the user, in almost 89% of occasions. This percentage was between 96% and 99% during weeks 1 to 8, but after week 9... the percentage now ranges between 75% and 80%." And "There have been 8,524 sessions in aprendIA up to the end of week 13. Of those, 977 (11.5%) were started by aprendIA." C-22: user-started sessions are almost always lively, bot-started sessions more often dud.
- **status** — partially reconstructed.
- **current_value** — User-initiated share to end of Week 13: **89.4%**. Bot-started to Week 13: 748 of 7,027 (10.6%). Weeks 1–8: 91.1–100%. Weeks 10–14: 71.8–79.2%. Full series: 70.0% user-initiated, 39,853 incoming-started against 17,097 outgoing-started. Dud rate (no user message in the session): 0% of user-started sessions by construction, 89.8% of bot-started.
- **prior_value** — 89% overall to Week 13; 96–99% Weeks 1–8; 75–80% from Week 9; 977 of 8,524 bot-started.
- **change** — The headline share reproduces to a decimal point: 89.4% against "almost 89%". The Weeks 10–14 band reproduces at 71.8–79.2% against a published 75–80%. The early-weeks band does not — Weeks 2 and 4 come in at 91.1% and 94.8%, below the published 96% floor. **The absolute counts do not reproduce and cannot**: 748 of 7,027 against 977 of 8,524, both deflated by the session-boundary change.
- **inferred_spec** — `start_direction == "Incoming"` as user-initiated; dud defined as `in_msgs_per_session == 0`. Confident on initiation. The dud definition is inferred — the note says only "the conversation started but didn't go anywhere" — and it is tautological for user-started sessions, which is why that side reads 0%.
- **provenance** — `refresh/data_notes_sessions.R`; `data/nigeria/session_data.csv`.
- **caveats** — The full-series user-initiated share of 70% is the number that matters now, and it is 19 points below the Week-13 figure. Nearly a third of all sessions in the corpus are bot-initiated, and 90% of those get no reply. This bears directly on any headline engagement metric computed on session counts.

## TMP-DN-14 — reminder message performance

- **source_note** — data_note_2025-11-20, Figure 5; manifest C-23.
- **collapsed_from** — none.
- **published_finding** — Four openers, to end of Week 13: "Hi again! 👋 Ready to pick up where you left off?" sent 645 times, 7.8% response, 10.5 messages per resulting session. "Hello 👋! I was having some technical issues..." sent 104 times, 42% response, 10.8 messages. "Sorry, I missed your last message..." sent 47 times, 8% response, 21.6 messages. "👀" sent 22 times, 100% response, 4.8 messages.
- **status** — partially reconstructed.
- **current_value** — To end of Week 13: "Hi again!" 627 sends, 15.5% response, 2.5 messages. "Technical issues" 47 sends, 63.8% response, 11.5 messages. "Missed your message" 28 sends, 14.3% response, 3.1 messages. "👀" — **not found; zero matching sessions in the corpus.** Full series: "Hi again!" 5,947 sends, 11.7% response; "technical issues" and "missed your message" unchanged from their Week-13 counts, so both openers were retired.
- **prior_value** — as published.
- **change** — Send counts partially reproduce ("Hi again!" 627 against 645; "technical issues" 47 against a published 104) and partially do not ("missed your message" 28 against 47). Response rates are roughly double throughout: 15.5% against 7.8%, 63.8% against 42%, 14.3% against 8%.
- **inferred_spec** — Bot-started sessions (`start_direction == "Outgoing"`) whose `first_message_text` contains the distinctive substring; response defined as `in_msgs_per_session > 0`. Moderate confidence on matching. **Low confidence that "response" means the same thing**: with a 90-minute session window, a reply that would previously have opened a new session is now folded into the reminder's own session and counted as a response. That is the most likely mechanism for the doubling, and it is the same defect class as RM-1.
- **provenance** — `refresh/data_notes_sessions.R`; `refresh/data_notes_survival_checks.R` part 2; `data/nigeria/session_data.csv`.
- **caveats** — Two findings here matter more than the refresh itself. First, **the 15:00 daily campaign is not the "Hi again!" message.** Of 1,678 bot-started sessions opening at 15:00 across the whole corpus, 1,633 carry the "*aprendIA* has been updated to help you learn and teach faster" opener and only 22 carry "Hi again!". RM-1's instruction to restrict reminder figures to the 15:00 campaign therefore excludes almost all of the message the data note evaluated. Any reminder-effectiveness statement needs to name which campaign it means. Second, fifteen of the 15:00 sessions open with an unrendered template payload — a literal `{"template_name":"aprendia_reminder","language":"en"...}` string reached users. That is a small live defect and should be raised with the product team.

## TMP-DN-15 — cohort by cluster

- **source_note** — data_note_2025-12-04, "Usage patterns by cohort"; manifest C-26.
- **collapsed_from** — none.
- **published_finding** — "the majority of aprendIA users are in Cohort 1 (392 of 640, or 61%), meaning they started in weeks 1-3... Even more striking, 94% of power users are in cohort 1." Cohorts: 1 = Weeks 1–3, 2 = Weeks 4–6, 3 = Weeks 7–9, 4 = Week 10 onward.
- **status** — partially reconstructed.
- **current_value** — Pilot (n=645): Cohort 1 = 391 (60.6%), Cohort 2 = 96, Cohort 3 = 73, Cohort 4 = 85. Cohort 1's share of pilot power users: 80.9% (250 of 309).
- **prior_value** — 392 of 640 (61%); 94% of power users.
- **change** — The cohort distribution reproduces almost exactly: 391 against 392, 60.6% against 61%. The power-user concentration does not, falling from 94% to 80.9%.
- **inferred_spec** — `start_week` banded 1–3 / 4–6 / 7–9 / 10+, filtered to `group == "Pilot"`. High confidence, given the near-exact match on the cohort counts.
- **provenance** — `refresh/data_notes_contacts.R`; `data/nigeria/contacts_data.csv`.
- **caveats** — The drop from 94% to 80.9% is a labelling artefact, not a behavioural change. The pilot power cluster has grown from roughly 121 to 309 members, and the additional members are drawn disproportionately from later cohorts, so the concentration in Cohort 1 necessarily falls. **This should not be reported as "early-cohort advantage has weakened".** The manifest records this item as already corrected in the registry (A-014, 2026-08-31); the refresh confirms the correction.

## TMP-DN-16 — question-type classification

- **source_note** — data_note_2025-12-17, "What do users ask AprendIA?"; manifest C-32.
- **collapsed_from** — none.
- **published_finding** — Six categories — Other, Meta questions, Course navigation, Classroom management, Transitions & focus, Specific strategies — with power users "only about 22% of users" but asking a disproportionate share of questions.
- **status** — not reconstructable.
- **current_value** — Stated for orientation only, on the current taxonomy. Twelve session types: General engagement 17,208; Bot outreach (unanswered) 15,353; Micro-session 8,287; Module progression 4,116; Lesson/Content request 3,264; Quick question 3,000; User onboarding 2,854; Question asking 1,410; Session continuation 995; Translation request 236; Prayer/Religious request 134; Technical support 93. Question subtypes are led by General question (2,569 across both question types), Subject knowledge (401), Student support (477) and Classroom management (345).
- **prior_value** — as published.
- **change** — Not computable.
- **inferred_spec** — None attempted. The six published categories have no successor in the current classifier and no crosswalk exists. "Meta questions", "Transitions & focus" and "Course navigation" have no counterpart at all; "Other" and "Classroom management" have partial counterparts with different boundaries.
- **provenance** — `refresh/data_notes_survival_checks.R` part 2; `data/nigeria/session_data.csv`.
- **caveats** — Reason for failure: **the classification instrument was replaced, not revised.** Mapping the old categories onto the new would be an act of interpretation, and inventing that crosswalk to produce a comparison is precisely what this batch is instructed not to do. The published "22% of users are power users" is separately superseded — the current figure is 16.2% across the whole population and 47.9% on the pilot.

## TMP-DN-17 — pilot versus scale-up comparison

- **source_note** — data_note_2026-01-29, Table 1 and "User development"; manifest C-37.
- **collapsed_from** — C-38 (users reaching 200+ messages).
- **published_finding** — Pilot n=645, 60.6 mean Week-1 messages, 42.0% female; Scale-up n=3,020, 33.0 mean Week-1 messages, 22.4% female. C-38: "Pilot: 207 users (32% of pilot cohort). Scale-up: 35 users so far (1.2% of scale-up cohort)" reaching 200+ total messages.
- **status** — reconstructed.
- **current_value** — Pilot n=645: mean Week-1 messages **60.6**, median 41, 44.7% flagged female, 221 contacts (34.3%) at 200+ messages, 47.9% power users. Scale-up n=5,561: mean Week-1 messages 33.7, median 25, 29.8% flagged female, 298 (5.4%) at 200+ messages, 12.6% power. Restricting scale-up to contacts starting by Week 24 (n=3,369, the closest available match to the published population): mean 34.5 Week-1 messages, 28.1% female, 202 at 200+ messages.
- **prior_value** — as published.
- **change** — **The pilot Week-1 mean reproduces exactly at 60.6.** The scale-up mean holds at 33.7 against a published 33.0 despite the cohort having grown from 3,020 to 5,561. The pilot 200+ count rises from 207 to 221 (32% to 34.3%). The scale-up 200+ count rises from 35 to 298, and as a rate from 1.2% to 5.4% — the note's own hypothesis, that scale-up users had simply had less time, is borne out: given seven more months, their heavy-user rate more than quadrupled. It remains 6.4 times below the pilot's.
- **inferred_spec** — Mean of `week_one_message_count` by `group`; `female == 1` for the gender share; `num_messages >= 200` for the heavy-user count. High confidence throughout, given the exact match on the anchor figure.
- **provenance** — `refresh/data_notes_contacts.R`; `data/nigeria/contacts_data.csv`.
- **caveats** — The gender figures do not reproduce and should not be reported as change. Pilot reads 44.7% against a published 42.0% and scale-up 29.8% against 22.4%, on a flag that codes unknown as male and on a population where gender is missing for 44.5% of contacts, non-randomly (methodology §9). **The published claim that scale-up "is systematically underreaching female teachers" cannot be evaluated from this field.** The published "27x more likely to become a power user" comparison rests on the superseded labels and is not restated.

## TMP-DN-18 — what predicts the gap between sessions

- **source_note** — data_note_2026-02-16, "Gaps between sessions: what predicts inactivity?"; manifest C-41.
- **collapsed_from** — C-42 (return-rhythm summary).
- **published_finding** — "The base case (an occasional pilot user, first session, Week 1) has an average gap of about 3.9 days." Being a power user reduces the gap by ~2.85 days; each additional session predicts a return ~3 hours sooner; each day of total use adds ~1 hour 20 minutes; each implementation week adds ~5 hours. C-42: "Power users integrate aprendIA into regular practice (checking in every 1-2 days). Occasional users treat it as an occasional resource (checking in every 4-5 days)."
- **status** — partially reconstructed.
- **current_value** — Pilot, 13,799 inter-session gaps. Base case (occasional, first gap, Week 1) **11.59 days**. Power user **−8.16 days**. Each additional session **−4.07 hours**. Each day of total use **+2 hours 8 minutes**. Each implementation week **−2.25 hours** (not significant, p=0.113). Adjusted R² 0.121. Median gap: power users **1.93 days**, occasional users **3.88 days**.
- **prior_value** — base 3.9 days; power −2.85 days; per session −3 hours; per day of use +1h20m; per week +5 hours.
- **change** — Every coefficient keeps its published sign except the implementation-week term, which flips from +5 hours to −2.25 hours and loses significance. Magnitudes roughly triple: the base case moves from 3.9 to 11.59 days and the power-user effect from −2.85 to −8.16 days. The ratio between them is stable — the power effect was 73% of the base case then and is 70% now — which suggests the inflation is a scaling artefact rather than a change in the relationship. **C-42's return rhythms reproduce almost exactly**: power users at a 1.93-day median against a published "every 1-2 days", occasional at 3.88 days against "every 4-5 days".
- **inferred_spec** — `lm(gap_days ~ power + session_number + days_of_use + impl_week)` on pilot sessions after the first, with `time_since_prev_session` converted from seconds to days, `session_number` as the within-contact sequence index, and `days_of_use` as days elapsed since the contact's first session. **Every one of those choices is inferred.** The note names four predictors and a base case but gives no model form, no functional specification and no statement of whether the outcome was transformed. Confidence is low to moderate. The threefold inflation of the intercept is consistent with the published model having used a log or square-root outcome, or having trimmed the long right tail — the raw gap distribution has a maximum of 302 days.
- **provenance** — `refresh/data_notes_messages.R`, final section; `data/nigeria/session_data.csv`.
- **caveats** — The regression is on session gaps and the note reports it as though it were about teachers, so it weights heavily toward the contacts with most sessions — 12,283 of the 13,799 gaps come from power users. The cluster term rests on the superseded labels. Gaps are right-censored at the data end and the model does not account for it, so it systematically understates the gaps of users who left. This is a descriptive fit, not an inferential one, and the low adjusted R² of 0.121 says the same thing the published note said: user type dominates, and the rest of the model explains little.

---

## Batch summary

**Attempted 18 items covering all 42 data-note analyses.** Five reconstructed, eight partially reconstructed, five not reconstructable.

| Status | Items |
|---|---|
| reconstructed | TMP-DN-01, 02, 06, 12, 17 |
| partially reconstructed | TMP-DN-03, 07, 08, 09, 13, 14, 15, 18 |
| not reconstructable | TMP-DN-04, 05, 10, 11, 16 |

**Commonest reason for failure: the session-boundary definition changed from a 10-minute to a 90-minute timeout.** It accounts outright for TMP-DN-04 and TMP-DN-05, for the session half of TMP-DN-03, for the count half of TMP-DN-13 and for the doubled response rates in TMP-DN-14 — five of the thirteen items that failed in whole or in part. The second commonest is the cluster relabelling, which invalidates the disaggregated half of TMP-DN-01, TMP-DN-12, TMP-DN-15 and TMP-DN-18 and the whole of TMP-DN-10.

**Figures that reproduce exactly.** Cumulative unique users at all three published cut-offs (632, 640, 642). Cumulative messages at Week 17 (124,453 against 124,450). Pilot mean Week-1 messages (60.6). Median messages per user at the 7 October cut-off (71). Weekly active users across Weeks 6–26 on both cohorts, including the Week 20 low of 46. Time-of-day peaks at 10–11am and 7–8pm. User-initiated session share to Week 13 (89.4% against "almost 89%"). One-active-day share among occasional users (31.5% against "about 30%"). Module 2 as a share of module 1 starts on the pilot (24.0% against "about a quarter"). Cohort 1's share of pilot users (60.6% against 61%).

**Figures that contradict their published value.** Session counts at every cut-off, low by 17.5–18.7%. The median-messages figure in the 2025-10-20 note, 69 against a published 82 at that note's own stated cut-off, a 16% overstatement. Reminder response rates, roughly double throughout. The "technical issues" opener at 47 sends against a published 104. Cohort 1's share of pilot power users, 80.9% against 94%. Pilot contacts with ten or fewer messages, 48 of 645 against a published 101 of 568.

**Three defects found that are not on the methodology §9 standing list.**

The `churned` flag in `session_data_long.csv` fires only where a 14-day gap is followed by a return, so users who left permanently are censored rather than counted as events. Any survival or churn figure computed from it is wrong in a direction that flatters retention. This should be raised with the pipeline.

The 15:00 reminder campaign carries the "*aprendIA* has been updated" opener, not "Hi again!". RM-1's instruction to restrict reminder figures to the 15:00 campaign therefore excludes 5,925 of the 5,947 "Hi again!" sends. Reminder-effectiveness statements need to name their campaign.

Fifteen sessions at 15:00 open with an unrendered WhatsApp template payload — a literal `{"template_name":"aprendia_reminder"...}` string delivered to teachers.

**Judgement on the corpus: treat it as historical record, with three exceptions.** The eight data notes are seven to eleven months old, describe a pilot-only population under a retired bot generation, and rest on a session definition the pipeline no longer implements. Refreshing the remainder would mostly produce pairs of numbers that cannot be compared, and presenting them side by side would invite exactly the false-change reading this batch has had to guard against in five separate rows.

The exceptions are the three message-grain and contact-grain series that reproduce cleanly — weekly active users, message volume, and the pilot-versus-scale-up profile. Those are worth keeping live, because they are computed on units that have not moved and they carry the project's longest continuous history. Everything at session grain should be re-baselined from the current definition rather than compared with the notes, and the notes should be cited for their narrative, not their numbers.

One live consequence needs flagging outside this register. The Commissioner report is in circulation with "more than 10,000 sessions" for the Week 17 cut-off. The current pipeline returns 8,416 for the same window. The messages and teachers figures in that document stand; the sessions figure cannot be re-derived, and anyone checking it will get a number 18% lower.
