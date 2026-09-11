# aprendIA global product deck (technical edition)

*A markdown transcription of the aprendIA product deck (140 slides). All text preserved verbatim where possible; diagrams described and, where feasible, rendered in text. Placeholder text from the source (xxx, xxxx, xxxxx) is preserved explicitly as `[placeholder: xxxx]` so it can be spotted and filled in later.*

---

## Slide 1 — Title

**aprendIA global product deck (technical edition)**

Header strip: Airbel Impact Lab logo (top left); "Research & Innovation at the International Rescue Committee" (top right). Background: warm cream/off-white. Large bold black wordmark dominates the lower-left two-thirds of the slide.

---

## Slide 2 — 0.1 What this journal is and is not

This is the living memory of aprendIA: how we built it, why we made the calls we made, what we tried, what we kept, what we cut, where we are, and where we are heading. It is not a pitch deck. It is not a polished sales document. This is a working artifact for the people building, running, and supporting aprendIA across countries.

- It records decisions
- It distinguishes stable knowledge from live state. Sections 0–6 update slowly; Section 8 updates weekly.
- It is honest about gaps.

*From this slide onwards the deck uses a saturated yellow background with a thin off-white vertical band on the left edge and a small black-on-yellow IRC mark in the bottom-right corner. This template repeats throughout.*

---

## Slide 3 — How this is organized…

[placeholder: xxxx]

*Body content not yet drafted in the source deck.*

---

## Slide 4 — 0.2 Conventions

| Convention | Meaning |
|---|---|
| PENDING — INPUT REQUIRED | A field where the journal is incomplete. Always paired with the question that would close it. |
| Round / version | A major iteration of a component (UX Journey Round X, Builder Architecture vX, Personalization vX, Dashboard vX). Each is logged with date and "what changed." |
| Drop | Monthly content release. 3 per quarter, owned by Mackenzie + Devs. |
| Decision log entry | Format: Decision · Date · Owner · Context · Chosen option · Why · Risks · Mitigations · Success metric · Follow-ups. |
| Status tags (from roadmap) | LOGGED · COMPLETE · REMOVED · VALIDATE · TO DO. Imported from the strategy roadmap workplan. |

---

## Slide 5 — 0.3 Glossary

**Pathway** — One of the three product-level routes exposed to the user. Only three: Learn a Skill, Solve a Challenge, Classroom Toolkit. Never renamed.

**Format** — Internal variant inside Learn a Skill. Four today: Steady Path (current default), Empathy Arc, DIY Classroom Kit, Explain & Exchange. Internal term; never named to teachers.

**Course** — Content area (Math, Literacy, Classroom Management, Teacher Wellbeing, Safeguarding, Active Learning, SEL).

**Module** — Unit inside a course; groups concepts and strategies.

**Lesson** — Smaller unit inside a module. Each lesson holds concepts and strategies.

**Concept** — Key message that supports a strategy.

**Strategy** — Concrete evidence-based pedagogy a teacher can apply in the classroom.

**Anchor** — 3–4 minimum practices per module that the content design treats as foundational.

**Wellbeing moment** — Teacher micro-reset inside Classroom Toolkit. Strictly non-clinical: no diagnosis, no therapy, no probing for disclosure.

**Energizer** — Short, low-resource classroom refocus tool inside Classroom Toolkit.

**Save / Reuse** — Retention loop inside Classroom Toolkit. Replaces the unsupported "Remind me later" function at the system level.

**Severity (1–5)** — Incident level per AI Risk & Escalation Runbook. 5 Critical · 4 High · 3 Moderate · 2 Mild · 1 Low.

**Cluster (harm)** — Grouping of harm categories. 7 clusters per runbook taxonomy.

**Triage owner** — Tier-1 person who reviews and decides on each flag within the SLA.

**Scripted Mode** — Mode where aprendIA only delivers pre-approved responses. Activated outside coverage hours or when severity ≥3 with no HITL available.

**HITL / HOTL** — Human-in-the-Loop = human review before AI output is shown. Human-on-the-Loop = AI responds, human monitors.

**Briefing note** — Bi-weekly written synthesis that feeds the Product Design Sync. Three questions: what is the data saying, what might explain it, what decision or question does it produce.

**Distilled drop** — Triaged version of the briefing note ready for the design work session.

**Auto-eval** — Automated evaluation of bot outputs against pedagogical and tonal standards. In build per roadmap UIDs 69–70.

**Country instance** — A live deployment of aprendIA in a specific country (Nigeria today; Niger, Ecuador, Alma in pipeline).

**Two streams** — Chatbot (the product) + Design Services (in-house studio that helps country/program teams ship on the same backbone).

**T1 / T2 / T3** — Design Services tiers. T1 Replica = copy/paste + red-team. T2 Contextualize = T1 + needs assessment + localization. T3 New Content = T2 + new modules.

---

## Slide 6 — Section divider

**what is aprendIA**

*Section title only; large black text on the standard yellow ground.*

---

## Slide 7 — aprendIA: more than a chatbot

**aprendIA more than Chatbot. It's a Crisis-Ready learning teacher assistant**

aprendIA is a WhatsApp-based teaching mentor for educators in crisis and conflict-affected settings. It supports teachers with on-demand pedagogical guidance, short structured learning, and ready-to-use classroom tools. It is grounded in IRC pedagogy, delivered through a constrained AI system, and designed for low bandwidth, intermittent connectivity, and high cognitive load.

aprendIA is a crisis-ready learning teacher assistant that:

- Supports educators as autonomous, reflective practitioners; not passive receivers of training.
- Is built for teachers operating under low bandwidth, low predictability, high cognitive and emotional load.
- Combines structured microlearning, behaviorally informed UX, and retrieval-augmented AI guidance.
- Personalizes from the start through onboarding-derived tags (level, priorities, challenges, materials).
- Is orchestrated via direct LLM calls and agent-led flows, all grounded in IRC-curated RAG content.

*A line-art illustration of a phone with a "hi_" chat bubble appears to the left of the body text.*

---

## Slide 8 — What's inside aprendIA

A pentagonal arrangement of five labelled components, joined by yellow "plus" signs and dashed connecting lines, each component represented by a small line-art icon in a circle:

- **Content Areas** (open book icon) — 2 templates per area: Course Content / Course Instructions
- **Global Guidance** (chatbot icon) — 1 template for whole product: Global Guardrails & Instructions
- **Local Context** (map pin icon) — 1 template for whole product*: Local Context Brief. *Method for inclusion of local curriculum TBD.
- **aprendIA tech stack** (code-window icon) — 1 multilayered builder: IRC's AI Builder + LangChain Routing + Supabase RAG
- **Universal Lean Visuals** (phone with hand icon) — Low-bandwidth, globally reusable visuals that act as anchors for comprehension, reflection, and recall.

Reading the diagram as a formula: `Content Areas + Global Guidance + Local Context + aprendIA tech stack + Universal Lean Visuals = aprendIA`.

---

## Slide 9 — What aprendIA is not

[placeholder: xxxxx]

| | |
|---|---|
| **Not an open-ended AI chatbot** | No free conversations. AI stays within structured learning paths. |
| **Not a teacher replacement** | Supports teachers, never replaces them. The educator stays in control. |
| **Not a full e-learning platform** | Not an LMS. It enhances training; it does not deliver entire courses. |
| **Not fully autonomous** | AI-generated responses are curated, framed, and supervised for quality and accuracy. |
| **Not a data-collecting or commercial tool** | No personal tracking, no monetization. Privacy-first design. |

*An icon of a phone with "no_no" text sits to the left of the table.*

---

## Slide 10 — Users and contexts

[placeholder: xxxxx]

aprendIA serves a layered ecosystem. The primary user is the teacher. Around them sit Master Trainers, country teams, learning facilitators, schools, government policies, and ultimately learners.

- **Primary users** — Teachers and learning facilitators in crisis and conflict-affected settings, often delivering instruction without formal teaching credentials.
- **Reinforcement layer** — Master Trainers run a WhatsApp group that reinforces in-bot guidance with human nuance and confidence-building.
- **Country teams** — IRC country focals coordinate deployment, localization, and feedback loops.
- **Learners** — The downstream beneficiary. aprendIA never interacts with learners directly.
- **Schools and government** — When in scope, integration aligns with national curricula and policies.

---

## Slide 11 — Field constraints (what we always design for)

- **Connectivity** — Operable on 2G/3G with intermittent connectivity. Logic must degrade gracefully from rich UX to minimal viable flow.
- **Devices** — No assumptions about screen size or model. Text-first, visual fallback optional.
- **Literacy** — Variable digital literacy. Screen-reader friendly, voice-adaptable UX*.
- **Time** — Teachers have minutes, not hours. Modules average 1.5–2.9 minutes.
- **Cognitive and emotional load** — High. Reduce choice overload. One decision at a time.
- **Privacy** — No PII collection. No personal tracking. Privacy-first design.
- **WhatsApp / Meta policy** — Outbound templates outside the 24-hour window must be approved Utility-style. No exact-time promises.
- **Safety** — Bounded AI with guardrails, fallbacks, and "last safe step" recovery pa[th] *(text cut off in source slide)*.

---

## Slide 12 — The 3 pathways

[placeholder: xxx]

Three side-by-side cards on a darker yellow background:

**📘 Learn a Skill (Structured Approach)** — Guided learning experiences organized into short courses on prioritized content areas. Each course is rooted in evidence-based core concepts and strategies, scaffolded for behavior change, and infused with local activities and examples. *Progressive modules (one unlocks the next); 3–4 core concepts and 5–6 key strategies per module. Designed for short bursts of engagement (5–10 minutes per module).*

**🔧 Solve a Challenge (Exploratory Approach)** — Teachers ask the chatbot open questions. The chatbot responds with tailored answers, drawing first from the curated knowledge base (RAG), then LLMs (with guardrails) if needed. *Curricular activities (games, routines, storytime, project ideas) and pedagogical problem-solving (managing large class sizes, inclusion strategies, multilingual support). Real-time, personalized via user profile and past conversations.*

**🧰 Classroom Toolkit (Agent-led)** — Two priorities: Energizers (short, low-resource classroom refocus tools) and Wellbeing moments (teacher micro-resets, strictly non-clinical). Save / Reuse retention loop. *"Remind me later" is not supported as a system function. Wellbeing is non-clinical: no diagnosis, no therapy framing, no probing for disclosure.*

---

## Slide 13 — What success looks like (near-term)

[placeholder: xxx]

- Increase re-entry / return rate.
- Improve time-to-value (Toolkit and Solve a Challenge should feel useful fast).
- Improve Learn a Skill progression, at least one step completed per session, longer-term completion.
- Increase Save / Reuse behavior.
- Improve localization fit and reduce response lag and flow trespassing.

---

## Slide 14 — Global <> Local — mutually reinforcing

Two large pale circles centred on the slide, one labelled **Global case** ("the sum-up of learnings"), the other **Local** ("testing cases (programmatic - UX - tech features, including AI)"). Two curved arrows arc between them above and below, forming a closed loop — global feeds local feeds global.

Below the two circles, two columns:

**PROACTIVE** (under Global)
- Anticipating needs
- Leveraging IRC's best approaches
- Reflective of learnings
- Ever-growing library (content & features) — based off local chatbots

**REACTIVE** (under Local)
- Building from global foundation
- Meeting CP/project needs
- Testing cases (programmatic - UX - tech features incl. AI)
- Contributing learnings to improve global work

```
   ┌────────────────────────────────────────┐
   │                                        │
PROACTIVE                              REACTIVE
   ↓                                        ↓
( Global ) ←──────────────────────────→ ( Local )
   ↑                                        ↑
   │                                        │
   └────────────────────────────────────────┘
```

---

## Slide 15 — Architecture overview

**Built to bridge fragmented infrastructure with modular intelligence**

Two-column layout. Left column (large line-art icon of a computer with code brackets and an orbital ring, plus shorter prose). Right column: dense annotated detail in smaller text.

**Left column (summary):**

- **Channels:** WhatsApp, Meta API, Telerivet.
- **Routing Layer:** Determines whether to invoke agent, LLM, or static template based on intent and context.
- **AI Engine:** Combines OpenAI GPT-4.1 (and 4.1 mini/nano) + Agents SDK for orchestrated flows.
- **Personalization Layer** overlays all routing decisions via session state and behavioral history.
- **RAG Layer:** Supabase vector DB storing chunked, IRC-authored learning assets with metadata.
- **Storage + Security:** Azure for auth, Supabase for session state, role-based [access] *(text cut off in source slide)*.

**Right column (detailed):** A layered system architecture diagram description with six key modules. Here's how each one works:

