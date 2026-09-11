# Field reliability survey — calculated fields across the Nigeria pipeline

*7 September 2026. Covers every calculated field in `clean_message_data`, `session_data`, `session_data_long` and `contacts_data`. Method: read the derivation in source, classify by what the calculation reads, then test the field's behaviour over time against the message record.*

---

## Headline: the selection and module detectors are not unreliable, they are dead

Every detector that matches the bot's own template strings returns **zero from May 2026 onward**. Not "less often" — zero, across 161,318 Nigeria messages since 1 May.

Monthly counts of non-zero rows, Nigeria, `clean_message_data`:

| month | messages | given_options | select_course | select_question | select_classroom | select_maths | select_reading | any module start |
|---|---|---|---|---|---|---|---|---|
| 2025-10 | 24,549 | 123 | 100 | 25 | 72 | 38 | 48 | 319 |
| 2025-11 | 38,697 | 28 | 40 | 8 | **4** | **4** | **4** | 572 |
| 2026-01 | 135,972 | 470 | 351 | 117 | **7** | **3** | **6** | 1,729 |
| 2026-03 | 23,232 | 26 | 28 | 5 | **0** | **0** | **0** | 566 |
| 2026-04 | 16,262 | 31 | 17 | 8 | 0 | 0 | 0 | 143 |
| 2026-05 | 47,621 | **0** | **0** | **0** | 0 | 0 | 0 | **26** |
| 2026-06 | 67,995 | **0** | 1 | **0** | 0 | 0 | 0 | 14 |
| 2026-07 | 33,199 | **0** | **0** | **0** | 0 | 0 | 0 | 19 |
| 2026-08 | 12,503 | **0** | **0** | **0** | 0 | 0 | 0 | 10 |

**There are two cliffs, not one.**

The emoji course selectors — `select_classroom_mgmt`, `select_maths`, `select_reading` — died around **November 2025**, when the bot stopped echoing `Reading 📚` / `Math ➕` / `Classroom 📘` in the form the matcher expects. They have been effectively zero for ten months.

The text-prefix detectors — `given_options`, `select_course`, `select_question` — and the fourteen module-start flags died at the **April–May 2026 bot transition** (`cutover_dating.md`: 5 Apr – 18 May).

**The module flags fail in a particularly misleading way.** `has_start_phrase` *rises* across the transition — 357 in April, 1,625 in May, 2,634 in June. The bot is still announcing module starts. But the module-start flags additionally require the bot's exact module titles (`functions/message_processing.R:110–119` matches "Module 1" plus "Reading|What is Reading", "Building the Foundation", "Language.*Sounds.*Print"). The titles changed; the flags went to zero while the underlying behaviour increased.

**A consequence worth stating plainly.** The `which_course` KNOWN BUG comment at `functions/session_classification.R:77` prescribes a fix: use `select_reading` / `select_maths` / `select_classroom_mgmt` instead. Those three have been dead since November 2025. The documented remedy points at fields that do not work either.

---

## The tiers

Fields are classified by **what the calculation reads**, because that predicts how it fails.

**A — Structural.** Timestamps, counts, identifiers, and arithmetic over them. No text matching, so no exposure to bot wording. These are the trustworthy two-thirds of the pipeline.

**B — Bot-template detectors.** Match strings the bot emits. They are version-pinned by construction: when the bot's wording changes they return zero silently, and nothing distinguishes "did not happen" from "no longer detected". Every field in this tier is confirmed dead from May 2026.

**C — Teacher-text detectors.** Match the teacher's incoming messages only, with a direction filter. Sound in principle. In practice the three that exist are also dead, for the same drift reason.

**D — Mixed-source detectors.** Match across the full session transcript without distinguishing speaker. Broken by design: they attribute the bot's words to the teacher.

**E — Classified.** Rule-based session typing. Inherits D's inputs in places; separately unvalidated (the 55.3% figure is agreement between two passes, not accuracy).

