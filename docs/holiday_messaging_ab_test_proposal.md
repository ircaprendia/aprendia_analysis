# Holiday messaging test — design proposal

*Draft — Philip Blue, 2026-06-09. Placeholders in `[brackets]` to be settled at the next 1:1.*

---

## The question

Can a holiday-period message keep teachers engaged into the next term? Teachers go quiet over school breaks, and some never return. We do not yet know whether a message during the break changes that, nor which kind of message works best. This test answers both.

## Hypothesis

A tailored holiday message raises next-term retention above the standard reminder. We expect at least one of two message types to lift the share of teachers active in the term after the break, relative to a control arm receiving business-as-usual outreach. We state the boundary plainly: the test can show *that* a message type works, not *why* a given teacher re-engaged.

We have a strong prior that message type matters. Earlier analysis (A-03) found the standard greeting reminder drew a 7.8% response rate against 42% for a technical-issue message — a five-fold gap from wording alone. Reminders also help power users and act as noise for occasional users (A-13), so we expect the effect to vary by user type.

## The intervention

Three arms, varying one factor: **message type**. We hold interval and time-of-day constant so the comparison stays clean and properly powered.

- **Arm A — control.** Business-as-usual: the existing standard reminder, or no holiday message. `[Confirm which: a true no-message holdout measures absolute lift; a standard-reminder control measures lift over current practice.]`
- **Arm B — `[message type 1, eg relational]`.** A warm, low-demand message acknowledging the break. `[Exact copy to be drafted.]`
- **Arm C — `[message type 2, eg practical]`.** A value-first message offering one concrete idea to use next term. `[Exact copy to be drafted.]`

Each teacher receives their arm's message at a fixed interval and time-of-day, identical across arms. Those constants come from the descriptive analysis below, not from guesswork.

## Why interval and time-of-day are held constant

Varying message type, interval, and time-of-day together would fragment the sample beyond what we can read. Three factors crossed is a factorial design needing a far larger population than we have. So we isolate type now and set the other two from data we already hold. Three open registry questions answer them directly: Q-024 (optimal time of day and day of week), Q-022 (optimal inactivity gap before sending), and Q-023 (whether effectiveness differs by user type). Running those first sets defensible constants and costs no experimental arms.

## Primary outcome

Retention into the next term, measured per teacher. A teacher counts as retained if they have at least one session in the first `[4]` weeks of the term following the holiday. This is the truest measure of lasting engagement and the outcome the test is powered on. Its limitation: it cannot be observed until the next term runs, so results arrive `[N]` weeks after the break ends.

**Secondary outcomes** (measured, not powered): holiday re-engagement (≥1 session during the break), session frequency in the first month of term, and response rate to the message itself. Response rate is the shallowest — A-03 showed high response does not mean real engagement — so it informs interpretation only.

## Population and randomisation

Randomise at the teacher level (`contact_id`), so each teacher sees one arm only. Eligible teachers are those active in the term *before* the holiday, in `[Nigeria — confirm pilot, scale-up, or both]`. We exclude teachers already churned before the break, since the test concerns retaining the active, not reviving the lapsed `[confirm]`. Equal allocation across the three arms unless power analysis argues otherwise.

## Timing and sample size

The test runs across `[the next school holiday window — dates needed from the Nigerian school calendar, the same dependency as Q-044]`. Sample size follows from three numbers: baseline next-term retention, the smallest lift worth detecting, and the standard 80% power at a 5% significance level. We do not yet have baseline next-term retention — the holiday-vs-term-time usage analysis (below) produces it. Once we have it, the per-arm sample is a direct calculation; if the eligible population is smaller than that figure, we widen the minimum detectable effect or drop to two arms.

## Rules and guardrails — for the 1:1

The following constraints need agreeing before the test runs, and form the agenda for the next 1:1:

- **Frequency.** How many messages over the break, and the minimum gap between them.
- **Time-of-day window.** Permitted send hours (eg no overnight sends).
- **Content guidelines.** Tone, length, language, and what the message may and may not promise.
- **Consent and ethics.** Opt-out handling, and whether institutional or teacher-level consent is required for experimental messaging.
- **Equity.** Whether withholding messages from the control arm is acceptable, and for how long.

## Analysis plan and decision rule

Analyse by intention-to-treat: every randomised teacher counts in their assigned arm regardless of whether they opened the message. The primary test compares next-term retention across arms by logistic regression, with arm as the predictor and baseline covariates (user cluster, prior-term engagement) included to sharpen precision. We pre-specify the primary comparison before launch to avoid fishing. Decision rule: if a message arm beats control by `[≥X percentage points]` and the difference is statistically significant, adopt that message type as standard holiday outreach. We also report the effect separately for power and occasional users, given A-13.

## What this design leaves for later

This test fixes interval and time-of-day to isolate message type. That is the right first move, not the only possible one. Once type is settled, three further designs open up. First, make **interval or time-of-day the experimental factor**, holding the winning message type constant — turning Q-022 and Q-024 from descriptive into causal. Second, use **recipe arms**: each arm a full strategy bundling type, interval, and timing, which tests whole approaches at the cost of not isolating which lever worked. Third, a **factorial design** crossing all three factors, viable only with a substantially larger eligible population. The present test is the foundation the others build on.

## What we need to lock before running

1. Which cohort, and the no-message-vs-standard-reminder control choice.
2. The two message types and their copy.
3. The holiday dates (Nigerian school calendar).
4. Baseline next-term retention, from the holiday-vs-term-time usage analysis.
5. The rules and guardrails, from the 1:1.