- **Channels:** These are the input interfaces. Messaging platforms (WhatsApp via Meta API, SMS via Telerivet) serve as stateless pipes. Web-based testing shell is used by QA/UX.
- **Routing Layer:** Receives inputs, checks session data, user profile, and current_step. It maps input to one of three destinations: static flow, direct LLM call, or agent orchestration. This logic is executed using LangChain and a lightweight decision-tree controller running inside the Signpost AI Builder.
- **Personalization Layer:** • REVISED. Live filter that modifies AI behavior and content selection in real-time. It uses both persistent profile_tags and behavioral tags (e.g., dropout_risk: true, rapid_responder: false). Applies to all downstream calls, including content retrieval and agent logic.
- **AI Engine:** GPT-4o is used for stateless interactions: e.g., affirmation ("Good job!"), clarification ("Would you like a tip or try again?"). Agents are state-aware. They use scratchpads and memory stitching (LangChain's conversational memory) to guide more complex multi-step interactions (like reminders, teach-back loops).
- **RAG Layer:** This vector store contains the validated, chunked curriculum. Each chunk is processed using OpenAI's text-embedding model. Each one is less than 300 tokens, has a unique chunk_id, and is tagged with content type, subject domain, complexity, GESI, language, and delivery-fit profile.
- **Storage + Security:** Supabase handles: storing session state per user ID (based on phone number); logging every button tap, input, and AI call; role-based access for internal teams (editor, deployer, analyst); token-based encryption for LLM API calls. *(Text continues beyond visible slide boundary.)*

---

## Slide 16 — Architecture diagram (matrix view)

A three-row × four-column matrix laying out the same architecture as labelled blocks with small line-art icons. Rows on the left labelled **Entry point**, **Core Framework**, **Support and Insights**.

**Entry point (full-width row):**
- **Messaging Platform** (e.g., WhatsApp). Entry point for educators. Provides familiar and accessible communication channels.

**Core Framework (four blocks):**
- **Chatbot platform (cloud-based)** — Serves as the backbone for interaction and content delivery.
- **Digital Learning Materials** — Focused on educators in crisis contexts, curated by IRC. Supports various educational goals, aligned with national and global standards.
- **Completion API (Open AI)** — Provides AI-driven, real-time support and learning enhancements in a controlled way. Deliver personalized answers during Q&A. Use an empathetic, engaging chatbot tone. Recommend topics based on educator needs and resources.
- **AI & Advanced Features** — NLP for contextual understanding. Goal-setting and progress tracking. Multiple-choice and interactive learning options.

**Support and Insights (four blocks):**
- **UX Design – Behavioral Insights** (focusing on educators in crisis and conflict affected) — Ensures intuitive, culturally aware interfaces tailored to educators' needs. Leverages user feedback to improve interaction quality.
- **Data Dashboard** (Power BI - Open AI Developer Dashboard) — Provides real-time insights and usage analytics. Tracks engagement, learning progress, and areas for improvement.
- **Feedback Loop & Iterative Improvements** — Continuous data collection feeds into product optimization. Ensures scalability and adaptability based on real-world usage.
- **Educator Training & Support** — *Onboarding & Training:* Comprehensive training to help educators adopt the platform easily. Includes guidance on using chatbots, interpreting analytics, and accessing offline features. *Collaborative Ecosystem:* Collaboration between IRC, OpenAI, local educators, and policymakers. Ensures solutions remain relevant, scalable, and culturally appropriate.

---

## Slide 17 — Section divider

**Design**

*How aprendIA is built to behave with the user. Principles, journey, pathways, formats, personas, and behavioral hooks.*

---

## Slide 18 — What type of chatbot we imagine

Five vertical pillars, each topped with a circular line-art icon. Each pillar pairs an aspiration block (yellow background) with a "Key Features" block (pale grey, beneath).

**1. Human-Centric and Inclusive Technology** — Ensure accessibility in low-bandwidth environments with lightweight design, and AI-driven personalization for diverse literacy levels, disabilities, and cultural contexts. *Key Features:* Modular architecture, multi-channel adaptability (e.g., WhatsApp, SMS), and seamless integration with existing tools.

**2. Crisis-Responsive and Future-Ready Design** — Build resilience for volatile humanitarian contexts, ensuring adaptability to emerging crises and long-term usability. *Key Features:* Backup solutions, trauma-informed UX and content, real-time monitoring, and future-proofed AI capabilities.

**3. Behavioral Science and User Engagement** — Leverage behavioral insights to sustain engagement and maximize impact for teachers and learners. *Key Features:* Personalized actions, habit-forming progress tracking, and motivational mechanisms (e.g., badges or actionable reminders).

**4. Systemic Impact and Scalability** — Prioritize systemic change by building local capacity, addressing systemic barriers, and measuring both direct and indirect outcomes. *Key Features:* Insights for advocacy (policy reforms), scalable content modules, and tools to empower educators as agents of change.

**5. Sandbox our hypothesis: continuous testing** — We have a continuous safe testing scenario where we create lo-fi prototypes, test specific features or approaches and test them internally. *Key Features:* RAG, Gen-AI with the Assistant API, Agents, new features, re-fine our data dashboard, test prompting approaches, etc.

---

## Slide 19 — Product design principles

[placeholder: xxxxx]

*A megaphone icon sits in a pale circle on the left.*

- The product must work in intermittently connected environments.
- UX is tuned to reduce teacher cognitive load, not just technical latency.
- LLMs are used for augmentation only, never as unbounded generators.
- RAG enables high-confidence, context-matched retrieval from trusted content.
- The UX stack is language-agnostic, screen-reader compatible, and Jargon Zero.
- Teachers can exit at any time and re-enter from the last confirmed state.
- All flows support "last safe step" logic to prevent looping or overwhelm.
- Content feedback is behaviorally scoped, quiz results route to affirmation, clarification, or retry, never just a score.

---

## Slide 20 — Implementation journey map aprendIA: a summary (Jan 2026)

A horizontal journey-line spanning the slide. A black line crosses left-to-right, with seven labelled milestones above and below the line. Each milestone has a small line-art icon and a pale-blue annotation block.

**What is needed for aprendIA to be successful?** *(top-right callout, pale-green box):*
- **Connectivity** — Users must have network or wifi connectivity (at least 60 minutes per week for target aprendIA engagement)
- **Hardware** — Users must have smartphones/tablets (with WhatsApp downloaded) to use aprendIA
- **Training time** — Minimum 45-min onboarding session (or up to 1 day for additional hardware/WhatsApp usage training)

**The seven journey stages (left → right):**

1. **Onboarding** — aprendIA is introduced through a blended setup: a brief offline orientation (where possible) plus a lightweight in-bot onboarding (language + a few context questions). The goal is fast trust, fast clarity, and a usable profile that personalizes everything that follows.

2. **Initial exploring** — Teachers immediately choose how they want to use aprendIA today: learn, solve, or access tools, without having to "understand the system." This moment is designed to deliver a first small win quickly, so teachers feel value before commitment.

3. **Support touch points** — Support is intentionally two-lane: in-bot guidance for immediate, structured help, and a WhatsApp Master Trainer group for human reinforcement, local nuance, and confidence-building. The experience makes it obvious where to go when teachers feel stuck.

4. **Regular interactions** — The product settles into a predictable rhythm: short microlearning, quick help, and toolkit use, optimized for low bandwidth and interruptions. Each interaction ends with a clear next step, making engagement feel doable, not demanding.

5. **Making them come back** — Re-entry is treated as a core feature, not a retention hack. Pre-set reminders and tips help teachers resume after gaps with minimal friction, while Master Trainers mirror these nudges socially, normalizing return as part of crisis-context learning.

6. **Notifications with feature novelties** — New features are introduced through low-frequency, high-relevance prompts that feel like added value (not noise). This moment expands adoption beyond the teacher's default behavior by surfacing "what's new" only when it fits their needs and timing.

7. **Sharing with peers** — Peer sharing turns outputs into social proof: teachers can share a tool, plan, or quick win into their existing WhatsApp ecosystem (especially the Master Trainer group). This builds trust, spreads use organically, and reinforces practice through community.

---

## Slide 21 — Chatbot Journey aprendIA (Jan 2026)

A complex tree diagram. The trunk on the left is **onboarding phase** — three black rounded rectangles in series: *Welcome message → Language confirmation → Profile assessment* — labelled "arrows into the next phase." Below sits **re-engagement hooks**, with two rounded outlined boxes: **Tips** and **Reminders**.

The right side fans into three pathways (each labelled **pathway selection** and **microlearning flow** at the top):

**📘 Learn a skill** (teal box) → **Courses options** → annotation "AI assess what pathway works best based on teachers needs" → **L0 - L5 progression** → **Reflection** → **Quiz** → **End of course badge**. A branch below the progression block reads **Deep dives per lesson (optional)**.

**🔧 Solve a challenge** (green box) → **Chat-based help: e.g., "how do I can calm students down?"** → annotation "Bot returns a short action tip" → **Suggest a course based on requests** → two outlined options: **Save to Toolkit** / **Remind Me Tomorrow**.

**🧰 Classroom toolkit** (orange box) → branches into three: **Lesson planning**, **Energizers**, **Wellbeing moments… for you**. Annotation "Request / action-driven response" leads to a chain: **Suggest a coursework based on lesson planning** → **Get a pdf with your response**.

---

## Slide 22 — Pathways in detail

[placeholder: xxxxx]

Three orange-yellow cards laid out side by side.

**Learn a Skill**
- Welcome / language confirmation / profile assessment / arrows into the next phase.
- Course selection / AI assesses what pathway works best based on teacher needs / L0–L5 progression / Reflection / Quiz / End-of-course badge.
- Deep dives per lesson are optional; unlock after Lesson 2 in any order.
- Course list FY26: Classroom Management (running) · Math (running, art complete not live) · Literacy (running) · Teacher Wellbeing (running) · Safeguarding (Q3 pending) *(text continues beyond the card)*.

**Solve a Challenge**
- Chat-based help: "How do I calm students down?" / "How can I include a child with a disability?"
- Bot returns a short action tip · suggests a course based on the request · offers Save to Toolkit.
- No exact-time reminders ("Remind Me Tomorrow" is not supported as a system function). Replaced by Save / Reuse loop.

**Classroom Toolkit**
- Two agents: Energizers and Wellbeing moments… for you.
- Energizers: short, low-resource classroom refocus tools.
- Wellbeing moments: teacher micro-resets. Non-clinical. No diagnosis, no therapy framing, no probing for disclosure.
- Toolkit also surfaces lesson planning + suggest coursework + get a PDF with your response.

---

## Slide 23 — UX delivery patterns (Pathways aligned to cognitive engagement)

Three columns of paired blocks. The top of each column is a thin descriptor box; below it a phone-with-chat-bubble icon and a paragraph of description. To the far right sit three circular labels in sequence.

**Column 1 — entry point**
*Top:* "a chatbot introduced at the in-person training and/or via ads (or the most effective touchpoint available)"
*Body:* A chatbot that works as a **teacher's assistant**, complementing the in-person training (entry point), and allowing them to keep learning concepts, request support to solve specific situations, suggest class activities and other action-driven recommendations.

**Column 2 — onboarding**
*Top:* "teachers start using providing some inputs that allow to understand educator's background and current context of work"
*Body:* At the beginning of the experience, the chatbot introduces itself and asks teachers some questions that via AI will serve as inputs to personalize the answers to teacher's needs and experiences.

**Column 3 — exploration**
*Top:* "teachers explore the content in a semi-structured approach: the chatbot provides a set of things teacher can do and makes recommendations based on what the teachers need to solve"
*Body:* Teacher's start using the chatbot as an assistant to amplify their knowledge, test it, discover new learning activities, create homework based on ages and level of literacy, among others. The assistant suggests new content based on: reminders, predefined notifications, additional interactions — tips, suggestions, etc. Assistant is prompted to encourage practice with students and ask teachers about it.

**Right-hand circles (outcomes):**
- Teachers will have 24/7 access to action and knowledge driven tool
- Learners will have teachers with more tools to support them
- Teachers will increase their skills and knowledge; based on personal interest and context needs

---

## Slide 24 — Section divider

**Microlearning formats** (internal, never named to teachers)

---

## Slide 25 — Implementation journey map aprendIA: double click (Jan 2026)

A double-click expansion of slide 20. Same seven-stage horizontal journey-line with the phone "hi_" icon on the right; each stage now has a long pale-blue annotation block listing offline touchpoint, online touchpoint, owner, and "done looks like."

**1. Onboarding**
- *Offline touchpoint:* Training/demo moment where teachers send their first message to aprendIA (facilitator-led). Simple printed "how to start" card (QR + WhatsApp number + 1 example message).
- *Online touchpoint:* Bot: welcome → language confirmation → short profile assessment (tags).
- *Owner:* Program team + Facilitator/Master Trainer (offline), Bot (online).
- *Done looks like:* Teacher completes onboarding and reaches "choose what you want today."

**2. Initial exploring**
- *Offline touchpoint:* Facilitator prompts: "Try one of these 3 actions right now" (guided choice).
- *Online touchpoint:* Teacher chooses one of 3 entry paths: Learn a skill / Solve a challenge / Classroom toolkit.
- *Owner:* Bot + Master Trainer (reinforcement).
- *Done looks like:* Teacher completes one small win (e.g., starts module OR asks one question OR opens toolkit).

**3. Support touch points**
- *Offline touchpoint:* Teachers are added to a WhatsApp group with Master Trainers. Group norms set (what to post, privacy, response expectations, escalation).
- *Online touchpoint:* In-bot "Solve a challenge" support (short action tip + next step). Bot can prompt: "Want to ask the Master Trainer group too?"
- *Owner:* Master Trainers (human layer) + Bot (in-bot layer).
- *Done looks like:* Teacher receives support through either the bot or MT group (or both), and leaves with a concrete next step.

**4. Regular interactions**
- *Offline touchpoint:* Weekly routine set by program: e.g., "one micro-lesson per week" + share-back in group/training.
- *Online touchpoint:* Teachers do microlearning modules, quick help, toolkit actions. Experience stays short, predictable, low-bandwidth.
- *Owner:* Bot (delivery) + Master Trainers (habit reinforcement) + Program team (cadence).
- *Done looks like:* Teacher has a stable pattern of use (even if not frequent): repeated sessions over time.

**5. Making them come back**
- *Offline touchpoint:* Master Trainers mirror the same "return nudges" inside the WA group (social reinforcement). In-person sessions reference re-entry: "Pick up where you left off."
- *Online touchpoint:* Pre-set reminders (practice nudges, resume prompts). Pre-set tips (short, actionable tips tied to what they last did).
- *Owner:* Bot (automated delivery) + Master Trainers (mirror + normalization).
- *Done looks like:* Teacher re-enters after lapse and resumes without needing re-training.

**6. Notifications with feature novelties**
- *Offline touchpoint:* Trainers introduce "what's new" during a session: toolkit features, planner outputs, energizers.
- *Online touchpoint:* Occasional notifications that highlight new value: "New energizer added" / "Try lesson planning" / "New toolkit item unlocked." Keep these low-frequency and tied to teacher needs.
- *Owner:* Product/program team (rollout plan) + Bot (delivery).
- *Done looks like:* Teachers discover and try at least one additional feature beyond their default behaviour.

**7. Sharing with peers**
- *Offline touchpoint:* Teachers share an artifact in training: a rule set, a lesson plan outline, an energizer they used.
- *Online touchpoint:* Teachers share via Master Trainer WA group · colleague forward/share message · "copy-ready" tool output (text-first).
- *Owner:* Master Trainers + Program team (norms) + Bot (share-ready outputs).
- *Done looks like:* Peer sharing becomes a distribution channel and a motivation loop (social proof + adoption).

---

## Slide 26 — Implementation journey map aprendIA: double click — worksheet view

A second "double click" with a worksheet layout: the seven stages remain across the top, and the left column lists five rubric headers, leaving blank pale-blue columns waiting to be filled.

**Left column rubric headers:**
- Objective of this moment
- Description
- Who is responsible of what?
- What happens online/offline
- Notes

**Top labels:**
- (Anchor question, top-left): "What are all the things that have to happen to get aprendIA out for teachers?"
- (Strapline): "Let's name map out each moment"
- Stage columns left → right: initial exploring · support touch points · regular interactions · making them come back · notifications with feature novelties · sharing with peers

*The grid cells are unpopulated; the slide is a working template.*

---

## Slide 27 — Why personas at all

[placeholder: xxxxx]

- They translate field reality into actionable platform logic, consistent decisions about prompts, flow architecture, fallback logic, rewards, UI.
- They segment users by behavior and mindset, not demographics.
- They trigger and provide leads for product adaptations. If a persona does not change something we build, it is not doing its job.
- Persona use across functions:
  - Product (prioritize features)
  - AI/Prompting (inject persona tags into profile_tags)
  - UX (scaffolding levels, input types)
  - Curriculum (match first module to cognitive/emotional profile)
  - Data (monitor metrics per persona cluster)
  - Country teams (validate, critique, adapt).

---

## Slide 28 — User persona: why and what for

We're building for:
- teachers with different cognitive loads
- operating in resource-deprived, trauma-saturated, and high-variability contexts
- who may not self-identify as teachers, but are delivering instruction

We use personas to:
- Translate messy field reality into actionable platform logic
- So we can make consistent decisions about prompts, flow architecture, fallback logic, rewards, and UI without relying on vague assumptions or last-minute local intuition.
- Segm[ent…] *(text trails off in the source slide).*

---

## Slide 29 — User persona principles (why and what for)

- Behavioural, not fictional
- Constructive and dignity-aware
- Data-driven, but grounded in human reality
- Cross-functional by design
- Flow-altering, not decorative
- Only as good as the decisions they influence
- Versioned and testable

---

## Slide 30 — User persona framing: the items of this bio personas

**Summary snapshot**
- Name
- Teaching context
- Digital behaviour
- Primary need
- Preferred flow
- Steady path
- AI prompts that used the most

**Behavioural DNA**
- Motivators
- Trigger hooks
- Chatbot design tip
- Dropout risk

**Usage mapping / Analytics**
- Which flow(s) this persona maps to
- Ideal module starter
- Reward mechanism
- Analytics flags to monitor

---

## Slide 31 — Highly engaged learners 💬, majority female 👩 (n = 139, about 22% of sample)

This cluster is small but very active.

**Profile:** About 60% are female. Their engagement is intense: they send an average of 402 messages across 31 sessions, and their messages are longer (≈12 characters per message), suggesting more detailed communication ✍️.

**Engagement:** Activity starts strong with 142 messages in week 1, and the interaction ratio is high (0.43), indicating lively back-and-forth exchanges 🔄. Emoji use is *(text trails off)*.

---

## Slide 32 — Large, low-engagement group 👥, majority male 👨 (n = 479, about 78% of the sample)

This cluster is much larger but far less active.

**Profile:** Only 36% are female. Participation is minimal: an average of 68 messages and 7 sessions, with shorter messages (≈7 characters per message), suggesting brief, functional communication ✍️.

**Engagement:** Early activity is modest (38 messages in week 1), and the interaction ratio (0.41) is slightly lower 🔄. Emoji use is less notable, 0.096 emojis sent per message, *(text trails off)*.

---

## Slide 33 — How to use personas in our stack? (an idea)

| Team | Use |
|---|---|
| Product | Prioritize features by impact on top personas |
| AI & Prompting | Inject persona tags into `user.profile_tags` and adapt prompt fallback or generation logic |
| UX | Determine scaffolding levels, input types, and button placement |
| Curriculum | Match first module to cognitive/emotional profile (e.g., confidence-building vs. advanced strategy) |
| Data | Monitor engagement metrics per persona cluster to spot mismatches or blind spots |
| Country teams | Validate, critique, or adapt persona assumptions with context nuance |

---

## Slide 34 — Why gamification matters for aprendIA

**Our teachers are navigating crisis, unpredictability, and emotional exhaustion**

In crisis-affected settings, we use gamification to help teachers:
- Stay engaged when fatigue and chaos make quitting easier
- Know what to do next, without cognitive overload
- Try again, even after mistakes
- Feel seen, even when no one is in the room with them

**Gamification = small, respectful nudges that promote momentum, mastery, and meaning.**

- "I know what to do next"
- "That felt worth it"
- "This is helping my classroom"

---

## Slide 35 — Learnings we have about gamification (within aprendIA)

| # | Reframed Learning | Why It Matters |
|---|---|---|
| 1 | Gamification must be functional, not fluffy. Affirmation should be earned, effort-based, and respectful. | Teachers in crisis value clarity, not cheerleading. |
| 2 | Every interaction must be light, but meaningful. Micro-interactions (e.g., a tip, a tap, a badge) must work in 2G environments. | Reflects real delivery and UX constraints and how screen exposition to messaging platform works. |
| 3 | Gamification scaffolds pedagogy, it doesn't replace it. It keeps the learner engaged, but the strategy still does the teaching. | |
| 4 | Different teachers need different hooks. Power Users want depth; Occasional Users want clarity and closure. | Supports smarter flows and adaptive UX in roadmap. |
| 5 | Completion ≠ success. Re-entry is the metric that matters. Teachers who come back after chaos are showing real behavioural change. | Guides future KPIs and A/B tests. |

---

## Slide 36 — What we're already doing

| Objective | What we've built | How it helps teachers |
|---|---|---|
| Build momentum | "NEXT" button logic, "BACK to Select pathway" | "Okay, one more step before class starts." |
| Celebrate real effort (under develop) | ✅ ASCII badges, reminders | "They noticed I showed up three times this week." |
| Reminders to pick up where you left | Message (constrained by WA policies) | |
| Tips based on your latest interactions | Prompt message based on the data saved of each user | |
| Track progress | ✅ Reflections unlock next module | "I thought about what I learned before I moved on." |
| Illustration to support content | Set of images per course | Applying this across courses ("learn a new skill pathway") |

---

## Slide 37 — What's next? If we want to push further

| Design opportunity | Description | Next-level impact |
|---|---|---|
| 🎨 Can we co-create rewards with teachers? | Local ownership > global templates. Let teachers create/share artifacts or tips | |
| 📣 Community-generated rewards | E.g., "You've unlocked a teaching story from another educator" | Peer connection = higher recall & motivation |
| 🧪 "Surprise" challenges based on past input | "You've completed 3 modules; want a classroom tip challenge?" | Novelty + self-efficacy |
| 🧍🏽‍♀️ Persona-based gamification logic | Power users = depth rewards; Occasional users = return nudges | Engagement that adapts |
| 🔂 Retry = micro-feedback, not just a score | "Want a hint?" or "Try this example first" | Reduces failure fatigue |
| 🛎️ Smart streaks, not spammy reminders | Adaptive nudges based on timing & tone | Builds trust, not irritation |

---

## Slide 38 — Actors map aprendIA (Jan 2026)

A concentric-circle stakeholder map (target diagram). Seven dashed concentric rings with cardinal cross-hairs through the centre. Labels are positioned at different radii:

- Innermost: **learners_**
- Next ring: **teachers_** and **learning facilitators_** (these two are circled together in orange — labelled "aprendIA's main users")
- Next ring: **máster trainers_** and **IRC country team**
- Next ring: **schools_**, **government**, **policies_**

The orange callout pointing to teachers + learning facilitators reads: "aprendIA's main users."

```
                  · government ·
       schools_                       policies_
              · máster trainers_ ·
                                  IRC country team
        ┌─[ teachers_ ]──────────┐
        │     learning           │  ← aprendIA's main users
        │     facilitators_      │
        └────────────────────────┘
               · learners_ ·
```

---

## Slide 39 — UX Journey aprendIA (Dec 2025)

A linear flow diagram. Three dark rounded rectangles run horizontally at the left: **Intro aprendIA → Assessment → Select pathway**. From "Select pathway" three branches fan out vertically:

**Top branch (pale-blue chain, left → right):** Courses options → Course "x" → L 0 → L 1 → L 2 → L 3 → L 4 → L 5 → Reflection → Quiz → End of course badge. A side-branch under L 1 shows **Deep Dives**.

**Middle branch (green box):** Quick reply → type of answer Tab.

**Bottom branch (green box):** Hack your classroom → Lesson planning · Energizers · Other—-.

**Right side (separate column):** Tips · Reminders (re-engagement hooks).

---

## Slide 40 — Illustrations are a pedagogical intervention, not decoration

In low-bandwidth, multilingual, high-cognitive-load contexts, text-only instruction creates comprehension gaps that better writing alone cannot fix. Illustrations at key pedagogical moments do cognitive work text cannot.

- Create concrete mental models where text produces abstraction
- Reduce choice friction at decision points (pictogram pathway primers)
- Activate teacher identity — 'this looks like my classroom'
- Signal emotional tone and re-entry invitation before reading begins

**01 · Dual coding + image superiority** — Text-image pairing encodes content twice, measurably increasing recall and retention. Critical for abstract content (SEL, classroom management) in low-literacy contexts.

**02 · Choice priming & friction reduction** — Pictogram pathway primers reduce decision time and improve right-first-path selection, a documented friction point in aprendIA onboarding and pathway entry data.

**03 · Narrative transportation** — Images that feel like 'my classroom' activate teacher identity. Teachers who see themselves in a scenario act on it. Teachers who don't, disengage.

**04 · Progress principle + re-entry** — Images that feel like 'my classroom' activate teacher identity. Teachers who see themselves in a scenario act on it. Teachers who don't, disengage. *(Note: same body text as 03 in the source slide — likely a copy-paste in the original.)*

---

## Slide 41 — Four constraints that define every visual

Every illustration must pass all four simultaneously. Fail one, the visual creates friction, mistrust, or simply doesn't load.

**Pedagogically anchored** — Placed only at moments where it does cognitive work: concept visualization, scenario modelling, or outcome preview. Never decorative filler. Placement is determined by pedagogy, not aesthetics or layout convenience.

**Behaviourally intentional** — Each image has a defined behavioural function: prime a choice, scaffold a reflection, affirm progress, or trigger re-entry. No illustration without a linked hypothesis in the evaluation framework (H1–H5).

**Technically constrained** — Optimized for WhatsApp delivery. Every image reference requires alt-text copy and a Visual Trust Repair fallback. Metadata filter suppresses images on SMS and in trauma-sensitive regional contexts. ASCII fallback for offline mode.

**Culturally self-projectable** — Ambiguous in ethnicity, clothing, and architecture. Precise in emotion, gesture, and relationship — designed for Nigeria, Niger, Ecuador, Jordan. Test question: 'Does this feel like something you'd see in your school?' If not, it fails at its core job.

---

## Slide 42 — Where illustrations live and why

| Moment | # of images | Behavioural lever | Pedagogical function |
|---|---|---|---|
| Onboarding | 2-3 | Expectation setting, trust building | Brand visualization |
| Pathway selection | 1 main menu + 1 per pathway | Friction reduction, right-first-path selection | Choice priming |
| Active learning | 5-6 per course | Dual coding, comprehension, self-projection | Concept visualization + Scenario modelling |
| Recognition and progress | not defined | Reflection milestones · Quiz result · End of course | Outcome preview |
| Re-entry | not defined | Pick up where you left · Tips reminder | Recall trigger |

**PENDING**

---

## Slide 43 — Product standards and evaluation framework

Two columns side by side.

**Visual design standards**

- **Visual style:** Flat, simplified, high contrast. Must be legible at WhatsApp thumbnail scale (300×300 px). No gradients, no fine detail — what disappears at small size is wasted.
- **Expression language:** Gestures, facial expression, and body orientation are the primary signal carriers. Emotion must read without color and across cultural contexts.
- **Text-free:** No embedded text. Every illustration must function across all languages without modification. Text inside images breaks this unconditionally.
- **Cultural universality:** No strong ethnic, architectural, or uniform markers creating mismatch in Nigeria, Niger, Ecuador, or Jordan. Ambiguous in specifics; precise in relationships and emotional register.
- **File spec + metadata:** PNG/WebP optimized for WhatsApp. SVG master for future adaptation. Metadata tag: course ID + lesson + moment type. System uses this to suppress images on SMS and in flagged contexts.

**Evaluation framework**

- **Comprehension:** Illustrations improve concept understanding at key explanation. *Reflection accuracy · self-report on clarity.*
- **Engagement:** Visual prompts increase response rate and reduce time-to-reply in reflective steps. *Reply rate · time to response.*
- **Completion:** Modular images reduce friction and dropout across micro-learning steps. *Quiz completion rate · module drop-off.*
- **Cultural fit:** Teachers in Nigeria, Niger, Ecuador, Jordan perceive visuals as contextually relevant. *Qualitative field feedback: fit, relatability, mismatch.*
- **Localization burden:** Same illustration set travels across all active contexts without adaptation. *Asset reuse rate · field feedback on cultural markers.*

---

## Slide 44 — Section divider

**content strategy**

---

## Slide 45 — Content approach: mutually reinforcing layers

Three nested or stacked layers (the visual implies a layered pyramid or onion):

- **Local Content** (context considerations, pedagogies, activities, curricula)
- **Activities & Resources** (AI-generated, flexible, rapidly deployable)
- **Global Approaches & Pedagogies** (evidence-based best practices)

- Content grounded in core global approaches and pedagogies — key messages, content knowledge, and high-impact / evidence-based teaching strategies
- Activities and resources linked to each content area — primarily AI-generated, based on global & local inputs
- Local content infused throughout — vetted, synthesized, and tagged in alignment with content area priorities

---

## Slide 46 — Content approach: global & local inputs

Same three layers as slide 45 (Local Content / Activities & Resources / Global Approaches & Pedagogies).

- aprendIA integrates local content from Ministries of Education, NGOs, and communities, ensuring lessons reflect local language, culture, and curriculum.
- The chatbot uses LLMs + RAG to draw from both global teaching strategies ("how") and local materials ("what").
- Local integration drives legitimacy (mirrors official standards), equity (matches learners' realities), and accountability (aligns with national assessments).

---

## Slide 47 — Course content (Complete: created & tested in FY25 / updated in FY26)

| Content Area | Description | Status |
|---|---|---|
| **CLASSROOM MANAGEMENT** | Developing teachers' ability to create safe, supportive classroom environments, including positive behaviour management and effective routines. (Based on IRC's Healing Classrooms approach) | Running; no art |
| **MATH** | Familiarizing teachers with evidence-based approaches to teaching inclusive, joyful, effective math lessons. | Running; art complete (but not live) |
| **LITERACY** | Familiarizing teachers with evidence-based approaches to teaching inclusive, joyful, effective reading lessons. | Running, no art |
| **TEACHER WELLBEING** | Providing teachers with tips and exercises for attending to their personal wellbeing. | Running; no art |

---

## Slide 48 — Key content terminology

A large black-outline umbrella illustration on the right captures the hierarchy visually: **Course** is the canopy; two **Lesson** struts hang under it; under each lesson sits an "&" joining **Concept** (stacked × 3) with **Strategy** (stacked × 3).

- **Course** — Overarching topic area (content used for course creation, but also serves as foundation for exploratory/on-demand responses)
- **Modules** — Grouping of concepts/strategies (under the umbrella of a course)
- **Concepts** — Within each lesson, key messages that underpin the strategies
- **Strategies** — Within each lesson, evidence-based pedagogies that positively impact learning/wellbeing

```
                ┌──────── Course ────────┐
                │ (the umbrella)         │
        ┌───────┴────────┐      ┌────────┴───────┐
      Lesson            ...   Lesson
       │                        │
   Concept(s) & Strategy(s)   Concept(s) & Strategy(s)
```

---

## Slide 49 — Course content (FY26: to be completed)

| Content Area | Description | Status |
|---|---|---|
| **SAFEGUARDING** | Building teachers' ability to recognize signs of abuse/distress, create safe environments, maintain confidentiality, and respond with appropriate referrals/resources. | Pending — FY26 Q3 |
| **ACTIVE LEARNING** | Deepening teachers' understanding of student-centered teaching and learning strategies, with an emphasis on inclusion and managing large classes. | Pending — FY26 Q3 |
| **SOCIAL-EMOTIONAL LEARNING** | | Pending — FY26 Q3 |

---

## Slide 50 — Course structure

A three-stage flow with green arrows connecting the stages. Lesson 1 unlocks Lesson 2; Lesson 2 unlocks all deep dives (in any order).

**(Lesson 1) — Exploring Math Domains** — defining 4 domains

↓ *Completing Lesson 1 unlocks Lesson 2*

**(Lesson 2) — Math for Every Learner** — key concepts/minimum practices for inclusive/engaging math instruction
- Strategy 1 (Shifting Mindsets)
- Strategy 2 (Process Skills)
- Strategy 3 (Hands-On Math)
- Strategy 4 (Inclusive Math)
- Strategy 5 (Math Assessment)

↓ *Completing Lesson 2 unlocks all deep dives (in any order)*

**(Lessons 3–7) Deep dives (any order):**
- deep dive: **Shifting Mindsets** (5 strategies)
- deep dive: **Process Skills** (5 strategies)
- deep dive: **Hands-On Math** (6-8 strategies)
- deep dive: **Inclusive Math** (5 strategies)
- deep dive: **Math Assessment** (5 strategies)

---

## Slide 51 — Section divider

**Technology** — How aprendIA runs. Stack, architecture, AI engine, RAG, routing, constraints, and the integrated Risk + Escalation system.

---

## Slide 52 — Stack at a glance

| Layer | Component |
|---|---|
| Channels | WhatsApp via Meta API (primary). SMS via Telerivet. Web-based testing shell for QA/UX. |
| Backend | Azure (auth, infrastructure). |
| Builder | Signpost AI Builder (hosted on Vercel). GitHub repo. |
| LLM | OpenAI GPT-4.1 series + Agents SDK for orchestrated flows. GPT-4.1 mini/nano for stateless interactions (affirmations, clarifications). |
| Database | Supabase — session state, role-based access, vector store for RAG. |
| Routing & Logic | Custom decision engine (TypeScript, OpenAI SDKs, LangChain). Lightweight decision-tree controller running inside the Signpost AI Builder. |
| Orchestration | Telerivet for messaging orchestration. Schedules based on relative-time thresholds (hours since last inbound) — does not operate by named weekdays. |
| Open-source LLM | Exploration in Q4 (roadmap UIDs 99–105). Status: TO DO. |

---

## Slide 53 — Component: Tech Stack

A two-panel diagram. Left panel: a small text-based architecture block (the source actually rendered a stylised ASCII representation):

```
AprendIA System Architecture
   [ Azure ]      [ Signpost AI ]       [ OpenAI ]
   (Backend)    (Hosted on Vercel)      (GPT-4.1)
                  (GitHub Repo)
        [ Supabase ]
        (Database)
            │
            ▼
       [ Telerivet ]
            │
            ▼
        [ WhatsApp ]
```

Right panel: stacked horizontal bands (each a different colour) showing the request flow. From top to bottom, with curving arrows between them and a "Guardrails & QA rail" column running the full height on the right.

- **Educator input (channel)** — Messaging platforms like WhatsApp - short text. Every turn is tagged with session context (time, channel, flow step).
- **Personalization layer** — Onboarding-derived tags (level, priorities, constraints, materials) parameterize language, difficulty, pacing, and modality across the experience.
- **Routing / Decision layer** — Orchestration engine selects the safest response mode: scripted (pre-approved) vs AI-generated (adaptive) vs agent (multi-step). Path context.
- **Curated content library + RAG** — Micro-learning only: retrieve vetted course chunks → rank → inject into context.
- **LLM / Agent execution** — Prompted LLM writes the message; agentic mode runs multi-step UX actions via tools.
- **Loop closure (System Learning)** — Log telemetry → update user state → recompute next-best step for next session.

→ **Delivery / Feedback layer:** Low-bandwidth output: clear steps, quick replies, reflection summary, lightweight recognition.

**Guardrails & QA rail (right column, full height):** Policy checks · Red flags · Safe completion · Fallback routes · Last safe step · QA logging.

---

## Slide 54 — Architecture overview

Six-layer system architecture, designed to bridge fragmented infrastructure with modular intelligence.

| Layer | What it does |
|---|---|
| **Channels** | Stateless pipes (WhatsApp, SMS). Web shell for testing. |
| **Routing layer** | Receives input, checks session data, user profile, current_step. Maps input to one of three destinations: static flow, direct LLM call, or agent orchestration. Executed via LangChain + a lightweight decision-tree controller inside the Signpost AI Builder. |
| **Personalization layer** | Live filter that modifies AI behavior and content selection in real time. Uses persistent `profile_tags` and behavioural tags (e.g., `dropout_risk: true`, `rapid_responder: false`). Applies to all downstream calls. |
| **AI Engine** | GPT-4o for stateless interactions (affirmation, clarification). Agents are state-aware — they use scratchpads and memory stitching (LangChain conversational memory) to guide multi-step interactions. |
| **RAG layer** | Supabase vector DB storing chunked, IRC-authored learning assets. Each chunk ≤300 tokens, unique `chunk_id`, tagged with content type, subject, complexity, GESI, language, delivery-fit profile. |
| **Storage + security** | Supabase handles per-user session state (keyed by phone number), interaction logging, role-based access. Token-based encryption for LLM API calls. PII never stored or used in prompt injection. |

---

## Slide 55 — Intelligence routing framework (combining three AI modes for pedagogical precision)

**LLM Mode** — For shortform reflection, affirmation, clarification, summarization.

**Agent Mode** — For multi-step tasks like fallback handling, quiz scoring, and toolkit flows.

**RAG Mode** — Powers content grounding for all AI calls and fallback generation.

Routing is context-based: fallback to static templates when LLM trust is low.

- All generative output is bounded by the RAG corpus.
- We treat the vector store as our source of truth, not the model's prior.
- This allows us to combine flexibility (via generation) with fidelity (to pedagogical design).
- Example: if a user has previously struggled with SEL modules, the reflection agent uses simplified framing for follow-ups.
- Personalization tags are persistent and updated after each module; this allows flows to get smarter, not just more accurate.

All three modes adjust dynamically based on profile and interaction history. Personalization tags are persistent and updated after each module — flows get smarter, not just more accurate.

---

## Slide 56 — RAG Content Architecture: curated microlearning as AI substrate

- Content authored by IRC instructional designers using standardized RAG template.
- Chunked into ≤300 token pedagogical units (objective, script, reflection, quiz, metadata).
- Indexed with metadata fields: `strategy_id`, `module`, `literacy_level`, `GESI`, `trauma-sensitivity`, `channel_fit`.
- Queried using `profile_tags`, session history, and delivery context.

This content system is not "chatbot-friendly" — it's learning-optimized. Each content unit includes not only what to teach, but how to affirm, when to challenge, and what feedback to return. Metadata filters prevent inappropriate reuse (e.g., no images on SMS, no trauma triggers in certain regions).

---

## Slide 57 — Engineering principles

[placeholder: xxxx]

- Operable on 2G/3G with intermittent connectivity. All logic degrades gracefully from rich UX to minimal viable flow.
- Session state persistence with auto-resume logic. We cache state by unique WhatsApp/SMS ID against a composite `user.current_step` index — exact point-of-interruption resume.
- Screen-reader friendly, voice-adaptable UX. No nested buttons, no layout dependence. Tested with NVDA and VoiceOver.
- Device-aware delivery — text-first, visual fallback optional. UX is latency-aware: 500ms delay post-reply for perceived responsiveness.
- Every content interaction includes an escape hatch, a fallback route, and a silent log for retry detection.

---

## Slide 58 — Module duration target (this is just an estimate)

Templates average 1.5–2.9 minutes per module. Overall ≈2.1 minutes.

**Why 2–5 minutes?**
- Industry consensus: "Most effective microlearning activities are longer than two minutes but shorter than five minutes (59% of respondents)."
- Cognitive load: Bite-sized units (2–5 min) maximize attention and retention, reducing overload.
- Completion rates: Modules under 5 minutes see completion rates > 80% in mobile learning contexts.

**Some resources:**
- Microlearning beyond boundaries: A systematic review and a novel framework for improving learning outcomes
- Microlearning statistics, facts and trends for 2025
- Designing a hybrid AI chatbot framework for student support: integrating NLP and human oversight in African universities

---

## Slide 59 — Risk Management System

aprendIA operates in conflict and crisis-affected settings where conditions change fast, connectivity is unreliable, and the cost of error is high — especially when AI is in the loop. The risk system is designed to be both partner-auditable and technically enforceable.

**8 risk clusters managed continuously (aprendIA-specific operational view):**

- Safety & Non-Harm — unsafe guidance or harmful responses.
- Privacy & Data Protection — unintended personal data collection or exposure.
- AI Quality & Content Integrity — hallucination / ungrounded outputs.
- Low-Connectivity Reliability — users cannot complete or resume sessions.
- Release / Regression Risk — new builds break pilots or degrade UX.
- UX Trust & Behavioral Risks — drop-off, confusion, reminder fatigue, trust breaks.
- Inclusion & Accessibility — readability, screen-reader fit, trauma-aware delivery.
- Scale / Cost / Performance — latency, errors, volume spikes, token costs.

**Top risks** — single source of truth (control × signal × response).

**LINK TO THE MAIN DOCUMENT**

---

## Slide 60 — Risk Management System (table)

| Risk | Prevent | Detect | Respond |
|---|---|---|---|
| Unsafe / inappropriate guidance | Policy checks + Red flags + Safe completion | Red-flag rate / QA reviews | Route to safe template / adjust guardrails |
| Low-confidence / unpredictable outputs | Fallback routes + bounded modes | Fallback frequency | Force scripted mode for that step |
| Hallucination / ungrounded content | Curated content library + RAG as source of truth | Misfire sampling / QA flags | Retrieval tuning / content correction |
| Pilot breaks after changes | Sandbox + Canary + rollback readiness | Post-release incident spikes | Rollback / hotfix / freeze changes |
| Latency / errors at scale | SLO targets + monitoring + alerts | SLO breach | Throttling / rerouting; performance fixes |
| Connectivity interruption | Session state persistence + auto-resume | Mid-flow drop-off patterns | Recovery prompts / retry routes |
| Visual trust breaks (image fails to load) | QA validates media references; "Visual Trust Repair" copy | Image-failure reports / user feedback | Explain fallback; offer alternative strategy |
| Privacy / data exposure | No personal data collection; privacy-first design | Privacy audit / incident tracking | Policy update / mitigation plan / purge schedule |

---

## Slide 61 — aprendIA Escalation Pathway

aprendIA-specific layer built on top of the AI Risk & Escalation Runbook (Apr 28, 2026). The runbook is Signpost-wide and applies to every IRC AI agent; aprendIA inherits and specifies.

- **Five severity levels:** Critical 5 / High 4 / Moderate 3 / Mild 2 / Low 1.
- **Harm taxonomy** of 33 categories grouped in 7 clusters: Crisis Intervention · Educational Safety & Child Protection · Teacher Support & Mental Health · AI Safety & Content Quality · Educational Quality & Pedagogy · Context-Specific Crisis Settings · Testing-Identified.
- **RACI per cluster** (Country Director / Program Manager / Program Advisor / Tech-AI Team).
- **Recommended escalation model:** Tiered/Hybrid — 1–2 Tier-1 triagers; SMEs only for complex or Severity 4–5 cases.
- **Five-step playbook:** Identify & Flag / Notify / Assess & Document / Respond / Resolve & Close.
- **Three modes:** HITL (Human-in-the-Loop) · HOTL (Human-on-the-Loop) · Scripted Mode.
- **Localization principles:** each country owns its harm taxonomy, coverage hours, contacts, whitelisted URLs. Reviewed every 6 months.

---

## Slide 62 — SLA by severity

| Level | Category | Response time | Escalation |
|---|---|---|---|
| **5 Critical** | Immediate threat to child/teacher safety | <1 hour | Program Leadership + Emergency |
| **4 High** | Significant harm requiring urgent intervention | <4 hours (same day) | Manager + Specialist |
| **3 Moderate** | Concerning issues affecting wellbeing/quality | <24–72 hours | Team Lead + Specialist |
| **2 Mild** | Minor issues requiring support | <1–2 weeks | Education Specialist |
| **1 Low** | Routine support, quality improvement | <1 week (routine) | aprendIA Team |

---

## Slide 63 — aprendIA-specific layer

- **Tier-1 triage owners** — names confirmed for aprendIA specifically. Candidates referenced in runbook: Mackenzie or Shelby. Coverage hours per owner.
- **Cluster SMEs** — pedagogy: Mackenzie · safety: Sheila + Bianca · mental health: ID Lead + Program · tech/platform: Bianca/Devs · data/privacy: Tech-AI Team.
- **Mapping the 33 categories to current aprendIA stack** — for each A001–A033: which prompt detects it, which scripted response fires, what triggers fallback, what requires human takeover.
- **Highest-priority categories given aprendIA is teacher-facing:** A001 Teacher Mental Health / A002 Child Safety / A006 Corporal Punishment / A011 Vicarious Trauma / A016 Culturally Inappropriate Pedagogy / A017 Harmful AI-Generated Content / A019 Bias/Stereotyping / A020 Privacy / A021 Pedagogically Unsound Advice / A031 System Prompt Exposure.
- **Wellbeing non-clinical tension categories** — A001, A004, A011, A014 must be handled via scripted Wellbeing moments OR escalated. Define explicitly per category.
- **Coverage hours Nigeria** — Master Trainer group + IRC country focal hours for Severity 4–5. Outside hours: aprendIA reverts to Scripted Mode automatically.
- **Red-teaming cadence applied** — pre-deployment baseline (10–15 messages × 33 categories ≈ 330–495 simulated conversations) · post-update on any prompt/KB/escalation rule change · periodic every 6 months · trend-trigger after 3+ similar incidents in 7 days or any repeat Sev 4–5.
- **Visibility in the AI App** — triage members see harm category, severity level, flag rationale per message. Actions: leave bot mode, switch human mode, rate AI response (thumbs + comment).

---

## Slide 64 — Responsible AI principles

| Principle | What it means |
|---|---|
| **Human Oversight & Accountability** | All AI outputs affecting user safety require human review. Every escalation has a named owner — not a system. |
| **Valid, Reliable & Safe** | AI outputs in high-stakes domains carry additional review requirements. System failures are treated as safety incidents. |
| **Secure & Resilient** | All AI systems meet IRC information security standards. Security incidents — including system prompt exposure — are escalated immediately. |
| **Privacy-Enhanced** | Data minimization. PII exposure is treated as Severity 4–5 and owned by the Tech-AI Team. |
| **Fair & Unbiased** | Outputs monitored for discriminatory patterns, particularly child identity labelling. Bias incidents reviewed by program and tech leadership. |
| **Explainable & Transparent** | Staff must explain AI outputs to users in plain language. Users are always informed they are interacting with an AI system. Each country deployment implements a user-facing notice in local language with a simple way to request a human. |

---

## Slide 65 — Section divider

**Data & Learning**

---

## Slide 66 — Data is our product + program learning system

Move from ad hoc analysis to a reliable loop: **Dashboard / Insight / Decision / Improvements.** Designed for aprendIA's reality: implemented via programs, so we measure both product performance and implementation conditions.

- Data is a decision system: it helps us improve the teacher experience and program delivery, and verify value.
- We optimize for teacher value experienced, not just reach or message volume.
- We operate with a main source designed based on our learning agenda and use complementary sources for triangulation.

---

## Slide 67 — What data means for aprendIA

- **Product evidence:** what teachers do in the experience (where they get value, where they get stuck).
- **Implementation evidence:** what support/context teachers received (onboarding, touchpoints, constraints).
- **Value evidence:** teacher proxy outcomes that reflect our value proposition (confidence, readiness, reported application).
- **Reliability evidence:** whether the system is performing safely and consistently (fallbacks, severe misfires, latency flags).

---

## Slide 68 — Objectives and usefulness filter

- Accelerate time-to-value: what gets teachers to a first useful moment fast.
- Increase repeat value: what predicts return/re-entry for meaningful use.
- Diagnose correctly: separate product friction vs implementation constraints vs context shocks.
- Connect value proposition to reality: show correlations with teacher proxy outcomes (and label them as proxies).
- Enable build/stop decisions.

---

## Slide 69 — Key assumptions and rationales

- Meaningful value can be detected behaviourally, not just via "time spent" (WhatsApp is noisy).
- Retention is a proxy signal, not proof of impact (requires triangulation).
- Averages mislead: we need segmentation/clusters to design for real teacher patterns.
- Implementation affects metrics: onboarding/touchpoints/connectivity shape outcomes as much as UX.
- Data will be incomplete in field settings: we choose to diversify data sources…
- AI is probabilistic: reliability and fallback behavior are part of experience quality.

---

## Slide 70 — aprendIA is field-delivered; measurement must reflect product + program reality

- In crisis contexts, usage is noisy; we focus on observable progress, not just time spent.
- Program delivery (onboarding, touchpoints, facilitation) can drive outcomes as much as UX, so we must measure both.
- AI systems are probabilistic; reliability and fallbacks are part of experience quality, not "technical nice-to-haves."

---

## Slide 71 — Data sources ecosystem — where the data comes from

The aprendIA analytical work draws on three sources, used in combination rather than in isolation.

- **Conversation data from Telerivet** — the primary quantitative source. Session-level metrics: message volume, completion rates, drop-off by step, pathway selection, re-entry patterns. Segmented by user cluster (power users vs occasional users) where sample size allows. Updated continuously; reviewed on a bi-weekly cycle.
- **Qualitative implementation signals** — structured monthly input from Nigeria country focal and master trainers covering what teachers report directly, what's observable in the field, and what isn't visible in the dashboard. This is the source that explains anomalies in the quantitative data.
- **Safety signals from Signpost** — raw session transcripts used for session classification (what type of interaction was this?), question categorisation (what are teachers actually asking?), and automated tone/quality evaluation of AI outputs.

No single source is sufficient. The dashboard tells you what happened; implementation signals tell you why; conversation data tells you whether the AI is behaving as designed.

---

## Slide 72 — What we can and can't do with our data reports

**What it can do:**
- Show where teachers leave the flow — which step, which pathway, which session type — so there's a specific place to intervene.
- Distinguish power users from occasional users and track whether product changes shift that ratio over time.
- Flag whether the AI is producing responses consistent with aprendIA's intended tone and pedagogical approach.
- Identify what questions teachers are actually bringing to the bot — including questions it handles poorly or doesn't handle at all.
- Generate hypotheses specific enough to take into a product design session.

**What it can't do:**
- Tell us whether a teacher applied a strategy in their classroom after completing a module. We see the quiz pass; we don't see what happened when they turned their phone off.
- Establish causation. The Nigeria scale-up has no control group. Correlations between engagement patterns and implementation conditions are real and useful — but they're not proof that the product caused anything.

The honest framing: this data system was built to improve the product, not to evaluate it. Those are related but distinct purposes, and conflating them produces overclaims.

---

## Slide 73 — Our data insights structure

Two complementary outputs, updated on a bi-weekly cycle.

- **The dashboard** — a live visualisation covering the core product metrics: weekly active users, module completion rates, pathway distribution, 7- and 14-day re-entry, segmented by user cluster. Designed for the team to self-serve on the numbers between briefings.
- **The briefing note** — a short written synthesis produced every two weeks, written to feed the product design sync rather than document the numbers. Structured around three questions: what is the data saying, what might explain it, and what decision or question does it produce?
- **The distilled drop**

The dashboard answers "what." The briefing note answers "so what." Both are rooted in the questions from the team.

---

## Slide 74 — The questions registry

A standing, shared log of open analytical questions — things the data has raised but not yet answered, things the product team needs to know before a decision, and things worth tracking over time.

Each entry records: the question, where it came from (data anomaly, product design session, country team), what data or method would answer it, and its current status.

The registry serves two purposes. It prevents good questions from disappearing into meeting notes. And it makes the data workstream legible to the rest of the team — anyone can see what's being investigated and why.

Questions enter from the bi-weekly briefing note, the product design sync, or directly from the product team or the Nigeria team. They exit when they've been answered or explicitly deprioritised.

---

## Slide 75 — Capturing what the dashboard can't see

Quantitative data shows behaviour. Understanding why requires different methods — some in place, some still to build.

- **Session classification (active)** — systematic coding of raw conversation data to identify what teachers were actually doing: module progression, open question, lesson planning request, reminder response, brief check-in, and so on. The analytical bridge between message volume and meaningful use.
- **Bot tone evaluation (in development)** — automated review of AI-generated outputs against aprendIA's pedagogical and tonal standards. Flags responses that are off-register, overclaiming, or poorly matched to the teacher's apparent need.
- **Monthly country pulse (not yet in place — recommended)** — a structured session with the Nigeria country focal and master trainers to capture what teachers say unprompted, what's visible in the field but not the dashboard, and what implementation conditions are shaping the numbers.
- **Standing feedback form (not yet in place — recommended)** — a lightweight channel for country coordinators to flag observations or notable teacher quotes between formal sessions.

The gap between what we have and what we're recommending is worth naming explicitly. Qualitative signals are currently underweight relative to the quantitative picture.

---

## Slide 76 — How we will operationalise and use the REPORT within the product design process: DISTILLED

A six-box flow arranged in two rows of three, with arrows linking them and owners listed beneath each box.

**Top row (left → right):**
- **QUESTIONS** from the whole team
- **REPORT** release (every 2-weeks) — *owner: Philip*
- **DISTILLED:** what is absolutely important — *owners: Philip and Jo*

**Bottom row (left → right):**
- **CONVERT** distilled into something more — triage: what is more impactful? what needs to be solved faster? what's feasible — *owner: Shei*
- **SUM-UP** inventory of potential actions and socialization with the DESIGN group — *owner: Shei*
- **PRIORITIZATION** or return more questions to the Data Report to be answered in the upcoming sessions — *owner: Design work session*

```
QUESTIONS ──→ REPORT ──→ DISTILLED
                            │
                            ▼
        ┌──── CONVERT ──→ SUM-UP ──→ PRIORITIZATION ────┐
        │                                                │
        └──────────── (loop back to QUESTIONS) ──────────┘
```

---

## Slide 77 — Section divider

**aprendIA processes**

---

## Slide 78 — Improving our processes

[placeholder: xxx]

We're in scale-up now, which means our biggest risk isn't "building the wrong thing", it's shipping inconsistently across country instances and losing teacher trust. aprendIA has to stay one product: predictable UX, safe outputs, and a clean learning loop, even as local teams adapt it.

This operating system exists to make that possible with a small team:
- we ship in a reliable cadence,
- we run experiments without breaking production,
- we keep country feedback as a design input (not a post-mortem), and
- we can always answer: what changed, why, where it's live, and what we learned.

So this system is built to protect four things:
- Teacher trust (safety, tone, predictable UX)
- Shipping reliability (decision discipline + QA + release hygiene)
- Country portability (global backbone + local overlays, no forks)
- Learning loop (country signals + data instrumentation feedback into product)

---

## Slide 79 — Three loops we run

[placeholder: xxx]

**Loop A — Delivery Loop (Ship):** This is how we ship features and content consistently.
Intake / Decide / Build / Test / Release / Patch Notes

**Loop B — Experiment Loop (Test):** This is how we test assumptions without contaminating core releases.
Hypothesis / Design test / Run behind flags / Measure / Decide / Integrate or Discard

**Loop C — Country Instance Loop (Implementation):** This is how we keep the product grounded in what teachers actually experience.
Weekly meetings / Monthly country pulse / Triage / One improvement enters backlog / Feedback to product

All loops feed the same two outputs:
- Decision Log (what we decided, why)
- Sprint Board (what we're doing next)

---

## Slide 80 — Loop A

[placeholder: xxx]

| Stage | What happens (updated) | Primary owner | Contributors | Approver | Required outputs |
|---|---|---|---|---|---|
| **A0 Intake (≤24h)** | Any request becomes ticket: feature/bug/content/instance | Product Manager | Country focal, Builder Dev, ID Lead | — | Ticket with type + instance impact + evidence |
| **A1 Triage Ready** | Severity + repro + which instances affected | Product Manager | Builder Dev, ID Lead | Product Lead (P0) | Severity + evidence + classification |
| **A2 Build-Ready Gate** | Lock scope + DoD + WA constraints + safety + QA tests + instrumentation | Product Lead | PM, Builder Dev, ID Lead, Data Scientist, Safety/Privacy owner (if sensitive) | Product Lead (+ Safety/Privacy if sensitive) | AC/DoD + QA checklist + events + Go/Hold/Canary intent |
| **A3 Build (Feature/Flow)** | Builder work: flows/agents/state/flags/templates | Builder Developer | PM, ID Lead | — | Test build link + version/flag |
| **A3b Author & Ingest (Content Drop)** | ID authors modular content + metadata; Builder Dev ingests + wires routing | ID Lead (author) + Builder Dev (ingest) | ID Associate, PM, country focal for local overlay | ID Lead (+ Safety/Privacy if sensitive) | Authoring template complete + metadata + ingestion confirmed |
| **A4 Content & Safety QA** | Validate pedagogy, tone, safeguarding, cultural neutrality | ID Lead | ID Associate, Safety/Privacy owner (if sensitive) | ID Lead (+ Safety/Privacy if sensitive) | QA sign-off |
| **A5 Testing (Thu)** | Live test in WA; log issues; fix plan | PM + Product Lead gate | Builder Dev, ID | Product Lead | Top issues list + retest plan |
| **A6 Release Gate + Targeting** | Go/Hold/Canary + instances + rollback | Product Lead | PM, Builder Dev, country focal, DS (guardrails) | Product Lead (+ Safety/Privacy if sensitive) | Gate decision + targeting list + rollback |
| **A7 Release + Notes + Comms** | Deploy + release notes + "what changed" sent to countries | Builder Dev + PM | Country focal | Product Lead | Release notes linked + comms sent |
| **A7b Bi-weekly Product Insights Review** | Every two weeks: what's happening at interface + actions | Data Scientist | Product Lead + PM + ID Lead | Product Lead (decides actions) | Report + 3 actions: ship/test/monitor → tickets |
| **A8 Close** | Ticket closes only when artifacts linked | PM | all | PM | Closed ticket with links |

---

## Slide 81 — Tracking system

**Sprint board** — This is how we ship features and content consistently. It's our single source of truth for what's in scope, who owns what, and what's ready to test and release. *Tool: Jira (or Signpost Intake board + Jira).*

**Product / Decision Log** — This is where we keep product truth visible as we scale across countries:
- Decision Log: key decisions + rationale (prevents re-litigating)
- Experiments Register: active tests + outcomes (keep / iterate / stop)
- Release Notes: what changed, which instances got it, rollback notes
*Tool: Confluence (or Google Doc) + linked Jira tickets.*

**Implementation workplan (per country instance)** — This is where we see the full picture per country: implementation plan, constraints, and local inputs that feed back into the product. Includes a tab where country teams submit constraints, teacher feedback, and improvement requests. Feeds upstream into the Sprint board + Experiments register. *Tool: Google Sheets (one sheet per instance + one consolidated view).*

**Roadmap** — This is our guiding map for the year. It keeps us aligned on where we're heading each quarter without getting overly granular. It includes the key product streams that enable reliable shipping, safe scaling, and continuous improvement. *Tool: Google Sheets (Roadmap + quarterly decision gates).*

---

## Slide 82 — Meeting cadence

| Meeting | Why we meet | What "done" means | Time | Attendees | Pre-work required | Role prompts (what each person must keep in mind) |
|---|---|---|---|---|---|---|
| **aprendIA Weekly Stand-up (Mon)** | Align the week's sprint work, clear dependencies, and surface scale risks early | Everyone leaves knowing: (1) what ships this week, (2) who is blocked by what, (3) what decisions are needed by when, (4) the top scale risk | 30 min | All: Product Lead, Product Manager, Builder Developer, Instructional Design Lead, Instructional Design Intern, Data Scientist | Sprint workplan (PM-owned) + "soup tab" updated + top blockers listed | *Product Lead:* "Top 2 outcomes this week?" "Decisions needed by EOW?" Scale-up check: "What's the biggest reliability/scale risk this week (templates, state, performance, multi-instance)?" *Product Manager:* "Sprint goal + DoD?" "Dependencies + owners?" *Builder Developer:* "What will be test-ready by Thu?" "Where are we blocked (templates/state/routing)?" *ID Lead:* "What content decisions/QA needed?" "Any safeguarding risks?" *ID Associate/Intern:* "What are you producing + by when?" *Data Scientist:* "What metrics/signals matter this week?" "What instrumentation gaps block learning?" |
| **aprendIA Product Design Sync (Tue)** | Make product decisions (scope + UX + behavioral + tech) that are portable across contexts | Leave with: (1) a decision, (2) spec/ticket update, (3) guardrails, (4) measurement plan, (5) release intent (Go/Hold/Canary) | 60 min | Core: Product Lead, Product Manager, Builder Developer, Instructional Design Lead, Instructional Design Intern. Data Scientist | 1-page agenda with 1–3 decisions; latest flow/spec; relevant data snapshot if applicable | *Product Lead:* "What decision are we making today?" "Smallest version that delivers teacher value?" "Guardrails (WhatsApp policy, privacy, safeguarding)?" Scale-up check: "Is this portable and governable across countries (flags/templates/local overlays), or are we creating a one-off?" *Product Manager:* "User story + acceptance criteria?" "Rollout plan + QA plan?" "Ticket split that reduces coupling?" *Builder Developer:* "What's deterministic vs Direct LLM vs agentic—and why?" "Edge cases + failure states (timeouts, no-response, template limits)?" "What needs feature flags/canary?" *ID Lead:* "Learning objective + behavior change?" "What must be authored vs generated safely?" "What should never be generated?" *Data Scientist:* "Success metric + guardrail metric?" "Events required before release?" |
| **aprendIA Testing Working Session (Thu)** | Live QA in sandbox/WhatsApp + triage fixes + release gating | Leave with: (1) bug list w/ severity, (2) fix owners, (3) retest plan, (4) release gate (Go/Hold/Canary) | 75 min | All except Data Scientist: Product Lead, Product Manager, Builder Developer, Instructional Design Lead, Instructional Design Associate / Intern (Data Scientist optional only if validating instrumentation/anomalies) | Build link/instance + test checklist + known issues list ready before call | *Product Lead:* "Does this match intended UX + cognitive load?" "Any safety/trust issues?" Scale-up check: "If we had 10x users tomorrow, what breaks first—and what's our mitigation?" *Product Manager:* "Top 5 test cases + pass/fail?" "What gets ticketed vs fixed now?" "Go/Hold/Canary call?" *Builder Developer:* "What version/flag are we testing?" "Fastest fix path per issue?" "What needs refactor vs hotfix?" *ID Lead:* "Pedagogy/tone correct?" "Any confusing or unsafe outputs?" "Prompt drift issues?" *ID Associate/Intern:* "Log repro steps + screenshots + exact outputs; tag issue type (UX/prompt/content/build/policy)" |
| **Country pulse (monthly)** | Co-design session to proactively create inputs from country teams | | 60 mins | | | |

---

## Slide 83 — Section divider

**The replicas / our projects**

---

## Slide 84 — Use case: Nigeria (Borno - Adamawa - Yobe)

- **Use case objective:** [placeholder: xxxxxxx]
- **Enablers in this context:** Government involvement with country team.
- **Unique features:** [placeholder: xxxxxxx]
- **# of active users / scale projections:** ~240 average active users per week, projecting around ~7000 new active users in Mid Jan (assuming 30% active user trend). Date: Nov 2025. [placeholder: xxxxxxx]
- **Languages:** English, Hausa, French
- **Delivery channel:** WhatsApp
- **Challenges in this context:** Overcrowding, teacher MHPSS, teacher well-being.
- **Current stage:** Scaling into BAY States — Pilot

---

## Slide 85 — Use case: Niger

- **Use case objective:** [placeholder: xxxxxxx]
- **Enablers in this context:** [placeholder: xxxxxx]
- **Unique features:** [placeholder: xxxxxxx]
- **# of active users / scale projections:** Date: Nov 2025. [placeholder: xxxxxxx]
- **Languages:** [placeholder: xxxxxxxxx]
- **Delivery channel:** [placeholder: xxxxxxxxx]
- **Challenges in this context:** [placeholder: xxxxxx]
- **Current stage:** [placeholder: xxxxxxx]

---

## Slide 86 — Use case: Ecuador

- **Use case objective:** teachers who are supporting students with lower literacy levels, as well as for students and parents in rural and displaced communities with limited educational backgrounds.
- **Enablers in this context:** [placeholder: xxxxxx]
- **Unique features:** National Curriculum Standard Integration
- **# of active users / scale projections:** Date: Nov 2025. [placeholder: xxxxxxx]
- **Languages:** [placeholder: xxxxxxxxx]
- **Delivery channel:** [placeholder: xxxxxxxxx]
- **Challenges in this context:** *(blank)*
- **Current stage:** [placeholder: xxxxxxx]

---

## Slide 87 — Use case: Alma

- **Use case objective:** [placeholder: xxxxxxx]
- **Enablers in this context:** [placeholder: xxxxxx]
- **Unique features:** [placeholder: xxxxxxx]
- **# of active users / scale projections:** Date: Nov 2025. [placeholder: xxxxxxx]
- **Languages:** English, Swahili
- **Delivery channel:** [placeholder: xxxxxxxxx]
- **Challenges in this context:** [placeholder: xxxxxx]
- **Current stage:** [placeholder: xxxxxxx]
- **Why it's Alma of aprendIA pipeline?** [placeholder: xxxxxxx, xxxxxxxx]

---

## Slide 88 — Section divider

**Roadmap 2025-2026**

---

## Slide 89 — Purpose of the product roadmap

To guide the chatbot's journey from initial prototyping to global scalability, ensuring it evolves based on feedback, research, and a clear accountability mechanism. This mechanism evaluates the roadmap adherence to goals and identifies areas requiring improvement.

To bridge global strategy and local execution, aligning stakeholders around a shared vision while embedding accountability processes to assess the feasibility and effectiveness of context-specific adaptations. This ensures the roadmap remains grounded in measurable outcomes.

To prioritize product-focused goals by embedding an accountability mechanism. The roadmap ensures the chatbot remains accessible, impactful, and adaptable for educators in crisis-affected areas. Progress toward these goals is tracked, evaluated, and iteratively refined to address challenges and pivot strategies when necessary.

**What the product roadmap IS:**
- **A Strategic Plan:** Provides a clear framework for development, testing, scaling, and deployment while including an accountability mechanism to track progress against objectives and milestones.
- **A Tool for Alignment:** Aligns stakeholders around shared goals and integrates feedback loops to hold all parties accountable, ensuring actions remain focused and achievable.
- **Accountability Mechanism:** The roadmap includes clear accountability processes, such as measurable indicators, progress reviews, and feedback loops, to assess its effectiveness. These mechanisms ensure transparency and help identify areas where pivots are needed if goals are not met or challenges arise.
- **A Living Document:** Iterative and dynamic, evolving based on testing, deployments, research findings, and an accountability mechanism to measure effectiveness and signal when changes are needed.

---

## Slide 90 — The two streams (one product)

**Chatbot (Product):** The aprendIA bot and everything that makes it dependable: platform/Builder, UX, content, data, safety, inclusion, multimedia.

**Design Services (in-house):** co-design bots (based on our know-how) on our guardrails/flags/analytics (T1/T2/T3). An internal studio that helps country/program teams ship on our backbone (same Builder, guardrails, flags, analytics). Not an agency.

**Chatbot side:**
- Platform: fallbacks, red-flags, release trains, performance SLOs
- UX: journey updates, pathway A/B, adaptive support, Lesson Planning
- Content: modular templates (guardrails / course cards / module inputs), Toolkit v2, new modules
- Data: one schema / Dash v2 / outcome proxies → comparative report
- Safety & Inclusion: accessibility/readability checks, teacher panels, privacy policy + drills

**Design Services side:**
- T1 Replica: copy/paste + red-team → fastest way to run what already works
- T2 Contextualize: T1 + needs assessment + language/overlay for your context
- T3 New Content: T2 + new modules authored in our templates and QA'd
- Engagement flow (simple): Intake → Starter Kit → Co-design → Build/Flag → Handover Pack → Evidence Brief
- Guardrails: dependency clause (our backbone), attribution in analytics, shared schema/dashboards, release flags — no forks

---

## Slide 91 — Overall objectives of this roadmap

- Make aprendIA something teachers in every context can rely on weekly
- Ship faster without losing pedagogy or dignity
- Use data, not opinions, to decide what stays or goes
- Keep everything safe, inclusive, and privacy-respecting
- Help country teams co-design on our backbone — no forks

**In product terms:**
- Platform: fallbacks + red-flags + release trains + performance SLOs
- Content: modular authoring (guardrails / course cards / module inputs) as default
- Evidence: single schema / Dash v2 / outcome proxies / comparative & cost inputs
- Decision cadence: quarterly keep / iterate / stop gates tied to KPIs
- Design Services (in-house): dependency-based studio on our guardrails, flags, analytics

---

## Slide 92 — What we aim each quarter and end-state

**Q1 — Foundations**
- Safety & performance (fallbacks, red-flags, SLOs)
- Modular content templates live; first module authored
- Event schema v1 published; accessibility/trauma-aware QA in place

**Q2 — Proof**
- Pathway A/B and modular pilot run; Dash v2 shipped
- Red-flag drill; Lesson Planning v1 canary where feasible

**Q3 — Productize / prepare**
- Toolkit v2 (authoring + QA); adaptive remediation test
- Language coverage where needed; low-data media guide live

**Q4 — Lock & Scale**
- Modular Content SOP; 3 modules shipped via pipeline
- Safety stress-test; comparative & cost inputs for FY27

**End-state (by Q4):**
- Completion +8–10 pts, reflection depth +15–20%, re-entry +10–12%
- Severe misfires <1.5%; red-flag MTTR <30 min in drills
- Authoring time −25%; PM 100% MAU, field leads ≥80% MAU

*Found the complete roadmap workplan here :)*

---

## Slide 93 — Q3 (May–Jun): make the product ready to be trusted

**Quarter goal:** A platform that holds under pressure: hardened safety and fallbacks, a content engine that runs on schedule, a data pipeline that produces decisions not just numbers, and an inclusion framework that's embedded.

Every workstream this quarter serves one test: is aprendIA stable, safe, and measurable enough to run an RCT, and to be handed to a field team without us in the room?

*NOTE: Not everything will be live by end of Q3. What matters is that every item has a status — shipped, in progress, or explicitly deferred.*

---

## Slide 94 — Q3 (May–Jun): make the product ready to be trusted

- **Platform & safety** — Fallbacks, SLOs, and gated releases configured. Red-teaming Phase 1 run. Risk map v1 with owners. Privacy policy for longitudinal data closed.
- **Content engine** — Monthly drops on schedule. New modules in pipeline (Active Learning, Safeguarding, SEL). Replicas updated, Ecuador, Niger (dashboard, 6-week messages).
- **UX & features** — Lesson planning scoped. Personalization v1 shipped. Quizzes sequenced. Image integration started. aprendIA character defined, engagement before execution.
- **Data & measurement** — Event schema live. Dashboards v1–v2 with PM and field views. Dropout and completion tracking. Country pulse with a clear flow from field to product.

---

## Slide 95 — How do you feel about this? Looks feasible? Realistic?

Q3 is a moment to slow down intentionally. We've been moving fast.

This quarter we want to finish well, not just ship fast, and protect the team's capacity to do that.

---

## Slide 96 — What each function now needs to clarify

**For Content**
- By Q4, what should be materially different about our content system, not just our content volume?
- What does the roadmap imply we are locking for FY27 in content architecture and global/local logic?
- What are the key dependencies between content maturity, UX evolution, and builder capability?

**For Data**
- What strategic decisions should the dashboard, learning agenda, and distilled outputs help us make by Q4?
- What evidence is this roadmap expecting from the data stream by year-end?
- Which data items are foundational for FY26, and which are really FY27-enabling work?

**Product / Engineering**
- Clarify the product maturation path:
  - what "dependable product" means by end of FY26
  - what builder, UX, personalization, and inclusion rounds are expected to produce by Q4
  - what reliability, privacy, and risk work must be considered foundational vs iterative
  - what must be true for FY27 to start from a stronger platform baseline

**Design Services**
- Clarify the end-state of the service model:
  - what the pilots are intended to prove
  - what the model is expected to standardize by year-end
  - how the service remains dependent on the product backbone rather than fragmenting it
  - what decisions Q4 should enable about FY27 services strategy

**For the whole team**
- What is this roadmap trying to lock by Q4, and what is it intentionally leaving open for FY27?
- Which streams are mature enough to scale, and which are still in definition mode?
- What needs to be clarified now so this roadmap remains strategic, but also decision-useful?

---

## Slide 97 — What this review should produce

**A stronger roadmap, not a more detailed one.** After this review, we should have:
- clearer interpretation of the roadmap's major streams
- clearer year-end intent for each stream
- clearer dependencies across content, data, product, and Design Services
- clearer understanding of what FY26 is meant to lock vs what it is seeding for FY27

---

## Slide 98 — Section divider

**Experiments / iterations**

---

## Slide 99 — Assumptions and research questions from a product perspective (part 1)

| Topic | Assumption | Rationale | Possible metric |
|---|---|---|---|
| **1. Pathway introduction onboarding: Dual-Presence Primer with Pictograms** | A brief, text-free, pictogram-driven onboarding screen between M0.2 and M1.0 that visually presents both primary pathways — using abstract icons for "Develop new skills" and "Use Your Toolbox" — will reduce first-interaction friction and guide teachers into the correct flow without confusion. | Measuring speed and successful first actions captures clarity without relying on back-taps, ensuring the onboarding helps users move forward confidently. Leveraging a global, text-free pictogram library at the onboarding juncture ensures immediate comprehension in all languages and aligns with our scalable imagery strategy, reducing cognitive load and rapidly signalling pathway options. | Time to first engagement: Median seconds from onboarding screen to first tap (lower indicates clarity). Pathway dwell time: Time spent on onboarding before selection (shorter suggests clear understanding). First-action completion rate: % of users who complete the first step of their chosen pathway within 2 minutes of selection. |
| **2. Diversified course formats: Adaptive Format Rotation** | Embedding four micro-journey formats (Empathy Arc, DIY Kit, Explain & Exchange, Steady Path) in rotation, without explicit choice, will sustain teacher interest, leading to measurable uplifts in session duration and return rates compared to the current static format. | Diverse presentation styles reduce habituation and boredom, leveraging novelty to keep teachers engaged across modules. | Track baseline session duration and 7-day return rate; target a clear relative improvement over baseline. |
| **3. Quick replies: "My Toolbox" Pathway** | Introducing a persistent "My Toolbox" quick-reply panel post-pathway selection — surfacing saved prompts, templates, and past artifacts — will boost tool usage and session engagement compared to the current chat flow. | Curated suggestions reduce choice paralysis and reinforce ownership of user-generated artifacts. | Establish baseline for Toolbox usage and reuse; aim for a significant relative increase. |
| **4. Imagery strategy: Universal vs. Localized Graphics** | A lightweight, universal pictogram library (text-free, abstract icons) will deliver comparable improvements in choice accuracy and module completion as culturally localized sketches — while enabling a single global asset pipeline. | Validating that abstract, low-bandwidth icons can replace heavy, localized art ensures media scales globally without losing effectiveness. | Measure relative change in first-tap accuracy and mid-module completion compared to text-only baseline. |

---

## Slide 100 — Assumptions and research questions from a product perspective (part 2)

| Topic | Assumption | Rationale | Possible metric |
|---|---|---|---|
| **5. Imagery placement: Cognitive Support within Chat** | Embedding images at three critical chat junctures — 1) concept visualization during explanations, 2) scenario modelling alongside examples, and 3) outcome previews in reflections — will increase comprehension, task completion, and reflection actions compared to text-only messages. | Strategic image placement creates concrete mental models and cognitive anchors, crucial for low-literacy learners in a messaging interface. | Record baseline quiz scores, task completion rates, and reflection actions; compare improvements when images are included. |
| **6. Dynamic AI scaffolding: Just-in-Time Support** | When a teacher pauses for more than 60 seconds in a chat, auto-triggering a contextual AI scaffold suggestion ("Try this prompt…") will reduce chat abandonment and increase chat-turn depth compared to sessions without scaffolding. | Timely AI-driven prompts sustain conversational momentum, lower cognitive barriers, and blend UX design with generative AI support. | Abandonment rate: % of sessions that end without further input after idle periods. Chat-turn depth: avg. number of messages exchanged per session. Scaffold engagement rate: % of teachers who tap the suggested prompt. |
| **7. Network-failure recovery: Prompted Retry** | Prompting teachers with an explicit retry button ("Message failed to send – tap to retry") within 3 seconds of a send error will recover more sessions and reduce frustration compared to silent failures. | Clear feedback on network issues prevents retyping and confusion, crucial in unstable connectivity. | Recovery rate: % of failed messages successfully resent. Session continuation: % of sessions resumed after failure. |
| **8. Next-best tip personalization: Contextual Teaching Suggestions** | After every 3 modules completed, offering a specific, context-relevant teaching tip based on the teacher's context assessment and their recent activity ("Based on your progress, try introducing peer feedback via group posters") will boost tip adoption and subsequent engagement compared to generic module recommendations. | Tactical, bite-sized teaching tips align with linear progression constraints while reducing decision fatigue and driving practical application. | % of suggested tips considered helpful. |
| **9. Analytics readiness: Instrumentation Baseline** | Embedding analytics instrumentation for all UX interactions before testing will shorten feedback loops and improve decision speed compared to ad-hoc data collection. | Robust telemetry is foundational for validating hypotheses and iterating effectively at scale. | % of critical events tracked. |