**F — Cluster outputs.** Downstream of everything above, and re-fit on each run.

---

## Register

### `clean_message_data` — 81 columns

**Raw from Telerivet (22):** `date`, `message`, `message_type`, `direction`, `status`, `error_message`, `time_sent`, `last_updated`, `starred`, `media_ur_ls`, `source`, `service_name`, `user_account`, `contact_id`, `message_id`, `broadcast_id`, `external_id`, `reply_to`, `row_id`, `type`, `recording`, `reply_to_message_id`.

Note `status`: ran at 100% "Service Error" Nov 2025 – Jan 2026, 108,221 messages. Any filter on `status == "Received"` silently drops five months.

**Tier A (31):** `time_corrected`, `hour_num`, `weekday`, `user_phone_country`, `msg_emoji_count`, `msg_rcvd_emoji_count`, `msg_sent_emoji_count`, `msg_url_count`, `msg_length`, `msg_length_rcvd`, `msg_length_sent`, `impl_day`, `impl_week`, `message_num`, `total_messages`, `first_message`, `time_lapse`, `hrs_lapse`, `day_lapse`, `wk_lapse`, `message_day`, `message_week`, `last_message`, `time_btwn_msgs`, `new_session`, `session_id`, `msgs_per_day`, `msgs_per_wk`, `sessions_per_wk`, `session_length`, `group`, `country`.

Standing gotcha: `hour_num` is Lagos time, `session_start` is UTC. Cost us a wrong correction in September.

**Tier B — dead from May 2026 (20):** `given_options`, `select_course`, `select_question`, `has_start_phrase`, `has_completion`, `has_quiz`, and all fourteen `*_mod*_start` flags.

`given_options` matches one literal string, "Can I support you with something specific?", with **no direction filter** (`functions/data_cleaning.R:139`). `select_course` and `select_question` match string prefixes, also with no direction filter.

**Tier C — correct construction, dead since Nov 2025 (3):** `select_classroom_mgmt`, `select_maths`, `select_reading`. These do filter on `direction == "Incoming"`, which is why the `which_course` comment recommends them.

**Needs a trace (4):** `female`, `male`, `msg_sticker`, `message_corrected`.

### `session_data_long` (27) and `session_data` (21)

Tier A throughout, other than the text carriers `first_message_text`, `all_messages`, `first_user_messages`, which are inputs rather than measures. `gap_secs`, `churned`, `churned_time`, `churned_msg_day`, `churned_msg_week`, `reactivated` are all timestamp arithmetic.

### `data/nigeria/session_data.csv` — adds 15

**Tier E (4):** `engagement_level`, `session_type`, `subtype`, `module_number`.

**Tier D (5):** `started_with_reminder`, `course_selected`, `which_course`, `completed_quiz`, `asked_question`.

Failure rates against hard invariants, measured 7 Sep on 57,081 sessions:

| field | invariant | violations |
|---|---|---|
| `asked_question` | requires ≥1 incoming message | 13,991 (24.5%) |
| `which_course` | requires ≥1 incoming message | 5,869 (10.3%) |
| `started_with_reminder` | session must start Outgoing | 947 (1.7%) |
| `completed_quiz` | requires ≥1 incoming message | 4 |
| `course_selected` | requires ≥1 incoming message | 0 |

`asked_question` traces to `functions/session_classification.R:54`: when the teacher sent nothing, `first_user_msg` falls back to the session's first message, which is the bot's. The guard that would prevent this already exists at line 185 and was applied to session typing but not to the flag. Its pattern also lacks word boundaries — `wa`, `ina`, `who` match inside "want", "thinking", "whole".

`course_selected` passes every invariant and is still wrong: it matches the bot's menu strings (`line 73`), so it fires when the menu is displayed rather than when a teacher selects.

**Tier F (6):** `cluster`, `cluster_group`, `cluster_label`, `cluster_order`, `cluster_group_label`, `cluster_group_order`.

