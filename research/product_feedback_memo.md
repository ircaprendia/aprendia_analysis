# aprendIA product feedback — bot behaviour findings from the event schema build

*Philip Blue — 2026-07-03* *For: Bianca (dev), Sheila (PM), Jo (Education TA)* *Status: Draft*

------------------------------------------------------------------------

## In short

Building the event schema surfaced fifteen findings about how the bot actually behaves, distinct from anything about the analytics pipeline itself. One is urgent: Niger's system prompt carries unedited Nigeria-specific privacy content and an active contradiction over reflection prompts. Three describe a recurring pattern — teachers interrupting a menu flow with a live classroom question, and the bot answering it instead of returning them to the flow. The rest are spec-versus-deployment discrepancies and small, cheap fixes. None of this is a data problem — every finding below traces to real conversations, not an assumption from Bianca's design documentation.

------------------------------------------------------------------------

## Priority: Niger's privacy content is wrong for its country

- **Niger's system prompt carries unedited Nigeria-only privacy content — and it is actively reaching real users, not just sitting in a config file.** `niger_system_prompt.md` is a near-verbatim copy of the older, pre-2.0 Nigeria system prompt, with only the language section and one file reference edited for Niger.
  - Evidence in the source file: retains, unedited, an entire Nigeria-specific identity-documents list (NIN, TRCN, Voter's Card, NHIS, Pension PIN), Nigeria-only administrative terms (IPPIS, SUBEB, LGA), and a stray "for Nigeria" skin-tone emoji instruction. None of this applies in Niger.
  - Evidence in live conversations: checked real Niger message data directly. The bot's French-language privacy reminder sends the literal fragment "NIN/TRCN" to Niger teachers — eg *"...numéros d'identification comme NIN/TRCN, infos bancaires..."* (message `SMd430d1f3f4f5a4d3`, 2026-06-06; near-identical wording in `SM8486163cba9914a4`, 2026-04-30, the earliest occurrence found).
  - Time window: first seen 30 April 2026, 52 occurrences across 49 distinct contacts through the most recent occurrence on 24 June 2026 (message `SM7d6254a173420ae5`). The rate is climbing, not shrinking: 1 occurrence in April, 2 in May, 49 in June — tracking with Niger's overall message volume growing sharply in June, so not yet clear whether the rate itself is worsening independent of volume. No occurrence found in the 451 Niger messages sent since 24 June through 3 July, but that gap is too short and low-volume to confidently call this stopped — worth Bianca confirming directly rather than inferring from absence.
  - Why it matters: live privacy guidance built for the wrong country's ID system, and demonstrably reaching real Niger teachers, not a theoretical risk.
- **A separate, active contradiction over reflection prompts.** `niger_local_context.md` states the bot should never ask about personal reflections; the inherited system prompt and `global_pathway_instructions.md` both require two reflection prompts per module.
  - Why it matters: a real contradiction in the source-of-truth files, not an unused fossil — the bot cannot follow both instructions at once.
- **For:** Bianca, first. Sheila for the compliance and safeguarding implications.

------------------------------------------------------------------------

## A recurring pattern: menu interruptions get answered, not returned to flow

When a teacher interrupts a structured flow with an unrelated live question, the bot answers the question and does not return them to the flow. Three independent findings point at this one underlying behaviour.

- **Solve a Challenge: over a third of teachers don't get the promised output.** It's the most-chosen pathway (370 replies, vs 341 for Learn a Skill and 210 for Classroom Toolkit), but only \~232 (63%) go on to receive the intended four-part action plan.
- **Classroom Toolkit shows the same shape.** Of 191 teachers who genuinely pick the toolkit (confirmed by the bot's own welcome reply, not just the incoming word "toolkit"), 82 (43%) never receive actual content.
  - Evidence: nearly all 82 ask an unrelated classroom question (a lesson plan, a word definition, a scheme of work) right after the welcome message or the wellbeing sub-menu, and the bot answers that instead.
- **Onboarding shows a related but distinct failure.** Teachers get substantive answers to off-topic questions before completing — sometimes before starting — onboarding, despite the bot's own "Onboarding Scope Lock" saying this should gate everything else.
  - Evidence: \~1,751 of 5,938 Nigeria contacts (29.5%) never produce a single tracked onboarding, course, quiz, challenge, or toolkit event. The sampled cases suggest gate non-enforcement is a meaningful part of this, though not the whole of it.
- **A second, distinct wellbeing-support path exists and isn't instrumented.** One teacher who described feeling "aggressive" with pupils received genuine breathing-exercise guidance, delivered ad hoc in response to detected distress rather than through the toolkit's formatted wellbeing menu.
  - Why it matters: the bot has two ways of offering wellbeing support — menu-driven/structured and contextual/free-form — and only the first shows up in any analytics.
- **For:** Sheila and Jo, on whether the interruption pattern reflects the intended teacher experience. Bianca, on whether the ad hoc distress response should be logged.

------------------------------------------------------------------------

## Spec versus deployment: six discrepancies worth confirming

- **Course-selection confirmation is skipped 81% of the time.** `pathway-selection-agent.md` specifies the bot should always confirm a pick with "Great — you've selected [course]. Let's begin!" before starting Module 1.
  - Evidence: of 694 contacts shown the course menu, only 132 (19%) ever receive it. The rest go straight from a bare numeric reply into module content.
- **Two onboarding script generations are both live.** The older six-question `onboarding-agent.md` script and the newer `system_prompt.2.0.md` `onboard` worker both appear in recent data.
  - Evidence: questions the newer prompt assumed had been retired were asked verbatim as recently as 30 April 2026.
- **Classroom Toolkit shows 2 of its 4 documented options.** `classroom-toolkit.md` specifies an energy shifter, a wellbeing moment, a Teacher Wellbeing Plan, and a save-file feature — only the first two ever appear in real delivered menus.
- **Teacher Wellbeing appears to have launched without the team's awareness.** Real, sustained usage since 1 May 2026 — 290 Module 1 deliveries across 160 distinct contacts — which Philip did not expect to find live.
- **The course menu shows 4 of its 5 documented courses.** Active & Inclusive Learning and a planned Safeguarding course are confirmed still pending, so the gap itself is expected — but the spec carries no "pending" marker to say so.
- **Math delivers its three deep-dive modules in strict sequence, not the free-order unlock the course design specifies.** Checked against all 93 real completions, not a sample: 100% show sequential delivery, 0% show the non-linear framing the other three courses exhibit.
- **For:** Bianca, on all six. Sheila, on whether Teacher Wellbeing's rollout was tracked internally.

------------------------------------------------------------------------

## Small, cheap fixes

Narrow and low-risk — worth a single cleanup pass rather than individual escalation.

- **`{{final_score}}` template placeholder bug (likely already fixed).** Appeared unrendered in course-completion messages for 13 contacts, August 2025–March 2026, with no occurrences after 12 March — worth confirming closed.
- **Quiz messages sometimes leak an internal slot label to the teacher.** A literal "Question 1:" label shown to the user directly violates the system prompt's own rule against this.
- **Field-naming inconsistency across Bianca's own docs.** `onboarding_profile_fields.md`/`onboarding-agent.md` call a field `instructional_materials_tier`; `system_prompt.2.0.md`'s own state table calls it `instructional_materials`.
- **A validation-rule fossil.** `onboarding-agent.md`'s hidden validation logic still references a "Q5 priority outcome" question that no longer appears anywhere in the scripted onboarding text — a question was cut without a full logic cleanup.
- **A genuine cross-file contradiction in Classroom Management's deep-dive unlock logic.** `deep_dive_engagement_inclusion_learning.md` requires a specific prior deep dive before it unlocks; the Classroom Management course file claims both deep dives unlock together. Not an inference from data — a direct contradiction between two of Bianca's own source files.
- **For:** Bianca.

------------------------------------------------------------------------

## What this does not tell us

The 29.5% of contacts with no tracked event of any kind is context for the onboarding-gate finding above, not a separate result. Most of that population looks like genuine ad hoc question-askers who never engage with a structured pathway — a scope boundary, not a data gap, though gate non-enforcement is one plausible contributor to its size.

None of these findings are causal claims. Where a possible mechanism is named — the interruption pattern, the two onboarding generations — it is one plausible explanation among others the data cannot yet distinguish between.
