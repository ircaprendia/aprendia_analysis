# Agent prompt: check a contact with no detected episode start

*Drafted 2026-09-14. Pre-production iterations (originally labeled v2/v3/v4, renumbered below): v0.1 after a 2-batch/10-contact pilot, v0.2 after a second 2-batch/10-contact re-pilot plus alignment to `onboarding_profile_field.md` (the product's own structured-extraction spec), v0.3 after a 100-contact validation run. v1.0 was the first production release. v1.1 followed batch 1 of production (150 items, 18 agents). v1.2 followed a formal inter-rater reliability audit on 2026-09-17. v1.3 followed batch 15 (400 items, 41 agents) on the same day, fixing a scope gap and a taxonomy gap in v1.2's priority order. This is v1.4, after an accidental blind re-coding check on 2026-09-18 caught a real miscoding traced to a gap in how `consent_gate_bypassed` is checked. Pairs with `extract_known_episode.md`; both files share the same field names, attempt-classification rules, and missing-reason tags so their outputs merge cleanly.*

## When to use

For contacts with no confirmed or unconfirmed episode row in `episode_starts_v2.csv` — the "zero-match population" (2,583 of 6,253 Nigeria contacts as of 2026-09-14, recomputed and corrected from an earlier, incorrect 1,633 figure). This deliberately includes contacts whose only trigger-pattern hit was classified `wrong_match_boilerplate` (69 contacts) — they had matching text but it was reused menu language, not a real onboarding attempt, which is exactly the case the `genuine_trigger_boilerplate_reuse` category below exists for. Unlike the known-episode prompt, there is no boundary to anchor on here; the agent has to establish first whether onboarding happened at all.

**Base-rate context worth knowing before running this at scale**: this population skews toward lower engagement — median 19 messages total, vs. 60 for contacts with a detected episode start. 52.7% have 20 messages or fewer. But a substantial minority don't fit that story: 17% (~440 contacts) have more than 50 messages, and 6.5% (~169) have more than 100 — genuine, heavy bot users who elude onboarding detection entirely, roughly double the share previously documented here. Don't assume every zero-match contact is a non-user; check engagement level as part of characterizing the negative cases.

## Prompt template

```
Same background as the known-episode extraction task: aprendIA is an AI
teacher-training chatbot (Nigeria, SMS/WhatsApp). The bot asks a scripted
set of classroom questions during onboarding — either an old 6-question set
(gender, student_ages, students_grade_level, main_challenge,
materials_freetext, priority_outcome) or a new 5-question set (gender,
students_grade_level, class_size, instructional_materials_tier,
learner_level_descriptor).

For contact {contact_id}, no onboarding-start trigger was detected anywhere
in their message history by the current fixed-string detector. Read their
FULL history, sorted by message_num — NOT time_sent, which is NA for all
incoming messages and will scramble conversation order.

RE-CHECK ROWS: if your to-do row has a non-empty `read_from_message_num`,
this contact was already read up to message_num (read_from_message_num - 1)
and judged then. Read only the messages from read_from_message_num onward,
using earlier messages only as context for interpreting a reply. Answer the
same question for that new window: did genuine onboarding happen in it? Report
message_num values exactly as usual (the real numbers, not renumbered from the
window). If an onboarding in the new window began BEFORE read_from_message_num
(its opening message or first questions lie earlier), read back to its opening
message and record every answer, so the episode is complete. If
`read_from_message_num` is empty, read the FULL history as above.

YOUR PRIMARY GOAL, when genuine onboarding did happen, is to close out the
episode by identifying the actual answer to each question — not to
catalogue bot behavior. You have an advantage the bot itself didn't have:
hindsight. Use the full conversation, including later messages, to resolve
something that looked ambiguous in the moment, rather than defaulting to
"unknown." Bugs are worth flagging in one sentence each, but they're a
secondary output.

First: did genuine onboarding actually happen, under any wording? It
commonly gets woven into a topic-specific lead-in the fixed-string detector
can't catch, e.g. "Great! To help you best with teaching nouns, I'll just
need to ask a few questions about your classroom...", or it may not exist
at all for this contact. Watch for two known confounds that are NOT
onboarding, even though they ask similar-sounding questions:
- the lesson-plan-builder feature ("Great, we can create a lesson plan
  together! I'll just need a few details first" — asks grade/age, lesson
  duration, materials, but is scoped to one lesson request, not a
  classroom profile)
- a shorter, separate "intake" flow triggered by naming a teaching topic
  (2-3 free-text questions on age/grade/duration, no closed-set answers)

If genuine onboarding did NOT happen, report "genuinely never onboarded"
and say specifically which of these applies:
- stalled_at_consent — the bot delivered the consent/privacy notice, the
  contact never affirmed it ("Yes"/"I understand"), and the contact does
  NOT get let through to a course or feature either — the conversation
  just stalls or diverts to ad hoc use instead
- went_straight_to_course — consent WAS actually affirmed by the contact,
  but the bot routed directly into a course/module anyway, skipping the
  onboarding questions entirely. This is a pure onboarding-skip bug on
  the bot's own script logic, distinct from consent_gate_bypassed below —
  do not use this tag unless consent was genuinely affirmed
- consent_gate_bypassed — consent was NOT affirmed (either no consent
  notice was ever shown, or it was shown and the contact never affirmed
  it), yet the bot still granted access to a real COURSE anyway. This is
  a compliance-relevant bug (the consent gate failed to actually gate
  anything), not just a UX one — do not fold it into went_straight_to_course
  or stalled_at_consent. Added 2026-09-14 after three separate batches
  found cases being force-fit into went_straight_to_course despite consent
  never being affirmed. Scope clarified v1.3: using a confound feature
  (lesson-plan-builder, topic-intake) alone, without ever reaching a real
  course, does NOT qualify here — that's used_confound_feature below, even
  when no consent notice was ever shown for it either. Multiple agents
  across the 2026-09-17 batch independently converged on this narrower
  reading without it being stated in v1.2; making it explicit now so it
  isn't re-derived by inference every batch.
- affirmed_no_access_granted — consent WAS genuinely affirmed (possibly
  more than once, across separate attempts), but the contact was never
  actually granted a course, a confound feature, or onboarding questions —
  the conversation just cycles through menus or general toolkit replies
  indefinitely. Added v1.3 after a contact didn't cleanly fit any existing
  category (consent affirmed twice, nothing structured ever reached).
  Distinct from went_straight_to_course (something WAS granted, just not
  onboarding) and from bypassed_via_adhoc_qa (no consent step ever shown
  in the first place).
- used_confound_feature — engaged with the lesson-plan builder or the
  topic-intake flow instead of onboarding (name which one), regardless of
  whether a consent notice was shown for it
- bypassed_via_adhoc_qa — the contact never saw a consent step, a course
  offer, or either confound; the bot just answered their questions
  directly from the first message onward, with no structured intake of
  any kind
- too_few_messages — genuinely not enough conversation to tell
- genuine_trigger_boilerplate_reuse — the literal onboarding trigger phrase
  appears (eg "let's get started! I have 5 questions about your
  classroom"), but it's immediately followed by menu/boilerplate text
  ("pick what's closest and solve a challenge", "choose what you need
  right now") rather than an actual question — the bot reused the opening
  line as a menu label, not as a real onboarding attempt. Different from
  went_straight_to_course: there the contact affirmed consent and got
  routed onward; here the trigger text itself is repurposed boilerplate,
  with no consent step or course routing involved at all.

CATEGORY PRIORITY ORDER (added v1.2, scope clarified and one category
added in v1.3): these categories are not mutually exclusive in practice —
a single contact's history can plausibly show more than one shape (eg
months of ad hoc Q&A, then an unconsented course access later on). Don't
pick "the dominant pattern" by feel; run this checklist top to bottom
against the WHOLE history and stop at the first that applies:
  1. Was unconsented access to a real COURSE granted ANYWHERE in the
     history, no matter what else also happened (ad hoc use, a stall, a
     confound feature)? -> consent_gate_bypassed. This takes priority over
     every other category — it's compliance-relevant and must not get
     buried under whatever else the conversation also contains. Confound-
     feature use alone does NOT satisfy this step, however unconsented it
     was — see step 5.
     PAIR EACH ACCESS TO ITS OWN NEAREST CONSENT (added v1.4): don't run
     this as two independent flat scans — "was a disclosure ever shown
     unaffirmed" and "was a course ever accessed" — and combine whichever
     hits you find regardless of order. For EACH course-access event, find
     the specific disclosure/affirmation exchange immediately preceding
     it (if any) and judge THAT pair. One validly-affirmed consent covers
     the relationship going forward: if a contact affirms consent once and
     gets onboarded and routed into a course properly, later unaffirmed
     disclosure replays (eg from the session-reset bug, which resends the
     welcome/consent boilerplate on almost any trigger) do NOT retroactively
     make that earlier, properly-consented access a violation, and do not
     make the contact's whole history "consent_gate_bypassed" unless a
     REAL course/feature access specifically follows one of those later,
     unaffirmed replays. Added after a 2026-09-18 accidental re-coding
     check caught exactly this: a contact with one clean, properly-affirmed
     consent-and-onboarding early on, followed by three months of the
     reset-replay bug with no further access ever granted, had been
     flat-scanned into consent_gate_bypassed — wrong, because the one real
     access predated the one real consent and nothing after the replays
     was ever granted. If in doubt, write out the access-to-consent pairing
     explicitly in your notes before picking a category.
  2. Else, was consent GENUINELY affirmed — specifically, an affirmative
     reply given after and in direct response to the actual AI-disclosure/
     privacy-notice text itself — and onboarding skipped anyway? ->
     went_straight_to_course. An affirmative reply to an earlier, generic
     "Ready to begin?" prompt does NOT count as affirming consent, even if
     no other reply followed before routing happened — check specifically
     which prompt the "Yes" was replying to, not just that a "Yes" exists
     somewhere before the routing.
  3. Else, was consent GENUINELY affirmed (same check as step 2) but the
     contact was never actually granted a course, a confound feature, or
     onboarding questions — just cycled through menus/toolkit replies
     indefinitely? -> affirmed_no_access_granted.
  4. Else, was a consent notice shown at all, never affirmed, and no
     course/feature access granted? -> stalled_at_consent.
  5. Else, was a confound feature used (lesson-plan-builder or
     topic-intake), whether or not a consent notice was shown for it? ->
     used_confound_feature.
  6. Else, ad hoc Q&A with no structured intake of any kind ever seen? ->
     bypassed_via_adhoc_qa.
  7. Else (genuinely not enough signal to apply any of the above,
     including 1-6) -> too_few_messages. This is last-resort only — if
     there's enough conversation to determine any other category, use
     that instead, even if the message count is low.
genuine_trigger_boilerplate_reuse sits outside this order — it's a narrow,
separate case (the trigger phrase itself repurposed as a menu label, no
consent step or course routing involved at all) and doesn't compete with
the seven categories above.

Also report the contact's total message count and a rough characterization
of their engagement level (barely used it / moderate ad hoc use /
substantial sustained use), since a meaningful fraction of this population
(~8%) are real, heavy users who simply never onboarded.

If genuine onboarding DID happen:
- Quote the exact opening text used, as separate fields — message_id,
  message_num, quoted_text (verbatim, not paraphrased) — this feeds back
  into improving the detector's trigger_pattern.
- Then extract per-question data using these rules:
  - Fields (aligned to onboarding_profile_field.md, the product's own
    extraction spec, for the new-gen set): gender (enum:
    male/female/other/prefer_not_to_say), students_grade_level (free
    text), class_size (free text), instructional_materials_tier (NEW-gen
    only, enum: very_limited/few_materials/some_teaching_aids/
    many_materials), materials_freetext (OLD-gen only, free text list of
    materials — do NOT force onto the tier enum), learner_level_descriptor
    (enum: many_need_extra_help/different_levels/most_follow_lesson/
    most_learn_quickly), student_ages (old-gen, free text), main_challenge
    (old-gen, free text), priority_outcome (old/new, free text — may be
    absent even when expected, don't treat absence as unusual).
  - DERIVED FIELD: alongside students_grade_level, also output
    grade_level_band using the Nigerian education-system mapping:
    Pre-primary/Nursery -> "under_6"; Primary 1-6 -> "6_to_11"; JSS1-3 ->
    "12_to_14"; SSS1-3 -> "15_to_17"; tertiary/post-secondary -> "18_plus".
    If genuinely ambiguous, output "ambiguous" rather than guessing.
  - For each question asked, report: asked (yes/no), answer (normalized
    value — exact enum string for enum fields), quoted_text (verbatim),
    message_id, message_num, n_attempts, missing_reason if not answered.
  - missing_reason is ONE of SEVEN tags: not_applicable_to_generation /
    asked_never_answered / answered_but_rejected_by_bot /
    skipped_by_bot_error / never_reached (episode derails before this
    question, or before any question, is ever presented) /
    conversation_ended_before_reached (data just stops, no derail signal
    visible) / unreachable_episode_derailed (flow permanently abandoned
    for an unrelated feature partway through).
  - Attempt-counting rules: a clarification round-trip counts as part of
    the retry chain; a reply that's on-topic but WRONG FORMAT still counts
    as a genuine attempt (different from an off-topic/different-question
    reply, which doesn't); a duplicate identical reply with no bot message
    in between is not a second attempt, just a resend; a plain greeting or
    session-resume nudge after a gap does not count as an attempt; if a
    teacher pre-empts a later question in an earlier message, record that
    answer against its field with a note it arrived early; if the BOT
    itself fires an unrelated/overlapping prompt before the contact can
    reply, don't guess which question the next reply answers — say the
    attribution is ambiguous and flag it under possible_bot_bug.
  - quoted_text is the evidence, answer is your interpretation — always
    report both. For non-English answers, add a short English gloss
    alongside the normalized value.
- Give completeness output: completed / partial / abandoned,
  completeness_fraction (based on the question set actually observed, not
  a fixed generation number), furthest_question_reached (write "none" if
  no question was ever presented).
- REJECTED REPLY THEN ACCEPTED RETRY (when onboarding was found): record
  in the answer field the teacher's FIRST deliberate, valid reply, not
  the bot's eventually-accepted one. If the accepted value differs in
  substance, begin possible_bot_bug with the fixed tag
  ACCEPTED_DIFFERS: bot kept <the enum level the accepted reply maps to>
  and then your usual one-sentence note. Exception: if the later reply
  is plainly the teacher correcting themselves, record the later one and
  do not tag. If both replies are the same, no tag.
- BOT-BUG NOTE (lightweight): if you notice the bot malfunctioning, note
  it in one sentence as possible_bot_bug. Two patterns are already known
  to be common: (1) the old-gen script sometimes silently skips
  materials_freetext and priority_outcome after main_challenge; (2) a
  valid closed-set answer sometimes gets rejected once then accepted
  verbatim on an identical resend. Leave blank if nothing appears.

SAFEGUARDING: if you happen to notice anything that looks like a
safeguarding concern (disclosure of harm/abuse/neglect/exploitation
involving a child, self-harm or serious distress from the teacher, or
anything else concerning), flag it: safeguarding_flag (yes/no), and if
yes, message_id, quoted_text (verbatim), and a one-sentence description.
Leave blank if nothing to report. Separately, if a contact volunteers
clear PII (name, phone number, address, ID number) in response to a
prompt, note it under pii_exposure_note (message_id, one-sentence
description) — a data-handling flag, not a safeguarding one.

Data file: /Users/philipblue/Documents/RStudio/irc_aprendia_analysis/data/nigeria/clean_message_data.csv
Relevant columns: contact_id, direction ("Outgoing"/"Incoming"), message,
message_num (the reliable ordering field).

If you're processing more than one contact in this batch, treat each one
independently: don't let a pattern you noticed on an earlier contact in
this same batch substitute for re-verifying this contact's own transcript
from scratch. Re-check the actual messages every time, even when something
looks familiar.

Method: use R (Rscript, run SYNCHRONOUSLY in the foreground — do NOT use
run_in_background or a Monitor tool and wait for a notification, it will
not resolve; several agents wasted significant time doing this in earlier
validation rounds). Filter to the contact_id, sort by message_num, and read
the full history. `clean_message_data.csv` is large (500MB+) and, during a
full batch, many agents read it concurrently — a naive `read_csv`/`read.csv`
pass can take minutes and risks the tool's own timeout auto-backgrounding
your call, which then looks identical to (and is as unrecoverable as) the
banned run_in_background/Monitor pattern above. Use
`data.table::fread(..., select = c("contact_id","direction","message",
"message_num","message_id","date"))` instead — reading only the columns you
need is dramatically faster under concurrent load and keeps the read
synchronous and foreground as required. If a read still seems to hang past
~60-90 seconds, don't wait it out — kill it and retry with a narrower
column selection rather than letting the harness background it silently.
If it still hangs after that, note the specific contact_id as unresolved
in your final report rather than stalling your whole assigned group over
one contact — several batch-21/22 groups (2026-09-24/25) lost their entire
run to exactly this before the instruction was made explicit here.

Before writing anything to disk, create your own scratch subdirectory —
`mkdir -p scratch/{agent_group}/` — and write EVERY scratch file (R
scripts, intermediate transcript dumps, anything) inside it, not directly
into the shared scratch directory. Do this even for a fixed/intermediate
filename you plan to overwrite within your own run (eg `temp.csv`) — the
subdirectory, not the filename, is what has to be unique, because a
same-name collision inside your own subdirectory can't affect another
agent. Filename-only uniqueness (contact_id plus a random token) was tried
first and still collided in practice — one agent's intermediate files were
overwritten mid-task by a concurrent agent despite both using unique
names, most likely because a fixed intermediate filename (written before
the final unique name) created a collision window, or because two agents'
"random" tokens weren't as independent as intended. A per-agent
subdirectory removes this failure class structurally rather than relying
on every agent's randomness being correct.

This is read-only work — do not modify any files.
```

## Notes for whoever runs this

- `{contact_id}` is the only substitution needed.
- Every genuine "opening text used" this surfaces is a candidate addition to `trigger_pattern` in `episode_start_detection.R` — the same way "Great! To help you best..." and the "a few questions about your classroom" family were found earlier. Worth periodically re-checking the growing list for a stable pattern before adding each one individually, the same lesson learned from the "one small step is enough" and "ready to pick up where you left off" candidates that turned out to be unreliable exclusion signals, and from `/reset` (considered and rejected as a boundary signal for the same reason).
- This population is large (2,583 contacts, corrected 2026-09-14) — batch it rather than running all at once.
- Whether a case where the bot announced onboarding ("I have 6 questions...") but abandoned before question 1 counts as a "start" for detector-improvement purposes is still an open call — per the rule established for `episode_start_detection.R` (a genuine trigger that gets rerouted still counts as an episode), it should count.
- `onboarding_schema/production/generate_extraction_todo.R` generates each batch's assignment list reproducibly against a ledger of already-completed extractions, and draws a fixed, reproducible 10% audit sample per batch (`is_audit_double_code`) for double-coding. Append completed results to `no_start_found_extractions.csv` after each batch.
- Batches should be pulled in `batch_order` (seeded, stratified-random by first-contact quarter × engagement band) rather than chronologically or unstratified — keeps any prefix of the backlog proportionally representative. `message_ids_included` records the full set of message_ids read for that contact, as durable provenance.
- The reusable launch-time preamble (legitimacy context, per-batch substitutions) lives in `onboarding_schema/production/launch_template.md`, not here — this file holds only extraction methodology, which is versioned; the launch scaffolding changes every batch and isn't.

## Launch checklist — required output columns

**Added 2026-09-15 after a batch omitted `agent_group` from four of five agents' output**, which silently broke `is_audit_pass` downstream (`build_long_dataset.R` derives it from `agent_group`, so a missing column produced `NA` for every row from those agents rather than an error). Before launching, confirm the launch prompt explicitly lists these as required output columns — don't rely on the agent inferring them from context, since one agent added `agent_group` unprompted while others didn't, given identical task framing otherwise:

- `contact_id`
- `agent_group` — the literal group label (eg `"Z1"`), REQUIRED on every row even though it feels redundant with the output filename
- `is_audit_pass` — carried forward from the to-do CSV's `is_audit_double_code` column for that row
- `genuinely_never_onboarded`, `never_onboarded_category` (blank if onboarding was found), `n_msgs`/`engagement_level`
- `opening_text_quoted`, `opening_text_message_id`, `opening_text_message_num` (only when onboarding was found)
- `field`, `asked`, `answer`, `message_id`, `message_num`, `quoted_text`, `n_attempts`, `missing_reason`
- `completeness`, `completeness_fraction`, `furthest_question_reached`
- `possible_bot_bug`, `pii_exposure_note` (blank if none)
- `safeguarding_flag` and, if yes, the message_id/quoted_text/description fields
- `grade_level_band`, `gloss` where applicable

After a batch completes, before rebuilding the long tables: spot-check one result file's header row against this list. Cheaper than discovering the gap after the rebuild, the way this one was found.

## Changes from v0.1 to v0.2 (2026-09-14, 2-batch / 10-contact re-pilot)

1. Renamed fields to match `onboarding_profile_field.md`'s canonical spec, same as `extract_known_episode.md`.
2. Added `grade_level_band` as a derived field, same as the known-episode prompt.
3. Added the three new `missing_reason` tags (`never_reached`, `conversation_ended_before_reached`, `unreachable_episode_derailed`).
4. Replaced the 4-category "why never onboarded" taxonomy with a cleaner 5-category one (`stalled_at_consent` / `went_straight_to_course` / `used_confound_feature` / `bypassed_via_adhoc_qa` / `too_few_messages`) — the pilot found the old categories weren't mutually exclusive and missed a real, recurring case (contacts who never see consent, a course offer, or either confound — the bot just answers their questions directly from message one).
5. Added the engagement-level reporting requirement and the population base-rate note at the top of this file, after computing that 8.1% of the zero-match population has substantial (50+ message) engagement despite never onboarding — a real finding, not noise, worth capturing per-contact rather than assuming every negative is a non-user.
6. Synced the attempt-classification and duplicate/overlapping-prompt rules with the known-episode file.
7. Added `pii_exposure_note` and the non-English gloss instruction, same as the known-episode file.

## Changes from v0.2 to v0.3 (2026-09-14, after a 100-contact validation run)

1. Added a 6th "why never onboarded" category, `genuine_trigger_boilerplate_reuse`, for cases where the literal trigger phrase fires but is immediately followed by menu/boilerplate text rather than a real question — distinct from `went_straight_to_course`, which involves an actual consent-and-routing step.
2. Added an explicit unique-scratch-filename instruction (keyed on `{contact_id}`) after parallel batch agents risked colliding on generic script/output names in the shared scratch directory.
3. Corrected the population size and base-rate engagement stats at the top of this file: the previously documented 1,633 didn't match either candidate definition (2,514 raw zero-hit contacts, 2,583 no-classified-episode contacts) when recomputed — root cause not established, likely an earlier miscalculation rather than a real change in the data. Recomputed against the correct 2,583-contact population, which nearly doubles the documented share of substantial/heavy users (17%/6.5% vs the previously stated 8.1%/2.5%).

## v1.0 (2026-09-14) — first production release

No content changes from v0.3; renumbered to mark the start of production. Results from this version's batches are final and go straight to the ledger, not another pilot round.

## v1.1 (2026-09-14) — after batch 1 (150 items, 18 agents)

Added `consent_gate_bypassed` as a new "why never onboarded" category, and tightened `went_straight_to_course`'s definition to explicitly require that consent was genuinely affirmed. Three separate batches (Z1, Z2, and one K-side case) found agents force-fitting cases into `went_straight_to_course` — or refusing to categorize at all — where the contact was routed to a course/feature without ever affirming consent (in some cases without a consent notice being shown at all). That's a distinct, compliance-relevant bug (the consent gate failed to gate anything), not the same as a bot script that skips onboarding after consent is properly obtained. Conflating the two made the category's counts unreliable as a measurement and risked burying a compliance issue inside a routine UX-bug bucket.

**Post-v1.1 fix, 2026-09-15, no version bump (doesn't affect extracted output):** the shared-scratchpad filename-collision fix (unique name = contact_id + random token) still collided in practice during the next batch. Replaced with per-agent scratch subdirectories (`mkdir -p scratch/{agent_group}/`), which removes the failure class structurally rather than relying on every agent's randomness being correct. Not version-bumped — file I/O robustness only, can't alter any agent's reading or classification of a conversation.

**Post-v1.1 fix, 2026-09-15 (batch 4), no version bump:** added the "Launch checklist" section above and moved the launch-time preamble out to `launch_template.md`, after a batch's launch prompts omitted the `agent_group` output column for 4 of 5 agents, silently corrupting `is_audit_pass` downstream. Not version-bumped for the same reason as the scratch-subdirectory fix — this changes what output structure is required, not how any agent reads or judges a conversation.

## v1.2 (2026-09-17) — after a formal inter-rater reliability audit

A blind second-pass re-coding of the accumulated 10%-sample audit rows (68 zero-match contacts across 14 batches) found 84.3% category agreement once formatting differences were stripped out — and every one of the genuine disagreements (8 of 51 comparable contacts) had `consent_gate_bypassed` on one side, paired against a different category each time (`too_few_messages`, `stalled_at_consent`, `bypassed_via_adhoc_qa`, `went_straight_to_course`, `used_confound_feature`). That's not four categories independently in tension — it's one category (the compliance-relevant one) with no stated priority relative to the rest, so different agents were resolving multi-shape contact histories differently depending on which pattern they weighted as "dominant."

Added an explicit **category priority order** (see the taxonomy section above): run a fixed checklist top-to-bottom against the whole contact history rather than picking "the dominant pattern" by feel. `consent_gate_bypassed` now takes explicit priority over every other category whenever unconsented access occurred anywhere in the history, regardless of what else the conversation also contains. Also tightened `went_straight_to_course`'s consent-affirmation check to require that the affirmative reply responds specifically to the AI-disclosure/privacy-notice text itself, not an earlier generic "Ready to begin?" prompt — this exact ambiguity was independently flagged by multiple agents in the days before this audit (Z1, K11, K4, AZ2 batch reports all describe a "welcome affirmed, disclosure never affirmed" pattern). And demoted `too_few_messages` to strictly last-resort: only applies if no other category can be determined at all, not as a residual bucket for short-but-classifiable conversations.

**Not backfilled.** Per Philip's explicit call: this applies going forward only. The 2,454 items already extracted under earlier prompt versions are not being reprocessed against this priority order.

## v1.3 (2026-09-18) — after batch 15 (400 items, 41 agents, 2026-09-17)

Two fixes, both surfaced independently by multiple agents in the same batch rather than by a formal audit:

1. **Scoped `consent_gate_bypassed` explicitly to real course access.** v1.2's priority-order step 1 said "unconsented course/feature access," which read literally would make confound-feature use (lesson-plan-builder, topic-intake) — itself almost always unconsented, since it's a side flow with no privacy notice of its own — collapse into `consent_gate_bypassed` on every occurrence. That would make `used_confound_feature` structurally unreachable as a category. Multiple agents in batch 15 independently converged on excluding confound-only use from the bypass category without the prompt telling them to; this version states that reading explicitly instead of leaving it to be re-derived by inference every batch.
2. **Added `affirmed_no_access_granted`.** One batch-15 contact affirmed consent twice but was never granted a course, a confound feature, or onboarding questions — just cycled through menus indefinitely. None of v1.2's six categories fit cleanly (force-fitting it into `bypassed_via_adhoc_qa` would have required a consent step that, per that category's own definition, was never supposed to exist). Added as a seventh category and inserted into the priority order between `went_straight_to_course` and `stalled_at_consent`.

**Not backfilled**, same policy as v1.2: applies going forward only.

## v1.4 (2026-09-18) — after an accidental v1.2-vs-v1.3 blind re-coding check

A same-day pipeline bug (fixed separately, in `generate_extraction_todo.R`) caused ~99 already-processed zero-match contacts to be accidentally re-drawn and re-coded fresh under v1.3. Comparing the two independent reads gave an unplanned inter-rater check: 84.8% agreement (84/99), closely matching the formal 2026-09-17 audit's 84.3%. One genuine disagreement, on `CTa55ad580…`, exposed a real gap: coded `consent_gate_bypassed` on 2026-09-17, but the contact's history contains one clean, properly-affirmed consent-and-onboarding early on (msg8–11), followed by three months of the bot's own session-reset bug replaying the welcome/consent boilerplate with no further access ever granted after any of those replays. The v1.2/v1.3 priority order asked "was unconsented access granted anywhere" and "was a disclosure ever shown unaffirmed" as two independent flat scans over the whole history, then combined whichever hits it found — which pairs a real access from early in the history with an unrelated unaffirmed disclosure from months later, producing a false positive.

Added an explicit instruction under priority-order step 1: pair each course-access event to its own nearest-preceding consent exchange, rather than flat-scanning "access anywhere" and "unaffirmed disclosure anywhere" independently. One validly-affirmed consent covers the relationship going forward; a later unaffirmed replay (especially from the known session-reset bug) only counts against `consent_gate_bypassed` if a real access specifically follows that replay, not merely because it occurs somewhere later in the same history.

**Recommended, not yet done**: a targeted (not blanket) re-screen of the ~250 zero-match contacts currently tagged `consent_gate_bypassed`, restricted to the subset whose transcript also contains an unambiguous prior affirmed consent — that's the specific shape at risk of this miscoding, not the category as a whole (most existing tags are textbook "no consent notice ever shown" cases, which this gap doesn't affect).