### `data/nigeria/contacts_data.csv` — 69 columns

Aggregations inherit their source's tier.

**A-derived (25):** `num_messages`, `num_sessions`, `avg_time_btwn_msgs`, `interaction_ratio`, the five emoji and message-length averages, `week_one_message_count`, `week_one_session_count`, `week_one_days_active`, `first_session_length`, `avg_interaction_ratio_week_one`, `day_one_message_count`, `day_one_session_count`, `returned_within_week`, `days_until_second_session`, `end_first_week`, `churn_count`, `reactivate_count`, `start_time`, `start_week`, `n_bot_outreach_sessions`.

`n_bot_outreach_sessions` is A rather than E: it counts zero-incoming sessions, and the invariant that `session_type == "Bot outreach (unanswered)"` ⟺ `in_msgs == 0` holds in both directions with no violations.

**B-derived — dead from May 2026 (22):** `given_options`, `select_course`, `select_question`, the fourteen module-start flags, `classroom_modules`, `maths_modules`, `reading_modules`, `asked_question_week_one`, `selected_course_week_one`.

`asked_question_week_one` is built from `select_question`, not from `asked_question` (`functions/data_aggregation.R:180`) — so it belongs to the dead tier, not the mixed-source one.

**C-derived — dead since Nov 2025 (3):** `select_classroom_mgmt`, `select_maths`, `select_reading`.

**D-derived (2):** `pct_sessions_with_reminder`, `ever_completed_quiz`.

**E-derived (6):** `n_module_sessions`, `n_question_sessions`, `n_lesson_sessions`, `n_onboarding_sessions`, `pct_substantive_sessions`, `n_session_types`.

**F (6):** the cluster columns.

---

## Correction to the headline above (same day)

The monthly table masks two things, found when validity windows were computed per field rather than per month.

**Eighteen fields are dark, not twenty-three.** Five still fire: `has_start_phrase` (last 2026-09-04), `has_completion` (09-02), `has_quiz` (09-03), `reading_mod1_start` (09-02) and `maths_mod1_start` (08-12). Those are degraded — volume collapsed but not to zero. "Zero from May 2026" was too strong and applies to the selection family and most module flags, not to all of them.

**"Live" must not be read as "working" (Philip, 2026-09-07).** Liveness and correctness are independent. A dark field is proved broken; a live field is merely unclassified. `which_course` fires constantly and is wrong on at least 17.4% of sessions; `asked_question` fires 13,991 times on sessions with no teacher message. Live-and-wrong is the normal case here, not the exception.

Spot-checked on `reading_mod1_start`, the healthiest-looking survivor: 851 fires before the transition, 36 after. Of twelve post-transition fires read directly, at least three are false positives — two onboarding confirmations, and one message reading "🌱 Module 1: Creating Safety and Predictability", a classroom-management module flagged as a reading module start. So it is under-firing by roughly 95% *and* misfiring on about a quarter of what remains.

The sample also explains the mechanism and gives the rebuild its starting material: the course is now *Building Strong Readers* and module 1 is *"How We Learn to Read"*, where before the transition it was *"What is Reading?"*. The detector requires "Module 1" plus "Reading", so it survives by coincidence of wording rather than by design.

**Consequence for this survey: the five live fields are unvalidated, not sound.** They need precision and recall against the gold standard exactly as much as the dark ones need windows. Nothing in this document licenses treating them as trustworthy.

**Two never worked.** `reading_mod5_start` has fired exactly once in thirteen months (2025-09-08). `maths_mod5_start` eight times, last 2025-11-15. That is not drift; it is a detector born broken and never checked. A fourth failure mode, and the only one a drift monitor would not catch — you cannot detect a drop from a level that never existed.

### Validity windows, Nigeria

