# Pipeline refactor — unify clean and aggregate, isolate classification, add a cache

*Drafted 2026-06-15. Plan of record for the universal-pipeline refactor.*

## CURRENT STATUS (2026-06-16)

**Steps 1–3 DONE and VERIFIED against data. Steps 4–5 (dashboards, run_all, retire old) not started.**

- DONE + VERIFIED:
  - `scripts/01_clean.R`, `scripts/02_aggregate.R` — universal combined versions.
  - Country-aware grain built into `functions/data_aggregation.R`: `create_session_data`
    and `create_contacts_data` add `country` to the group_by / keys when the column is
    present (`across(any_of(...))` + a `has_country` flag), falling back to the old
    `contact_id + session_id` grain when it is absent. The post-hoc country join was removed
    from `02_aggregate.R`. This replaced the deviation noted below and fixes both the fan-out
    and the session-collision bugs.
  - Classification cache: `classify_all_sessions_cached()` + `add_content_hash()` added to
    `functions/session_classification.R` (rule functions untouched). Keyed on
    `country + contact_id + session_id`; content_hash over the six classifier inputs;
    `classifier_version` lever; store `data/session_classification_cache.csv`.
    `03_classify.R` now calls the cached wrapper.
  - VERIFICATION (2026-06-16, in RStudio, all green):
    - Grain: contacts_data 5,996 rows = distinct contact_id×country, no duplicates; Nigeria
      5,625 (was 5,678 fan-out); 51 dual contacts split correctly (51 nigeria / 45 niger /
      6 ecuador); example dual contact 11 niger + 13 nigeria sessions.
    - Cache: first run 43,676 misses, second run 43,676 hits; cached output == direct
      classifier output (byte-equal on sorted cols/rows), both runs.
    - Old-vs-new Nigeria: sessions 43,676 = 43,676; session_type distribution identical
      (all diffs 0); contacts 5,625 = 5,625; all non-churn features 0 mismatches; churn 0
      differences (Nigeria holds the global max timestamp, so the extract date matches).
- DEVIATIONS / things to know:
  - `country` values are lowercase `cohort_name`: `"nigeria"`, `"ecuador"`, `"niger"`.
  - Churn is censored at the GLOBAL max timestamp (one extract date for the whole repo).
    Currently identical to the old per-country result because Nigeria holds the latest
    message; a future pull where another country is later would shift some Nigeria churn
    values by the gap. By design.
  - TRAP for step 4 (cluster): the Nigeria `contacts_data` now carries a constant `country`
    column. kmeans will choke on a zero-variance column — add `"country"` to
    `clustering_exclude_vars` in `nigeria_config.R` when wiring up `04_cluster.R`.
- NEXT ACTION: **Step 4** — renumber dashboards (Ecuador/Niger `04`→`05`, Nigeria `04`→`05`),
  point cluster (`03_cluster.R`→`04_cluster.R`) and dashboards at the `_nigeria` objects /
  the combined files with a country filter. Then **Step 5** — rewrite `run_all.R`, retire old
  per-country `01_clean`/`02_aggregate` to `archive/` (confirm file moves with Philip first).

### OPEN THREAD — cross-country contacts — RESOLVED 2026-06-16

The 51 cross-country contacts (45 niger+nigeria, 6 ecuador+nigeria) are REAL dual users, not
testers or an artefact. Evidence: the three bot phone numbers are distinct (no shared-number
filter overlap), and every one of their 7,093 messages is assigned to exactly one country
(no double-counting). The names read as genuine teachers. The 28-Feb mass first-seen is a
Niger launch cohort, but with sustained activity through June. Decision: model them with the
country-aware grain (one row per contact×country) — no exclusion, no extra test-user purge.

## The goal

Produce one combined dataset for messages, sessions, and contacts — all three countries
in a single object with a `country` column — so cross-country work has one canonical
place to start. Classification stays Nigeria-only and moves into its own step behind a
cache. Clustering stays Nigeria-only and is otherwise untouched.

## Why this shape

Classification is the only genuinely country-specific step. Cleaning and aggregation run
identical functions for all three countries today, so a unified version needs no column
reconciliation — the schemas already match. The single divergence is Nigeria's
`session_type` contact features, and those leave for the new classify step regardless.

`contact_id` is anonymised once over the whole repository in `00_load_raw_data.R`, so it
is globally unique across countries. Binding the three countries never collides keys.

## How country is derived

There is no `country` field in the raw data. Each country is isolated by a phone-number
filter in `clean_messages()` (`data_cleaning.R:41`): `from == phone_num_from | to ==
phone_num_to`, with the numbers set per country in config. Timezone and group logic are
also config-driven. So country is only knowable during cleaning, which means the unified
`01_clean.R` loops over the three configs, cleans each (filtering to that country's
phone), stamps a `country` column, then unions the results. Aggregation then runs once on
the combined table.

