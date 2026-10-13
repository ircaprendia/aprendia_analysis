# Generates the reproducible "to-do" list of extraction agent assignments for
# the next onboarding_schema batch, checking a persistent ledger of completed
# extractions so already-processed episodes/contacts aren't re-sent unless the
# prompt version changes, the episode boundaries change, or a contact moves
# between the known-episode and zero-match populations. Mirrors the existing
# event_schema rule: the cache is content-addressed, only a version bump
# justifies a re-resolve.
#
# Also draws a reproducible audit sample for double-coding (two independent
# agents per episode) as a periodic inter-rater reliability check, per the
# 2026-09-14 decision not to double-code every episode.
#
# Assigns a reproducible batch_order via stratified random sampling (not
# chronological, not plain unstratified random) so that any prefix of the
# ordered to-do list -- eg "the first 100 rows" -- is proportionally
# representative of the whole population across generation/time-period/
# engagement strata. This means an intermediate completion-rate or bug-
# frequency estimate computed after any batch is trustworthy on its own,
# without waiting for the full backlog to clear, and it avoids concentrating
# a date-clustered bug (eg the Q4-skip regression, Nov 2025-Feb 2026) into
# whichever batches happen to fall in that window.
#
# Also records the full list of message_ids each row's extraction will read,
# so the ledger is a durable, auditable record of exactly which physical
# messages were seen -- independent of message_num, which is an ordering
# convenience, not a stable identifier if the underlying export ever changes.

suppressMessages(library(tidyverse))

# reproducible stratified interleaving: within each stratum, give each ROW a
# deterministic hash-derived fractional position in [0,1] (seed mixed in as
# a salt), then sort ALL rows by that fraction. Any prefix of the resulting
# order contains strata in roughly their true population proportions.
#
# Fixed 2026-09-18: this used to call set.seed(seed) once and draw
# sample(n()) per stratum -- reproducible ONLY if the exact same rows enter
# in the exact same order every time. Since the ledger is appended to
# continuously through a working day, n() and row order shift between
# reruns, so sample()'s per-call RNG stream landed differently even with an
# unchanged seed -- a same-day rerun with no *intended* input change could
# still reassign every contact to a different agent_group. Hashing each
# row's own identity (rather than drawing from a shared per-call RNG stream)
# makes a given contact's position depend only on its own key and the
# fixed seed/salt, not on how many other rows happen to be present when the
# script runs -- so two same-day regenerations agree on any contact present
# in both, and a population change only reshuffles the contacts actually
# added or removed.
assign_batch_order <- function(df, strata_col, seed) {
  id_cols <- setdiff(names(df), strata_col)
  row_key <- df %>%
    select(all_of(id_cols)) %>%
    mutate(across(everything(), as.character)) %>%
    pmap_chr(paste, sep = "|")
  df %>%
    mutate(
      .hash_frac = map_dbl(row_key, function(k) {
        h <- rlang::hash(paste0(seed, "::", k))
        strtoi(substr(h, 1, 8), base = 16L) / 4294967295
      })
    ) %>%
    group_by(across(all_of(strata_col))) %>%
    mutate(.frac = (rank(.hash_frac, ties.method = "first") - 0.5) / n()) %>%
    ungroup() %>%
    arrange(.frac) %>%
    mutate(batch_order = row_number()) %>%
    select(-.hash_frac, -.frac)
}

batch_order_seed <- 20260914

# bump these whenever extract_known_episode.md / extract_no_start_found.md
# change in a way that should trigger re-extraction of already-processed rows.
# v0.1/v0.2/v0.3 were pre-production pilots (never persisted to the ledger);
# v1.0 is the first production release. Future bumps increment by 0.1 (v1.1,
# v1.2, ...) unless a major redesign justifies a full version bump.
prompt_version_known <- "known_v1.2"
prompt_version_zero <- "no_start_v1.4"

# fraction of each to-do batch held back for double-coding (audit sample)
audit_sample_rate <- 0.10
# fixed seed so the audit sample is the same list every time this script is
# run against the same inputs -- reproducibility, not a one-off random draw
audit_sample_seed <- 20260914

production_dir <- "onboarding_schema/production"

ledger_known_path <- file.path(production_dir, "known_episode_extractions.csv")
ledger_zero_path <- file.path(production_dir, "no_start_found_extractions.csv")

# --- load current populations ---------------------------------------------

episodes <- read_csv(file.path(production_dir, "episodes_with_end_v1.csv"), show_col_types = FALSE)