| field | fires | first | last | days dark at 2026-09-07 |
|---|---|---|---|---|
| `select_reading` | 228 | 2025-08-20 | 2026-01-23 | 227 |
| `select_classroom_mgmt` | 353 | 2025-08-20 | 2026-01-30 | 220 |
| `select_maths` | 231 | 2025-08-20 | 2026-02-11 | 208 |
| `select_question` | 347 | 2025-08-16 | 2026-04-24 | 136 |
| `given_options` | 1,362 | 2025-08-16 | 2026-04-28 | 132 |
| `select_course` | 1,066 | 2025-08-20 | 2026-06-05 | 94 |
| `classroom_mod1_start` | 2,322 | 2025-08-20 | 2026-04-30 | 130 |
| `classroom_mod2_start` | 215 | 2025-08-21 | 2026-04-22 | 138 |
| `classroom_mod3_start` | 123 | 2025-08-21 | 2026-04-23 | 137 |
| `classroom_mod4_start` | 87 | 2025-08-23 | 2026-03-30 | 161 |
| `reading_mod2_start` | 83 | 2025-08-22 | 2026-03-03 | 188 |
| `reading_mod3_start` | 45 | 2025-08-24 | 2026-02-01 | 218 |
| `reading_mod4_start` | 24 | 2025-09-03 | 2026-02-03 | 216 |
| `reading_mod5_start` | **1** | 2025-09-08 | 2025-09-08 | 364 |
| `maths_mod2_start` | 123 | 2025-08-20 | 2026-04-22 | 138 |
| `maths_mod3_start` | 54 | 2025-08-23 | 2026-04-23 | 137 |
| `maths_mod4_start` | 43 | 2025-08-21 | 2026-03-20 | 171 |
| `maths_mod5_start` | 8 | 2025-09-02 | 2025-11-15 | 296 |
| `reading_mod1_start` | 887 | 2025-08-20 | 2026-09-02 | live, degraded |
| `maths_mod1_start` | 792 | 2025-08-20 | 2026-08-12 | live, degraded |
| `has_start_phrase` | 17,711 | 2025-08-15 | 2026-09-04 | live |
| `has_completion` | 3,591 | 2025-08-20 | 2026-09-02 | live |
| `has_quiz` | 2,957 | 2025-08-20 | 2026-09-03 | live |

---

## The plan

**Founding principle (Philip, 2026-09-07): a dark field is not wrong, it is bounded.** `classroom_mod1_start` fired 2,322 times between August 2025 and April 2026 and every one of those is a true record. Deleting it destroys real history to tidy a boundary. What was missing was never the data — it was the metadata saying when the field was valid.

**Corollary: never repair a dark field in place.** If `select_course` is made to match the current templates, that one column then means "matched the old template" for 2025, "nothing" for mid-2026, and "matched the new template" thereafter — three regimes in one name, undocumented, and every historical comparison across it silently wrong. Freeze the old field with its window; create a new versioned field alongside.

### What "retire" means, mechanically — settled 2026-09-08

**Retirement is a flag on the column, never a deletion of the derivation code.** The pipeline rebuilds from raw on every run; `01_clean` recomputes everything. Delete the derivation and the next full run loses the historical values too — `classroom_mod1_start`'s 2,322 real fires exist only because that code still runs. Keep the code, keep computing, mark the column not-for-use after its `valid_to`. Getting this wrong destroys precisely the history the founding principle exists to protect.

**Two reclassifications follow from that.** `has_start_phrase`, `has_completion` and `has_quiz` match generic bot phrases rather than course or module titles, so they never drifted — 17,711 fires, still live. They are also intermediates feeding the module flags, not reported fields. They belong in tier D, and they should be kept as raw material for the rebuild rather than retired with the rest.

**And one genuine judgement call, Philip's.** `reading_mod1_start` and `maths_mod1_start` run at roughly 5% of prior recall with about 25% false positives. Retiring them leaves the pipeline with zero module signal of any kind. The recommendation is to retire — bad data is worse than none — but this is a decision, not a consequence of the survey.

