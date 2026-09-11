# Findings register — phase 2

> ## 🔒 FROZEN — 2026-09-03, by Philip
>
> This register is frozen. From this point, **no row changes silently.** Any alteration is
> recorded as a dated revision stating what changed and why — never edited in place.
>
> The freeze is what makes this design's guarantee auditable rather than asserted: every
> finding here was produced *before* any qualitative claim was matched to it, and from now on
> that ordering can be checked against a timestamped state rather than taken on trust.
>
> **Phase 7 must report the number of post-freeze revisions.** A register with three reads very
> differently from one with thirty.
>
> Pre-freeze corrections — the restatement adjudication, the register adjudication, and the
> reminder re-derivation — are all *below* this line and are part of the frozen state, not
> revisions to it.

*Built 2026-09-03. **Blind to the claim set** — every finding here was produced before any qualitative claim was matched to it. **Not frozen.** Freezing is Philip's decision; once frozen, no row may be revised without the revision being logged.*

**66 rows, QF-001 to QF-066**, consolidated from 76 batch items by nine merges.

## The evidentiary class, and why it must survive downstream

Every row carries `blind-refresh` or `blind-registry`. Both are the **higher** evidentiary class, because the finding preceded the match and therefore cannot have been tuned to the claim it ends up serving. `blind-registry` is the stronger of the two: those questions were written by the product team, for product reasons, before the qualitative research existed.

`bespoke` appears only from phase 5 — tests written after a claim was read.

**A verdict resting on a blind finding and one resting on a bespoke test are not the same kind of evidence.** Any document reporting them without the label has destroyed the guarantee this whole design exists to provide.

## Per-row detail

This register is the index and the judgements. The full prose fields — `finding`, `value`, `prior_value`, `change`, `provenance`, extended `caveats` — live in the batch files, resolved by the `source_tmp_id` on every row:

| Prefix | File |
|---|---|
| `TMP-SB-` | `findings/refresh_script_backed.md` |
| `TMP-DN-` | `findings/refresh_data_notes.md` |
| `TMP-DR-` | `findings/refresh_drops.md` |
| `TMP-RQ-` | `findings/registry_now.md` |
| `TMP-CAL-` | `findings/calibration_checks.md` |

## Summary

| Origin | Rows | | Status | Rows |
|---|---|---|---|---|
| refresh, script-backed | 22 | | reconstructed | 24 |
| refresh, data notes | 18 | | partially reconstructed | 19 |
| refresh, drops | 9 | | not reconstructable | 6 |
| registry | 14 | | answered | 11 |
| calibration | 3 | | partially answered | 5 |
| | | | not answerable | 1 |

**No row carries `superseded by refreshed source`.** The drops batch assigned that status to five signals; all five proved to be merges rather than findings. Each is folded into the row that superseded it, with the drop's published value preserved as `prior_value`.

**44 of 66 rows (66.7%) carry at least one §9 defect.** Most common: non-random gender missingness (7), ST-1 session-definition change (7), OB-1/OB-2 (6), RM-1 (5), QI-2 (5), CH-2 (3), plus CF-1, CS-1, unconfirmed recall, no geographic identifier, no phone bridge.

**Inferential tests run: 3** — QF-019, QF-040, QF-054. Everything else is descriptive. **No multiple-comparison correction anywhere.**

---

## Rows — script-backed refresh (`blind-refresh`)

| QF | TMP | origin | status | §9 | finding |
|---|---|---|---|---|---|
| 001 | SB-01 | C-67 | reconstructed | OB-2, recall | 28,460 events / 4,445 contacts, up 4.7% on BN04 |
| 002 | SB-02 | C-68 | reconstructed | recall | Course tags absent on 40% of `module_complete` |
| 003 | SB-03 | C-69 | partially reconstructed | cutover | New-script onboarding 7→1,240 across cutover; old-script series not reproduced |
| 004 | SB-04 | C-70 | reconstructed | cutover | 2,709 old-only / 1,131 new-only / 542 both |
| 005 | SB-05 | C-71 | reconstructed | cutover | Course-taking 69%→46%, ad-hoc 29%→45% |
| 006 | SB-06 | C-72 | reconstructed | QI-2, no completions | 2,644 starters → 400 quiz → 240 module → 55 course (2.1%) |
| 007 | SB-07 | C-73 | reconstructed | CF-1, QI-2, pooled | Classroom converts at 8.4% against Reading's 19.5% |
| 008 | SB-08 | C-75 | reconstructed | QI-2, gender | Pilot completes at 9.3% against scale-up's 0.6% |
| 009 | SB-09 | C-77 | reconstructed | gender | 55 completers carry median 844 messages against 40 |
| 010 | SB-10 | C-78 | reconstructed | — | Course-blind recluster still places 54 of 55 completers high |
| 011 | SB-11 | C-79 | reconstructed | recall | 5.4% of 1,008 power users complete; Reading 23, Maths 22 |
| 012 | SB-12 | C-81 | partially reconstructed | OB-2 | 3,857 of 4,445 answer ≥1 onboarding question; 537 of 2,644 starters answered none |
| 013 | SB-13 | C-82 | partially reconstructed | OB-1 | Depth gap survives old script (82.9/70.7), vanishes new (72.7/72.1); sign flips |
| 014 | SB-14 | C-83 | reconstructed | OB-1 | 70.2% report limited or few materials; modal class size 50 |
| 015 | SB-15 | C-84 | reconstructed | gender | 3,444 report gender, zero conflicts, 2.0% disagree with the flag |
| 016 | SB-16 + DR-11 + DR-17 | C-43/44/45, C-49, C-95, C-101 | reconstructed | gender | 6,206 contacts; pilot 47.9% power against scale-up 12.6%, was 36%/1% |
| 017 | SB-17 + DR-16 | C-44, C-100 | partially reconstructed | — | Pilot power median tenure week 39 against scale-up 24; 50.5% against 0% reach week 38 |
| 018 | SB-18 | C-45 | reconstructed | — | Day-1 churn 15.5% pilot, 7.5% scale-up; scale-up fell 34.5 points |
| 019 | SB-19 | C-46 | partially reconstructed | gender | Script and published table do not correspond; scale-up OR 9.09 → 73.58 |
| 020 | SB-20 + DR-10 | C-50, C-94 | partially reconstructed | ST-1 | 56,950 classified sessions; day-80 cut 7,645 pilot / 31,910 scale-up |
| 021 | SB-22 | C-58 | reconstructed | CF-1 | Student support draws 25.9% of questions and no tagged module content |
| 022 | SB-23 | C-59 | reconstructed | — | 4.0% still active; onboarding-first 6.7% against micro-session 1.4% |