cm <- read_csv("data/nigeria/clean_message_data.csv", show_col_types = FALSE)

all_contacts <- cm %>% distinct(contact_id)
contacts_with_episode <- episodes %>% distinct(contact_id)

# per-contact engagement stats, used both for zero-match stratification and
# for the message_ids_included lookup below
contact_msg_stats <- cm %>%
  group_by(contact_id) %>%
  summarise(n_msgs = n(), first_date = min(date, na.rm = TRUE), .groups = "drop")

zero_match_contacts <- all_contacts %>%
  anti_join(contacts_with_episode, by = "contact_id") %>%
  left_join(contact_msg_stats, by = "contact_id") %>%
  mutate(
    quarter = paste0(year(first_date), "-Q", quarter(first_date)),
    engagement_band = case_when(
      n_msgs > 100 ~ "heavy",
      n_msgs > 50 ~ "substantial",
      n_msgs > 20 ~ "moderate",
      TRUE ~ "low"
    ),
    stratum = paste(quarter, engagement_band, sep = "_")
  )

cat("known-episode population:", nrow(episodes), "episodes across",
    n_distinct(episodes$contact_id), "contacts\n")
cat("zero-match population:", nrow(zero_match_contacts), "contacts\n\n")

# --- load or initialize the ledgers -----------------------------------------
# the ledger only needs the identifying key + prompt_version + a timestamp;
# the actual extracted fields live wherever the agent writes its output, the
# ledger's job is purely to answer "has this already been done."

empty_ledger_known <- tibble(
  contact_id = character(),
  start_message_num = double(),
  end_message_num = double(),
  prompt_version = character(),
  is_audit_double_code = logical(),
  extracted_date = as.Date(character())
)
empty_ledger_zero <- tibble(
  contact_id = character(),
  prompt_version = character(),
  is_audit_double_code = logical(),
  extracted_date = as.Date(character()),
  n_msgs_at_extraction = double()
)

# explicit col_types: an empty ledger CSV round-trips with columns guessed as
# character/logical rather than their real types, which breaks the anti_join
# below on a type mismatch -- always specify types when reading these back
ledger_col_types_known <- cols(
  contact_id = col_character(),
  start_message_num = col_double(),
  end_message_num = col_double(),
  prompt_version = col_character(),
  is_audit_double_code = col_logical(),
  extracted_date = col_date()
)
ledger_col_types_zero <- cols(
  contact_id = col_character(),
  prompt_version = col_character(),
  is_audit_double_code = col_logical(),
  extracted_date = col_date(),
  n_msgs_at_extraction = col_double()
)

ledger_known <- if (file.exists(ledger_known_path)) {
  read_csv(ledger_known_path, col_types = ledger_col_types_known)
} else {
  empty_ledger_known
}

ledger_zero <- if (file.exists(ledger_zero_path)) {
  read_csv(ledger_zero_path, col_types = ledger_col_types_zero)
} else {
  empty_ledger_zero
}

# --- compute to-do lists: anti-join against ALL ledger rows, any prompt -----
# version. A boundary change (new start/end message_num) or a contact moving
# between populations produces a key that was never in the ledger, so it's
# picked up automatically -- no separate invalidation logic needed.
#
# Fixed 2026-09-18: this used to filter the ledger to
# `prompt_version == prompt_version_{known,zero}` before anti-joining, so a
# same-day version bump (eg no_start_v1.2 -> v1.3) left the filtered ledger
# empty and excluded nothing -- the entire population got redrawn as "to do"
# on the day of the bump, silently turning the explicit "not backfilled"
# policy (stated in extract_no_start_found.md's v1.2 and v1.3 changelogs)
# into an accidental full backfill. Caught when a v1.3 zero-match batch drew
# 2,583 of 2,583 contacts instead of the ~1,441 still genuinely unprocessed.
# A contact once extracted under ANY prompt version stays excluded going
# forward, full stop -- a deliberate version-specific re-draw, if ever
# wanted, should be a separate one-off script, not the default here.

# 7-day wait (agreed 2026-10-12/13 from the maturation curve): nothing is drawn
# for a first read until it is WAIT_DAYS old at the data end. For a known
# episode the clock runs from the episode's own start, so an episode whose
# boundaries may still move is held too. Re-checks (zero-match) are unaffected.
WAIT_DAYS <- 7
data_end_date <- as.Date(max(cm$time_corrected))