`reading_mod5_start` retires either way. The open question is not the field: does module 5 exist in the reading course, and has anyone reached it? If it does, that single fire in thirteen months is a finding about the funnel.

### Phase 0 — record the windows. Do this first.

Write first-fire and last-fire dates for all 23 detectors into the codebook, and a `valid_from` / `valid_to` note beside each in the data dictionary. Mechanical, an hour, and until it exists every other decision is being made without the metadata. Nothing else in this plan is safe before it.

### Phase 1 — stop the bleeding. No rebuilds.

Restrict clustering to tier-A features only. Not "exclude the known-bad ones" — tier A is era-invariant by construction (counts, timestamps, ratios), so it cannot develop this failure the next time the bot changes. Everything else comes out.

Pull or date-bound any dashboard element standing on a dark field. A chart is either withdrawn or carries "valid to 30 April 2026" on its face.

### Phase 2 — classify each field, then act. Three outcomes, not two.

**Dark → retire with a window.** Freeze the implementation, record `valid_to`, stop producing it forward. Applies to the eighteen.

**Dark but the measure still matters → retire *and* rebuild under a new name.** Course selection and module starts are still things we need to know. `select_course_v2`, `classroom_mod1_start_v2`, each with its own `valid_from`. Blocked on knowing the current templates — either Bianca's canonical scripts or an inventory recovered from outbound messages.

**Live but wrong → repair in place, no window needed.** The tier-D five: `asked_question` (line 54 fallback plus word boundaries), `which_course`, `course_selected`, `started_with_reminder`, `completed_quiz`. These are not bounded, they are incorrect, and repairing them changes no historical meaning because the meaning was never right.

`reading_mod5_start` and `maths_mod5_start` are a separate case: retire without rebuilding until someone establishes whether module 5 exists in those courses at all.

### Phase 3 — make recurrence impossible rather than unlikely.

Hard-invariant gates on the seven that already pass, growing as each tier-D repair lands.

A drift monitor: monthly non-zero count per detector, logged append-only, alerting on a drop to zero. It would have caught all eighteen within a month rather than between four and twelve.

A birth check, which drift cannot provide: any new detector must fire above an agreed floor in its first month or be treated as broken on arrival. `reading_mod5_start` fired once, thirteen months ago, and nothing ever asked why.

And a standing rule: no new detector without a declared validity window and a drift check attached at the point it is written.

### Phase 4 — remove the class.

Bot-emitted structured events. Every failure in this survey is a string the bot stopped sending, and none of it recurs if the bot reports what it did instead of us inferring it from what it said.

### Who decides what

Philip: which measures still matter, and therefore what gets rebuilt. Bianca: current templates, and whether structured events are feasible. The retire/repair split is determined by the table above and needs no judgement.

---

## What follows

**The clustering is the urgent consequence.** `clustering_exclude_vars` currently drops four fields. On this survey, 25 of roughly 53 clustering features are B-, C- or D-derived, and the B and C sets are structurally zero for every contact who joined after May 2026. Contacts are therefore being clustered partly on features that encode *when they joined* rather than how they behaved. That is a sufficient explanation for the instability the persistence design was written to solve — the power-user share moving 36% to 47.9% on an unchanged population.

**Template drift needs its own detector.** Every failure in tiers B and C is the same failure: a string the bot stopped sending. A monthly non-zero count per detector, logged and alerted on a drop to zero, would have caught all twenty-three of these within a month rather than after ten. This is the drift tier, and it matters more here than the hard invariants — the dead fields violate no invariant at all, because zero is always internally consistent.

**Retirement is now a defensible option for tiers B and C**, which was not true before this survey. Twenty-three fields have returned zero for between four and ten months. They are not repairable by better patterns; they encode a bot that no longer exists. The choice is to rebuild them against the current templates, replace them with bot-emitted structured events, or delete them.

**Do not fix `which_course` as documented.** Its prescribed remedy depends on three fields that died in November 2025.
