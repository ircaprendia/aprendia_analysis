# Builds the two long-format onboarding_schema tables from the raw per-agent
# result CSVs in production/results/. Regenerated fresh each run, not
# incrementally appended -- the raw per-agent CSVs are the permanent source
# of truth, kept forever, and at this scale a full rebuild is instant.
#
# Two tables, not one, because two different grains coexist in the raw data:
# - onboarding_attempts: one row per (contact_id, episode_number, source,
#   agent_group) -- "what happened when we checked this contact." Covers
#   both known-episode completeness and zero-match never-onboarded summaries.
# - onboarding_answers: one row per (contact_id, episode_number, field,
#   agent_group) -- the actual question-answer data. Only exists where a
#   field was actually asked, so never-onboarded contacts contribute no rows.
#
# Both tables are full history (every prompt_version ever run), not just the
# current version -- "current" is computed at query time (max prompt_version
# per key), never stored and mutated. Both keep audit-pass rows, tagged
# is_audit_pass, rather than collapsing to one canonical answer.

suppressMessages(library(tidyverse))

production_dir <- "onboarding_schema/production"
results_dir <- file.path(production_dir, "results")

# --- load raw per-agent result files, tagging source ------------------------

# pattern allows an optional trailing _YYYY-MM-DD date suffix (batch 2
# onward names files this way to avoid overwriting an earlier batch's
# identically-named group file) -- caught 2026-09-15 when this pattern's
# lack of underscore support silently excluded an entire batch's results
# date suffix now also allows a trailing single letter (eg _2026-09-15b) for
# a same-day second batch under the same prompt version -- caught 2026-09-15
# when the "b"-suffixed batch-3 files didn't match and were silently excluded
known_files <- list.files(results_dir, pattern = "^known_episode_results_K[0-9A-Za-z-]+(_[0-9]{4}-[0-9]{2}-[0-9]{2}[a-z]?)?\\.csv$", full.names = TRUE)
zero_files <- list.files(results_dir, pattern = "^no_start_results_Z[0-9A-Za-z-]+(_[0-9]{4}-[0-9]{2}-[0-9]{2}[a-z]?)?\\.csv$", full.names = TRUE)

# source_file tracks provenance at the batch level -- needed because two
# batches under the same prompt_version reuse identical agent_group values
# (K1, Z1, etc.), so agent_group alone can't distinguish "which run" a row
# came from once a version has more than one batch. basename, not full path.
known_raw <- map_dfr(known_files, ~ read_csv(.x, show_col_types = FALSE, col_types = cols(.default = "c")) %>%
                        mutate(source_file = basename(.x))) %>%
  mutate(source = "known_episode")
zero_raw <- map_dfr(zero_files, ~ read_csv(.x, show_col_types = FALSE, col_types = cols(.default = "c")) %>%
                       mutate(source_file = basename(.x))) %>%
  mutate(source = "no_start_found")

# no_start_found rows have no episode_number (they weren't in
# episodes_with_end_v1.csv); assign 1 by convention for the subset where
# genuine onboarding was found, since it's the only episode observed in that
# pass. If the detector later picks this contact up formally, reconciling
# this synthetic episode_number against a real one is a follow-up task, not
# solved here.
zero_raw <- zero_raw %>%
  mutate(episode_number = if_else(genuinely_never_onboarded == "no", "1", NA_character_))

both_raw <- bind_rows(known_raw, zero_raw) %>%
  filter(!is.na(contact_id)) %>%  # drop stray fully-blank rows some raw CSVs contain
  # Prefer the per-row is_audit_pass value agents actually wrote (carried forward
  # from is_audit_double_code in the to-do CSV, per the launch instructions) --
  # fixed 2026-09-17 after discovering this was previously being unconditionally
  # overwritten by an agent_group-name heuristic that only matched the single
  # dedicated "K-audit1" batch-1 group, silently discarding the real flag for
  # every subsequent batch (which mix audit rows into ordinary K/Z-labeled
  # groups). Fall back to the name heuristic only where no raw value exists.
  mutate(is_audit_pass = case_when(
    tolower(is_audit_pass) %in% c("true", "false") ~ tolower(is_audit_pass) == "true",
    TRUE ~ str_detect(agent_group, regex("audit", ignore_case = TRUE))
  ))

