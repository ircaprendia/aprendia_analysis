# Follow-on brief: Reminder timing analysis
*Noted 2026-05-05 — follow-on from clustering robustness brief (data brief 03)*

## Context

The clustering work established that Occasional users are more reminder-dependent
(28% of their sessions are reminder-started vs 15% for Power users), and that
reminder frequency/timing is one of the few operational levers available within
Meta's WhatsApp constraints.

This brief addresses two distinct questions:

---

## Question 1 — Time of day / day of week

**What it asks:** When do users actually engage? Are there peak hours or days
that should inform when reminders are sent?

**Data needed:** `time_corrected` on incoming messages — already available.

**Approach:**
- Distribution of incoming message times by hour and day of week
- Broken down by cluster (Power vs Occasional) and cohort (Pilot vs Scale-up)
- Identify peak engagement windows per group

**Type:** Descriptive. No experimental variation needed.

---

## Question 2 — Reminder cadence (n_days between reminders)

**What it asks:** Does the interval between reminders affect whether users respond
and return?

**Data needed:** Requires either (a) natural variation in reminder intervals in the
existing data that can be exploited, or (b) a prospective experiment.

**Approach (if natural variation exists):**
- Identify reminder-started sessions
- Compute time since last reminder for each
- Model response rate (did the user send a substantive message?) ~ days since last reminder

**Type:** Causal — harder to answer cleanly without experimental variation.
Flag whether the existing data has enough variation in reminder spacing before
committing to this analysis.

---

## Notes

- Both questions are separate from the clustering robustness brief and should
  not be folded into data brief 03.
- Time-of-day analysis is the more tractable starting point.
- Cadence question may require a prospective experiment to answer cleanly.