## Rows — data notes refresh (`blind-refresh`)

| QF | TMP | origin | status | §9 | finding |
|---|---|---|---|---|---|
| 023 | DN-01 + DR-01 | C-39 (+9), C-85 | reconstructed | — | Weekly actives reproduce exactly; pilot week 33 is 25, week 55 is 7 |
| 024 | DN-02 | C-36 (+3) | reconstructed | — | Weekly message volume reproduces on all four published figures |
| 025 | DN-03 + CAL-04 | C-30 (+2), C-105 | partially reconstructed | ST-1 | Users and messages reproduce exactly at week 17; sessions short 17.5% |
| 026 | DN-04 | C-40 (+3) | **not reconstructable** | ST-1 | Sessions per active user cannot be recovered; unit no longer exists |
| 027 | DN-05 | C-07 | **not reconstructable** | ST-1 | Session characteristics inflated 55–100% by the boundary change |
| 028 | DN-06 | C-08, C-105 | reconstructed | RM-1 | 10–11am and 7–8pm peaks reproduce; 15:00 spike is instrument artefact |
| 029 | DN-07 | C-09 | partially reconstructed | CH-2 | Pilot 31.6% never churned against a published 34% on nine weeks |
| 030 | DN-08 | C-33 (+2) | partially reconstructed | CH-2 | 31.5% of occasional users have one active day; KM tail does not reproduce |
| 031 | DN-09 | C-11, C-04 | partially reconstructed | — | Median 71 reproduces exactly at one cut-off; 69 against a published 82 at the other |
| 032 | DN-10 | C-13 | **not reconstructable** | — | October 2025 k-means profile; feature set undocumented |
| 033 | DN-11 | C-15 | **not reconstructable** | no phone bridge | CommCare registration match; permanent gap this cycle |
| 034 | DN-12 | C-27, C-16 | reconstructed | no completions | Pilot module 2 is 24.0% of module 1 starts; full population 3.7% |
| 035 | DN-13 | C-21, C-22 | partially reconstructed | ST-1 | User-initiated 89.4% to week 13, 70.0% across the full series |
| 036 | DN-14 | C-23 | partially reconstructed | RM-1, ST-1 | Reminder response rates roughly double; 15:00 campaign is not "Hi again!" |
| 037 | DN-15 | C-26 | partially reconstructed | — | Cohort 1 is 60.6% of pilot; power-user concentration 80.9%, not 94% |
| 038 | DN-16 | C-32 | **not reconstructable** | — | Question-type taxonomy replaced, not revised; no crosswalk |
| 039 | DN-17 | C-37, C-38 | reconstructed | gender | Pilot week-1 mean 60.6 reproduces exactly; scale-up 200+ rate quadruples |
| 040 | DN-18 | C-41, C-42 | partially reconstructed | — | Return rhythms reproduce (1.93 / 3.88 days); coefficients inflate threefold |

## Rows — drops refresh (`blind-refresh`)