## CRITICAL MODEL DECISION (2026-06-15): country is a dimension of activity, NOT of the person

Discovered during the first run: a `contact_id` can carry messages across more than one
country (52 such contacts — 45 niger+nigeria, 7 ecuador+nigeria). This is **real and
wanted**: one person may try the Nigeria bot, then switch to Ecuador. We want to track
them as an aprendIA user AND as a Nigeria user AND as an Ecuador user — all three.

So:
- `contact_id` = one person, stable across countries (the anonymisation already gives one
  anon_id per real Telerivet contact — that part is correct).
- `country` is an attribute of messages → sessions → per-country rollup, NOT of the person.
- **Contacts grain = `contact_id × country`** ("user_country"): one row per user-per-country,
  usage honestly apportioned. Whole-person view = roll up over country.
- **Session key = `contact_id + country + session_id`** (matches the cache key).

### Two bugs this fixes (both seen in the first run)

1. Fan-out: joining a contact-level `country` lookup fanned out 52 contacts (many-to-many),
   inflating outputs (Nigeria contacts 5678 vs 5626 real, +52 exactly).
2. Session collision: `01_clean` sequences per country, so a dual user gets `session_id`
   1..N in nigeria AND 1..M in niger, both from 1. Aggregating by `contact_id + session_id`
   (no country) MERGES "nigeria session 1" with "niger session 1", contaminating sessions.

Both vanish once `country` is part of the grouping grain. So `create_session_data` /
`create_contacts_data` must become country-aware (`country` in the `group_by`), replacing
the post-hoc join in the current `02_aggregate.R`.

### Test-user removal — a SEPARATE, real bug to fix alongside

Test/staff users span countries naturally (they test multiple bots), so they polluted the
cross-country set. Removal currently happens ONLY in `00_load_raw_data.R` via a hardcoded
`all_test_users` (15 names); the `test_users` defined in EACH config are DEAD CODE — never
passed to `clean_messages()`, and unusable there anyway since `contact_name` is dropped
first. The config lists are subsets of the hardcoded list, so they add nothing today, but
the hardcoded list is INCOMPLETE — eg "Catherine Alayon Torres" survives and is a tester.
FIX: one canonical test-user list applied in `00_load` (only place contact_name exists),
expanded with spotted survivors, dead config lists deleted. DONE 2026-06-15: 17 names added to `all_test_users` in `00_load_raw_data.R` (takes effect
on next 00 run): Catherine Alayon Torres, Katharine, Gaby, Rena Deitz, Annie Smiley,
Josh Delgadillo, SignpostAI, Diana C. - Caseworker, Briana Orr, LaurenS, Miroslav,
Beth Farmer, Jon Vosper, Megan See, Kim, Patrick Curry, Liz Somes. (Found via the
cross-country + US-number sweep; Emma Kane, Jo, Bianca, Brian, Camilo were already listed.)
STILL TO DO: consolidate to one canonical list + delete dead config `test_users` (refactor);
optionally bake the +1 US-number check into `clean_messages` (already drops one US number,
`data_cleaning.R:44`).

Sequence: (1) clean test users properly; (2) re-run names check; (3) adopt user_country
grain to model the genuine dual users that remain.

## Target architecture

```
00_load        scripts/00_load_raw_data.R     unchanged
01_clean       scripts/01_clean.R             NEW (moved up): per-country loop → combined
02_aggregate   scripts/02_aggregate.R         NEW (moved up): once on combined; no classify
03_classify    scripts/nigeria/03_classify.R  NEW: Nigeria slice, cached; + session_type features
04_cluster     scripts/nigeria/04_cluster.R   renamed from 03_cluster.R; logic unchanged
05_dashboard   scripts/{country}/05_dashboard.R   Ecuador/Niger renamed from 04; all filter country
```

### run_all.R

```r
# Data prep (universal, all countries)
source("scripts/update_repository.R")   # + Box backup
source("scripts/00_load_raw_data.R")
source("scripts/01_clean.R")
source("scripts/02_aggregate.R")

# Ecuador
source("scripts/ecuador/05_dashboard.R")

# Niger
source("scripts/niger/05_dashboard.R")

# Nigeria
source("scripts/nigeria/03_classify.R")
source("scripts/nigeria/04_cluster.R")
source("scripts/nigeria/05_dashboard.R")
```

## File-by-file changes