# pull extracted_date from the ledgers (raw per-agent CSVs don't carry a date
# themselves).
#
# FIXED 2026-09-22: known_episode_extractions.csv now carries episode_number
# (backfilled from episodes_with_end_v1.csv -- see
# fix_ledger_boundaries_2026-09-21.R's own comments for the full story), so
# the known-episode join can finally be per-episode. Before this fix, the
# join was (contact_id, prompt_version) only -- a contact with two episodes
# under the same prompt_version but extracted on different dates had BOTH
# episodes' rows stamped with whichever date happened to survive `distinct()`
# first, silently wrong for the other episode. Confirmed to affect 4 rows in
# the ledger as it stood that day; the join itself was wrong regardless of
# how many rows it happened to hit.
#
# no_start_found_extractions.csv has no episode dimension by design (one row
# per CONTACT, not per episode) -- that join stays on (contact_id,
# prompt_version), unchanged.
ledger_known <- read_csv(file.path(production_dir, "known_episode_extractions.csv"), show_col_types = FALSE,
                          col_types = cols(.default = "c")) %>%
  distinct(contact_id, episode_number, prompt_version, extracted_date)
ledger_zero <- read_csv(file.path(production_dir, "no_start_found_extractions.csv"), show_col_types = FALSE,
                         col_types = cols(.default = "c")) %>%
  distinct(contact_id, prompt_version, extracted_date)

# REWRITTEN 2026-10-13: extracted_date is resolved from the ledgers, with
# prompt_version as a tie-breaker and not as a join key. Two earlier versions
# of this join failed:
#   - keyed on prompt_version alone, it left the date NA for the many result
#     files that carry no prompt_version column (7,046 of 7,707 rows), and for
#     re-checked contacts whose ledger row keeps an older prompt_version;
#   - once a detector refresh shifted episode boundaries, one episode could
#     hold two ledger rows (an older read and a re-read), and a join on
#     (contact, episode, prompt_version) then DUPLICATED the result rows.
# One date per (contact, episode, result file), first rule that applies:
#   1. an audit second-read file: the date in its file name;
#   2. the date in the result file's name, if the ledger holds that date;
#   3. exactly one ledger date for the contact + episode with the result's
#      own prompt_version;
#   4. exactly one ledger date for the contact + episode;
#   5. otherwise NA, rather than a guess.
# Zero-match has no episode dimension, so it keys on the contact. Its ledger
# row is updated in place on a re-check, so the earlier read of a re-checked
# contact cannot be dated from the ledger: rules 3 and 4 are skipped for a
# zero-match result file when another file of that contact carries the ledger date.
cand_known <- ledger_known %>%
  distinct(contact_id, episode_number, ledger_pv = prompt_version, ledger_date = extracted_date)
cand_zero <- ledger_zero %>%
  distinct(contact_id, ledger_pv = prompt_version, ledger_date = extracted_date)

both_raw <- both_raw %>%
  mutate(file_date = str_extract(source_file, "[0-9]{4}-[0-9]{2}-[0-9]{2}"))

resolve_dates <- function(keys, cand, join_by, group_vars, multi_file_guard) {
  keys %>%
    left_join(cand, by = join_by, relationship = "many-to-many") %>%
    group_by(across(all_of(group_vars))) %>%
    summarise(
      is_audit_file = first(str_detect(source_file, "audit")),
      file_date = first(file_date),
      n_dates = n_distinct(ledger_date[!is.na(ledger_date)]),
      file_date_in_ledger = first(file_date) %in% ledger_date,
      pv_dates = n_distinct(ledger_date[!is.na(ledger_date) & !is.na(first(result_pv)) & ledger_pv %in% first(result_pv)]),
      pv_date = first(ledger_date[!is.na(ledger_date) & !is.na(first(result_pv)) & ledger_pv %in% first(result_pv)]),
      only_date = first(ledger_date[!is.na(ledger_date)]),
      n_files = first(n_files),
      .groups = "drop"
    ) %>%
    mutate(
      extracted_date = case_when(
        is_audit_file & !is.na(file_date) ~ file_date,
        file_date_in_ledger ~ file_date,
        multi_file_guard & n_files > 0 ~ NA_character_,
        pv_dates == 1 ~ pv_date,
        n_dates == 1 ~ only_date,
        TRUE ~ NA_character_
      )
    ) %>%
    select(all_of(group_vars), extracted_date)
}

known_keys <- both_raw %>%
  filter(source == "known_episode") %>%
  group_by(contact_id, episode_number, source_file, file_date) %>%
  summarise(result_pv = first(prompt_version), .groups = "drop") %>%
  mutate(n_files = 1L)
resolved_known <- resolve_dates(
  known_keys, cand_known,
  join_by = c("contact_id", "episode_number"),
  group_vars = c("contact_id", "episode_number", "source_file"),
  multi_file_guard = FALSE
)

