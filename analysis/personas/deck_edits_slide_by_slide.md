# Product deck — persona update, slide by slide (EGC-498)

*Philip Blue — 2026-07-21. Edit instructions for `docs/aprendIA Product Deck 2025-2026.pdf` (the live deck), from `persona_update_2026-07.md`. Numbers are current-data (6,015 contacts) and supersede the v1.0 figures.*

**Changes:** slides 31 and 32 (refresh + fill the two empty boxes + version bump); slide 27 (fill placeholder — confirm live state first). **Leave unchanged:** slides 29 (principles), 30 (framing), 33 (how-to-use).

**Do NOT refresh three metrics** — their v1.0 definitions don't match anything reproducible, so leave those sentences as-is or delete them pending confirmation: chars-per-message, % registered, churn/reactivation.

---

## Slide 31 — "User persona: Power Users"

**How:** keep the layout; swap the version tag, replace the snapshot body text, and fill the two empty boxes.

**Persona alias:** Power User — *aka the Committed Returner*.

**Narrative lead (put at the top of the persona's content area, or on a companion "story" slide before this one). Full:**
> The Committed Returner teaches a class of around fifty children, with a board and their voice — the most common answer teachers like them give when the bot asks what materials they have. Their students are mixed-level and many need extra help; asked what is hardest, they name the same thing most do: managing the classroom. They came to aprendIA and, unlike most, stayed — one of the roughly one in seven who return. They don't move in a straight line: start a course, ask a question mid-week, come back after a few days of chaos and ask another. Over 26 sessions they range widely but almost never finish a course — fewer than one in sixteen do. Finishing was never the point; coming back is. What they need is somewhere to go deeper and the sense that the product remembers them; what loses them is a dead end.

**Condensed (if space is tight):**
> The Committed Returner teaches ~50 children with a board and their voice; mixed-level students, many needing extra help. Unlike most, they stayed — one of the ~1 in 7 who return. They don't move in a straight line: start a course, ask a question, come back after chaos. Over 26 sessions they range widely but rarely finish. Finishing was never the point; coming back is.

1. **Version tag:** `v.1.0` → **`v.2.0`**
2. **Heading:** currently "Highly engaged learners 💬, majority female 👩". At 49% female this is no longer a majority — change to **"Highly engaged learners 💬, nearly half female 👩"** (or drop the gender clause).
3. **Sub-line:** `(n = 139, about 22% of sample)` → **`(n = 924, about 15% of contacts)`**

**Replace the snapshot paragraph with:**

> This cluster is small but very active. **Profile:** About **49%** are female — far more than the occasional group. Their engagement is intense: an average of **286 messages** across **26 sessions**, suggesting sustained, detailed communication ✍️.
>
> **Engagement:** Activity starts strong with **93 messages in week 1**, and the interaction ratio is high (**0.42**), indicating lively back-and-forth exchanges 🔄. Emoji use is notable, **0.095 emojis sent per message** 😊.
>
> **Learning choices:** They explore broadly and go deeper than most — **30.6% reach a quiz** (against ~2% for the occasional group), though even here only **5.8% finish a whole course** ❓.
>
> *[Registration / Retention: leave the v1.0 sentences or delete — % registered has no field in current data; churn/reactivation need the original rate definition.]*

**Fill the empty Behavioral DNA box:**
- **Motivators:** Progress and depth — re-entry, not completion, is their signal.
- **Trigger hooks:** Depth rewards; next-step clarity; being remembered between sessions.
- **Chatbot design tip:** Give them somewhere to go deeper; cross-session continuity matters most.
- **Dropout risk:** Lower, but real — 94% still never finish a course.

**Fill the empty Usage mapping / Analytics box:**
- **Which flows this persona maps to:** All three — 75% start a course, 73% use the question path, 11% the toolkit.
- **Ideal module starter:** Advanced / strategy-first.
- **Reward mechanism:** Depth rewards; streaks that respect their return behaviour.
- **Analytics flags to monitor:** Session re-entry rate; quiz-reach rate (30.6%); course completion (5.8%) as a depth signal, not a headline.

---

## Slide 32 — "User persona: Occasional Users"

**How:** same pattern as slide 31.

**Persona alias:** Occasional User — *aka the Drifter*. (NOT "One-Time Sampler" — only 7.8% engage once; the median is 4 sessions.)

**Narrative lead. Full:**
> The Drifter teaches the same crowded, under-resourced classroom as everyone — around fifty children, a board and their voice, students at mixed levels who need more help than one teacher can give. Managing all of it is what brings them to aprendIA. They arrive, look around, and come back a few times — four visits is typical, thirty-odd messages in all — but never go deep. They rarely start a course, and when they do they almost never reach the first quiz; roughly one in fifty gets that far. Then, mostly, they fade. They are the large majority — five in six teachers — overwhelmingly from the Scale-up intake, arriving in a wave and thinning out just as fast. The Drifter is not a failed Committed Returner: many never wanted a course, and some came for a single answer and got it. What loses the ones who might have stayed is the opening — value that arrives too slowly, a first step that asks too much before it gives anything back. Reach them in the first few minutes, or not at all.

**Condensed (if space is tight):**
> The Drifter teaches the same crowded, under-resourced classroom as everyone. They come back a few times — four visits is typical, thirty-odd messages — but never go deep; barely one in fifty reaches a quiz, then most fade. The large majority (five in six), overwhelmingly Scale-up. Not failed Returners — many never wanted a course. What loses the rest is the opening: value that arrives too slowly.

1. **Version tag:** `v.1.0` → **`v.2.0`**
2. **Heading:** "Large, low-engagement group 👥, majority male 👨" — keep (27% female → still majority-not-female).
3. **Sub-line:** `(n = 479, about 78% of the sample)` → **`(n = 5,091, about 85% of contacts)`**

**Replace the snapshot paragraph with:**

> This cluster is much larger but far less active. **Profile:** Only **27%** are female. Participation is minimal: an average of **42 messages** and **5 sessions**, suggesting brief, functional communication ✍️.
>
> **Engagement:** Early activity is modest (**26 messages in week 1**), and the interaction ratio (**0.38**) is slightly lower 🔄. Emoji use is less notable, **0.085 emojis sent per message** 🙂.
>
> **Learning choices:** Narrow and shallow — of the **37% who start a course**, almost none get anywhere: **2.2% reach a quiz**, effectively none finish ❓.
>
> *[Registration / Retention: same as slide 31 — leave or delete pending definitions.]*

**Fill the empty Behavioral DNA box:**
- **Motivators:** Immediate, low-effort usefulness; closure over depth.
- **Trigger hooks:** Clarity; a reason to return; a quick win.
- **Chatbot design tip:** Deliver value in the opening minutes; don't gate it behind a long path to the first quiz.
- **Dropout risk:** High and front-loaded — the loss is before the first checkpoint, mostly the Scale-up intake.

**Fill the empty Usage mapping / Analytics box:**
- **Which flows this persona maps to:** Usually one, usually once — 37% start a course, 23% use questions, 5% the toolkit.
- **Ideal module starter:** Confidence-building, short, self-contained.
- **Reward mechanism:** Return nudges, not depth rewards.
- **Analytics flags to monitor:** Week-one return rate; start-to-first-quiz drop; share who onboard but never start anything.

---

## Slide 27 — "Why personas at all" (CONFIRM live state first)

The transcription shows a `[placeholder: xxxxx]` here; I haven't seen this slide in the live deck. If it's still a placeholder, fill with the headline insight:

> Personas here segment by **behaviour, not demographics**. Both groups report the same field reality — large classes (~50), very limited materials, learners needing extra help — so context doesn't separate them; **engagement does**. A persona earns its place only if it changes what we build.

---

## Optional — new slide: candidate personas (for a v3)

If you want to surface what the two-cluster model misses (ties to the segmentation briefing):
- **The Q&A-only teacher** — 936 teachers used only the question path, never started a course. Not a funnel failure; a reference-tool user the current personas render invisible.
- **The toolkit user** — since the ~May 2026 bot change, 24% of teachers offered the toolkit take it up. A growing, behaviourally distinct type the personas predate.

---

## Old → new numbers, at a glance

| Metric | Power v1.0 → v2.0 | Occasional v1.0 → v2.0 |
|---|---|---|
| n (share) | 139 (22%) → **924 (15%)** | 479 (78%) → **5,091 (85%)** |
| % female | 60 → **49** | 36 → **27** |
| Mean messages | 402 → **286** | 68 → **42** |
| Mean sessions | 31 → **26** | 7 → **5** |
| Week-1 messages | 142 → **93** | 38 → **26** |
| Interaction ratio | 0.43 → **0.42** | 0.41 → **0.38** |
| Emojis / message | 0.12 → **0.095** | 0.096 → **0.085** |
| Start a course *(event schema — replaces "selections/user")* | — → **75%** | — → **37%** |
| Reach a quiz | — → **30.6%** | — → **2.2%** |
| Finish a course | — → **5.8%** | — → **~0%** |
| chars/msg, % registered, churn/react | — leave as-is (flagged) | — leave as-is (flagged) |

*The old "course/question selections per user" metric (v1.0: 2.27/0.52) is retired — it's on the `select_*` counter, which undercounts starts (~460 occasional selections logged vs ~1,890 starters in the event schema). Use the event-schema reach rows.*