todo_known <- episodes %>%
  filter(as.Date(as_datetime(start_time)) <= data_end_date - WAIT_DAYS) %>%
  mutate(
    quarter = paste0(year(as_datetime(start_time)), "-Q", quarter(as_datetime(start_time))),
    stratum = paste(coalesce(generation, "unknown_generation"), quarter, sep = "_")
  ) %>%
  select(contact_id, episode_number, generation, start_message_num,
         end_message_num = ended_message_num, outcome, stratum) %>%
  anti_join(
    ledger_known,
    by = c("contact_id", "start_message_num", "end_message_num")
  )

# Added 2026-10-13: skip a detector episode that an agent has ALREADY extracted
# as a zero-match "genuine onboarding found". When the detector is refreshed it
# picks these onboardings up with real boundaries, so the key is new to the
# known-episode ledger even though the work is done. In a test against a fresh
# detector run, 112 of 117 such episodes had the agent's opening message inside
# (or within 3 messages of) the detector episode. A second onboarding by the
# same contact lies outside that window and is still drawn.
onboarding_attempts_path <- file.path(production_dir, "onboarding_attempts.csv")
if (file.exists(onboarding_attempts_path)) {
  agent_found_openings <- read_csv(
    onboarding_attempts_path,
    col_select = c(contact_id, source, genuinely_never_onboarded, opening_text_message_num),
    col_types = cols(.default = "c")
  ) %>%
    filter(source == "no_start_found", genuinely_never_onboarded == "no") %>%
    mutate(opening_message_num = suppressWarnings(as.numeric(opening_text_message_num))) %>%
    filter(!is.na(opening_message_num)) %>%
    distinct(contact_id, opening_message_num)

  already_extracted <- todo_known %>%
    inner_join(agent_found_openings, by = "contact_id", relationship = "many-to-many") %>%
    filter(
      opening_message_num >= start_message_num - 3,
      opening_message_num <= coalesce(end_message_num, Inf) + 3
    ) %>%
    distinct(contact_id, episode_number)

  cat("detector episodes skipped as already extracted by an agent:", nrow(already_extracted), "\n")
  todo_known <- todo_known %>%
    anti_join(already_extracted, by = c("contact_id", "episode_number"))
}

# Fixed 2026-09-23: a plain anti_join on contact_id alone meant a zero-match
# contact was excluded FOREVER once ledgered, even if they later sent enough
# new messages to plausibly contain a real onboarding attempt -- there was no
# mechanism at all to notice growth in an already-ledgered contact's message
# count (unlike the known-episode side, which re-surfaces a new episode
# automatically since its anti-join key includes start/end message_num, not
# just contact_id). Fix: re-draw a ledgered zero-match contact if their
# CURRENT message count has grown by RE_CHECK_THRESHOLD or more messages
# since their `n_msgs_at_extraction` checkpoint -- enough new activity to
# plausibly contain a full onboarding attempt (a real attempt runs roughly
# 10-15+ messages end to end), not just noise from one or two stray replies.
# `n_msgs_at_extraction` was backfilled 2026-09-23 using each contact's
# CURRENT message count as of that date (no historical count was ever
# recorded), so this only catches growth from 2026-09-23 onward -- any drift
# between a contact's actual extraction date and the backfill date is
# invisible to this check, a known and accepted limitation of the backfill,
# not a bug in the re-draw logic itself.
# Changed 2026-10-13 (weekly intake rules agreed with Philip):
#   - growth trigger lowered from 15 to 8 messages;
#   - a second trigger: the last read is RE_CHECK_DAYS or more old and the
#     contact has at least one new message;
#   - a re-check now carries `read_from_message_num` (the message after the
#     last checkpoint), so the agent reads only what is new. First reads carry
#     NA and read the whole history, as before;
#   - the ledger is reduced to one row per contact (latest read) first, because
#     audit twin rows made a contact appear twice when both twins triggered.
# weekly_intake_status.R applies the same rules; keep the two in step.
RE_CHECK_THRESHOLD <- 8
RE_CHECK_DAYS <- 30
# WAIT_DAYS and data_end_date are defined above, before todo_known. A zero-match
# contact whose first message is under WAIT_DAYS before the data end is held.

ledger_zero_latest <- ledger_zero %>%
  arrange(contact_id, desc(extracted_date)) %>%
  group_by(contact_id) %>%
  summarise(
    n_msgs_at_extraction = max(n_msgs_at_extraction),
    extracted_date = max(extracted_date),
    .groups = "drop"
  )

