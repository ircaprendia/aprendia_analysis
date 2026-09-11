# aprendIA briefing note — #5
*Philip Blue — 2026-09-02*
*Questions informed: Q-008, Q-051, Q-053, Q-055*
*Status: Draft*

---

## In a nutshell

Teachers pull value from aprendIA constantly but almost never push into a course, and the two datasets that should confirm this — the qualitative research and the completion numbers — now tell the same story from different angles. Vaidehi Uberoi's teacher interviews describe chat as an immediate-reward "pull" behaviour and courses as an effort-upfront "push" one; the event-schema funnel independently shows 85% of course-starters never reach a quiz, and full completion remains a 54-person behaviour against thousands of users. A five-contact pilot this cycle, reading full chat histories rather than just structured flags, found the same pattern in every case — course abandoned early, general assistant use continuing for months — and also surfaced a separate problem: the "completed a quiz" flag itself may not reliably mean course completion. The team needs to decide whether the fix is to redesign courses to work as pull (short, embedded, triggered by the problem a teacher already has), or to stop treating course completion as the product's central success metric.

---

## Data notes

- Quantitative: `contacts_data.csv`/`event_schema.csv`, Nigeria only, 6,015 contacts (current scale-up cut).
- Qualitative: Vaidehi Uberoi's implementation research, Borno/Yobe/Adamawa, Aug 2026 (32 interviews, 8 FGDs, 15 KIIs) — `research/aprendia_qualitative_findings_2026-08.md`.
- New this cycle: a 5-contact pilot (2026-09-02) reading full message histories end-to-end and cross-checking against event-schema records — `analysis/personas/pilot_stories_2026-09.md`. **Not a representative sample** — directional signal, not a population estimate.
- Does not cover Ecuador or Niger (qualitative research is Nigeria-specific; quantitative course/quiz data is Nigeria-only in this build).

---

## Finding 1: Teachers pull chat, but don't push into courses

**What we see.** Course-starting fell from 69% to 46% of teachers under the new bot as lighter, on-demand help absorbed the shift (Briefing #4). Of those who do start a course, 85% never reach the first quiz (Q-051: 2,583 starters, 15.3% reach a quiz), and full completion is a 54-person behaviour. All five contacts read in full this cycle showed the identical shape independently of cluster (two power users, one median power user, two occasional users): a course started once, abandoned within the first module, followed by continuing — sometimes months of continuing — general-assistant use (translation, lesson planning, ad hoc questions). Vaidehi's Part 1, Insight 3 names the mechanism directly: chat is a pull behaviour with an immediate reward; a course is a push behaviour asking for effort now against a benefit later.

**Possible explanations (not yet tested):**
- Courses require upfront effort with no immediate payoff, so teachers default to chat every time the two compete for the same need (Insight 3).
- Teachers dismiss course content by its title before assessing its relevance — the "mental model" barrier Vaidehi documents for Safeguarding/SEL/Wellbeing specifically (Insight 4), which may extend to Classroom Management and Reading framings too.
- Teachers already get equivalent value from ad hoc Q&A, so course completion may simply not be necessary for a meaningful share of them — a product-design question (is completion the right ask), not only a content one.

**Confidence:** Medium. The pattern is consistent across the funnel data, the qualitative interviews, and every contact in this cycle's pilot — but the pilot is n=5, and the qualitative base is 32 interviews from three states, not yet cross-checked against Scale-up specifically.

---

## Finding 2: The "completed a quiz" flag may not mean what it's assumed to mean

**What we see.** Of the five contacts read in full this cycle, two carried a supplied `ever_completed_quiz = 1` flag. Neither held up under a full-history read: one had no quiz-related message or event anywhere in seven months of activity; the other's flag traced entirely to the teacher pasting in external JAMB exam questions and using the bot to self-mark them, not to completing an in-course quiz. Two for two is a small base, but it's the first time this metric has been checked against real conversation content rather than trusted as a structured field.

**Possible explanations (not yet tested):**
- A detection or definition bug conflates any `quiz_interaction` event with course-quiz completion, regardless of source.
- The event schema genuinely can't distinguish in-course quiz content from teacher-pasted external content, which would need a scope fix, not a bug fix.
- Coincidence in a 5-contact sample — a proper audit could show this is rare.

**Confidence:** Low-Medium. Real and replicated twice out of two applicable cases, but the sample is too small to say how often this happens across the full population.

---

## The strategic question this briefing surfaces

If courses are structurally a push behaviour that most teachers won't take up regardless of content quality, there are two different fixes with different implications, and the data so far can't tell them apart.

**Theory A — redesign courses to behave like chat.** Break courses into short, single-sitting units triggered by the problem a teacher already has (Vaidehi's own recommendation: "want a 5-minute lesson on managing disruptive behaviour?" rather than a standalone course label). This treats the pull/push gap as a design failure to fix, and keeps completion as a meaningful goal once the redesign is done.

**Theory B — stop treating course completion as the headline metric.** If chat already delivers most of the value teachers actually want, keep courses as an opt-in depth layer for the minority who want it, and measure success by problem-solving reach instead. This is Q-055's question directly, and Finding 2 adds a reason to move on it sooner rather than later: if the current completion metric is also unreliable at the row level, it's a weak thing to keep centring product decisions on regardless of which theory is right.

The memo doesn't resolve which theory holds — both are consistent with everything seen this cycle. The interviews Q-053 has already agreed to run (Philip-led 1-on-1s with starters who stopped) are positioned to distinguish them, since they can ask directly whether teachers wanted the course reshaped or didn't want the course at all.

---

## What we still need to answer

| Question | What is needed |
|---|---|
| Q-008 — what specifically stops teachers at module 1? | The planned 1-on-1 interviews (Q-053) — data alone has reached its ceiling here |
| Q-053 — why do course-starters not complete? | Same interviews; frame questions to separate Theory A from Theory B directly |
| Q-055 — is course completion still the right headline metric? | A team/strategy decision, informed by both findings above — not a data question |
| New — is the quiz-completion metric reliable at scale? | An audit of `ever_completed_quiz = 1` contacts beyond this cycle's 5-contact pilot, checking message content against the flag |

---

## Implications

- **Product:** Sheila/Jo should treat Q-055 (is completion the right metric) as time-sensitive, not parked — Finding 2 means the current metric may already be misleading decisions built on it.
- **Product:** the Q-053 interview guide should explicitly test Theory A vs Theory B (reshape the course vs drop it as a goal), not just ask generically why teachers stopped.
- **Content:** MacKenzie/Shelby should pilot Vaidehi's problem-led reframing (eg Safeguarding → "how to discipline learners without hitting or causing harm") on at least one course before the next cycle, to see if mental-model dismissal (Insight 4) is separable from the pull/push effect.
- **Data:** before `ever_completed_quiz` is cited in any further briefing or deck, run the audit in the table above — a metric wrong in 2 of 2 checked cases shouldn't be trusted as-is.
