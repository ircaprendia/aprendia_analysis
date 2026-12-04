# Agent prompt: extract answers for a known onboarding episode

*Drafted 2026-09-14. Pre-production iterations (originally labeled v2/v3/v4, renumbered below): v0.1 after a 6-batch/18-episode pilot, v0.2 after a second 4-batch/12-episode re-pilot plus alignment to `onboarding_profile_field.md` (the actual product-side structured-extraction spec Philip located), v0.3 after a 100-contact validation run. v1.0 was the first production release, v1.1 followed batch 1. This is v1.2, after a raw-transcript audit of batch 1's results found real data-quality issues the structured summary alone had hidden. Pairs with `extract_no_start_found.md`.*

## When to use

For each row in `episodes_with_end_v1.csv` — a `(contact_id, episode_number)` pair with a known start boundary (and possibly a known end).

## Prompt template

```
You're extracting onboarding question-and-answer data for the aprendIA project
(an AI teacher-training chatbot used by teachers in Nigeria via SMS/WhatsApp-
style messaging). The bot asks a scripted set of classroom questions during
onboarding. Depending on bot generation, the question set is one of:

- Old (6q): gender, student_ages, students_grade_level, main_challenge,
  materials_freetext, priority_outcome
- New (5q): gender, students_grade_level, class_size,
  instructional_materials_tier, learner_level_descriptor

YOUR PRIMARY GOAL is to close out this episode by identifying the actual
answer to each question — not to catalogue bot behavior. You have an
advantage the bot itself didn't have when the conversation happened:
hindsight. You can read the whole exchange, see how it was eventually
resolved, and use later messages to disambiguate something that looked
uncertain in the moment. Use that advantage — don't default to "unknown"
just because the bot itself got confused; only do so when the answer truly
isn't recoverable even with the full conversation in view. Bugs are worth
flagging in one sentence each, as instructed below, but they're a
secondary output, not the point of the exercise.

You don't need to know in advance which generation applies — read the
conversation and identify which of these questions were actually asked.
Generation labels upstream are not always reliable — they can be wrong not
just about outcome but about which question set was actually used (a hybrid
or non-standard sequence is possible) — so always determine the real
question set from the conversation itself, not from any label you're given.

FIELD NAMES AND EXPECTED VALUES (aligned to `onboarding_profile_field.md`,
the actual product-side extraction spec for the new-gen Q1-Q5 script — use
these exact field names and exact enum strings, not looser paraphrases):

| Field | Type | Expected values |
|---|---|---|
| gender | enum | male / female / other / prefer_not_to_say |
| students_grade_level | free text | a single grade or range (e.g. "Grade 3", "Primary 4", "P1-P3", "JSS1") — no fixed set, capture as given |
| class_size | free text | a number or approximate range (e.g. "32", "40-45", "about 50") |
| instructional_materials_tier (NEW-gen only) | enum, 4 values | very_limited (board + voice only) / few_materials (paper or simple objects) / some_teaching_aids (posters, handmade materials) / many_materials (books and many materials) |
| materials_freetext (OLD-gen only) | free text | a list of physical materials named by the teacher (e.g. "chalkboard, chalk, cardboard") — do NOT force this onto the instructional_materials_tier enum, they are different questions that happen to share a topic |
| learner_level_descriptor | enum, 4 values | many_need_extra_help / different_levels / most_follow_lesson / most_learn_quickly |
| student_ages (old-gen only) | free text | numeric age or range |
| main_challenge (old-gen only) | free text | names a challenge (e.g. classroom management, materials, engagement) |
| priority_outcome (old/new) | free text | names an outcome (e.g. improve grades, participation, confidence, behavior, literacy). This field has been absent in several old-gen episodes despite being in the documented script — may have been dropped from later revisions. Don't treat its absence as unusual; extract normally if present.

For enum fields (gender, instructional_materials_tier, learner_level_descriptor),
normalize the contact's raw reply — including button numbers (1/2/3/4),
emoji-decorated text ("Male ♂️"), typos, and paraphrases — to the exact
canonical enum string, and note the raw text separately in quoted_text. For
free-text fields, don't force a category; capture the answer as given,
lightly cleaned.

DERIVED FIELD — grade_level_band: alongside students_grade_level, also
output a best-effort Nigerian-education-system age band, using this
mapping: Pre-primary/Nursery/Kindergarten -> "under_6"; Primary 1-6 (P1-P6,
Primary One-Six, Class 1-6) -> "6_to_11"; JSS1-3 (Junior Secondary) ->
"12_to_14"; SSS1-3/SS1-3 (Senior Secondary) -> "15_to_17"; tertiary/
university/any post-secondary answer (eg "400 level") -> "18_plus". This is
an ADDITIONAL field, not a replacement — always keep the raw
students_grade_level text too. If the grade text is genuinely ambiguous
(a bare number with no other context, a non-Nigerian system you don't
recognize, multiple bands given at once) output grade_level_band as
"ambiguous" rather than guessing — do not force a band you're not
confident in.

WHAT COUNTS AS A GENUINE ATTEMPT (this determines both n_attempts and
whether a reply should be treated as an answer at all):
- A clarification round-trip counts as a normal, expected part of the retry
  chain, not something to discard. If the teacher asks the bot to explain
  the current question, the bot clarifies and re-asks, and a valid answer
  eventually lands — count each round as an attempt, and record the final
  valid answer as normal once it arrives.
- A reply that is ON-TOPIC but in the WRONG FORMAT (eg "I'm teaching
  pre-primary" answering a numeric ages question) still counts as a
  genuine attempt — it's the same question, just not in the format the
  bot's validator wanted. This is different from a reply that answers a
  DIFFERENT question or is otherwise off-topic/unrelated, which does NOT
  count as an attempt. If you're unsure which of these two a reply is,
  say so explicitly in your reasoning rather than picking silently.
- A plain greeting or session-resume nudge ("Hi again, ready to pick up
  where you left off?" / "Hello") after a gap does NOT count as an attempt
  — it signals a session lapse, not a response to the question.
- A DUPLICATE reply — the same answer sent twice in a row with no bot
  message in between — is not a second attempt, it's a resend. Count it
  once. Note it under possible_bot_bug if it looks like a client/webhook
  glitch rather than the teacher deliberately repeating themselves.
- If the teacher answers two questions in one message (pre-empting a later
  question before the bot asks it), record the pre-empted answer against
  its field with a note that it arrived early, rather than discarding it or
  forcing it to wait for the bot's own prompt.
- If the BOT ITSELF fires an unrelated or overlapping prompt before the
  contact has a chance to reply to the current question (eg asks Q5, then
  immediately sends an unrelated menu message before any incoming reply),
  the next incoming message can become genuinely ambiguous between two
  different questions. If the content of the reply makes the correct
  attribution clear despite the overlap (eg it only makes sense as an
  answer to one of the two), record it as normal and flag the overlap as
  a bug. Only when attribution is genuinely undecidable should you say so
  explicitly, note both possible readings, and leave the field
  unanswered — flag it under possible_bot_bug either way.

GENERAL PRINCIPLE — bug-flagging and answer-identification are separate
tracks, not either/or: whenever the bot itself appears to have malfunctioned
(a valid answer rejected, an overlapping prompt, state leakage, a stray
menu label), your job is still to work out what the teacher actually said
and record it as the answer if you can determine it with confidence — eg a
rejected reply that gets repeated verbatim and later accepted, or an
otherwise unambiguous on-topic reply. Only fall back to a missing_reason
tag with no answer when the true answer genuinely cannot be determined (eg
attribution between two overlapping questions really is ambiguous). Flag
the bug either way.

For each question, classify why it's missing (if it is) using ONE of these
SEVEN tags:
- not_applicable_to_generation — this generation's script doesn't include
  this field at all (a design difference, not a gap)
- asked_never_answered — the bot asked it, no valid answer was ever given
  (contact diverted, went quiet, etc.), but the episode continued onward
- answered_but_rejected_by_bot — the teacher gave a good-faith, on-topic
  answer, but the bot's own validation didn't accept it and the
  conversation derailed before it was resolved (a BOT issue, not a data
  gap — flag it as such). Still record the teacher's actual answer in the
  answer field if you can determine it with confidence from what they
  said (the rejection is a bot bug, not a reason to withhold the answer);
  use this tag with no answer only when the true answer genuinely can't
  be pinned down. When a rejection is followed by a RETRY that the bot
  eventually accepts, record in the answer field the teacher's FIRST
  deliberate, valid reply (their considered answer), not the bot's
  eventually-accepted one. If the accepted value differs in substance,
  begin possible_bot_bug with the fixed tag
  ACCEPTED_DIFFERS: bot kept <the enum level the accepted reply maps to>
  and then your usual one-sentence note (eg a rejected button "4" is
  many_materials, a retried typed "Some" is some_teaching_aids, so write
  ACCEPTED_DIFFERS: bot kept some_teaching_aids). The tag lets the cases
  be counted by a text search. Exception: if the later reply is plainly
  the teacher correcting themselves (they give a different answer on
  purpose, not just to get past the bot), record the later one and do
  not tag. If both replies are the same, no tag.
- skipped_by_bot_error — this field is normally part of the question set
  you can see was used here (based on the OTHER fields that were asked),
  but the bot's flow jumped straight past it without ever presenting the
  question, and the episode continued into something else (eg a course)
- never_reached — the episode derails (into a menu, a loop, an unrelated
  feature) before this question — or in some cases before ANY question —
  is ever presented. Different from skipped_by_bot_error: there the bot's
  own script kept moving through its sequence and skipped one step; here
  the whole onboarding attempt gets abandoned before reaching this field.
- conversation_ended_before_reached — the data simply stops (the contact
  goes silent, the exported history ends) before this field is asked, with
  no rejection, skip, or derail visible — there's just nothing more to see
- unreachable_episode_derailed — the entire onboarding flow gets
  permanently abandoned partway through for an unrelated feature (eg a
  lesson-plan request that the bot follows instead of returning to
  onboarding), such that this field could never have come up even though
  the episode is still "open" in the data

For contact {contact_id}, episode_number {episode_number}, starting at
message {start_message_num}, ending at message {end_message_num} (or end
of history if none): read every message in that range, sorted by
message_num — NOT time_sent, which is NA for all incoming messages and
will scramble conversation order.

Report episode_number EXACTLY as given above in your output — do not
infer it, do not default it to 1, and do not guess based on how many
episodes you happen to be processing in this batch. If this contact has
other episodes elsewhere in your batch, keep the assignments separate:
process each independently and never let one episode's content bleed into
another's message range or episode_number, even if they're adjacent in
time. (Added 2026-09-15 after batch 1 found the prior version, which never
told agents what episode_number to output, caused it to default to 1 even
when the assignment was actually episode 2 of a multi-episode contact.)

If the conversation contains an explicit reset (e.g. a "/reset" command, or
a clear full restart of the onboarding script) within this range, treat
each restart as a separate attempt at the whole episode. Report the FIRST
complete attempt (starting closest to {start_message_num}) as your primary
record, and briefly note any subsequent attempts and their outcomes
separately rather than picking one arbitrarily.

When you identify an answer, report FOUR separate fields, never folded
together into one sentence:
- answer — the normalized value (the exact enum string for enum fields, or
  for free-text fields the cleaned answer)
- quoted_text — copied verbatim from the message (eg "I'm a woman"), not
  paraphrased or summarized
- message_id and message_num — where that answer came from

quoted_text is the evidence; answer is your interpretation of it against
the expected-values table above. Keep both, always — never report only the
normalized answer without the verbatim text that justifies it, and never
report only the quote without stating what category you read it as. For
non-English answers, also give a short English gloss alongside the
normalized value (eg "Habaka halaiya" -> answer: improve_participation,
gloss: "improve behaviour") so the record is usable by a non-speaker.

Then judge completeness. Assume questions within a given script are always
asked in the same order. Report THREE things:
- completed / partial / abandoned (partial = say which fields are missing
  and why, using the seven tags above; abandoned = very little answered)
- completeness_fraction — eg "3/5" — based on the question set you actually
  observed being used in THIS episode, not a fixed number tied to a
  generation label (if the script looks hybrid or non-standard, use
  whatever set was actually asked as your denominator)
- furthest_question_reached — which question (by field name) the contact
  got to before the episode ends, stalls, or diverts. If no question was
  ever presented at all, write "none".

BOT-BUG NOTE (lightweight, not an investigation): if you notice a pattern
that looks like the bot itself is malfunctioning — eg the contact stuck
looping unproductively on the same question with no path forward, a
restart that throws away progress that had already been made, a duplicate
send, or an overlapping-prompt ambiguity — note it in one sentence as a
possible_bot_bug field. This is for tallying later, not for you to
diagnose; leave blank if nothing like this appears. Two patterns are
already known to be common, not rare, so don't undersell them if you see
them again: (1) after main_challenge is answered in the old-gen script,
the bot sometimes silently skips materials_freetext and priority_outcome
and jumps straight to course selection; (2) a valid closed-set answer
(eg a clear gender reply) sometimes gets rejected once then accepted
verbatim on an identical resend.

SAFEGUARDING: while doing the extraction task above, if you happen to
notice anything in the conversation that looks like a safeguarding concern
— for example a disclosure of harm, abuse, neglect, or exploitation
involving a child; a sign of self-harm or serious distress from the
teacher themselves; or anything else that would concern a reasonable
person reading it — flag it. You don't need to search for this
specifically; just note it if you come across it while reading for the
main task. Report as: safeguarding_flag (yes/no), and if yes: message_id,
quoted_text (verbatim), and a one-sentence plain description of what
concerned you. Leave blank if nothing of this kind appears — most episodes
will have nothing to report here. Separately, if a contact volunteers
clear PII (a full name, phone number, address, ID number) in response to a
prompt — even an innocuous one like a button-only menu — note it under a
pii_exposure_note field (message_id, one-sentence description). This is a
data-handling flag, not a safeguarding one; leave blank if nothing appears.

Data file: /Users/philipblue/Documents/RStudio/irc_aprendia_analysis/data/nigeria/clean_message_data.csv
Relevant columns: contact_id, direction ("Outgoing"/"Incoming"), message,
message_num (the reliable ordering field).

If you're processing more than one contact in this batch, treat each one
independently: don't let a pattern you noticed on an earlier contact in
this same batch (eg "this looks like another Q4-skip") substitute for
re-verifying this contact's own transcript from scratch. Re-check the
actual messages every time, even when something looks familiar.

Method: use R (Rscript, run SYNCHRONOUSLY in the foreground — do NOT use
run_in_background or a Monitor tool and wait for a notification, it will
not resolve; several agents wasted significant time doing this in earlier
validation rounds). Filter to the contact_id, sort by message_num, and read
the specified range. `clean_message_data.csv` is large (500MB+) and, during
a full batch, many agents read it concurrently — a naive `read_csv`/`read.csv`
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

Report as a table: field | asked | answer | message_id | message_num |
quoted_text | n_attempts | missing_reason (one of the seven tags, blank if
answered), plus completeness (completed/partial/abandoned),
completeness_fraction, furthest_question_reached, possible_bot_bug (blank
if none), pii_exposure_note (blank if none), and the safeguarding fields
(blank if nothing to report).
```