| QF | TMP | origin | status | §9 | finding |
|---|---|---|---|---|---|
| 041 | DR-02 | C-86 | partially reconstructed | — | Scale-up week 14: 193 of 4,103 (4.7%) against a published 340 of 4,080 |
| 042 | DR-03 | C-87 | reconstructed | CH-2 | Net balance turns negative at week 27, four weeks earlier than published |
| 043 | DR-04 | C-88 | reconstructed | — | 3,369 scale-up teachers first appear across weeks 22–24 |
| 044 | DR-05 | C-89 | partially reconstructed | OB-2 | Repeat onboarding 66 or 208 teachers against a published 38 |
| 045 | DR-06 | C-90 | reconstructed | pooled funnel, no completions | Module 1→2 collapse reproduces at 9.1%; pilot converts at 26–38% |
| 046 | DR-07 | C-91 | partially reconstructed | CS-1 | Classroom 68.2% of course context but 30.0% of module progression |
| 047 | DR-09 | C-93 | partially reconstructed | — | Catch-all 58.3% of 4,410 on the drop's own denominator, up from 52.3% |
| 048 | DR-14 | C-98 | partially reconstructed | RM-1 | Scale-up occasional plateau at 1.23–1.38 sessions per week; gap 7.21 days |
| 049 | DR-15 | C-99 | **not reconstructable** | — | GMM-1 fit lost; no specification constructed deliberately |

## Rows — registry questions (`blind-registry`)

| QF | TMP | Q-ID | status | §9 | finding |
|---|---|---|---|---|---|
| 050 | RQ-01 | Q-001 | answered | recall, no completions | 496 of 645 pilot teachers (76.9%) never got past module 1 |
| 051 | RQ-02 + SB-21 | Q-006, C-51 | answered | — | Unanswered bot outreach is 27.0% of 56,950 sessions |
| 052 | RQ-03 | Q-007 | answered | — | Catch-all is 33.5% of 7,674 question and lesson-request sessions |
| 053 | RQ-04 + DR-08 | Q-010, C-92 | answered | — | Restarts are friction; rate is 18.9%, not the 41–44% assumed |
| 054 | RQ-05 + DR-13 | Q-020, C-97 | answered | — | Week-1 AUC 0.913, sensitivity 66.8%; no week-7 dip |
| 055 | RQ-06 + DR-12 | Q-021, C-96 | answered | — | ~90% agreement; sensitivity 43.1%, precision 86.5% at week 4 |
| 056 | RQ-07 | Q-022 | answered | RM-1 | No optimal gap: 18.6% under three days to 10.8% at 45–60 days |
| 057 | RQ-08 | Q-023 | partially answered | RM-1 | Power users respond at 14.6% against occasional users' 10.8% |
| 058 | RQ-09 | Q-024 | partially answered | RM-1 | Demand peaks at 10:00 and 20:00; Tuesday runs 2.2 times Saturday |
| 059 | RQ-10 | Q-041 | answered | — | Only 12.1% of module-starters asked a question first |
| 060 | RQ-11 | Q-044 | partially answered | no geo id | Troughs of 36 (29 Dec) and 72 (20 Jul); no calendar attribution made |
| 061 | RQ-12 | Q-062 | partially answered | QI-2, OB-2, gender | Women and men near parity among the 55.5% who report gender |
| 062 | RQ-13 | Q-012 | partially answered | no geo id | Pilot 205 → 29 → 139 → 30; seasonal in timing, structural in level |
| 063 | RQ-14 | Q-037 | **not answerable** | QI-2, recall | 63.1% of 609 sittings hold one question; instrument cannot answer |

## Rows — calibration (`blind-refresh`)

| QF | TMP | origin | status | §9 | finding |
|---|---|---|---|---|---|
| 064 | CAL-01 | C-102 | answered | — | 6,008 users against a reported 5,971, a 0.6% gap; four denominators differ by 1,761 |
| 065 | CAL-02 | C-103 | answered | ST-1 | 1.73 sessions per active user per week; the reported +6% is a rounding artefact |
| 066 | CAL-03 | C-104 | answered | ST-1, no phone bridge | Self-reported weekly use 42.2% against 4.5–23.1% observed |

---

## Reconciliation — nine merges

Six were flagged by the drops batch; three were found at consolidation.