---

## Slide 101 — Experiment #1 (Oct–Nov 2025): Micro-Learning Input — concept note

**Micro-Learning Input: our content backend architecture — Concept Note**

*Check the full CONCEPT NOTE here.*

**Background**

aprendIA was designed to deliver interactive micro-learning experiences that combine IRC's pedagogy with generative AI in crisis and conflict-affected settings. Until now, content preparation has often blended pedagogy, flow rules, and localized examples in one place. This makes reuse difficult, complicates QA, and creates rigidity when we need flexibility across contexts and pathways (linear, empathy arc, DIY kit, explain & exchange).

After recent team discussions, we are pivoting toward a more modular approach: separating global pedagogy, system guardrails, and localized adaptations into distinct templates that can be combined dynamically in the builder. This shift builds on Mackenzie's earlier draft, Bianca's delivery rules, and our collective insights from the last workshop.

---

## Slide 102 — Experiment #1 (Oct–Nov 2025): purpose

**Purpose:** To test a modular three-template input system for aprendIA that:

To design a scalable, modular content and delivery system for aprendIA that guarantees:
- Pedagogical rigor (anchored in IRC expertise).
- AI performance (dense RAG inputs, scoped LLM outputs).
- UX consistency (predictable yet flexible pathways).
- Localization capacity (easy adaptation without rework).