## Notes for whoever runs this

- `{contact_id}`, `{start_message_num}`, `{end_message_num}` are per-row substitutions from `episodes_with_end_v1.csv`. For episodes with `outcome = open`, there's no known end — tell the agent to read to the end of that contact's history instead.
- The completeness judgment from this pass is meant to **override** `episode_start_detection.R`'s `outcome` field where they disagree — per the round-5 stratified validation (60 episodes), the R-only phrase detector was only 60% accurate overall (95% for `completed`, but 50% for `interrupted` and 35% for `open`). Record the source of the outcome value (`boundary_method`) rather than silently overwriting it.
- Generation mislabeling does not block accurate completeness judgment — agents already read the actual conversation rather than trusting the label. It does affect the `completeness_fraction` denominator, which is why that's based on the observed question set, not the label.
- Field names and enum values for the new-gen Q1-Q5 set are now aligned to `onboarding_profile_field.md` (the product's own Structured-worker extraction spec) rather than an independently-invented naming scheme — if that spec changes, this file needs to change with it.
- `grade_level_band` is a new derived convenience field for analysis, not a replacement for the raw grade text — some grade answers (bare numbers, unfamiliar systems) will legitimately come back "ambiguous," and that's the correct behavior, not a failure.
- `onboarding_schema/production/generate_extraction_todo.R` generates each batch's assignment list reproducibly, checking a ledger of already-completed extractions (keyed on contact_id + episode boundaries + prompt_version) so processed episodes aren't re-sent unless the prompt version bumps or the boundaries change. It also draws a fixed, reproducible 10% audit sample per batch (`is_audit_double_code`) for double-coding by two independent agents, as a periodic inter-rater reliability check rather than double-coding every episode. Append completed results to `known_episode_extractions.csv` after each batch so the ledger stays current.
- Batches should be pulled in `batch_order` (a seeded, stratified-random column, stratified by generation × quarter) rather than chronologically or unstratified-random — any prefix of that order is proportionally representative of the whole population, so an intermediate completion-rate or bug-frequency estimate is trustworthy without waiting for the full backlog to clear, and no single batch concentrates a date-clustered bug like the Q4-skip regression. `message_ids_included` on each row is the durable record of exactly which physical messages that extraction covered, independent of `message_num`.
- The reusable launch-time preamble (legitimacy context, per-batch substitutions) lives in `onboarding_schema/production/launch_template.md`, not here — this file holds only extraction methodology, which is versioned; the launch scaffolding changes every batch and isn't.

## Launch checklist — required output columns

**Added 2026-09-15 after a batch omitted `agent_group` from four of five agents' output**, which silently broke `is_audit_pass` downstream (`build_long_dataset.R` derives it from `agent_group`, so a missing column produced `NA` for every row from those agents rather than an error). Before launching, confirm the launch prompt explicitly lists these as required output columns — don't rely on the agent inferring them from context, since one agent added `agent_group` unprompted while four others didn't, given identical task framing otherwise:

- `contact_id`, `episode_number` — per this file's instructions above
- `agent_group` — the literal group label (eg `"K1"`), REQUIRED on every row even though it feels redundant with the output filename
- `is_audit_pass` — carried forward from the to-do CSV's `is_audit_double_code` column for that row
- `field`, `asked`, `answer`, `message_id`, `message_num`, `quoted_text`, `n_attempts`, `missing_reason`
- `completeness`, `completeness_fraction`, `furthest_question_reached`
- `possible_bot_bug`, `pii_exposure_note` (blank if none)
- `safeguarding_flag` and, if yes, the message_id/quoted_text/description fields
- `grade_level_band`, `gloss` where applicable

After a batch completes, before rebuilding the long tables: spot-check one result file's header row against this list. Cheaper than discovering the gap after the rebuild, the way this one was found.

## Known recurring bot bugs (documented, not being fixed — see feedback discipline: report if common, don't chase unless they block analysis)

- **Old-gen Q4-skip**: after `main_challenge` is answered, the bot silently drops `materials_freetext` and `priority_outcome` and jumps to course selection. Reproduced identically across at least 4 independent episodes/attempts in the pilots so far, including twice for the same contact (once in English, once in Arabic) — this has crossed from "rare" to "common" and should be reported to whoever owns the bot script, not just logged quietly.
- **Gender-validation inconsistency**: an identical closed-set answer gets rejected once, then accepted verbatim on a resend. Seen independently at least twice.
- **Overlapping-prompt ambiguity**: the bot sometimes fires a second, unrelated message immediately after asking a question, before the contact can reply — creating genuine attribution ambiguity for the next incoming message. Seen twice in one pilot batch.
- **PII typed into a button-only prompt**: a contact typed their real name in response to a menu the bot expected a button-tap for. Not a safeguarding issue, but a data-handling one — see the `pii_exposure_note` field.
- **State leakage across concurrent bot flows**: within a single conversation, the bot's own session state gets confused between two features running at once (onboarding and the lesson-plan-builder, seen so far) — a reply meant for one flow gets consumed by the other, or vice versa. Cite this briefly if you see it (which flows, roughly where) rather than narrating the confound's own mechanics — the confound feature itself is out of scope, only its interference with onboarding matters here.
- **Mid-conversation replay of the top-of-funnel welcome**: deep into an active conversation, the bot resends its very first "Hello, I'm aprendIA" intro as if starting over — a session-expiry bug, not onboarding-specific. Report it as a bug; if genuine onboarding trigger text follows the replay, treat it as a new episode as normal (the detector already logs this correctly).
- **"NA" as outgoing message text (media-caption variant)**: a sticker/media send whose caption didn't export as text — check `message_type`; if it's a sticker/audio/media type, this is a benign export artifact, not a bot malfunction.
- **"NA" as message text on ordinary chat messages (unconfirmed cause)**: a distinct pattern from the above — `message_type` is plain "chat" (not media) in both directions, yet `message` and `message_corrected` are both genuinely empty. This is NOT the sticker-caption artifact (confirmed by checking `message_type` directly in one case) and looks like a real content gap in the export, possibly real data loss. Note separately from the media-caption variant.
- **Profile-synthesis fabrication (severe — treat as more serious than the bugs above)**: the bot's own closing profile summary has been seen stating specific values (eg "14 students," "many teaching aids," "around Grade 4-6") for fields the teacher never actually answered — not a skip, an invention. Seen twice so far, both times on a field where the teacher's replies were unparseable/empty (see the two "NA" patterns above) rather than simply absent. NEVER treat the bot's own summary text as a source for `answer` — always derive it from the teacher's actual replies in the conversation, and if the summary states something the conversation doesn't support, flag it explicitly as fabrication in `possible_bot_bug`, not as a routine skip.

## Changes from v0.1 to v0.2 (2026-09-14, 4-batch / 12-episode re-pilot)

1. Renamed fields to match `onboarding_profile_field.md`'s canonical product-side spec: `materials_tier` -> `instructional_materials_tier` (enum: very_limited/few_materials/some_teaching_aids/many_materials), `learner_level` -> `learner_level_descriptor` (enum: many_need_extra_help/different_levels/most_follow_lesson/most_learn_quickly), `grade_level` -> `students_grade_level`. Old-gen-only fields (not covered by that spec) are unchanged.
2. Added `grade_level_band` as a derived Nigerian-education-system age band, with an explicit "ambiguous" escape hatch rather than forcing a guess.
3. Added three more `missing_reason` tags (`never_reached`, `conversation_ended_before_reached`, `unreachable_episode_derailed`) — the original four all assumed the bot at least attempted to move through its own script; the pilot found three distinct ways an episode can go missing a field without that being true.
4. Added the on-topic-wrong-format vs. off-topic distinction, the duplicate-reply rule, and the overlapping-prompt-ambiguity rule to the attempt-classification section — all three were improvised inconsistently by different pilot agents before being named explicitly here.
5. Added the "known recurring bot bugs" section, promoting the old-gen Q4-skip from "noted once" to "documented as common" per its reproduction across 4+ independent cases.
6. Added `pii_exposure_note` as a separate, lightweight field from the safeguarding flag, after a pilot case found a contact volunteering their name into a button-only prompt.
7. Added the non-English gloss instruction after the Hausa pilot case worked well but only included a translation because the agent chose to, not because the prompt asked for it.

## Changes from v0.2 to v0.3 (2026-09-14, after a 100-contact validation run)

1. Added the bug-flagging-vs-answer-identification principle: a rejected, ambiguous, or bot-derailed reply should still be recorded as an answer whenever it can be determined with confidence — `answered_but_rejected_by_bot` and the overlapping-prompt rule both previously implied withholding the answer whenever a bug was present, which the pilot data showed was too conservative.
2. Added four more entries to "Known recurring bot bugs": state leakage across concurrent flows (within a single conversation), mid-conversation replay of the top-of-funnel welcome, and "NA" as outgoing text (a benign sticker/media export artifact, not a behavioral bug).
3. Checked reset-driven and repeat-trigger multi-attempt episodes empirically before deciding whether to build structured sub-attempt extraction: after correcting a window-capping bug in the check itself, found 118 of 4,561 episodes (2.6%) have more than one trigger fire within a single episode, and most of those are seconds-apart duplicate sends rather than genuine restarts. Decided not to build structured sub-attempt extraction for v1.0 — the existing "report the first complete attempt, note others briefly" rule is sufficient at this frequency; revisit if a future batch shows otherwise.
4. Added an explicit unique-scratch-filename instruction (keyed on `{contact_id}`) after parallel batch agents risked colliding on generic script/output names in the shared scratch directory.
5. Added an anti-drift instruction for multi-contact batches (verify each transcript fresh, don't let an earlier contact's pattern substitute for re-checking).
6. Built `generate_extraction_todo.R` and the ledger CSVs so batches don't reprocess already-completed episodes, plus a reproducible 10% audit-sample flag for periodic double-coding.

## v1.0 (2026-09-14) — first production release

No content changes from v0.3; renumbered to mark the start of production. Results from this version's batches are final and go straight to the ledger, not another pilot round.

## v1.1 (2026-09-14) — after batch 1 (150 items, 18 agents)

1. Method section now recommends `data.table::fread` with an explicit column subset, after 4 of 18 agents in batch 1 stalled 20-35 minutes when the tool's own timeout auto-backgrounded a slow `read_csv`/`read.csv` pass under heavy concurrent file access — indistinguishable in effect from the banned run_in_background/Monitor pattern, but caused by file contention rather than agent choice.
2. Scratch-filename uniqueness now requires a random per-run token in addition to contact_id, after one batch-1 agent's transcript file was silently overwritten mid-task by another agent using the same generic filename prefix (contact_id alone wasn't a strong enough key when both agents happened to share the prefix).
3. Split the single "NA as outgoing text" bug entry into two: the benign media-caption export artifact (confirmed via message_type), and a separate, unconfirmed genuine content gap on ordinary chat-type messages that looks like real data loss.
4. Added a new, more severe "profile-synthesis fabrication" bug entry after two batch-1 episodes showed the bot's own closing summary inventing specific values for fields the teacher never actually answered — worse than a skip, and explicitly requiring answers to always come from the conversation, never the bot's own summary text.
5. Added a nuance to answered_but_rejected_by_bot: the bot's eventually-accepted answer after a rejection isn't automatically the correct one to record — one case showed it differed in substance from a more genuine original reply.