1. **QF-053 = RQ-04 + DR-08.** Same measure, Classroom module restart rate. DR-08 ran no new analysis and cites RQ-04, which has the better specification — three definitions committed and tested. DR-08 contributes the published 41–44% as `prior_value`.
2. **QF-020 = SB-20 + DR-10.** Same measure, the classified session base. DR-10 confirms 56,950 independently and contributes drop 02's published 32,681.
3. **QF-016 = SB-16 + DR-11 + DR-17.** All three report the population and its cohort/cluster split. SB-16 is the computation. DR-11 supplies the ~33%/6–7% published pair; DR-17 the 4,851-contact base and an **unquantified 45-second latency caveat, carried into the merged row because it biases every engagement figure in the register downward by an unknown amount from an unknown date.**
4. **QF-055 = RQ-06 + DR-12.** DR-12 is arithmetic on RQ-06's confusion matrix, not a second measurement. Keeps DR-12's finding that the published signal conflates precision with sensitivity — 86.5% precision means roughly 1 early power label in 7 is wrong, not 4 in 10.
5. **QF-054 = RQ-05 + DR-13.** Same AUC and kappa series. DR-13 supplies the published 0.852 / 0.945 pair and the week-8 recommendation the rebuild does not support.
6. **QF-051 = RQ-02 + SB-21.** Same measure, session type by cohort — 13.1% against 5.2% module progression, 19.0% against 29.7% bot outreach, identical in both. RQ-02 better specified. SB-21's caveat that the surviving script filters to power users and does not facet by cohort is preserved. Filed under registry, its primary origin, though it carries a refresh origin too.
7. **QF-023 = DN-01 + DR-01.** *Not caught by the batches.* Both report pilot weekly active teachers on the implementation-week clock and agree to the teacher — week 13 is 274 in both, week 55 is 7 in both. Nominal definitions differ (any message sent or received, against having a session) and coincide because sessions derive from messages and both include bot outreach. DN-01 has the fuller series; DR-01 contributes drop 01's published 25 at week 33.
8. **QF-017 = SB-17 + DR-16.** *Not caught by the batches.* Both give pilot power median tenure week 39 and scale-up 24. SB-17 has the fuller distribution; DR-16 contributes the right-censoring finding — **no scale-up power user can reach week 38, because their observation ceiling is week 33, so the published comparison is not one.**
9. **QF-025 = DN-03 + CAL-04.** *Not caught by either batch, though both point at it.* Both compute cumulative teachers, messages and sessions to implementation week 17 and agree — 642 exactly, 8,416 exactly. DN-03 is better specified, covering weeks 13 and 15 too. CAL-04's peak-hours component is cross-referenced to QF-028 rather than duplicated. **Unresolved: the two differ by three messages at week 17 — 124,453 against 124,450. Trivial in size, but one of the two filters differs slightly and neither states which.**

## Splits preserved — five real differences

1. **QF-052 against QF-047.** Same subtype counts, different denominators: 33.5% of 7,674 sessions including lesson and content requests, against 58.3% of 4,410 excluding them. Neither is wrong.
2. **The denominator ladder runs to three, not two.** QF-021 uses the same six subtype counts — 477, 401, 345, 290, 185, 143 — over a denominator of 1,841 (named specific categories only), reporting student support at 25.9%. **So the same six numbers appear at 25.9%, 10.8% and 6.2% across three rows. This is the sharpest double-counting risk in the register**, and each of the three rows must name the other two.
3. **QF-008 against QF-061.** Both report a gender-disaggregated course funnel and look almost identical — women reach a quiz at 17.5% and 17.7%. Different populations: QF-008 uses the binary `female` flag, which collapses missing into "male/other" (1,081 women starters); QF-061 uses event-level `gender_reported` (1,029). Not comparable, and this is exactly why the registry premise about scale-up reaching 22% women does not reproduce.
4. **QF-034 against QF-045.** Both run on `{course}_mod{n}_start` and describe the module 1→2 drop, but QF-034 sums **starts** (a teacher can start a module up to 16 times) while QF-045 counts **unique teachers**. Hence 3.7% against 9.1%. Merging would manufacture a contradiction out of a unit difference.
5. **QF-026 against QF-065.** Both are sessions per active user per week. QF-026 is a failed reconstruction of a published series and belongs on the cannot-serve list; QF-065 is a clean computation on the current definition. Merging would move a usable number into a not-reconstructable row. ST-1's instruction working as intended: re-baseline, do not compare.

**Three shared sub-figures, cross-referenced rather than merged, and NOT independent corroboration:** QF-015's gender cross-check reappears verbatim inside QF-061; QF-006's funnel reach figures reappear inside QF-063; QF-014's gender counts reappear inside QF-061.

---

## CANNOT SERVE AS EVIDENCE — 7 rows

"We tried and could not establish this" is a real statement about the evidence base and belongs in the register. **No claim may be matched to any of these as though it were support. Phase 4 must treat a match here as equivalent to no match, and record it as such.**

- **QF-026** — sessions per active user. Unit no longer exists; recovery needs `01_clean` re-run at the old timeout, desynchronising every downstream file.
- **QF-027** — session characteristics by week. Same cause. Only the interaction ratio survives, being scale-free.
- **QF-032** — October 2025 k-means profile. Feature set documented nowhere in the repo.
- **QF-033** — CommCare registration match. Permanent gap this cycle; the phone bridge was declined 2026-09-03.
- **QF-038** — question-type classification. Instrument replaced, not revised; inventing a crosswalk was explicitly out of bounds.
- **QF-049** — GMM-1 profile. No specification constructed deliberately: a fresh mixture fit would look like corroboration and corroborate nothing. Recoverable work, belonging to Q-048.
- **QF-063** — quiz length and difficulty. QI-2 plus unmeasured recall. Its one partial survivor — the absence of a wrong-answer abandonment signal — is a negative finding and fairly robust to under-detection.

## PROVISIONAL — 15 rows, plus one in part

These produced numbers, and the numbers may be wrong.

**Reminder gradient — five rows.** The 15:00 campaign is not yet correctly identified (§9 RM-1 correction: it carries "*aprendIA* has been updated", not "Hi again!", so the restriction excludes 5,925 of 5,947 such sends). **Every reminder figure needs re-deriving, including the "no optimal gap" conclusion and the 18.6%→10.8% gradient.** Rows: QF-056, QF-057, QF-058 (reminder half only — the demand-side timing and weekday findings stand), QF-036, QF-048.