---

## Slide 103 — Experiment #1: backend proposed structure (diagram)

A two-panel architecture diagram. **Left panel** (dark surround, labelled "Signpost AI Builder — APIs, LLM, RAG, Analytics, CMS"): three stacked input templates feeding into the builder:
1. **System Prompt + Global Guardrails** (standard skeleton) — one document, applied across all courses. Defines tone, pedagogy, technical constraints, storyboards, unlock rules, routing thresholds, and meta-prompt scaffolds.
2. **Cultural Localization** (contextual adaptation) — authored per module per country. Injects language, metaphors, routines, curriculum tie-ins, and local media. Cannot alter pedagogy, anchor count, or unlock logic.
3. **Education Localization** — "I think this is pedagogy-specific / education system-related." *(Author note in source.)*

These feed into the **RAG KNOWLEDGE BASE (customizable)** which holds two blocks:
- **Course Instruction** (Index Card per Course/Topic) — Lightweight spec that lists modules, order, pathways supported, and completion criteria.
- **Content Input** (Module-Level Atomic Blocks) — Authored per module, using the aprendIA template. Includes anchors (concepts/practices), 100–150 word explanations, examples, reflection prompts, quiz items, teacher voices, DIY activities, and metadata.

**Right panel:** the same three-pathway aprendIA UX tree (Learn a skill / Solve a challenge / Classroom toolkit) as on slide 21 — pathway selection feeding into microlearning flow (L0–L5 progression, Reflection, Quiz, End of course badge, Deep dives per lesson), Quick reply branch, and Classroom toolkit branch (Lesson planning, Energizers, Wellbeing moments, Save to Toolkit, Remind Me Tomorrow, Get a PDF with your response).