todo_zero <- zero_match_contacts %>%
  select(contact_id, n_msgs, engagement_band, stratum, first_date) %>%
  left_join(ledger_zero_latest, by = "contact_id") %>%
  mutate(
    mature = as.Date(first_date) <= data_end_date - WAIT_DAYS,
    growth = n_msgs - n_msgs_at_extraction,
    due_growth = !is.na(growth) & growth >= RE_CHECK_THRESHOLD,
    due_age = !is.na(growth) & growth >= 1 & !is.na(extracted_date) &
      extracted_date <= data_end_date - RE_CHECK_DAYS,
    read_from_message_num = if_else(!is.na(n_msgs_at_extraction), n_msgs_at_extraction + 1, NA_real_)
  ) %>%
  filter((is.na(n_msgs_at_extraction) & mature) | due_growth | due_age) %>%
  select(contact_id, n_msgs, engagement_band, stratum, read_from_message_num)

n_held <- zero_match_contacts %>%
  anti_join(ledger_zero_latest, by = "contact_id") %>%
  filter(as.Date(first_date) > data_end_date - WAIT_DAYS) %>%
  nrow()
cat("zero-match contacts held under the", WAIT_DAYS, "day wait:", n_held, "\n")

n_re_checks <- sum(!is.na(todo_zero$read_from_message_num))
cat("zero-match re-checks (already ledgered, but grown >=", RE_CHECK_THRESHOLD, "messages since):", n_re_checks, "\n")

cat("known-episode to-do:", nrow(todo_known), "of", nrow(episodes), "\n")
cat("zero-match to-do:", nrow(todo_zero), "of", nrow(zero_match_contacts), "\n\n")

# --- record the exact message_ids each row's extraction will read ----------
# durable provenance, independent of message_num, in case the underlying
# export is ever re-run and numbering shifts

cm_ids <- cm %>% arrange(contact_id, message_num) %>% select(contact_id, message_num, message_id)

message_ids_for_window <- function(cid, start_mn, end_mn) {
  end_use <- if (is.na(end_mn)) Inf else end_mn
  cm_ids %>%
    filter(contact_id == cid, message_num >= start_mn, message_num <= end_use) %>%
    pull(message_id) %>%
    paste(collapse = ";")
}

message_ids_for_contact <- function(cid) {
  cm_ids %>% filter(contact_id == cid) %>% pull(message_id) %>% paste(collapse = ";")
}

# Guard added 2026-10-13: rowwise() on a zero-row tibble calls the function with
# zero-length arguments and crashes. The known-episode to-do is legitimately
# empty whenever every detected episode is already ledgered (the normal weekly
# state until the detector tables are refreshed).
todo_known <- if (nrow(todo_known) == 0) {
  todo_known %>% mutate(message_ids_included = character())
} else {
  todo_known %>%
    rowwise() %>%
    mutate(message_ids_included = message_ids_for_window(contact_id, start_message_num, end_message_num)) %>%
    ungroup()
}

# Same zero-row guard as the known-episode side (added 2026-10-13): the zero-match
# to-do is empty whenever every eligible contact is read and no re-check is due.
todo_zero <- if (nrow(todo_zero) == 0) {
  todo_zero %>% mutate(message_ids_included = character())
} else {
  todo_zero %>%
    rowwise() %>%
    mutate(message_ids_included = message_ids_for_contact(contact_id)) %>%
    ungroup()
}

# --- draw the reproducible audit sample -------------------------------------
# a fixed fraction of each to-do list gets flagged for double-coding; the
# fixed seed means re-running this script against the same to-do list always
# picks the same rows, so "which episodes were audited" is itself reproducible

set.seed(audit_sample_seed)
todo_known <- todo_known %>%
  mutate(is_audit_double_code = row_number() %in%
           sample(row_number(), size = round(audit_sample_rate * n())))

set.seed(audit_sample_seed)
todo_zero <- todo_zero %>%
  mutate(is_audit_double_code = row_number() %in%
           sample(row_number(), size = round(audit_sample_rate * n())))

cat("known-episode audit sample (double-coded):", sum(todo_known$is_audit_double_code), "\n")
cat("zero-match audit sample (double-coded):", sum(todo_zero$is_audit_double_code), "\n\n")

# --- assign the reproducible stratified batch_order -------------------------

todo_known <- assign_batch_order(todo_known, "stratum", batch_order_seed) %>%
  arrange(batch_order)