| Action | File | Detail |
|---|---|---|
| New | `scripts/01_clean.R` | per-country clean loop → `data/clean_message_data.csv` with `country` |
| New | `scripts/02_aggregate.R` | once on combined → `data/session_data.csv`, `_long`, `contacts_data.csv` with `country`; classification block removed |
| New | `scripts/nigeria/03_classify.R` | Nigeria slice, cached; rebuilds `session_type` contact features; writes `data/nigeria/session_data.csv` + `contacts_data.csv` |
| Rename | `scripts/nigeria/03_cluster.R` → `04_cluster.R` | reads the `_nigeria` objects; logic unchanged |
| Rename | `scripts/ecuador/04_dashboard.R` → `05_dashboard.R` | reads combined, `filter(country == "Ecuador")` |
| Rename | `scripts/niger/04_dashboard.R` → `05_dashboard.R` | reads combined, `filter(country == "Niger")` |
| Edit | `scripts/nigeria/04_dashboard.R` → `05_dashboard.R` | already 04; renumber and point at `_nigeria` objects |
| Edit (light) | `functions/data_aggregation.R` | carry `country` through the group_by in `create_session_data` / `create_contacts_data` |
| Retire | `scripts/{nigeria,ecuador,niger}/01_clean.R`, `scripts/nigeria/02_aggregate.R` | to a repo `archive/` folder (git holds history; archive kept for readability) |

## Naming convention (removes the contacts_data ambiguity)

- Plain names are always all-country: `clean_message_data`, `session_data`,
  `session_data_long`, `contacts_data`.
- The `_nigeria` suffix means the classified/clustered Nigeria slice:
  `session_data_nigeria`, `contacts_data_nigeria` — produced by `03_classify`, read by
  `04_cluster`.

On disk, filenames stay put — `data/contacts_data.csv` (master) versus
`data/nigeria/contacts_data.csv` (enriched). The `nigeria/` folder disambiguates the
files; only the in-memory objects needed distinct names.

## The classification cache (drops onto 03_classify)

The rule classifier is a pure function of six per-session inputs (`msgs_per_session`,
`in_msgs_per_session`, `start_direction`, `first_message_text`, `all_messages`,
`first_user_messages`). So it is fully cacheable.

- **Store:** `data/session_classification_cache.csv`, keyed on
  `country + contact_id + session_id`.
- **Columns:** the ten classifier outputs, plus `content_hash` (fingerprint of the six
  inputs), `classifier_version`, `classified_at`.
- **Logic:** a wrapper around the untouched `classify_all_sessions()`. A session is a hit
  only if `content_hash` AND `classifier_version` both match; misses get (re)classified;
  the merged cache is rewritten.
- **Version lever:** bump `classifier_version` to force a full reclassification — the
  mechanism for the eventual LLM cutover into the same column.
- **Country-aware from day one:** classification runs on `country == "Nigeria"` only, but
  the key carries `country` so Ecuador/Niger LLM labels later join the same cache without
  collision or migration.

### Robust to session renumbering

The label is a pure function of the inputs, and the hash covers all of them. An unchanged
old session keeps its hash (hit); a session that grew gets a new hash (miss, reclassified).
No stale input can produce a hit on a label that should have changed.

### Free correctness test

While labels are deterministic, a cached run must equal a full recompute byte-for-byte.
Assert this once, before the LLM enters. The check is impossible after labels go
non-deterministic, which is the argument for building the cache now.

## Build order

1. **[DONE — written, pending verification]** Combine + standardise: `01_clean.R` and
   `02_aggregate.R` written. `country` joined post-aggregation (no `data_aggregation.R`
   edit — see deviation above). Still to do: run against data, confirm combined outputs.
2. **[DONE — written, pending verification]** `scripts/nigeria/03_classify.R` written;
   carries the contact-feature join from old `nigeria/02_aggregate.R:46-68`. Calls
   `classify_all_sessions` directly (no cache yet).
3. **[NEXT]** Drop the cache onto `03_classify`; run the cached-equals-full assertion.
4. Renumber dashboards; repoint cluster and dashboards at the `_nigeria` objects.
5. Rewrite `run_all.R`; retire the old scripts to `archive/`.

## Open items

- Hashing function: `rlang::hash()` (no new dependency, tidyverse already loads rlang) vs
  `digest::digest()`. Leaning `rlang::hash()`.
- Whether to suffix the Nigeria on-disk filenames too (`contacts_data_nigeria.csv`) for
  grep-ability, or leave the folder to disambiguate. Current plan: leave them.

## Out of scope (deliberately)

- Clustering logic — unchanged; only its input object and script number change.
- Cross-country clustering — not now; clustering stays Nigeria-only.
- The LLM classifier — the cache is built to receive it, but the rebuild is its own track.