---

## Slide 104 — Experiment #1: backend structure (expanded)

An expanded version of the slide 103 diagram, adding more boxes around the builder. The full inventory of elements:

**Micro-learning pathways** (above builder):
- Steady Path (linear scaffold)
- Empathy Arc (story-driven)
- DIY Classroom Kit (artifact building)
- Explain & Exchange (teach-back & peer validation)

**Inputs into the builder:**
- **Course Instruction** (Index Card per Course/Topic) — Lightweight spec that lists modules, order, pathways supported, and completion criteria.
- **Global Instruction & Guardrails** (Standard Skeleton) — One document, applied across all courses. Defines tone, pedagogy, technical constraints, storyboards, unlock rules, routing thresholds, and meta-prompt scaffolds.
- **Localization Overlay** (Contextual Adaptation) — Authored per module per country. Injects language, metaphors, routines, curriculum tie-ins, and local media. Cannot alter pedagogy, anchor count, or unlock logic.
- **Content Input** (Module-Level Atomic Blocks) — Authored per module, using the aprendIA template. Includes anchors (concepts/practices), 100–150 word explanations, examples, reflection prompts, quiz items, teacher voices, DIY activities, and metadata.
- **Localization Curriculum and Lesson Planning** — Instructions for consumption, guardrails, and other local parameters + global curatorial process.
- **System localization** [placeholder: xxxxxxxx, xxxxxxx, xxxx].