# A zero-match result file is an EARLIER read when another result file of the
# same contact carries the ledger's (latest) date in its name. n_files counts
# those other anchor files for each (contact, file); the guard applies when
# it is above zero.
zero_keys <- both_raw %>%
  filter(source == "no_start_found") %>%
  group_by(contact_id, source_file, file_date) %>%
  summarise(result_pv = first(prompt_version), .groups = "drop")
zero_anchor_files <- zero_keys %>%
  filter(!str_detect(source_file, "audit"), !is.na(file_date)) %>%
  inner_join(cand_zero %>% distinct(contact_id, ledger_date), by = "contact_id", relationship = "many-to-many") %>%
  filter(file_date == ledger_date) %>%
  distinct(contact_id, anchor_file = source_file)
zero_other_anchors <- zero_keys %>%
  distinct(contact_id, source_file) %>%
  left_join(zero_anchor_files, by = "contact_id", relationship = "many-to-many") %>%
  group_by(contact_id, source_file) %>%
  summarise(n_files = sum(!is.na(anchor_file) & anchor_file != source_file), .groups = "drop")
zero_keys <- zero_keys %>%
  left_join(zero_other_anchors, by = c("contact_id", "source_file"))
resolved_zero <- resolve_dates(
  zero_keys, cand_zero,
  join_by = "contact_id",
  group_vars = c("contact_id", "source_file"),
  multi_file_guard = TRUE
)

n_rows_before_dates <- nrow(both_raw)
both_raw <- bind_rows(
  both_raw %>% filter(source == "known_episode") %>%
    left_join(resolved_known, by = c("contact_id", "episode_number", "source_file")),
  both_raw %>% filter(source == "no_start_found") %>%
    left_join(resolved_zero, by = c("contact_id", "source_file"))
) %>%
  select(-file_date)
# the join must neither add nor drop rows
stopifnot(nrow(both_raw) == n_rows_before_dates)

cat("extracted_date still missing after the ledger join:", sum(is.na(both_raw$extracted_date)),
    "of", nrow(both_raw), "field-level rows\n")

# --- detector layer: join in boundary/timing/generation-guess from ----------
# episode_start_detection.R's output. This is a genuinely separate source
# (R-derived, not agent-derived) -- kept as its own set of columns, prefixed
# detector_*, rather than merged/overwritten against the agent's own
# generation determination below.

detector_episodes <- read_csv(file.path(production_dir, "episodes_with_end_v1.csv"), show_col_types = FALSE,
                               col_types = cols(.default = "c")) %>%
  select(contact_id, episode_number,
         detector_generation = generation, detector_status = status,
         detector_start_time = start_time, detector_ended_at = ended_at,
         detector_outcome = outcome, detector_boundary_method = boundary_method)

# --- table 1: onboarding_attempts -------------------------------------------
# one row per (contact_id, episode_number, source, agent_group) -- collapse
# the per-field rows down to their shared summary columns, then attach the
# detector layer (only known_episode-source rows have a real match here --
# no_start_found rows were never in the detector's episode table)

# NOT a plain distinct(): the prompt instructs agents to repeat these
# summary columns identically on every field-level row for an episode, but
# agents don't reliably do this -- eg possible_bot_bug sometimes only
# appears on the one field row where the bug happened, blank elsewhere.
# distinct() then treats each distinct combination as a separate "attempt",
# splitting one real episode into spurious duplicate rows (caught
# 2026-09-15 on CT9d2307a4…). Fix: group and take the first
# non-NA/non-blank value per column instead of relying on the raw rows
# already agreeing with each other.
first_non_blank <- function(x) {
  x <- x[!is.na(x) & x != ""]
  if (length(x) == 0) NA_character_ else x[1]
}

onboarding_attempts <- both_raw %>%
  group_by(contact_id, episode_number, source, agent_group, prompt_version, extracted_date, is_audit_pass, source_file) %>%
  summarise(
    completeness = first_non_blank(completeness),
    completeness_fraction = first_non_blank(completeness_fraction),
    furthest_question_reached = first_non_blank(furthest_question_reached),
    genuinely_never_onboarded = first_non_blank(genuinely_never_onboarded),
    never_onboarded_category = first_non_blank(never_onboarded_category),
    engagement_level = first_non_blank(engagement_level),
    total_message_count = first_non_blank(total_message_count),
    opening_text_quoted = first_non_blank(opening_text_quoted),
    opening_text_message_id = first_non_blank(opening_text_message_id),
    opening_text_message_num = first_non_blank(opening_text_message_num),
    possible_bot_bug = first_non_blank(possible_bot_bug),
    pii_exposure_note = first_non_blank(pii_exposure_note),
    safeguarding_flag = first_non_blank(safeguarding_flag),
    safeguarding_message_id = first_non_blank(safeguarding_message_id),
    safeguarding_quoted_text = first_non_blank(safeguarding_quoted_text),
    safeguarding_description = first_non_blank(safeguarding_description),
    .groups = "drop"
  ) %>%
  left_join(detector_episodes, by = c("contact_id", "episode_number"))