todo_zero <- assign_batch_order(todo_zero, "stratum", batch_order_seed) %>%
  arrange(batch_order)

cat("known-episode strata:", n_distinct(todo_known$stratum), "\n")
cat("zero-match strata:", n_distinct(todo_zero$stratum), "\n\n")

# --- group multi-episode contacts together, assign agent_group -------------
# added 2026-09-15 after a raw-transcript audit of batch 1 found agents
# mislabeling episode_number on multi-episode contacts whose episodes had
# been split across different batches/agents by the plain stratified order,
# with each agent unaware the contact had another episode elsewhere. Fix:
# re-sort so a contact's episodes are always contiguous (anchored at the
# contact's earliest stratified position, so representativeness is barely
# disturbed), then bin-pack into agent_group so no contact's episodes get
# split across two agents. Also moves agent_group assignment INTO this
# script rather than done by hand when launching agents, removing a
# recurring source of manual error (episode_number omitted from an
# agent's prompt was a hand-assembly mistake, not a to-do-list gap).

pack_agent_groups <- function(df, group_col, target_size, prefix) {
  contact_order <- df %>%
    group_by(across(all_of(group_col))) %>%
    summarise(contact_min_order = min(batch_order), n_items = n(), .groups = "drop") %>%
    arrange(contact_min_order)

  group_id <- character(nrow(contact_order))
  current_group <- 1
  current_count <- 0
  for (i in seq_len(nrow(contact_order))) {
    n_items <- contact_order$n_items[i]
    if (current_count > 0 && current_count + n_items > target_size) {
      current_group <- current_group + 1
      current_count <- 0
    }
    group_id[i] <- paste0(prefix, current_group)
    current_count <- current_count + n_items
  }
  contact_order$agent_group <- group_id

  df_joined <- df %>%
    left_join(contact_order %>% select(all_of(group_col), contact_min_order, agent_group), by = group_col)

  # keep a contact's own episodes in order (episode 1 before episode 2) --
  # contact_min_order + group_col alone would group them correctly but not
  # order them within the group
  if ("episode_number" %in% names(df_joined)) {
    df_joined <- df_joined %>% arrange(contact_min_order, .data[[group_col]], episode_number)
  } else {
    df_joined <- df_joined %>% arrange(contact_min_order, .data[[group_col]])
  }

  df_joined %>%
    mutate(batch_order = row_number()) %>%
    select(-contact_min_order)
}

todo_known <- pack_agent_groups(todo_known, "contact_id", target_size = 10, prefix = "K")
todo_zero <- pack_agent_groups(todo_zero, "contact_id", target_size = 10, prefix = "Z")

cat("known-episode agent groups:", n_distinct(todo_known$agent_group), "\n")
cat("zero-match agent groups:", n_distinct(todo_zero$agent_group), "\n")
cat("known-episode contacts with >1 episode in this to-do list:",
    sum(table(todo_known$contact_id) > 1), "\n\n")

# --- write outputs -----------------------------------------------------------

today <- Sys.Date()

todo_known_path <- file.path(production_dir, paste0("todo_known_episodes_", today, ".csv"))
todo_zero_path <- file.path(production_dir, paste0("todo_zero_match_", today, ".csv"))

# Added 2026-10-13: never overwrite a dated to-do. The to-do rows are the
# provenance for the ledger boundaries (see launch_template.md), and a same-day
# rerun after a batch is ledgered would replace them with an empty list. To
# regenerate deliberately, move or rename today's files first.
if (file.exists(todo_known_path) || file.exists(todo_zero_path)) {
  stop("A to-do for ", today, " already exists in ", production_dir,
       ". Not overwriting it. Move or rename it first if you mean to regenerate.")
}

write_csv(todo_known %>% mutate(prompt_version = prompt_version_known), todo_known_path)
write_csv(todo_zero %>% mutate(prompt_version = prompt_version_zero), todo_zero_path)

cat("wrote", todo_known_path, "\n")
cat("wrote", todo_zero_path, "\n")

# create empty ledgers on disk if they don't exist yet, so the next agent
# batch has somewhere to append completed rows to
if (!file.exists(ledger_known_path)) {
  write_csv(empty_ledger_known, ledger_known_path)
  cat("initialized empty ledger:", ledger_known_path, "\n")
}
if (!file.exists(ledger_zero_path)) {
  write_csv(empty_ledger_zero, ledger_zero_path)
  cat("initialized empty ledger:", ledger_zero_path, "\n")
}