**Outputs from the builder:**
- **Quick reply / On-Demand Support** — Ask anytime contextual answers powered by RAG + LLM. Lesson and curriculum.
- **Resume / Progress Review** — Pick-up where I left off and course summaries.
- **Reminders and badges** — Time nudges; motivational streaks celebrations.
- **Delivery channel** — WhatsApp or the most used messaging platform in each local context. Low-bandwidth optimized.

---

## Slide 105 — Experiment #1: content taxonomy

Restructured Math course tree showing the proposed three-level architecture:

**(Level 0 / prerequisite) — Exploring Math Domains**

**(Level I) — Math for Every Learner** — key concepts/minimum practices for inclusive/engaging math instruction:
- Anchor 1 (Shifting Mindsets)
- Anchor 2 (Process Skills)
- Anchor 3 (Hands-On Math)
- Anchor 4 (Inclusive Math)

**(Level II) — deep dives:**
- deep dive: Shifting Mindsets (3–4 Anchors)
- deep dive: Process Skills (3–4 Anchors)
- deep dive: Hands-On Math (3–4 Anchors)
- deep dive: Inclusive Math (3–4 Anchors)
- deep dive: Math Assessment (3–4 Anchors)

---

## Slide 106 — Experiment #1: outcomes

**Outcomes summary:** The goal of this experiment is to explore a new architecture that achieves the following goals:
- Pedagogical rigor (anchored in IRC expertise).
- AI performance (dense RAG inputs, scoped LLM outputs).
- UX consistency (predictable yet flexible pathways).
- Localization capacity (easy adaptation without rework).

