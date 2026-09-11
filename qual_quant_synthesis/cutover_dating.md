# Dating the bot generation cutover

*2026-09-03. Script: `refresh/cutover_dating.R`. Read-only, reproducible.*

**There is no cutover date. There is a six-week transition, roughly 5 April to 18 May 2026.**

This supersedes the "~May 2026" and "1 May 2026" placeholders used throughout the register and in `analysis/briefing_notes/briefing_note_bot_generation_DRAFT.md`.

---

## Why the marker route was abandoned

The existing generation classification **assumed** 1 May 2026 and split events either side of it. It never derived the date. And its instrument is demonstrably broken: across that assumed cutover, old-script events **rose** from 148 to 380 (QF-003, provisional). A genuine generation change cannot produce that. The text markers do not separate the scripts, so a changepoint estimated from them would inherit the breakage.

This analysis uses first-appearance dates instead. **A date is a fact; a marker classification is a judgement.**

## The evidence — four independent signals

| Signal | Date | Source |
|---|---|---|
| Daily "Hi again!" reminder campaign retired | **5 Apr 2026** | reminder re-derivation, QF-056 |
| `wellbeing_moment_delivered` first appears | **27 Apr 2026** | event schema |
| `energizer_delivered` and `toolkit_content_delivered` first appear | **4 May 2026** | event schema |
| `wellbeing_moment_delivered` reaches ≥5/week | 11 May 2026 | event schema |
| First new broadcast campaign, "Pick what's closest" | **14 May 2026** | reminder re-derivation |
| `energizer_delivered` and `challenge_delivered` reach ≥20/week | 18 May 2026 | event schema |
| "*aprendIA* has been updated" campaign — the bot announcing its own update | **22 May 2026** | reminder re-derivation |

Four independent instruments — reminder copy, new event types, campaign scheduling, and the bot's own announcement — converge on the same six-week window. None depends on classifying a message as old- or new-script.

## What the shape means

**Old generation ends ~5 April.** The daily campaign that had run 171 consecutive days stops.

**A quiet transition through April.** No broadcast campaign runs at all between 5 April and 14 May — a 39-day gap in a programme that had been sending daily.

**New features arrive 27 April – 4 May,** at trickle volume first.

**New generation live by 18 May,** with features at sustained volume and new campaigns running.

**This is not a step change, and that matters more than the dates.** Any analysis splitting the series on a single date misclassifies six weeks of transition in which both generations coexist — which is the most likely explanation for QF-003's old-script events *rising* across the assumed 1 May boundary. A single-date split is the wrong instrument regardless of which date is chosen.

## One marker corrected

**`challenge_delivered` is not a new-generation feature.** It first appears **18 September 2025**, seven months before the transition, and runs at trickle volume throughout before scaling to ≥20/week on 18 May 2026. It should not be used to identify the new generation. Only `wellbeing_moment_delivered`, `energizer_delivered` and `toolkit_content_delivered` are genuinely new.

## A confound, stated rather than resolved

`course_start` collapses from 73–109 per week through March to 22, 9, 16, 8 and 11 across the weeks of 6 April to 4 May, then recovers to 42 and 160 on 11 and 18 May. That trough sits exactly where the transition does.

**But Easter Sunday 2026 fell on 5 April**, so the collapse coincides with the Easter school break and cannot be attributed to the transition. **This signal is not used above**, and it should not be cited as evidence of the cutover. It is recorded here so nobody rediscovers it and mistakes it for confirmation.

The feature-appearance and campaign evidence is unaffected — features do not appear because of a school holiday, and campaign scheduling is a product decision.

## Confidence

**High on the window, low on any single date.** The four signals are independent and mutually consistent, and none rests on the broken generation markers. But they bound a transition rather than locating a switch, and the honest statement is a period: **5 April to 18 May 2026, with the new generation demonstrably live by 18 May.**

## What this unblocks

- **Briefing #4 / the bot-generation draft**, blocked since July on confirming the cutover date. The answer is that there is no date, and the reframe should be a transition period.
- **Register caveats** currently reading "cutover ~May 2026" — see revision R-002.
- **Q-074**, if it is revived: its clean post-window would need to close before 27 April, not before 1 May, which shortens it from four weeks to three.
