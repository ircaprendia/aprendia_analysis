# aprendIA questions repository — column spec for the Confluence Database build

Companion to `aprendia_questions_repository_v2.csv` (85 rows). Everything below is what to set up
in the Confluence UI before importing, plus the four places where the source brief and the actual
data disagree and I made a call.

**Database name:** aprendIA Questions Repository (TEST)

---

## Columns, in order

| # | Column | Type | Notes |
|---|---|---|---|
| 1 | UID | Text | Permanent identifier. Set as the database's title/primary column if the importer offers the choice. Format is `A-001` / `Q-053`, three digits, with one deliberate exception: `A-045/046/047`. |
| 2 | Question | Text | One line each. Longest is 78 characters. |
| 3 | Theme | Select — single | Ten values, listed below. Create them before import so the importer matches rather than inventing new options. |
| 4 | Status | Select — single | Four values: Known, Open, Partial, Later. |
| 5 | Needs Team | Checkbox | True on 5 rows: Q-003, Q-053, Q-055, Q-056, Q-061. |
| 6 | Live Now | Checkbox | True on 4 rows: Q-051, Q-053, Q-056, Q-060. |
| 7 | Method | Select — multi | Seven values, listed below. Cells are comma-separated. |
| 8 | Summary | Text — long | The "what we know" or "what we're asking" line. Longest is 254 characters. |
| 9 | Source | Text | Populated on Known rows only (15 of 85). |
| 10 | Last Verified | Date | ISO `YYYY-MM-DD`. Populated on all 15 Known rows, blank on the other 70. One of the 15 (A-006) carries a deliberate placeholder — see below. |

### Theme — the ten select values

Create these verbatim. Two contain commas, which is fine for a single-select but is the one thing
worth eyeballing after import (see risks).

```
Engagement and retention
What teachers are doing in the bot
Onboarding and orientation
Content and pedagogy
Prediction and early intervention
Product quality
Cross-context comparisons
The 2026 reframe
Outcomes, equity, safety, value
Method, interpretation, fairness
```

Row counts, for checking the import landed: Engagement and retention 19 · Prediction and early
intervention 12 · Content and pedagogy 10 · The 2026 reframe 10 · Onboarding and orientation 9 ·
What teachers are doing in the bot 7 · Method, interpretation, fairness 7 · Cross-context
comparisons 4 · Outcomes, equity, safety, value 4 · Product quality 3. Total 85.

### Method — the seven select values

```
Data
Classification
Event schema
Ad hoc
Outreach
Research
Product
```

### Status — distribution

Open 47 · Known 15 · Partial 13 · Later 10.

---

## What I changed from the brief's CSV, and why

**1. Method values are now canonical tokens.** The source CSV had 21 distinct Method strings,
joined variously with `+`, `/`, and `, then` — "Data + Outreach", "Ad hoc / Classification",
"Event schema/Classification + Product", "Product, then Data", "Product/pipeline". None of those
would have matched a seven-value multi-select; the importer would have created 21 one-off options
and the "By method" view would have been useless. All 85 rows now resolve to comma-separated
canonical tokens.

Two of those mappings lose a little information, and you may want them back:

- **Q-002** was `Product, then Data` — the sequencing was doing real work (a definitional decision
  has to precede the analysis). It is now `Product, Data`. The ordering survives as position, but
  nothing in the schema enforces it. If that dependency matters, it belongs in Summary or a
  separate Depends-on column rather than smuggled into Method.
- **Q-027** was `Product/pipeline`, now just `Product`. The pipeline detail is already in the
  Summary, which says the Claude-API evaluation pipeline hasn't been started.

I kept the source's ordering within each cell rather than alphabetising, on the reading that the
first-listed method is the primary route — which is how the existing mirror page describes the
convention. That's why Q-054 reads `Event schema, Data` and Q-064 reads `Data, Event schema`;
those are different primaries, not an inconsistency.

