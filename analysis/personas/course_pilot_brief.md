# Course-conversation pilot — reader brief

*Read this in full before starting. Every reader gets the same brief; only the contact differs.*

## What this is

You are reading one teacher's entire history with aprendIA, a WhatsApp teacher-training bot in Nigeria, and writing a **one-page story** of what happened.

This is a **proof of concept**, and the test is not whether you find something interesting. It is whether a qualitative researcher would find your story useful **before interviewing that teacher**. Write for that reader.

You are one of fourteen readers working independently. You will not see the others' work and should not speculate about it.

## Getting the data

Work from the repo root. Your contact's messages are in `data/nigeria/clean_message_data.csv` (506 MB — filter, do not load whole). Sessions are in `data/nigeria/session_data.csv`, events in `data/nigeria/event_schema.csv`, and teacher-level context in `data/nigeria/contacts_data.csv`.

Use R. Filter to your `contact_id`, order by time, and read the conversation in sequence. **`session_id` is a per-contact ordinal, not a unique key** — join on `contact_id + session_id`.

## What to describe

Read the whole history, then describe:

- **What they did first**, and how the opening went.
- **What course or courses they started**, if any — and how they arrived there.
- **Whether starting was easy.** Did the bot's offer make sense? Did they choose, or get steered?
- **Whether they got lost.** Repeated steps, restarts, invalid inputs, questions the bot didn't answer, silences after a bot message.
- **What they actually used it for**, over time, and whether that changed.
- **How it ended**, or whether it did.

## The discipline that matters

**Describe. Do not explain.** Say what happened and in what order. Do not write *why* a teacher did something — you are reading text, not minds, and a single case cannot support a cause. If a pattern suggests a reason, say "consistent with" and name the alternatives.

**Flag ambiguity rather than resolving it.** If two readings fit, say so and give both. A story that says "genuinely unclear whether she lost interest or lost airtime" is more useful than one that picks.

**Invent nothing.** Every statement traces to something in the record. If you find yourself inferring to fill a gap, describe the gap instead.

**Say when it doesn't fit.** If this teacher's behaviour doesn't resemble any recognisable pattern, say that plainly. Do not force a category. A teacher who fits nothing is a useful finding.

**Note what the record cannot show.** A message log has no tone, no classroom, no context outside the app. Where the interesting question is invisible to you, name it — that is what the interview is for.

## De-identification — mandatory

- **No names**, no phone numbers, no contact IDs anywhere in the prose.
- **No verbatim quotes of the teacher.** Paraphrase what they wrote. If exact wording matters, describe it ("asked for a lesson plan on fractions" rather than quoting).
- **Bot text is the exception, and you should quote it exactly.** The bot's own messages contain no personal data — they are product output. When you report anything about how the bot behaved (a menu, a rejection message, a mislabelled course description, a broken flow), **quote the bot's wording verbatim, or record the search string you used to find it.** Added 2026-09-09 after four readers independently reported the same bot-side defect and none of it could be verified at population scale later, because all four had correctly paraphrased under the old rule. A finding about the bot that cannot be searched for is a finding that dies with your file.
- Concrete role and context is fine and wanted: "female Grade 1 teacher, class of 22, textbook only, names classroom management as her main difficulty".
- **Safeguarding:** if anything in the record suggests risk to a child or adult — disclosure of violence, distress, anything requiring a referral — stop describing it, flag it in a clearly marked line at the end of the story, and do not reproduce the content.

## Output

Write `analysis/personas/course_pilot/<label>.txt` where `<label>` is given in your instruction. Use markdown content in the `.txt` file.

Structure:

```
# Story <label>

**Who:** [role, class size, materials, stated challenge — whatever the record holds]
**Span:** [first to last activity, number of sessions, rough message volume]

## What happened
[400–600 words. Chronological. Plain prose, no bullets.]

## What the event record says
[Does the structured data agree with the conversation? Note any disagreement —
this has previously surfaced real detection faults.]

## What is ambiguous
[Where two readings fit. Be specific.]

## What an interviewer should ask
[Three or four questions this record raises and cannot answer.]

## Doesn't fit
[Anything that resembles no pattern you can name. Optional but valued.]

**Safeguarding flag:** [none / see note]
```

## Report back

Two or three sentences only: who this teacher is in one line, the single most striking thing in the record, and whether you think the story would be useful to someone about to interview them.