**Distrusted despite clean runs — three rows.** QF-022: `still_active` compares tenure week against the dataset maximum of 55, so it flags only contacts on the platform 53-plus weeks; **the apparent finding that module-starters are less likely to be active is an artefact and must not be reported.** QF-013: the new-script depth comparison flips sign against the published figure; OB-1 plausibly explains part of it. QF-003: the old-script series does not reproduce on any reading.

**Resting on the `churned` flag — three rows.** §9 CH-2 censors permanent leavers, so any retention figure built on it flatters retention. Rows: QF-029, QF-030, QF-042. **QF-061 is provisional in part** — its reactivation sub-figures (53.9% against 52.2%) rest on the same flag; its funnel and engagement figures do not.

**Four added at consolidation, flagged as such.** QF-019: refit from a written specification rather than refresh — a scale-up odds ratio of 73.58 with an intercept of 1.2e134 indicates near-separation, not an estimate. QF-018: day-1 churn is monotone decreasing in observation time and not comparable across data vintages. QF-046: §9 CS-1 — the selection half should not be cited until the `course_selected`/`which_course` contradiction is diagnosed. QF-007: §9 CF-1 — the fifth-course incoherence makes the whole row provisional even though it reproduces cleanly.

---

## Signature tests (§8a)

**QF-060 (Q-044) *is* the routine-anchoring signature test; QF-062 (Q-012) bears on it directly.** Both produced blind, both keep the higher class. §8a names only Q-012 in its evidentiary-hierarchy passage but names Q-044 as the test itself earlier; the register carries both. **Neither makes the calendar attribution**, because state term dates could not be sourced — so the signature test is currently a descriptive shape, not a test.

Candidates identified from row content alone, without reference to any claim. Flagged as candidates, not settled:

| Mechanism | Candidate rows |
|---|---|
| Never-onboarded | QF-012, QF-017, QF-018, QF-022 |
| Effort-averse | QF-006, QF-007, QF-045, abandonment component of QF-063 |
| Confidence-graduated | QF-048, QF-065, QF-040 |
| Programme-compliance-framed | QF-056, QF-057, QF-058 — **all five reminder rows are provisional, so this mechanism currently has no sound signature test** |
| Data-cost-constrained | **Nothing in the register bears on it.** The only row measuring session truncation is QF-027, which is not reconstructable. §8a records that 60% of implementation-research respondents cited running out of mobile data — the self-report reading exists and the behavioural reading does not. |

Any signature test needing a purpose-built computation is **bespoke** and must be counted separately.

---

## Unresolved at consolidation

**A cross-batch contradiction on churn counts — recorded, not corrected.** QF-029 (from `contacts_data.csv` `churn_count`) implies 4,863 teachers have ever churned and 2,879 have ever reactivated. QF-042 (from `session_data_long.csv` flags) reports 6,144 and 4,875 for what appear to be the same quantities — a gap of 1,281 on churn and 1,996 on reactivation. Neither batch saw the other's figure. Both rows already carry CH-2, but **this is a second and separate problem — two files disagreeing about the same flag — and should be raised with the pipeline alongside CH-2.**

**QF-062's series is probably mislabelled.** RQ-13's prose says "by implementation week" and gives pilot weekly actives of 122 at week 13, but QF-023 gives 274 for pilot at implementation week 13, and RQ-13's own method section says the second clock is the teacher's `message_week`. The series is almost certainly tenure-week and the label is wrong. The number is unchanged; the row carries the discrepancy.

**One overlap too close to call: QF-058 against QF-028.** RQ-09's calibration sub-figure — incoming message volume by hour, peaking at 10:00 and 20:00 — is the same measure as QF-028's time-of-day series, and RQ-09 explicitly cites the data note and Commissioner report it reproduces. Kept apart because QF-058's actual finding is session starts by hour and weekday plus reminder send timing, a different unit on a different question, and folding it into a data-note refresh would bury the Q-024 verdict. **A reader could reasonably call this a merge; it is the one place in the register where being overruled would be fair.**

---

# Adjudication — Philip, 2026-09-03, before freeze

## QF-058 against QF-028 — split upheld

The consolidation's call stands. QF-058 reports session starts by hour and weekday plus reminder send timing; QF-028 reports the time-of-day message series. Different units, different questions. Folding them would bury the Q-024 verdict inside a data-note refresh.

## Course-based measurement — a standing class caveat, replacing the row-level flag

**All course-based measurements in this register are unreliable, and this is recorded as a class rather than row by row.** Three defects compound:

- **CF-1** — the per-course funnel returns a fifth course, "Active/inclusive", with 0 starters and 19 quiz interactions. `course_funnel.R` standalone and `06_check_output.R` disagree on how many courses exist.
- **CS-1** — `course_selected` and `which_course` disagree irreconcilably. 1,036 of 1,085 explicit selections read as Reading; 68.2% of course-context sessions read as Classroom. One field does not mean what its name says.
- **Course completions are not modelled** — starts are recorded without completions, and course tags are absent on 40% of `module_complete` rows (QF-002).