**2. Four ASCII double-dashes became em dashes** — in A-004's Question and in the Summaries of
A-007, Q-042, and Q-053. Cosmetic, but they'd have rendered as `--` on a page you intend people to
read.

**3. A-006 now carries a placeholder date of 2025-01-01.** It was the only Known row without a
Last Verified date — its Source is the endline survey, which the brief gives no date for. A blank
would have fallen out of the "Needs re-verification" filter entirely, so the one row nobody could
date would have been the one row that could never be flagged as stale. A deliberately old
placeholder inverts that: the row now fails safe into the view instead of out of it.

Because a fabricated date in a date column is itself the hazard the column exists to prevent, I've
annotated the Source so the placeholder is legible on the row rather than only in this document:
`Endline survey (no verification date on record — placeholder date)`. Strip that parenthetical
once the survey's real fieldwork dates go in.

**4. Theme naming resolved in favour of the CSV.** The landing copy writes "Outcomes, equity,
safety, and value" and "Method, interpretation, and fairness"; the rows drop the serial "and". The
select values follow the rows, and I'll match the landing page to them when I build it.

---

## The "Needs re-verification" view

The brief anticipates that Confluence may not support a rolling "today minus six months" filter.
Assuming it doesn't, the fixed cutoff is **2026-03-31**. That is a month later than a strict
six-month window would give, and deliberately so: the strict cutoff of 2026-02-28 would have left
A-007 two days on the safe side, and A-007 — the Day-1 churn figure benchmarked against Duolingo —
is precisely the kind of row this mechanism exists to catch. Setting the cutoff at end-March pulls
the whole Memo 01 cohort in one pass.

Eight of the fifteen Known rows fall the wrong side of it:

| UID | Last Verified | Question |
|---|---|---|
| A-006 | 2025-01-01 | What do teachers say they value most about aprendIA? *(placeholder date)* |
| A-002 | 2025-10-27 | How predictable are session gaps by user type? |
| A-003 | 2025-11-20 | How effective are different reminder message types overall? |
| A-004 | 2025-11-20 | Who initiates sessions — users or the bot? |
| A-005 | 2025-12-04 | Do teachers complete modules once they start? |
| A-007 | 2026-03-03 | What is the Day 1 churn rate and how does it compare to benchmarks? |
| A-008 | 2026-03-03 | What predicts whether a teacher returns after Day 1? |
| A-009 | 2026-03-03 | Is retention decline a scale-up phenomenon or programme-wide? |

The seven that pass: A-001 and A-014 (both 2026-08-31, this audit), A-010/A-011/A-012/A-013
(2026-04-13), and A-045/046/047 (2026-05-06).

Note the shape of that split. Over half the "known" base is due a recheck on day one of the new
view, and the two rows that aren't are the two this audit just corrected. That is the view working
as intended rather than a problem with it — but it does mean the first pass through
"Needs re-verification" is a real piece of work, not a formality.

---

## Import risks worth a glance afterwards

- **Commas inside select values.** Two Theme values contain commas, and Method cells are
  comma-separated multi-selects. If Confluence's importer splits Theme on commas the way it splits
  Method, you'll end up with stray options called "equity" and "interpretation". Check the Theme
  option list after import; if it's mangled, the fallback is to rename those two themes without
  commas ("Outcomes, equity, safety and value" won't help — it would need to be something like
  "Outcomes and equity") and update the two affected row sets.
- **Booleans.** Needs Team and Live Now are the strings `TRUE`/`FALSE`. Most importers read those
  as checkboxes; if yours doesn't, the counts to check against are 5 and 4.
- **Empty Source and Last Verified on 70 rows** is intentional, not a truncated import.

---

## What happens next

Once the database exists and the import looks right, send me its page ID or URL and I'll build the
TEST landing page around it, with the "Right now" and "By Theme" views embedded where the brief
marks them. Nothing goes near 1336803329, 1337196545, or 1570340868.