# --- table 2: onboarding_answers --------------------------------------------
# one row per (contact_id, episode_number, field, agent_group) -- only rows
# where a field was actually asked/answered

onboarding_answers <- both_raw %>%
  filter(!is.na(field)) %>%
  select(
    contact_id, episode_number, source, agent_group, prompt_version, extracted_date, is_audit_pass, source_file,
    field, asked, answer, quoted_text, message_id, message_num, n_attempts, missing_reason
  )

# --- agent-determined generation (distinct from the detector's guess) ------
# agents were told to determine the real question set from conversation
# content, not trust the upstream label, but that determination was never
# captured as its own column -- it only shows up implicitly as which field
# names appear. Make it explicit and queryable here rather than leaving it
# buried in which rows exist.

old_gen_fields <- c("student_ages", "main_challenge", "materials_freetext", "priority_outcome")
new_gen_fields <- c("class_size", "instructional_materials_tier", "learner_level_descriptor")

# IMPORTANT: only count a field as evidence of that generation if it was
# actually asked (asked is "yes"/TRUE). A field row with asked="no" and
# missing_reason="not_applicable_to_generation" is the agent EXPLICITLY
# stating the field is NOT part of this episode's script -- counting its
# mere presence as a row was a bug that inflated "hybrid" classifications
# (caught 2026-09-15: 81 of ~148 rows behind the initial 23 hybrid episodes
# were asked=no exclusion rows, not genuine mixed-script evidence).
agent_generation <- onboarding_answers %>%
  filter(asked %in% c("yes", "TRUE", "true", "Yes")) %>%
  distinct(contact_id, episode_number, source, agent_group, field) %>%
  group_by(contact_id, episode_number, source, agent_group) %>%
  summarise(
    agent_generation = case_when(
      any(field %in% old_gen_fields) & any(field %in% new_gen_fields) ~ "hybrid",
      any(field %in% old_gen_fields) ~ "old (6q)",
      any(field %in% new_gen_fields) ~ "new (5q)",
      TRUE ~ "undetermined"  # only gender/students_grade_level asked, common to both
    ),
    .groups = "drop"
  )

onboarding_attempts <- onboarding_attempts %>%
  left_join(agent_generation, by = c("contact_id", "episode_number", "source", "agent_group"))

# --- derived columns, added 2026-10-13 (conventions decided with Philip) ----
# The agents' own columns stay exactly as written. These are NEW columns, so
# analysis uses the derived ones and the raw ones remain as evidence.
#
# 1. answer_status: an answer counts only when the bot ACCEPTED it. A teacher's
#    repeated answer after a rejection is recorded as an attempt (n_attempts),
#    and only the accepted answer is the answer.
# 2. completeness_fraction_derived: accepted answers over the questions in the
#    script that episode followed (old 6, new 5), computed from the answer
#    rows, not taken from the agent's tally.
# 3. engagement_band: from the contact's total message count, using the bands
#    generate_extraction_todo.R already uses (over 100 heavy, over 50
#    substantial, over 20 moderate, else low). Counts are as of the data in
#    clean_message_data.csv today, not at the time of the reading.
# 4. never_onboarded_category_clean / _note: the leading category name, with any
#    parenthetical detail moved to the note column.

old_core_fields <- c("gender", "students_grade_level", old_gen_fields)
new_core_fields <- c("gender", "students_grade_level", new_gen_fields)

onboarding_answers <- onboarding_answers %>%
  mutate(
    asked_clean = case_when(
      str_to_lower(str_squish(asked)) %in% c("yes", "true", "y", "asked") |
        str_detect(str_to_lower(asked), "^yes") ~ "yes",
      str_to_lower(str_squish(asked)) %in% c("no", "false", "n", "n/a") |
        str_detect(str_to_lower(asked), "^(no|not_applicable|n/a)") ~ "no",
      is.na(asked) ~ NA_character_,
      TRUE ~ "other"
    ),
    answer_blank = is.na(answer) | str_squish(answer) == "",
    rejected_by_bot = str_detect(replace_na(missing_reason, ""), "rejected"),
    answer_status = case_when(
      asked_clean == "yes" & !answer_blank & !rejected_by_bot ~ "accepted",
      rejected_by_bot ~ "rejected_by_bot",
      asked_clean == "no" ~ "not_asked",
      TRUE ~ "not_answered"
    )
  ) %>%
  select(-answer_blank, -rejected_by_bot)

