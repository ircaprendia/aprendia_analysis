# aprendIA questions — triage document

*Prepared for weekly triage: Philip, Jo, Sheila*  
*February 2026*

**How to use this document:** Review each question. For each, agree: (1) priority — Now / Soon / Later / Drop; (2) owner; (3) any merges or reframes needed. Add notes in the Comments column.

---

## Already addressed

These questions are substantively answered. No triage decision needed — included here for shared awareness.

| Question | What we know |
|---|---|
| Are there distinct user types by engagement level? | Two stable clusters: power users (~20%, ~389 msgs, 28.6 sessions) and occasional users (~80%, ~72 msgs, 6.6 sessions). |
| How predictable are session gaps by user type? | User type is the dominant predictor. Power users return every 1–2 days, occasional users every 4–5. Rhythm established in Week 1 and persists. |
| How effective are different reminder message types? | Emoji prompt: ~100% response rate but short sessions. Technical issue message: 42%. Standard greeting: ~8%. High open rate does not equal high engagement. |
| Do teachers complete modules once they start? | Sharp progressive decline. Module 2 sees ~25% of Module 1 starts. Consistent across both user clusters. |
| What do teachers say they value most about aprendIA? | Classroom management support, lesson planning, practical hands-on guidance, just-in-time answers. From Adamawa endline survey open responses. |

---

## Outstanding questions — for triage

### Theme 1: Retention and re-engagement

| UID | Question | Status | Suggested priority | Comments / decision |
|---|---|---|---|---|
| Q-002 | What is the right way to measure disengagement, and at what point do teachers typically disengage? | Partial | Now | Combines: critical drop-off question, engagement intensity over time, and the churn-vs-active-window framing debate. ~30% of occasional users lost after Day 1; mechanism unclear. No final metric settled. |
| Q-012 | Was the Week 16–17 usage decline structural or seasonal, and is the pattern now stabilising? | Partial | Soon | Both clusters declined proportionally. Scale-up data may help distinguish. |
| Q-011 | Do power users and occasional users have fundamentally different needs, or just different usage volumes? | Partial | Soon | Current evidence suggests similar question types, different frequency. But the mechanism keeping occasional users from deepening engagement is unknown. |

---

### Theme 2: Onboarding — offline and online

| UID | Question | Status | Suggested priority | Comments / decision |
|---|---|---|---|---|
| Q-015 | Do oriented/registered users engage more deeply, and is that effect causal or a proxy for motivation and programme infrastructure? | Partial | Now | 38% of registered users became power users vs 22% unregistered. Correlation clear; causation unresolved. Causal identification strategy designed but not yet run. |
| Q-014 | Can we reliably identify orientation-exposed users in the data? | Open | Now | Registration lists available as a rough proxy. Cleaner options (training codes, in-bot tag) proposed for future cohorts. Needed before causal analysis can run. |
| Q-016 | What do the first 10 minutes and first 7 days look like for oriented vs non-oriented users? | Open | Now | Behavioural signal approach designed; downstream outcomes defined (7-day return rate, modules in W1–2, confusion signals). Analysis not yet run. |
| Q-017 | Does WhatsApp group membership explain part of the engagement effect, independent of orientation? | Open | Soon | Flagged as a confound — groups provide ongoing peer support separate from orientation content. Would need group membership data. |

---

### Theme 3: What teachers are doing in the bot

| UID | Question | Status | Suggested priority | Comments / decision |
|---|---|---|---|---|
| Q-006 | What proportion of sessions fall into each session type, and what does the overall distribution look like across 24k sessions? | Partial | Now | ~15-type classification scheme built in R. Classifier not yet run on full dataset. Running this is the single most unlocking step for several other questions. |
| Q-007 | What types of questions do teachers ask most, and in which subject areas? | Partial | Now | Classroom management, meta-questions, course navigation dominant. Subject taxonomy developed. Full cross-tabulation not yet run at scale. |

---

### Theme 4: Early prediction and intervention timing

| UID | Question | Status | Suggested priority | Comments / decision |
|---|---|---|---|---|
| Q-020, Q-021 | Can early behaviour — Day 1, Week 1, first four weeks — reliably predict whether someone becomes a power user? | Partial | Now | Combines: Day 1 prediction question, how quickly we can classify, whether truncated clustering (Weeks 1/2/4) reproduces full-history clusters, and whether session type in Week 1 predicts cluster membership. Engagement rhythm set in Week 1 and persists — signal is there, model is not. Method: re-run k-means on truncated windows, compare membership via cross-tab + kappa, logistic regression with AUC comparison across time windows. |
| Q-022, Q-024 | What is the optimal timing for reminders — days of inactivity, time of day, day of week? | Open | Now | Combines three related questions. Gap patterns known by user type. No analysis yet of whether gap length at point of send predicts re-engagement. Timestamp data likely available. |
| Q-023 | Does reminder effectiveness differ by user type? | Open | Now | Response rates known overall; not disaggregated by power vs occasional. Occasional users may need earlier or different prompting. |
| Q-025 | Are particular sequences of session types predictive of sustained engagement? | Open | Soon | Session types defined; sequences not yet analysed. e.g. does module progression → question asking → lesson request indicate a deepening user? |
| Q-026 | Can we build an early warning model for disengagement? | Open | Soon | Logistic regression or survival model on Week 1–2 features. Flagged in learning agenda; not yet built. Depends partly on settling the disengagement measurement question (Theme 1). |

---

### Theme 5: Content and product quality

| UID | Question | Status | Suggested priority | Comments / decision |
|---|---|---|---|---|
| Q-018 | Has teacher confidence changed, and does this vary by context or engagement level? | Partial | Soon | Matched pairs (n=224, Adamawa): improvements in student engagement, adapting lessons, classroom management. One context, one time point. Not yet linked to usage intensity. |
| Q-019 | Are there topics teachers ask about that the bot cannot address well? | Open | Soon | Content gap concept flagged. Requires fallback/failure coding in session classifier — dependent on classifier running first. |
| Q-027 | Can we evaluate and monitor bot response quality and tone at scale? | Open | Soon | Combines quality evaluation and tone consistency questions. Automated system proposed (Claude API). Targeted for June 2026. No analysis done yet. |

---

### Theme 6: Cross-context

| UID | Question | Status | Suggested priority | Comments / decision |
|---|---|---|---|---|
| A-11 | How do Nigeria pilot and Nigeria scale-up differ systematically in engagement patterns? | Answered | — | Scale-up session frequency declining faster in early weeks. Intensive vs light-touch onboarding the key structural difference. See Memo 02. |
| Q-028 | How does Nigeria compare to Ecuador, and do core patterns — user typology, session types, drop-off — hold across contexts? | Open | Later | Ecuador (Alma) data exists. Comparative framework not yet applied. Targeted for August 2026. |