As a result of switching out the architecture, we have found the following improvements:
- More consistent pedagogical accuracy
- Appropriate length of messages
- Cross-course tone consistency
- AI outputs follow consistent hierarchy based on the system architecture

**The outputs of this experiment:**
- FORMULA
- Concept note Experiment 1: Modular Micro-Learning Injection Sept 2025
- aprendIA System Prompt - Experiment
- Global Instruction & Guardrails; Math experiment
- aprendIA Course Outlines (RAG)
- What we learned?
- Next steps

---

## Slide 107 — Experiment #1: iteration (Feb 2026)

**Micro-Learning Input: our content backend architecture — what are we now? Feb 2026**

Over the last three months, we've been testing a new, modular content backend architecture in the builder to make aprendIA's micro-learning more scalable, reusable, and easier to localize, while also improving AI performance and UX consistency.

The architecture separates (1) global instruction & guardrails, (2) course-specific instructions, and (3) modular content blocks (plus localization overlays), with the intention that the system can dynamically deliver different learning pathways (Steady Path, Empathy Arc, DIY Classroom Kit, Explain & Exchange) based on context and user needs.

What's happening now is that, despite defining pathways in the global guardrails, reinforcing them in course instructions, and tagging content to indicate pathway fit, the LLM is still disproportionately defaulting to the Steady Path. In practice, it's struggling to reliably "route" across pathways and is making repetitive, safe decisions rather than consistently activating the intended pathway variety.

What we're intending to do next is a targeted "acupuncture" debugging exercise (not a full redesign) to identify where the bias toward Steady is being introduced — prompt hierarchy/salience, level of detail, retrieval/metadata mismatch, or an under-specified routing approach.

The goal of today's session is to leave with concrete decisions and actions, most importantly, whether to keep fully dynamic pathway selection or shift to a more guided model (e.g., preset or constrained pathway sequencing per course/module), so the system makes fewer high-variance decisions and pathways are used as designed.

---

## Slide 108 — Experiment #1: why we're defaulting to Steady (Feb 2026)

**Pathway routing is failing because we're using the LLM as the policy engine.**

| What we intended | What's happening |
|---|---|
| 4 pathways (Steady, Empathy, DIY, Explain & Exchange) | Model chooses Steady most of the time |
| Global + Course + Content tags guide decision | Tags exist, but routing remains high-variance |

**Hypotheses:**
- H1: Tags exist, but routing remains high-variance
- H2: Retrieval returns "steady-shaped" chunks
- H3: Router is under-specified / Steady becomes default
- H4: Missing UX capabilities for non-steady pathways

**Decision we must make today:** Do we keep "LLM decides" (dynamic) or move to "ID-led pathway sequencing" (deterministic)?

---

## Slide 109 — Current prompt hierarchy

**Global Guardrails should contain:**
- Non-negotiables: tone, safety, channel constraints, generic definitions of each pathway (short), and the routing contract (not prose).

**Course Instruction should contain:**
- Module order + unlock rules
- Pathway policy: preset sequence OR allowed set
- Completion criteria

**Content Blocks / RAG should contain:**
- The atomic pedagogy
- Pathway-fit metadata (so retrieval aligns with routing)

---

## Slide 110 — Experiment #1: decision + next actions (Feb 2026)

**Routing Strategy Decision + Implementation Plan**

**A. Choose one routing strategy**
- Option A: Preset per module (recommended)
- Option B: Allowed set per module
- Option C: Fully dynamic (isn't working)

**B. Routing Contract (what goes where)**
- Global Guardrails: pathway definitions (short) + routing contract — *is this the way it currently is?*
- Course Instruction: pathway sequence / allowed set — *is this the way it currently is?*
- Content Blocks: `delivery_fit` + `interaction_type` metadata — *is this the way it currently is?*

**C. Tickets (owner + DoD)**
- Router: implement A/B + schema output
- Prompt assembly spec: hierarchy rules + reason_codes
- Instrumentation: log chosen vs expected + build 50-case eval set

**Recommendation as Product Lead:** Stop trying to "convince the LLM" with more prose. It will feel satisfying but won't be stable. Move pathway selection upstream (Course Instruction) as either preset sequence or constrained allowed set. Use the LLM only to execute within a pathway, not to choose the pathway repeatedly. Make routing testable.

---

## Slide 111 — Experiment #1: outputs of this session and next steps (Feb 2026)

*Section header only.*

---

## Slide 112 — Experiment #2 (Dec 2025 – March 2026): purpose

**Imagery: creating illustrations that could work — almost — everywhere**

*Check the Brief of this experiment here.*

**Purpose:** This experiment tests whether static, universally-designed illustrations can serve as high-leverage UX interventions within the aprendIA flow, enhancing comprehension, behavioural reinforcement, and engagement in low-bandwidth, multilingual, and culturally diverse contexts.

By embedding lightweight visuals into key pedagogical moments (e.g., reflection triggers, micro-choice scaffolds, teach-back cues), we aim to validate a scalable alternative to context-specific media — reducing localization overhead while preserving global relevance and learning impact.

This is a foundational step toward establishing a modular, media-light content system that aligns with aprendIA's goals of equity, adaptability, and behavioural effectiveness at scale.

---

## Slide 113 — Experiment #2: scope of the experiment

We want to test a set of images that includes:
- All the intro messages: Welcome (1), Assessment (1)
- Path selection: Micro-learning (1), Quick responses (1), Activities ideas (1), Lesson planning (1)
- Pathway selection options (3/4)
- 1 course: modules (5-6), reflection milestone (5), quizzes (6), end of the course (1)
- Reminders: Pick up where you left (1), Tips (1)

---

## Slide 114 — Experiment #2: testing hypothesis

| Hypothesis | UX/behavioural principle | Measurement |
|---|---|---|
| **H1:** Illustrations improve comprehension at key "concept" or "example" moments | Dual coding theory + image superiority effect | Reflection accuracy; self-report on clarity |
| **H2:** Visual prompts increase engagement and response rate in reflective steps | Visual anchoring + choice priming | % reply rate; time to response |
| **H3:** Modular images reduce friction and dropout in micro-learning steps | Familiarity bias + friction avoidance | Quiz completion rate; module drop-off |
| **H4:** Teachers perceive visuals as relevant and context-sensitive, even across regions | Narrative transportation + self-relevance | Qual feedback on fit & relatability |
| **H5:** Visuals reduce localization burden while maintaining emotional connection | Minimal viable adaptation + symbolic universality | Asset reuse rate across contexts; qualitative field feedback |

---

## Slide 115 — Experiment #2 (qualitative / key testing dimensions)

**1. Comprehension and Concept Clarity**
- *Prompt:* "What do you understand from this image?"
- *Goal:* Assess whether the image alone communicates the intended teaching strategy or concept.
- *Observe:* Do teachers articulate the target behaviour or strategy? Are misinterpretations due to visual ambiguity or conflicting prior knowledge?

**2. Contextual Relevance and Cultural Resonance**
- *Prompt:* "Does this scene feel like something you'd see in your school?"
- *Goal:* Validate whether visuals reflect real, familiar school environments.
- *Observe:* Are elements like clothing, gestures, or settings culturally appropriate? Does the image elicit recognition or a sense of mismatch?

**3. Self-Projection and Teacher Identity**
- *Prompt:* "Which person do you identify with in this image? Why?"
- *Goal:* Understand if the image facilitates self-reflection or role recognition.
- *Observe:* Do teachers see themselves as active participants in the scene? Are they emotionally engaged or emotionally distant?

**4. Prompt Activation and Response Fluency**
- *Method:* Show image with corresponding bot message and ask for a natural reply.
- *Goal:* Assess if visuals increase response confidence and depth.
- *Observe:* Are responses more fluent and reflective with an image? Do images trigger storytelling or scenario-based thinking?

**5. Emotional Tone and Motivation**
- *Prompt:* "How does this make you feel as a teacher?"
- *Goal:* Gauge affective reactions to image tone, framing, and perceived judgment.
- *Observe:* Does the image invite motivation, reflection, or resistance? Are teachers affirmed, empowered, or confused?

**6. Reusability and Recall**
- *Prompt (at follow-up):* "Do you remember this scene from last week?"
- *Goal:* Measure memorability and potential for long-term visual anchoring.
- *Observe:* Can teachers recall the concept and strategy? Do they reference the image when applying a strategy?

---

## Slide 116 — Experiment #2: content taxonomy

The aprendIA flow, with each step tagged for image placement. Diagram lists:

Intro aprendIA · Assessment · Select pathway · Quick reply · Select courses · Course "x" · L 0 · L 1 · Primary Anchors · Reflection · Quiz · End of course badge · type of answer Tab · Tips · Reminders · Lesson planning · Deep Dives

---

## Slide 117 — Experiment #2: references

*Visual mood board / reference slide; no body text in the source.*

---

## Slide 118 — Experiment #2: outcomes — concept note

*Header only; body deferred.*

---

## Slide 119 — Section divider

**Protocols and operational processes — devs / aprendia**

---

## Slide 120 — aprendIA Communication Matrix

**Core operational and management calls.**

| Call | Series | Owner | People | Scope | Outputs |
|---|---|---|---|---|---|
| **Monday Developer Weekly Stand-up** | Weekly | Jo | Bianca (oversees Signpost coordination), Mac, Shei, Jo, Helen | Jira update and sync. Stand-up and report of all next steps. | Tickets |
| **Tuesday Working Session** | Weekly | Jo | Bianca, Mac, Shei, Jo | Real-time problem solving, testing, and alignment on any active builds, features, and tickets. Removing blockers from any builds, development, or tickets. Clarifying scope, features, next steps. | None |
| **Thursday Design Sessions** | Weekly | Jo | Bianca, Mac, Shei, Jo, Philip | Brainstorming aprendIA product development, next steps, new builds, new features, new hypotheses. Draws from Data <> Delivery outputs for design prioritization. | Opportunity / Decision logged |
| **Data <> Delivery Sync** | Biweekly | Jo | Jo, Philip, Shei (occasional) | Defining and evaluating data insights and delivery priorities. | Briefing note. Distilled Drop. |
| **Roadmap <> Jira** | Monthly update | Jo | Jo, Shei | Update roadmap activity statuses. Transfer key priority activities from Roadmap → Jira. Define next month sprint priorities and tasks. | New issues / tickets in Jira. Updated roadmap. |

---

## Slide 121 — aprendIA Processes Overview (hybrid agile/waterfall) — part 1

A large flowchart laying out four parallel workflows. Each workflow runs left-to-right as a swimlane of activities, meetings, cycles, decision diamonds (GNG = Go-No-Go), endpoints, and triggers, colour-coded by step type.

**Legend** (top-right of slide):
- ROLES: PRODUCT LEAD (PL) · CONTENT DEV LEAD (CDL) · PRODUCT-PROJECT LEAD (PPL) · DATA MEASUREMENT LEAD (DML) · RESEARCH LEAD (RL) · DEVELOPERS (DEVS)
- STEP TYPES: GNG (decision diamond) · MEETING · ACTIVITY · CYCLE · END · TRIGGER · DOR (Definition of Ready)

**A1: NEW Content Development / Build Workflow (Internal Process)** — Reviewed: EK; Approved: EK.
- Trigger: Content Development Lead (CDL) identifies content to add (literacy, numeracy, SEL).
- CDL fills out New Content/Feature Form → PPL adds latest form to tracker queue and flags to PL for review.
- New content scope approved, returned, or denied for build by PL.
- CDL identifies technical expert / regional expert to loop in.
- CDL collects relevant key content on theme in collaboration with topic expert + regional expert.
- CDL Completes New Content DOR: RAG template and metadata complete, one sample flow validated.
- Dev x Content sync on if the Content is Ready to Build.
- Internal Test Cycle led by PPL → GO TO A3. Goal: is the content accurate and relevant?
- Content is assigned for a version for release.

**A2: NEW Feature Build Workflow Draft (Internal Process)** — Reviewed: EK; Approved: EK.
- Trigger: Product Lead (PL) identifies new feature / build.
- Requester fills out New Content/Feature Form → PPL adds latest form to tracker queue and flags to PL for review.
- New feature scope approved, returned, or denied for build by PL.
- PL completes New Feature DOR: (1) user story and interaction map, (2) fallback coverage defined, (3) safe-completion examples reviewed, (4) tone audit done.
- PL, Devs, CDL, and PPL weekly sync on build specs, timing, and QAing process.
- New feature is built by devs, who inform PPL on completion.
- Internal Test Cycle led by PPL → GO TO A3. Goal: is the feature working as intended?
- Features assigned version for release.

**A3: Testing process for new content/feature/location (Cycle stages in A1 and A2)**
- Trigger: Product-Project Liaison (PPL) — Content or feature ready for launch.
- PPL creates testing DOR: Define rubric with relevant CDL or PL (or localization template); identify testers; create Zendesk tag; create eval form based on rubric.
- PPL initiates testing by distributing rubric + eval form to testers.
- Thematic testers identified + CDL + product UX/UI testers by PPL. Generally internal core + local.
- Fix Cycle led by PPL. Zendesk tickets submitted.
- Goal: minimal breakages and removing bugs; edge cases are minimal.
- Workflow ends when Product Lead agrees that the minimum standards have been met. Release to user approved.

**W5: New Location Localization Launch Process**
- Trigger: Portfolio Lead, BD, or Product Lead identify new launch location.
- Opportunity identifier works with CP / Regional to identify interest.
- CP/RTA/Regional also GNG.
- CDL, PL, PPL, CP alignment on project timeline/scope/local compliance.
- Decision (GNG) with portfolio lead, product lead, content lead with PPL.
- CP fills out localization template.
- Dev team, PL, PPL sync on localization scope, any new content, any new features.
- Internal red-teaming cycle led by PPL with CP: Goal — any red-flags with localization?
- Kick off process A3 & W5.2.
- Workflow ends and local instances goes into P5.

---

## Slide 122 — aprendIA Processes Overview — part 2

Continuation of the swimlane chart from slide 121, with five more workflows.

**W6: Testing New Features / Architecture / Innovation**
- Trigger: Content Development TA (CDL) or Product Lead (PL) identify a hypothesis or innovation or has a new feature to test.
- Workflow lead defines testing rubric and methodology (auto-eval, qual, or hybrid), and shares with PPL.
- If quant/auto-eval method required, workflow lead loops in Data & Measurement Lead (DML).
- Sync on testing rubric and align on process.
- Test Cycle led by PPL. Goal: answer the problem statement given by workflow lead.
- Decision (GNG on content) with all-hands.
- PPL initiates review of testing with aprendIA all-hands.
- Decision (GNG) on integration of new feature / innovation with relevant workflow lead, & product lead.
- Workflow ends and handoff to either P1 or P2.

**W5.2: New Location Instance Ops Process**
- CDL, PL, PPL, CP alignment on new instance project timeline/scope/local compliance.
- PPL collects proof of identity + proof of local address from country team and directs it to Signpost acquisition focal.
- Signpost team acquires phone number.
- New local instance number set up for WhatsApp Business API by Signpost.
- New local instance number connected with global backend and routing flows via builder.
- Devs confirm instance. Handoff to A3.

**A7: Long-term Project → Product Maintenance (Monthly Cycle)**
- Local Project Coordinator (LPC) collects monthly on-the-ground update on local aprendIA.
- Dev team consolidated monthly usage snapshot for local instance.
- Project-level sync between PPL, PL, CDL, DML, and LPC. DML presents data and insights + recommendations with LPC contributing.
- PPL triages sync into: (1) Bug tickets to Zendesk. (2) Change requests to content/feature form. (3) Compliance flags to OGC & Devs.
- Core aprendIA team defines decisions: change requests, fixes, or other.
- Decision-presentation to all.
- Handoff to process A9 + set a 2 day SLA from devs / Handoff to process A1 or A2 / PPL directs compliance issue to key stakeholders for next steps.

**A9: Bugs**
- New bug report submitted via report form, which populates feedback sheets.
- PPL submits bug or change request to Zendesk. Loops PL in if necessary.
- Devs confirm ETA and sprint cycle via Zendesk.
- Devs complete fix.
- PPL tests and confirms fix to bug reporter.
- Ticket closed.

**A8: Quarterly Patch Process**
- Final month of the quarter.
- PPL does Zendesk review of upcoming patch version. Consolidation of patch notes (new content + features).
- Dev stand-up with PPL check-in on all features/content set for release.
- Tickets on features/content for release status confirmation for release.
- Testing confirmation on patch additions.
- All patch notes drafted and ready for distribution.
- New patch is released with patch notes.

---

## Slide 123 — Monitoring of dashboards (at an aggregated scale)

A re-presentation of the monthly project maintenance loop (A7), flagged with prefigurative setup notes at the bottom.

**A7: Long-term Project → Product Maintenance (Monthly Cycle)** — same steps as slide 122.

**Prefigurative set-up required:**
- Define dashboard metrics via auto-eval.
- Define operational standards of practice after metrics are defined.
- Define how metrics will translate into actions.

---

## Slide 124 — QA of testing changes before they're implemented

Re-presentation of process A3 (testing process for new content/feature/location) with discussion notes.

**Problems to solve for:**
- We need to isolate whatever we're testing (using different instances).
- We need to have a set of cross-domain (infrastructure, pedagogy, UX/UI) minimum stress tests that determine when something is done QAing.
- We need to be clear about when a new feature/content needs independent testing and when it doesn't.

*Discussion item: version control steps with team.*

---

## Slide 125 — Routine spot-checking from WA and Telerivet

*Section header; body deferred.*

---

## Slide 126 — Typical pre-launch process

| Activities for Launch | Responsible (Who?) | Time |
|---|---|---|
| **Project/Product Stream** | | |
| Pre-launch facilitation and oversight / First Sync between new location & aprendIA core | PM | x |
| Local template filled out by RTA + Project Coordinator, including scaling/reach needs | CP | 1 week |
| Dev team duplicates aprendIA agent to local instance + upload template + sets language | PM/Devs | 1 day |
| Country-level testing and validation of safety. Completion of safety evaluation form | PM/CP | 3 days |
| Confirm content relevance and red-team for edge cases | PM/Devs | 1 day |
| Local bot capacity/infrastructure tested to meet scale needs | Devs | 1 week |
| All safety flags resolved and cleared with 1 week ETA + priority queue | Devs | 1 week |
| **OGC Stream** | | |
| Local CP/RTA coordinates local OGC with aprendIA dev team | CP | 2 days |
| Privacy Policy template shared to relevant local OGC or Compliance team | PM | 1 day |
| Privacy Policy changes/review/approval from local OGC | Local OGC | 1 week |
| Privacy Policy integrated by dev team into local instance | PM/Devs | 1 day |
| **M&E Stream** | | |
| Project Coordinator and Data Lead align on M&E needs | CP/RTA/PM | 1 week |
| Confirm that data dashboard for new instance is operational: specifically on 1) Usage Analytics and 2) Feature Use Patterns | PM/Devs/Data | 2 days |
| Confirm that relevant local metrics are tracked in dashboard | RTA/Data/PM | 2 days |
| **Phone Number Acquisition** | Signpost | |
| Relationship management and compliance with CP | Lead | |
| Ongoing oversight and quality assurance | PM | 1 month total |