fraction_derived <- onboarding_answers %>%
  filter(answer_status == "accepted") %>%
  left_join(
    onboarding_attempts %>% distinct(contact_id, episode_number, source, agent_group, source_file, agent_generation),
    by = c("contact_id", "episode_number", "source", "agent_group", "source_file")
  ) %>%
  mutate(
    in_core = case_when(
      agent_generation == "old (6q)" ~ field %in% old_core_fields,
      agent_generation == "new (5q)" ~ field %in% new_core_fields,
      TRUE ~ FALSE
    )
  ) %>%
  filter(in_core) %>%
  group_by(contact_id, episode_number, source, agent_group, source_file) %>%
  summarise(n_accepted = n_distinct(field), .groups = "drop")

contact_message_counts <- read_csv(
  "data/nigeria/clean_message_data.csv",
  col_select = c(contact_id),
  show_col_types = FALSE
) %>%
  count(contact_id, name = "contact_message_count")

onboarding_attempts <- onboarding_attempts %>%
  left_join(fraction_derived, by = c("contact_id", "episode_number", "source", "agent_group", "source_file")) %>%
  left_join(contact_message_counts, by = "contact_id") %>%
  mutate(
    # an episode with an answer-less outcome still has a fraction of zero when
    # its script is known, so fill the count before dividing; hybrid and
    # undetermined scripts get no denominator rather than a guess
    n_script_questions = case_when(
      agent_generation == "old (6q)" ~ 6L,
      agent_generation == "new (5q)" ~ 5L,
      TRUE ~ NA_integer_
    ),
    n_accepted = if_else(source == "known_episode" & !is.na(n_script_questions), replace_na(n_accepted, 0L), n_accepted),
    completeness_fraction_derived = if_else(
      !is.na(n_script_questions) & !is.na(n_accepted),
      round(n_accepted / n_script_questions, 3),
      NA_real_
    ),
    engagement_band = case_when(
      is.na(contact_message_count) ~ NA_character_,
      contact_message_count > 100 ~ "heavy",
      contact_message_count > 50 ~ "substantial",
      contact_message_count > 20 ~ "moderate",
      TRUE ~ "low"
    ),
    never_onboarded_category_clean = str_extract(never_onboarded_category, "^[a-z_]+"),
    never_onboarded_category_note = str_squish(str_remove(never_onboarded_category, "^[a-z_]+"))
  )

# checks printed every run: the cleaned categories should be few, and the
# derived fraction should mostly agree with the agents' own tally
cat("\nnever_onboarded_category_clean:\n")
print(onboarding_attempts %>% count(never_onboarded_category_clean, sort = TRUE))
agent_fraction <- onboarding_attempts %>%
  filter(str_detect(completeness_fraction, "^[0-9]+/[0-9]+$"), !is.na(completeness_fraction_derived)) %>%
  mutate(agent_value = map_dbl(completeness_fraction, ~ eval(parse(text = .x))))
cat("\nderived vs agent completeness fraction: rows compared", nrow(agent_fraction),
    "| equal within 0.01:", sum(abs(agent_fraction$agent_value - agent_fraction$completeness_fraction_derived) < 0.01), "\n")

write_csv(onboarding_attempts, file.path(production_dir, "onboarding_attempts.csv"))
write_csv(onboarding_answers, file.path(production_dir, "onboarding_answers.csv"))

cat("\ndetector vs agent generation agreement (known_episode source only):\n")
print(onboarding_attempts %>% filter(source == "known_episode") %>%
        count(detector_generation, agent_generation) %>% arrange(desc(n)))

cat("onboarding_attempts.csv:", nrow(onboarding_attempts), "rows,", ncol(onboarding_attempts), "columns\n")
cat("onboarding_answers.csv:", nrow(onboarding_answers), "rows,", ncol(onboarding_answers), "columns\n")
cat("\nattempts by source:\n"); print(onboarding_attempts %>% count(source, is_audit_pass))
cat("\nanswers by source:\n"); print(onboarding_answers %>% count(source, is_audit_pass))
