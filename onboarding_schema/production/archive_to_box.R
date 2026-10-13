# Off-machine backup of the onboarding_schema working files to Box.
#
# Same reasoning as the archive step in update_repository.R (in the pipeline
# repo): these files are gitignored because they carry verbatim message quotes
# and flagged PII, so the laptop is otherwise the only copy, and PII-bearing
# backups go to Box, not Dropbox or GitHub.
#
# What it copies (all under onboarding_schema/production/):
#   - onboarding_attempts.csv and onboarding_answers.csv (the two long tables)
#   - known_episode_extractions.csv and no_start_found_extractions.csv (ledgers)
#   - results/ (every agent result file: the expensive, hard-to-regenerate part)
#   - todo_*.csv (they fix the agent_group labels; regenerating changes them)
#   - batch_history/ (older to-dos, summaries, ledger scripts) and reliability_audits/
#   - optionally safeguarding/safeguarding_log.md (off by default, see below)
# What it leaves out: scratch/ (raw transcripts, regenerable) and the dated
# _BACKUP_ ledger copies (the ledgers themselves are copied).
#
# Behaviour, chosen after the 2026-09-04 lapse in update_repository.R, where a
# wrong folder name made a deliberately non-fatal skip go unnoticed for a week:
#   - DRY RUN by default: lists what would be copied and stops. Nothing is
#     written, and Box is not touched. Set ARCHIVE_COMMIT=yes to copy.
#   - FAILS LOUDLY (stop) if the Box folder is missing or any copy does not
#     match its source. It never skips quietly.
#   - NEVER overwrites or deletes. Each run writes a new folder named
#     YYYY.MM.DD_HHMM, so earlier snapshots are untouched.
#   - Verifies every copy by md5 checksum and writes MANIFEST.csv beside them.
#
# Run from anywhere:   Rscript onboarding_schema/production/archive_to_box.R
# To copy for real:    ARCHIVE_COMMIT=yes Rscript onboarding_schema/production/archive_to_box.R
# To include the safeguarding log: also set ARCHIVE_SAFEGUARDING_LOG=yes

suppressMessages(library(tidyverse))

analysis_dir <- "/Users/philipblue/Documents/RStudio/irc_aprendia_analysis"
production_dir <- file.path(analysis_dir, "onboarding_schema/production")

# Same Box folder as update_repository.R. The name has a SPACE, not an
# underscore ("00 aprendIA data archive"); verify against Box before editing.
box_archive <- file.path(
  "/Users/philipblue/Library/CloudStorage/Box-Box",
  "06 AprendIA",
  "00 aprendIA data archive"
)

# New subfolder per run, inside a sibling folder for this schema
snapshot_name <- format(Sys.time(), "%Y.%m.%d_%H%M")
box_target <- file.path(box_archive, "onboarding_schema", snapshot_name)

# ---- 1. Inventory of what to copy (local only) ------------------------------

fixed_files <- c(
  "onboarding_attempts.csv",
  "onboarding_answers.csv",
  "known_episode_extractions.csv",
  "no_start_found_extractions.csv"
)

# Paths below are relative to analysis_dir, so the folder layout is preserved
source_paths <- c(
  file.path("onboarding_schema/production", fixed_files),
  # results/ holds a scratch subfolder (Z7, raw transcripts) that the first real
  # run of 2026-10-11 copied by mistake; any path containing "scratch" is skipped
  list.files(
    file.path(production_dir, "results"),
    full.names = FALSE,
    recursive = TRUE
  ) %>%
    discard(~ str_detect(.x, "scratch")) %>%
    file.path("onboarding_schema/production/results", .),
  list.files(
    production_dir,
    pattern = "^todo_.*\\.csv$"
  ) %>%
    file.path("onboarding_schema/production", .),
  # Added 2026-10-13: the bug tracker and the top-level batch summaries exist only
  # on this machine and carry contact ids and quotes, so they go to Box too.
  "onboarding_schema/production/bot_bugs_escalation_tracker.md",
  list.files(production_dir, pattern = "^batch_summary_.*\\.md$") %>%
    file.path("onboarding_schema/production", .),
  # Added 2026-10-13, when production was tidied: older to-dos, batch summaries
  # and ledger scripts now live in batch_history/, and the September second-read
  # audit in reliability_audits/. They carry quotes and ids and exist nowhere
  # else, so they belong in the snapshot. wrapup_data.rds (derived from results/)
  # is left out, as are backups/ (the ledgers themselves are copied).
  list.files(
    file.path(production_dir, "batch_history"),
    full.names = FALSE,
    recursive = TRUE
  ) %>%
    discard(~ str_detect(.x, "wrapup")) %>%
    file.path("onboarding_schema/production/batch_history", .),
  list.files(
    file.path(production_dir, "reliability_audits"),
    full.names = FALSE,
    recursive = TRUE
  ) %>%
    file.path("onboarding_schema/production/reliability_audits", .)
)