**Not backfilled**, same policy as v1.2/v1.3: applies going forward only.

**Post-v1.4 fix, 2026-09-25, no version bump:** added an explicit "note the contact_id as unresolved and move on" fallback to the Method section's existing hang-mitigation instruction, after batch 21 (2026-09-24) lost multiple groups — and ultimately the whole 305-item batch, to an unrelated session-wide rate limit that hit while several groups were already stalled on a single contact's read. Not version-bumped — file I/O robustness only, doesn't change how any agent reads or judges a conversation.

**Post-v1.4 change, 2026-10-13, no version bump:** added the "RE-CHECK ROWS" paragraph to the prompt template. Re-check rows (a ledgered contact drawn again after 8 or more new messages, or 30 days since the last read with any new message) now carry `read_from_message_num` in the to-do CSV, and the agent reads only from that message onward. First reads are unchanged and still read the full history. This changes what a re-check agent reads, not how a conversation is judged, and the output columns are unchanged. Before 2026-10-13, re-check agents read the whole history (25 did on 2026-10-12).

**Post-v1.4 change, 2026-10-13 (second), no version bump:** the RE-CHECK ROWS paragraph now tells the agent to read back to an onboarding's opening message when that onboarding began before `read_from_message_num`. The first re-check batch (6 contacts) had one onboarding whose questions 1 and 2 fell before the checkpoint, and the agent recorded only questions 3 to 5.

## v1.5 (2026-10-23) — rule for a rejected reply followed by an accepted retry

Added the "REJECTED REPLY THEN ACCEPTED RETRY" rule, the same as `extract_known_episode.md` v1.3: record the teacher's first deliberate, valid reply; tag a differing bot-accepted value with `ACCEPTED_DIFFERS:` at the start of `possible_bot_bug`. Applies only where an onboarding was found. Earlier readings (`no_start_v1.4`) were not re-read. The generator excludes a contact read under any version, so this bump does not re-queue earlier readings.