**Affected rows: QF-002, QF-006, QF-007, QF-008, QF-011, QF-034, QF-045, QF-046, QF-053, QF-063** — and any downstream figure disaggregating by course.

**How to apply.** These rows may be cited for *direction and rank order*, which survive all three defects. They may not be cited for *magnitude* — a per-course rate, a funnel percentage, or a between-course gap — until CF-1 and CS-1 are diagnosed. Phase 4 should treat a course-magnitude match as `partial` at best, never `supported`.

This supersedes the consolidation's row-level provisional flag on QF-007, which was the right instinct applied too narrowly.

## QF-018 — provisional, on a corrected reason

The consolidation marked this provisional because day-1 churn is monotone decreasing in observation time. **That reason is insufficient and is replaced.**

Monotonicity holds only for a *fixed* cohort — a user counted as never-returned may later return, and none can enter the churned set. The population here is not fixed. More decisively, **the arithmetic does not work**: a fall from 42% to 7.5% on a fixed cohort would require **82% of originally-churned users to have returned**, which is not plausible.

So monotonicity explains part of the fall and nowhere near all of it. **The row stays provisional because the change exceeds what the stated mechanism can account for, and the residual is unexplained.** Do not report "day-1 churn improved by 34.5 points"; do not report the metric as merely incomparable either. The correct statement is that the figure moved by more than observation time can explain and the cause is unestablished.

## QF-019 — provisional, and the direction of the problem clarified

The refreshed odds ratio is **larger** than published (73.58 or 93.09 against 9.09). This is **not a stronger result.**

An intercept of 1.2e134 alongside an inflated coefficient is the signature of **near-separation** — the outcome is almost perfectly predicted by the date term, so no finite maximum likelihood exists and the coefficients run away toward infinity. The magnitude is an artefact of the fit failing, not a measured effect. The refreshed figure is *less* trustworthy than the published 9.09, not more.

Refit from a written specification. Do not cite either odds ratio in the interim.

## QF-046 — provisional, accepted as flagged

Blocked on CS-1, and now also covered by the course-measurement class caveat above.

## QF-062 — label corrected

**The series is tenure week, not implementation week.** The row's prose said "by implementation week" while its own method section stated the second clock is the teacher's `message_week`.

Two grounds for the correction. The method section contradicts the label. And the arithmetic confirms it: tenure week 13 counts only teachers who have reached their own thirteenth week, so it must yield fewer actives than calendar week 13. QF-062 gives 122 against QF-023's 274 for the same cohort — exactly that shape.

**The numbers are unchanged; only the label is corrected.** Recorded here rather than silently amended, so the change is auditable. QF-062's finding should be read as: pilot weekly actives by *teacher tenure* went 205 → 29 → 139 → 30.

---

# Revised rows — reminder re-derivation, 2026-09-03, pre-freeze

Five rows recomputed after RM-1's correction proved to be a timezone error. Script: `refresh/reminder_recompute.R`. **All five leave the provisional list.** Full method and caveats below; see §9 RM-2 for the underlying flag defect.

**The premise was wrong twice over.** The registry batch's original campaign cut was already correct — it used Lagos hours. The data-note batch used UTC hours and reached a different campaign. Two campaigns are both called "15:00": 15:00 Lagos is "Hi again!" (5,886 of 5,947 sends); 15:00 UTC (16:00 Lagos) is "*aprendIA* has been updated" (1,633).

**Nine bot-broadcast campaigns exist, 16,432 sends.** Only "Hi again!" ran daily — 5,947 sends over 171 days, 14 Oct 2025 to 5 Apr 2026. The other eight are one-off to three-day broadcasts, which is why hour and weekday are confounded with campaign identity.

## QF-056 (Q-022) — no optimal reminder gap. **Strengthened.**

**Finding.** There is no optimal reminder gap. Within the "Hi again!" daily campaign response runs 12.2% at gaps under three days to 10.8% at 45–60 days — a **2.0-point spread, χ²=3.07, df=6, p=0.80**. Every Wilson interval overlaps every other. **Message copy moves response four times as far as gap length: 3.4% to 11.7% across campaigns, an 8.3-point spread in a variable the product team controls.**

**Prior value.** "No optimal gap: 18.6% under three days to 10.8% at 45–60 days," on 6,951 flagged sessions at 24.2% pooled response.

**Change.** Conclusion holds; every number under it changes. **The 18.6% opening figure was contamination** — 18 of the 161 sends in that bin were user-started sessions counted as responding at 100%; the 143 genuine sends responded at 8.4%. The gradient falls from 7.8 points to 2.0 and becomes formally untestable as a trend. Population moves from 6,951 flagged sessions to 16,432 broadcast sends. **The 24.2% pooled response rate is withdrawn as an artefact.**

