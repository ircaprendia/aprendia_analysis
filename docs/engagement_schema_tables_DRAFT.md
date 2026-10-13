# engagement_schema: draft table definitions

*Draft, 2026-10-06. Nothing here is decided. Written to be argued with, and to show which fields a detector or R could fill and which need an agent. Companion to `docs/engagement_schema_design.md`.*

## How to read the source column

Every field carries one source tag:

- **R** — computed from message metadata. No judgement. Counts, timestamps, sessions, ids.
- **D** — a detector could propose the value. An agent would confirm or correct it. Evidence for each is in the last section.
- **A** — needs an agent's judgement. Meaning, intent, outcome, bot malfunction.
- **H** — hybrid. R lists candidates (for example the contact's first incoming messages after onboarding) and the agent picks.

The point of the tags is to see how much of a table is prefillable. An agent that confirms a prefilled row still reads the conversation, so the saving is consistency and pre-segmented spans, not necessarily fewer tokens. We have not measured whether tokens fall.

## Keys and provenance

- `contact_id` joins everything. `episode_id` is `contact_id` plus `_` plus a sequence number assigned in message order.
- Every agent-written table carries `prompt_version`, `agent_group` and `is_audit_pass`, as in onboarding_schema. A missing `agent_group` silently broke `is_audit_pass` once, so the launch checklist lists these columns explicitly and R checks headers before any append.
- A field left empty carries a reason tag in a sibling column, following the `missing_reason` pattern: `not_applicable`, `not_reached`, `asked_never_answered`, `unclear`, `conversation_ended`.

## Table 1: `contact_profile` (one row per contact)

| Field | Source | Note |
|---|---|---|
| contact_id | R | |
| entry_route | D / A | First message: campaign or reminder reply, direct start, other |
| consent_shown_affirmed | A | Link to the onboarding_schema row |
| main_language | A | Switches noted in `notes` |
| first_request_message_id | H | R lists the first incoming messages after onboarding. Agent picks the first real ask |
| first_request_position | A | Before, during or after onboarding |
| first_request_type | A | Closed vocabulary. Includes `greeting_or_test` and `none` |
| first_request_gloss | A | Plain words. Short verbatim quote only if it carries no personal details |
| first_request_served | A | yes, partly, no, unclear |
| main_want_gloss | A | One sentence, the teacher's terms |
| main_want_tag | A | Closed vocabulary, seeded from the existing session classifier |
| main_want_basis | A | stated or inferred, with message ids |
| main_want_shift | A | Does the want at the end differ from the start. One line on what changed |
| main_want_met | A | yes, partly, no, unclear |
| has_activity_outside_structured_episodes | R | Any message not inside a recorded episode. The guardrail agreed on 2026-09-29 |
| safeguarding_flag, safeguarding_message_id | A | Held-log protocol applies |
| pii_note | A | Message id and a description, never the detail |
| confidence | A | high, medium, low |

## Table 2: `episodes` (one row per bounded stretch)

Episode types: onboarding (already in onboarding_schema, linked not repeated), course, solve_a_challenge, toolkit, lesson_plan, ad_hoc_qa, reminder_response, other.

| Field | Source | Note |
|---|---|---|
| episode_id, contact_id, episode_seq | R | |
| episode_type | D / A | Detector proposes for menu-routed features. Agent confirms |
| start_message_id, end_message_id | D / A | |
| route_in | D / A | menu_pick, typed_request, resume_prompt, bot_recommendation, reminder_reply, other |
| route_out | A | finished, switched_feature, silent, asked_for_menu, hijacked_by_bot |
| purpose_gloss, purpose_tag | A | |
| outcome | A | offered_only, started_only, progressed, completed, abandoned, unclear |
| confidence | A | |

## Table 3: `course_episode` (one row per course episode)

| Field | Source | Note |
|---|---|---|
| course | D | Six keys. The structural menu rule is the strongest detector we have |
| furthest_module_id | D / A | Legacy era has markers. Current era does not |
| quiz_taken, quiz_passed | D / A | Needs checking against the event tier, which has no gold standard |
| summative_attempted, certificate_requested, completed | D / A | Certificate wording is a keyword candidate |
| resumed, restarted, switched_course | D / A | |
| typed_reply_count, button_tap_count | R | |
| application_evidence | A | A teacher says they will try or have tried something |
| stop_reason | A | Silence is not a reason. Record what preceded it |
| days_span | R | |

## Table 4: `module_progress` (one row per course episode and module)

*Possibly deferred. It is the costly table.*

| Field | Source | Note |
|---|---|---|
| episode_id, module_id | D | Ids from `research/course_taxonomy/module_catalogue_v4.csv` |
| state | D / A | offered, started, content_delivered, quiz_taken, quiz_passed |
| first_message_id, last_message_id | D / A | |

## Table 5: type-specific tables (draft, one per type)

- **`challenge_episode`:** problem_description (A), problem_category (A, closed), response_delivered (D / A), follow_up (A: thanks, repeat, applied, dropped).
- **`plan_episode`:** topic (A), grade (A), plan_delivered (D / A), stalled_at (A).
- **`adhoc_episode`:** topic_category (A, closed, seeded from the session classifier), about_teaching_or_own_study (A), bot_answered (A), question_count (R), unit (open: thread per contact or per topic).
- **Toolkit and reminder responses:** the shared `episodes` columns may be enough.

## Table 6: `notes` (one row per noted event)

| Field | Source | Note |
|---|---|---|
| contact_id, episode_id (nullable), message_id | R | |
| note_type | A | bot_bug, consent_event, media, feedback, unmet_request, handoff |
| tag | A | Closed vocabulary. Bot-bug tags come from `bot_bugs_escalation_tracker.md` |
| note | A | At most 25 words |

## Tables computed in R, not written by agents

`contact_activity` (incoming and outgoing counts, first and last date, days active, sessions) and `sessions`. `contact_profile` joins to them.

## What a detector could fill, from today's evidence

Measured in the current era (from 2026-05-01), on agent-labelled contacts, with wide intervals:

- **Course selection from a menu:** all 16 menu-pick episodes in the holdout were found, and 31 of 31 events from the structural rule were real. The strongest case for a **D** tag.
- **Course selection by typed name or topic:** 17 of 24 found. Weaker. The fixes identified (module titles as course evidence, inferring the course from the reply) are untested.
- **All routes together:** 34 of 42 episodes (81%, roughly 66 to 90% interval).
- **Other features** (Solve a Challenge, Toolkit, lesson plan): the menu rule is structural and should extend, but we have not tried it.
- **Legacy era (to 30 April 2026):** not built. The old `*_mod*_start` flags and the "Strategy N/M" markers exist but have never been scored.
- **Module-level states in the current era:** no detector. Module openers are model-written and vary.
- **The pipeline's own course-start flag** is close to blind after the bot change (a researcher found it flags 55 of about 276 post-May starters).
- **Everything tagged A** (purpose, main want, was-it-met, stop reasons, malfunction judgement) has no detector route.

## Open decisions

1. Defer `module_progress` to a second version?
2. Separate type-specific tables from the start, or the shared `episodes` table first?
3. Ad hoc unit: a thread per contact or per topic?
4. One output file per table per agent, with a header check in R, as the likely choice.
5. Seed the vocabularies from the existing session classifier. That file has not been checked.
6. Pilot on about 10 contacts with an over-complete draft, then cut.