include_log <- Sys.getenv("ARCHIVE_SAFEGUARDING_LOG") == "yes"
if (include_log) {
  source_paths <- c(source_paths, "safeguarding/safeguarding_log.md")
}

inventory <- tibble(relative_path = source_paths) %>%
  mutate(
    source_file = file.path(analysis_dir, relative_path),
    exists = file.exists(source_file),
    bytes = file.size(source_file)
  )

# A missing source file means the inventory is wrong: stop, do not copy a subset
if (any(!inventory$exists)) {
  print(inventory %>% filter(!exists))
  stop("Source file(s) missing. Nothing copied.")
}
if (any(duplicated(inventory$relative_path))) stop("Duplicate path in the inventory. Nothing copied.")

cat("Files to copy:", nrow(inventory), "| total size:", round(sum(inventory$bytes) / 1e6, 1), "MB\n")
cat("  tables and ledgers:", sum(basename(inventory$relative_path) %in% fixed_files), "\n")
cat("  result files:      ", sum(grepl("/results/", inventory$relative_path)), "\n")
cat("  to-do files:       ", sum(grepl("/todo_", inventory$relative_path)), "\n")
cat("  safeguarding log:  ", if (include_log) "included" else "NOT included (set ARCHIVE_SAFEGUARDING_LOG=yes)", "\n")
cat("Would write to:", box_target, "\n")

# ---- 2. Dry-run stop: nothing below runs without ARCHIVE_COMMIT=yes ---------

if (Sys.getenv("ARCHIVE_COMMIT") != "yes") {
  cat("\nDRY RUN: nothing copied and Box not touched. Set ARCHIVE_COMMIT=yes to copy.\n")
  quit(save = "no")
}

# ---- 3. Box guard: fail loudly, never skip quietly --------------------------

if (!dir.exists(box_archive)) {
  box_root <- dirname(box_archive)
  cat("Box archive folder not found:", box_archive, "\n")
  if (dir.exists(box_root)) {
    similar <- list.dirs(box_root, recursive = FALSE, full.names = TRUE)
    similar <- similar[grepl("archive", basename(similar), ignore.case = TRUE)]
    cat("Similar folders that do exist (has it been renamed?):\n")
    print(similar)
  } else {
    cat("Box root not present either: is Box Drive running and signed in?\n")
  }
  stop("Box archive missing. NOTHING WAS BACKED UP. The laptop is the only copy.")
}
if (dir.exists(box_target)) stop("Target folder already exists. Refusing to overwrite: ", box_target)

# ---- 4. Copy (overwrite = FALSE everywhere) ---------------------------------

copy_one <- function(relative_path, source_file) {
  target_file <- file.path(box_target, relative_path)
  dir.create(
    dirname(target_file),
    recursive = TRUE,
    showWarnings = FALSE
  )
  ok <- file.copy(
    from = source_file,
    to = target_file,
    overwrite = FALSE,
    copy.date = TRUE
  )
  tibble(
    relative_path = relative_path,
    target_file = target_file,
    copied = ok
  )
}

copy_report <- map2_dfr(inventory$relative_path, inventory$source_file, copy_one)
cat("\nCopied:", sum(copy_report$copied), "of", nrow(copy_report), "files\n")

# ---- 5. Verify every copy by checksum; any mismatch is a hard failure -------

verification <- inventory %>%
  left_join(copy_report, by = "relative_path") %>%
  mutate(
    md5_source = unname(tools::md5sum(source_file)),
    md5_copy = unname(tools::md5sum(target_file)),
    bytes_copy = file.size(target_file),
    verified = copied & !is.na(md5_copy) & md5_source == md5_copy & bytes == bytes_copy
  )

n_failed <- sum(!verification$verified)
cat("Verified by md5:", sum(verification$verified), "of", nrow(verification), "\n")
if (n_failed > 0) {
  print(verification %>% filter(!verified) %>% select(relative_path, copied, bytes, bytes_copy))
  stop(n_failed, " file(s) failed verification. The snapshot in Box is incomplete: ", box_target)
}

# ---- 6. Manifest, so a snapshot can be audited later ------------------------

verification %>%
  transmute(
    relative_path,
    bytes,
    md5 = md5_source,
    archived_at = format(Sys.time(), "%Y-%m-%d %H:%M:%S")
  ) %>%
  write_csv(file.path(box_target, "MANIFEST.csv"))

cat("\nBacked up to Box and verified:\n  ", box_target, "\n")