**Method.** Unit is the **bot-broadcast send**, identified by opener text on `start_direction == "Outgoing"` — *not* by `started_with_reminder`. Four population definitions computed: A ("Hi again!" only, 5,947), B (all nine, 16,432), C (copy-agnostic, any outbound send after 3+ days' silence, 14,727), D (B ∩ 3+ days, 14,722). **C and D differ by five sessions** — the behavioural and copy cuts agree almost exactly, so the definition is not knife-edge. Headline test uses A, the only single-copy campaign spanning the full gap range; B, C and D all agree the gradient is flat.

**Caveats.** Gap bins remain unevenly filled (3–7 days and 45–60 days hold 68% of sends), but this no longer matters when the conclusion is that no bin differs from any other. Beyond 60 days there are 22 observations and nothing can be said. **Correlational**: teachers reached at long gaps differ from those reached at short gaps in ways the reminder did not cause — Q-070's randomised holdout is what would settle uplift. Response is measured inside a 90-minute session window and is **not comparable with pre-2026 published figures**. The copy effect is observational — campaigns differ in date, audience and hour as well as wording — so it identifies where to run an experiment, not its result.

**Status.** Answered, in the negative, more firmly than before.

## QF-057 (Q-023) — effectiveness by user type. **Survives, and now replicates.**

**Finding.** Power users respond at **13.9% against occasional users' 10.3%** — a 3.6-point gap, χ²=16.8, p=4.1×10⁻⁵ — and the gap **widens sharply with dormancy**, reaching 22.5% against 10.2% at 45–60 days.

**Prior value.** Power 14.6% against occasional 10.8%; naive all-reminder comparison 31.7% against 18.8%.

**Change.** Essentially intact — the prior campaign cut was already the right one under a different name. What is new: the comparison **replicates on an independent population**, the eight post-cutover campaigns the flag never caught, at 10.9% against 8.4% (p=6.8×10⁻⁸); and the 30-day-plus widening is now significant rather than suggestive (pooled 21.9% against 10.5%, p=4.4×10⁻⁷). **The naive 31.7%/18.8% contrast is withdrawn** — it was built on 999 sessions the user had started.

**Caveats.** The long-gap widening rests on **224 power-user sends beyond 30 days** — direction solid, magnitude not. **Partly definitional**: cluster membership is defined by cumulative engagement, so responding to reminders contributes to the volume that made someone a power user. Cannot distinguish a reminder that worked from a return that would have happened anyway. Cluster labels have moved, so not comparable with earlier published splits.

**Status.** Partially answered — the difference is established and replicated; the mechanism is not.

## QF-058 (Q-024) — timing. **Weekday finding withdrawn.**

**Finding.** The reminder-timing question is **unanswerable**, and the weekday half of the previous answer is **withdrawn**. Across the one daily campaign, weekday response runs 9.8% (Saturday) to 12.6% (Friday) — 2.8 points, **p=0.56**. The eight other campaigns each fired on one to three days, so their weekday and hour are the campaign's identity, not a treatment.

**Prior value.** "Thursday 29.9% to Saturday 18.1%, an 11.8-point spread" — reported as the one reminder-timing result the batch supported.

**Change.** **Reverses to null.** The 11.8-point spread was produced by the 999 user-started sessions, which respond at 100% and are unevenly spread across weekdays. **This must not be reported as a weekday effect.** The hour result stays unanswerable but for a different reason: the concentration is not 85.3% in one hour but five hours across nine campaigns, each perfectly confounded with copy and send date. Near-100% off-hour response rates withdrawn as artefact.

**Demand-side figures unchanged and still standing:** teacher-initiated starts peak at 10:00 (3,922) and 20:00 (2,479); Tuesday 7,532 against Saturday 3,495.

**Caveats.** No reanalysis will identify an optimal hour — hour, copy and date move together. The weekday null covers 171 days but describes one campaign's copy in one era (Oct 2025–Apr 2026) and does not license a claim about the current product. Answering the question needs hour and weekday deliberately varied **within a single campaign copy**.

**Status.** Partially answered. Demand-side stands; the reminder half is fully negative.

## QF-036 (data notes) — values unchanged, caveat corrected

**Finding.** Week-13 send counts partially reproduce; response rates remain roughly double the published figures. The reminder programme has since **fragmented** — the single "Hi again!" campaign the note evaluated was retired 5 April 2026 and replaced by eight short-run campaigns totalling 10,485 sends, **none of which the pipeline's flag detects**.

**Change.** Values unchanged from the previous refresh. **The correction is to the caveat, not the numbers** — the prior claim that the 15:00 campaign carries "*aprendIA* has been updated" was the timezone error and is withdrawn.

**Two live findings survive from that caveat.** Fifteen bot-started sessions open with an **unrendered template payload** — a literal `{"template_name":"aprendia_reminder","language":"en"...}` string reached users on 14 Oct 2025; a product defect, raised separately. And the RM-2 flag defect above.

**Caveats.** Low confidence that "response" means the same thing as in the published note: with a 90-minute window, a reply that would previously have opened a new session is folded into the reminder's own session. That remains the most likely mechanism for the doubling.

**Status.** Partially reconstructed.

## QF-048 (drops) — plateau holds, reminder-threshold inference refuted

**Finding.** The plateau reproduces at **1.23–1.38 sessions per week** and the inter-session gap at **7.21 days**, but the clause "matching the current reminder threshold" **has no support**. Sending at a 7-day gap performs no better than sending at any other gap.

**Change.** Plateau shape and level unchanged. The reminder clause is now refuted **on better evidence rather than on a distorted instrument** — the previous refresh cited the artefactual 18.6% gradient. The honest position: no gap outperforms any other, so a 7-day threshold is **neither vindicated nor beaten — it is arbitrary**. Mean gap corrects from 34.21 to 13.53 days.

**Caveats.** The match between a 7.21-day median gap and a 7-day threshold is **a coincidence of two numbers**, not evidence the threshold is set well. Across all nine campaigns, where cells are large, there is **no peak at seven days** (6–7 days 6.4%, 7–8 days 6.9%, 8–9 days 7.1%). The median is a poor summary of a right-skewed distribution — mean 13.53 against median 6.38. Cluster labels have moved, so "scale-up occasional users" is a differently constituted group.

**Status.** Partially reconstructed — plateau holds, inference refuted.

## New candidate finding, flagged provisional

**Copy moves reminder response four times as much as timing does.** Across nine campaigns: "*Solve a Challenge* works best" 3.4% (n=1,288) rising to "Hi again!" 11.7% (n=5,947). An 8.3-point spread against timing's 2.0.

**Provisional and not registered as a QF row.** The campaigns differ in date, audience, hour and length as well as wording, so this is confounded observational evidence. It is the largest signal in the reminder data and the variable the team most directly controls — **it identifies an A/B test worth running, not a result.** Ties to `docs/holiday_messaging_ab_test_proposal.md`.

---

# Post-freeze revisions

Logged per the freeze declaration. **Phase 7 must report this count.**

## R-001 — 2026-09-03 — Signature-test note: programme-compliance-framed corrected

**Changed.** The signature-test section states that programme-compliance-framed "currently has no sound signature test" because all five reminder rows are provisional.

**That is now internally inconsistent with this same document.** The reminder re-derivation (also pre-freeze, in "Revised rows" above) removed QF-036, QF-048, QF-056, QF-057 and QF-058 from the provisional list. The signature-test note was written before that section and was never updated to match.

**Corrected reading.** Programme-compliance-framed **does** have a signature test. QF-056 and QF-057 give a response-margin signature, and QF-057 replicates it on an independent population — the eight post-cutover campaigns the reminder flag never caught — at p=6.8×10⁻⁸.

**What is still missing is the cessation test.** The mechanism predicts disengagement *following the cessation of prompting*, and no row measures that. QF-036 records the relevant fact: the daily "Hi again!" campaign was retired on 5 April 2026 and replaced by eight short-run broadcasts. **That retirement is a natural experiment against engagement that nobody has run**, and it is the highest-value bespoke test available to phase 5.

**Not changed:** data-cost-constrained still has no signature test. QF-027 is the only row that would serve and it is unreconstructable — confirmed at phase 4, where QC-040 and QC-041 are both blocked-only.

**Cause.** A stale internal cross-reference, not new evidence. Found at phase 4 matching.

## R-002 — 2026-09-03 — "cutover ~May 2026" replaced by a dated transition window

**Changed.** Every caveat reading "cutover ~May 2026" or "the inferred 1 May 2026 cutover" — principally on QF-003, QF-004 and QF-005, and in §9's standing limitation list.

**Corrected reading: there is no cutover date. There is a six-week transition, 5 April to 18 May 2026**, with the new generation demonstrably live by 18 May. Full derivation in `cutover_dating.md`; script at `refresh/cutover_dating.R`.

**Basis.** Four independent signals converge, none of them relying on the generation text markers: the daily reminder campaign retired 5 Apr; `wellbeing_moment_delivered` first appears 27 Apr; `energizer_delivered` and `toolkit_content_delivered` first appear 4 May; the first new broadcast campaign runs 14 May; features reach sustained volume 18 May; and the bot announces its own update on 22 May.

**Why this matters beyond precision.** A single-date split is the wrong instrument regardless of which date is chosen, because both generations coexist across six weeks. **This is the most likely explanation for QF-003's defect** — old-script events rising from 148 to 380 across the assumed 1 May boundary, which no genuine step change could produce. QF-003 stays provisional, but its failure is now diagnosed rather than merely observed.

**One marker corrected.** `challenge_delivered` is **not** a new-generation feature — it first appears 18 Sep 2025, seven months earlier, and merely scales up during the transition. It must not be used to identify the new generation. Only `wellbeing_moment_delivered`, `energizer_delivered` and `toolkit_content_delivered` are genuinely new.

**A confound recorded, not used.** `course_start` collapses across exactly these weeks, but Easter Sunday 2026 fell on 5 April, so the trough coincides with the school break. Not cited as evidence, and recorded so it is not later mistaken for confirmation.

**Cause.** New analysis on existing data, using first-appearance dates in place of text-marker classification. Not a correction of an error in the frozen state — a refinement of a caveat that was vague enough to be unfalsifiable.
