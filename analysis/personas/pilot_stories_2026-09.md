# 📖 Persona-mapping pilot — five user-journey stories

*Piloted 2026-09-02. Five contacts spanning the engagement distribution, each read in full by an agent and cross-checked against its event-schema record and its ML cluster/Vaidehi typology. Method and guardrails in `working_log.md`, 2026-09-01/02.*

---

## 1. 📚 Course abandoned after one strategy; the "completed a quiz" flag has no supporting evidence

Female Grade 1 teacher (22 students, textbook only, cites classroom management as her top challenge). Onboarded and started Classroom Management, but only ever restarted Module 1's first strategy — three times, never past it, over seven months. Instead used the bot as a general assistant throughout: content questions, translation, and increasingly personal requests from April on. Re-onboarded once in June with no stated reason (class size changed from 22 to 50). Ends 6 August with an unanswered nudge — course unresolved.

**🧩 Event schema:** One course_start, zero completion/quiz events — matches the narrative. **Disagreement:** carried a supplied "ever_completed_quiz = 1" flag with no supporting evidence anywhere in messages or events.

**🧭 Persona mapping:** ML cluster — Power Users / "The Committed Returner." Doesn't fit Vaidehi's Part 2 drop-off buckets well (she never really adopted the course to begin with, so this isn't "drop-off"). Better match is Part 1, Insight 3 — chat is a pull behaviour with immediate reward, the course a push behaviour she never took up. Genuinely doesn't sit in the six drop-off buckets.

---

## 2. 🤖 Reading course started once, then eight months as a general assistant; the quiz flag traces to self-marked exam questions

Female teacher (Grade 3/JSS1, 32 pupils), onboarded fully, started the Reading course, never returned to a second module. Eight months of heavy general-assistant use instead — lesson plans, translation, and extensively self-marking pasted-in JAMB exam questions. From May 2026, re-onboarding stalled twice on the same question (invalid-input errors); no messages since 17 July despite ongoing bot broadcasts. Tapered, not resolved.

**🧩 Event schema:** One course_start, no completions. Quiz-interaction events exist but align with the JAMB self-marking sessions, not an in-course quiz — the "ever_completed_quiz" flag doesn't mean course progress here either.

**🧭 Persona mapping:** ML cluster — Power Users / "The Committed Returner." Same Part 1, Insight 3 (pull vs push) pattern as #1. The twice-stalled re-onboarding in 2026 is a plausible late-stage echo of Part 2, Insight 1 (digital-capability friction) — worth noting even though this contact was clearly onboarded and engaged earlier.

---

## 3. 🌐 Classroom Management abandoned in favour of personal Hausa-English translation use

Onboarded with real context (class of 50, very limited materials), started Classroom Management, received Module 1, never returned. Traffic shifts almost entirely to personal Hausa-English translation from there, mostly affectionate/relationship content. One teaching-related exchange (17 June) sits inside that stretch. Tapers to inactive by early July, course unfinished, no stated reason.

**🧩 Event schema:** One course_start matching Classroom Management selection; no completion/quiz events, consistent with the narrative. One data-capture gap: grade level answered "11" in-message but the structured field is blank.

**🧭 Persona mapping:** ML cluster — Power Users / "The Committed Returner." Genuinely ambiguous between Part 2, Insight 3 (routine-anchored — the shift has a clean, dated onset consistent with a term/routine change) and Insight 5 (compliance-framed — repeatedly restarting the same structured entry point rather than progressing). Evidence argues *against* Insight 6 (confidence-graduated/satisfied reduction) reading. *(Contains the "friend beat" item flagged separately for a safeguarding read.)*

---

## 4. ⚡ One productive day — onboarding and a fractions lesson plan — then silence

Single-day interaction: onboarding, then a fractions lesson plan (45 min, class 16+), delivered with objectives/materials/activities/adaptations, plus a follow-up case study. No further activity that day. Six weeks later, an unanswered re-engagement nudge. Ends unresolved after one clean, useful interaction.

**🧩 Event schema:** Only onboarding events captured (gender, age range) — the entire lesson-plan interaction, the bulk of the actual story, has no corresponding event type. Coverage gap, not a disagreement.

**🧭 Persona mapping:** ML cluster — Occasional Users / "The Drifter." The best fit among the five for a *positive* reading — she got exactly what she came for, once, cleanly, with no sign of frustration. Closest to Insight 6's spirit (need met, not lost) though not its specific "growing confidence over repeated use" mechanism — this is a single-shot success, not a graduated reduction.

---

## 5. 🔍 Four unrelated curriculum questions, no course engagement, no follow-through

Four ad hoc questions over four days, each a different subject/grade, no course ever started. Bot offered to go deeper each time (activity, marking scheme, lesson plan); never taken up. Ends after the fourth session, no stated reason.

**🧩 Event schema:** Zero rows at all for this contact — not even onboarding. Consistent with the narrative on visible evidence, but the total absence (including onboarding) means this could reflect a detector coverage gap rather than confirmed non-activity.

**🧭 Persona mapping:** ML cluster — Occasional Users / "The Drifter." Doesn't map cleanly to any Vaidehi drop-off bucket — pure, narrow pull-use with zero push uptake. Closest match is actually your own July persona note's candidate "Q&A-only teacher" (the 936-teacher group who use aprendIA purely as a reference tool, never a funnel failure) — a stronger fit than anything in Vaidehi's typology.

---

## 📚 Reference — the two typologies in play

**ML personas (quantitative, `contacts_data.csv` clustering, k=2)** — from `analysis/personas/persona_update_2026-07.md`:
- **Power Users → "The Committed Returner"** — n=924 (15% of contacts). Sustained, structured support they return to; 75% start a course, but only 5.8% ever finish one — depth is rare even here.
- **Occasional Users → "The Drifter"** — n=5,091 (85% of contacts). Fast, useful answer then out; 37% start a course, ~0% finish one; most stick to a single narrow path.

**Vaidehi's typology (qualitative, `research/aprendia_qualitative_findings_2026-08.md`)** — no formally named persona catalog exists; this pilot treats her insights as the working typology:

*Part 1 — why teachers engage (7 insights):* routine/effort-relief loop, private judgment-free space, chat-as-pull vs course-as-push, mental-model dismissal of course titles, classroom-management advice→evidence loop, social reinforcement (peers/supervisors), confidence built through success. Insight 3 (pull vs push) came up twice in this pilot's five stories.

*Part 2 — the six drop-off mechanisms (this pilot's actual "Vaidehi personas"):*
1. **Never-onboarded** — enrolled but never crossed the adoption threshold (digital-capability blocked).
2. **Data-cost-constrained** — every use carries a fresh, repeat financial trade-off.
3. **Routine-anchored** — use is cued by teaching routines; drops when routines pause (holidays, exams).
4. **Effort-averse** — anticipated effort prevents ever experiencing the time-saving benefit.
5. **Program-compliance-framed** — used as "IRC's tool" rather than a personally-owned one; fades once external prompts stop.
6. **Confidence-graduated reduction** — reduced use reflects growing competence, not disengagement.

None of the five contacts in this pilot mapped cleanly onto a single Vaidehi bucket — see each story's Persona mapping note for the honest ambiguity, and the two cases (#1, #5) that fit better outside her Part 2 typology entirely.