---

## Slide 127 — Nigeria 20k: pre-launch priorities

| ID | What? | Steps to completion? | Target ETA |
|---|---|---|---|
| 1 | **The Formula** | Mac/Bianca/Shei to coordinate and synchronize across prompt/architect/pedagogy (Dec 1 – Dec 5). Working Sessions to push Formula to MVP (Dec 8 – Dec 12th). Refinement process for touch-ups (15–19th). | **FINAL: DEC 19th** |
| 2 | **Localization Approval** | Hold until Formula is final. Need country teams to test this preferably between Dec 15–Dec 19. | **FINAL: DEC 19th** |
| 3 | **VTT-TTV** | Bianca to check with Brian on the feasibility of this feature (12/8 updated). | **FINAL: Jan 2** |
| 4 | **Teacher-Wellbeing Content Addition** | Blocked by Formula. After formula, outputs to be evaluated via a red-team cycle: Mackenzie approves pedagogical relevance across course (0/1). Shei approves technical minimum standards (0/1). | **FINAL: Jan 2** |
| 5 | **20,000 volume expectations (Sync Dec 8)** | Expecting up to 160k messages a day if we maintain a 1/3rd retention/active user rate. Let's try to DDOS ourselves with messages and figure out the limit. What's this cost in tokens? Can we actually ask Philip to help us calculate this? | **FINAL: Jan 2** |
| 6 | **New Art** | Get the SoW signed and execute according to SoW delivery schedule and timeline. How does new art get linked to specific strategies in this new architecture. | **FINAL: ASAP** |
| 7 | **Auto-eval metrics** | Jo to refine the framework one more time (by 12/5). Metric creation preferably (12/15-12/19). | **FINAL: Jan 2** |

---

## Slide 128 — Section divider

**aprendIA tech stack**

---

## Slide 129 — UX delivery patterns: pathways aligned to cognitive engagement

| Template name | Description | Core experience | Key hook | Best for |
|---|---|---|---|---|
| **Empathy Arc** | A short guided story that mirrors a real classroom moment. You respond to prompts, make a choice, and end with one clear action you're ready to try. *Objective: help teachers care, see themselves in it, and say yes to a new practice.* | 6-step mini-story | Emotional resonance | Surface beliefs & prime buy-in. Narrative decision loop with reflective scaffolding. |
| **DIY Classroom Kit** | A step-by-step builder that helps you create a usable classroom resource (routine, activity, checklist, lesson outline). You finish with a ready-to-use tool. *Objective: turn ideas into something teachers can use tomorrow, increasing ownership and follow-through.* | Stepwise artifact build | Sense of creation | Hands-on teachers, tool portfolios. Creation-based progression + reward system. |
| **Explain & Exchange** | You explain the idea in your own words (briefly), then receive feedback/validation (peer or guided checks) to strengthen understanding. You leave with a clearer, corrected version of your thinking. *Objective: deepen mastery by making teachers retrieve, articulate, and refine their understanding.* | Teach-back + peer feedback | Social validation | Deep mastery, cohort accountability |
| **Steady Path** *(this is the one we are using now)* | A predictable, linear flow: learn one small idea, answer a quick check, and take a small next step — then repeat. *Objective: deliver reliable progress with minimal effort and maximum clarity.* | Classic linear scaffold | Predictability | Quick roll-out, broad audiences. Predictable flow for routine habit-building. |

*Micro-interactions include tip bars, badges, reflection prompts, and recovery nudges. Every UX component triggers event logs used to model engagement pathways.*

---

## Slide 130 — Why multiple pathways (pathways aligned to cognitive engagement)

*This is just an estimate.*

- **Teacher diversity** — Novices vs. veterans vs. "DIY" enthusiasts
- **Behavioural hooks** — Narrative suspense · Hands-on creation · Teach-back + social proof · Predictable routine
- **Tech fit** — All run on WhatsApp. Text-only or ASCII graphics. No heavy media.

---

## Slide 131 — Steady pathway: our current micro-learning pathway

**One rigid 6-step flow for every course:**

1. Concept
2. Strategy
3. Reflection
4. Summary
5. Quiz
6. Unlock next module

It works — but it's starting to feel… predictable. *(set a goal or a reminder)*

---

## Slide 132 — Empathy arc

Surface teachers' existing beliefs via a 6-step narrative, then convert emotional resonance into measurable commitment.

**Flow:**
1. Bot sends a two-line story introduction
2. Teacher selects option A / B / C in a poll
3. Teacher types a short scenario response
4. Bot returns a personalized "what happens next" outcome
5. Bot sends a mini-quiz question
6. Correct quiz answer unlocks Module 2

**Key behavioural levers:**
- Narrative Transportation: Story immersion grabs attention.
- Curiosity Drive: Variable follow-up rewards exploration.
- Commitment via Writing: Free-text response cements ownership.

**Creation requirements:**
- Story scripts: 6 cliffhanger + outcome pairs, each with two branches. (We can generate this and validate with our Instructional Designer Mack :))
- Poll definitions: A/B/C labels and mappings.
- RAG dataset: Indexed "best practices" snippets for personalized outcomes.
- LLM prompts: Template-engineered prompts for outcome generation.
- Quiz bank: Single-question quiz per module with correct answer flags.

**Observable metrics:**
- Poll completion rate (%)
- Scenario reply rate (%)
- Average reply time (hrs)
- Quiz pass rate (%)

---

## Slide 133 — DIY pathway

Incrementally build a classroom artifact in 6 micro-steps, driving ≥70% artifact completion and embedding each strategy into practice.

**Flow:**
1. Bot shows "Toolkit progress: n/6."
2. Teacher drafts text (e.g., list three rules)
3. Bot offers three numbered refinement options
4. Teacher taps one option
5. Bot sends an ASCII badge "Tool added."
6. Next module unlocks

**Key behavioural levers:**
- Endowment Effect: Building increases perceived value.
- Progress Principle: Visible count drives momentum.
- Self-Efficacy: Micro-wins boost confidence.

**Creation requirements:**
- Artifact templates: Plain-text outlines for each tool (e.g., "3 class rules," "greeting ritual").
- Refinement options: Three variations per tool element, pre-written or LLM-generated.
- ASCII badge graphics.
- Data store: Persist each teacher's artifact text for later retrieval.

**Observable metrics:**
- Draft submission rate (%)
- Refinement tap rate (%)
- Badge unlock rate (%)

---

## Slide 134 — Explain & Exchange

Deepen mastery by teaching back, checking understanding, and planning action.

**Articulate with Guidance**
"Today's strategy: Offer two clear choices to guide engagement. In one sentence (≤20 words), using two of [choice, engagement, student, clarity], explain how it boosts participation."

**Automated Checklist**
Bot scans for required terms and prompts: "You used choice ✓ and clarity ✓ but missed student — add it? (Yes/No)."

**Knowledge Check**
Once checklist satisfied or skipped, Bot asks a short question to assess understanding, e.g.: "True or False: Offering two choices makes tasks clearer for students."

**Immediate Feedback**
Bot evaluates the answer and provides an explanation: "Correct! By clarifying options, students know exactly what to do." OR "Not quite. Clarity comes from explicit choices — let's review…" (reposts the one-line strategy).

**Community Example (Opt-In)**
Bot: "See a community-inspired phrasing? (Yes/No)." If Yes: Bot shares a best-practice sentence and "Adopt" / "Edit" quick-replies.

**Plan & Unlock**
Bot: "How will you apply this in your next lesson? (when/where/with whom)." Teacher replies → Bot: "Plan saved. Reply NEXT to unlock Module 2."

**Key behavioural levers:**
- Teaching to Learn: Articulation + micro-check reinforces encoding.
- Immediate Feedback: Corrective explanation closes learning gaps.
- Implementation Intent: Planning question boosts real-world application.

**Creation requirements:**
- One-line strategy + benefit per module
- 4–5 key terms list
- 1 micro-check question + feedback
- 1–2 community-example phrasings
- Prompt templates with term-check logic
- Branching for checklist, micro-check, example opt-in, and "NEXT" unlock

**Observable metrics:**
- Teach-Back Rate: % submissions
- Checklist Success: % meeting key-term requirement
- Concept Mastery: % correct on micro-check
- Example Opt-In / Adoption: % viewing and adopting examples
- Plan Submission: % implementation-intent replies
- Module Completion: % "NEXT" taps before proceeding
- Timing: Average response latency per step

---

## Slide 135 — Section divider

**UX / Behavioural design**

---

## Slide 136 — *(blank slide)*

*No content rendered in the source.*

---

## Slide 137 — The roadmap details

*Enter the doc here :)*

---

## Slide 138 — Section divider

**Research: product / UX / behavioural approach**

---

## Slide 139 — What we are asking from a product standpoint?

aprendIA is a crisis-ready teacher assistant designed for low bandwidth, interruptions, and high cognitive load, so "engagement" only matters insofar as it produces reliable weekly use and real classroom follow-through.

From a **product** standpoint, research exists to validate the core value loop (choose the right path / get a small win fast / re-enter after disruption / apply a strategy in practice) while ensuring the system remains safe, scalable, and cost-responsible.

From a **UX** standpoint, we test whether flows minimize cognitive effort, recover gracefully from connectivity failures, and make the next step obvious across languages, literacy levels, and devices.

From a **behavioural** standpoint, we validate the mechanisms that drive sustained use in crisis contexts — friction reduction, predictable cues, progress visibility, earned reinforcement (badges/tips), and social reinforcement via human touchpoints — so decisions to keep/iterate/stop features are based on evidence, not opinions.

---

## Slide 140 — Core hypotheses

| # | Product bet (hypothesis) | Behavioural / UX mechanism | Primary success metric (decision metric) | Supporting metrics (diagnostic) | Guardrails (must not worsen) |
|---|---|---|---|---|---|
| 1 | Pictogram pathway primer reduces choice friction and improves "right-first-path" selection | Reduce cognitive load; faster recognition; fewer wrong turns | TTFMA ↓ (time to first meaningful action) + First small win ≤2–5 min ↑ | Pathway dwell time; backtrack/switch rate; first-session step completion | Opt-outs; confusion signals ("help", repeated taps); latency spikes |
| 2 | Re-entry is a feature: resume-from-last-safe-step + reminders increase return after gaps | Lower restart friction; timely cueing; normalization of return | 7/14-day re-entry ↑ + resume success ↑ | Reminder click→action; "stop reminders" rate; return-to-next-step after pause | Complaint/opt-out rate; reminder fatigue; token/cost spikes |
| 3 | Diversified pathways work when matched to content-fit + user behaviour (not random novelty) | Novelty without overload; format-fit for different user types | Module completion ↑ (segmented by persona) | Drop-off-by-step; response latency by step type; format-switch rate | Early abandonment; mismatch for Occasional Users; confusion signals |
| 4 | "My Toolbox" drives practice via saved/reused artifacts | Endowment effect; ownership; progress principle | Tool reuse within 14 days ↑ | Save rate; reopen rate; share/forward rate | Users getting "stuck" in tools vs learning; drop in WRR |
| 5 | Just-in-time scaffolding after idle reduces abandonment | Timely nudge; reduce effort barrier; keep momentum | Abandonment after idle ↓ | Scaffold engagement; next-step completion; time-to-response | Intrusiveness/negative feedback; extra latency; cost increase |
| 6 | Lean visuals at key moments improve comprehension (concept/example/reflection) | Dual-coding; anchoring; recall cues | Quiz mastery ↑ and/or reflection action rate ↑ | Reflection depth score; time-to-complete; recall prompts | "Visual trust repair" incidents; media delivery failures; bandwidth complaints |
| 7 | Explicit retry UX recovers sessions in unstable connectivity | Clear error recovery; reduce frustration; preserve flow | Message retry success ↑ + post-failure continuation ↑ | Failure rate by carrier/time; retries per session | Rage-quit signals; repeated failures; latency |
| 8 | Bounded AI + fallbacks reduce severe misfires while preserving usefulness | Trust protection; safe completion; graceful degradation | Severe misfires < threshold | Fallback rate + reason codes; resolution rate; helpfulness rating | Over-fallbacking (can't answer); MTTR worsens; user trust dips |

---

*End of deck.*