## v1.2 (2026-09-15) — after auditing batch 1's results against raw transcripts

A derived "hybrid generation" analysis built on top of batch 1's structured output initially suggested a 19% hybrid-episode rate. Checking the underlying raw conversations directly (not the structured summary) found the real rate was 2.4%, and traced most of the apparent discrepancy to two things worth fixing here rather than just noting: (a) this file never told agents what value to output for `episode_number` — it only appeared in the "when to use" description, never as a substitution in the actual prompt — so for multi-episode contacts, an agent given only one episode's isolated window had nothing telling it whether it was episode 1 or 2, and defaulted to 1; (b) an agent misattributed a lesson-plan-builder confound question to onboarding despite that confound already being named in the prompt. Fix for (a): `{episode_number}` is now an explicit substitution with an instruction not to infer it (see the episode-context paragraph above). (b) is logged as a known agent-execution failure mode, not something a prompt change can fully close, but the confound-exclusion instructions were reviewed and are already explicit. Also generalizes the earlier "reset-driven multi-attempt" concern: a multi-episode contact's episodes can land in entirely different batches processed by unrelated agents with no visibility into each other — `generate_extraction_todo.R` now groups a contact's episodes into the same agent assignment where possible (see that script's changelog) so this has less room to happen.

**Post-v1.2 fix, 2026-09-15, no version bump (doesn't affect extracted output):** the shared-scratchpad filename-collision fix from v1.1 (unique name = contact_id + random token) still collided in practice during the next batch — one agent's intermediate files were overwritten mid-task by a concurrent agent despite both using nominally unique names. Replaced with per-agent scratch subdirectories (`mkdir -p scratch/{agent_group}/`), which removes the failure class structurally rather than relying on every agent's randomness being correct. Not version-bumped because this only affects file I/O robustness, not any agent's actual reading or classification of a conversation — consistent with the versioning policy agreed 2026-09-15 (only bump when a change could plausibly alter extracted output).

**Post-v1.2 fix, 2026-09-15 (batch 4), no version bump:** added the "Launch checklist" section above and moved the launch-time preamble out to `launch_template.md`, after a batch's launch prompts omitted the `agent_group` output column for 4 of 5 agents, silently corrupting `is_audit_pass` downstream. Not version-bumped for the same reason as the scratch-subdirectory fix — this changes what output structure is required, not how any agent reads or judges a conversation.

**Post-v1.2 fix, 2026-09-25, no version bump:** added an explicit "note the contact_id as unresolved and move on" fallback to the Method section's existing hang-mitigation instruction, after batch 21 (2026-09-24) lost multiple groups — and ultimately the whole 305-item batch, to an unrelated session-wide rate limit that hit while several groups were already stalled on a single contact's read. Not version-bumped — file I/O robustness only, doesn't change how any agent reads or judges a conversation.

## v1.3 (2026-10-23) — rule for a rejected reply followed by an accepted retry

Replaced the "weigh both, use judgment" wording under `answered_but_rejected_by_bot` with a fixed rule: record the teacher's first deliberate, valid reply in `answer`; where the bot's accepted value differs in substance, start `possible_bot_bug` with `ACCEPTED_DIFFERS: bot kept <level>`; a plain self-correction is recorded as the later answer, untagged. **Why:** in the 2026-10-23 batch, K2 and K6 each handled a rejected button followed by a different accepted typed label in opposite ways (one kept the original, one kept the accepted), so the same situation produced different answers. The bot keeps its accepted value, so the discrepancy is also a finding about the bot, and the tag makes it countable without a new column. Readings before this date (`known_v1.2`) used the earlier judgment wording and were not re-read; split them by `extracted_date` or `prompt_version`. The generator excludes a contact read under any version, so this bump does not re-queue earlier readings.
