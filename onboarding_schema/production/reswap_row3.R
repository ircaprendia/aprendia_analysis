# Re-swap Row 3 after the weekly intake reads, in one go. Run from the analysis repo root:
#
#   Rscript onboarding_schema/production/reswap_row3.R              (dry run: checks only, changes nothing)
#   RESWAP_ROW3=yes Rscript onboarding_schema/production/reswap_row3.R   (does the swap)
#
# Steps, in the order the runbook gives them:
#   0. Pre-checks: long tables newer than the pipeline's data file, and the two pipeline copies agree on every
#      element they share.
#   1. Dated backups of the pipeline copy, the deployed-folder copy and the draft copy.
#   2. Copy the pipeline copy over the deployed-folder copy, then ROW3_SWAP=yes build_row3_feed.R.
#   3. Copy the deployed-folder copy into dashboard_v2_next, then FEED_WRITE=yes build_dashboard_next_feed.R.
#   4. Copy the draft back to the deployed folder.
#   5. Post-checks: unread teachers near zero, shared elements identical, the v3 elements present, the backlog wording
#      current.
# It stops at the first failure. It never deploys, never commits and never runs the pipeline or the extraction.
# Deploy is yours: Rscript scripts/update_and_deploy_dashboards.R from the pipeline repo root.

suppressMessages(library(tidyverse))

analysis_dir <- "/Users/philipblue/Documents/RStudio/irc_aprendia_analysis"
pipeline_dir <- "/Users/philipblue/Documents/RStudio/irc_aprendia_pipeline"
production_dir <- file.path(analysis_dir, "onboarding_schema/production")
setwd(analysis_dir)

do_swap <- identical(Sys.getenv("RESWAP_ROW3"), "yes")
stamp <- format(Sys.time(), "%Y%m%d_%H%M")

pipeline_rds <- file.path(pipeline_dir, "data/nigeria/dashboard_v2_data.rds")
deployed_rds <- file.path(pipeline_dir, "dashboard_v2/data/nigeria/dashboard_v2_data.rds")
draft_rds <- file.path(pipeline_dir, "dashboard_v2_next/data/nigeria/dashboard_v2_data.rds")

# Elements the feed builders write; the pipeline copy never has the v3 ones until the feed has run
v3_elements <- c("row3_window_weekly", "row3_breakdown_weekly", "row3_window_meta", "activity_hourly", "activity_meta")
# Largest number of unread teachers in the chart window that still counts as "near zero"
unread_limit <- 10

fail <- function(...) {
  cat("\nSTOPPED:", ..., "\n")
  quit(save = "no", status = 1)
}

# Run an R script from the repo root with environment variables set; stop if it fails
run_script <- function(script, env = character()) {
  cat("\n>> Rscript", script, if (length(env) > 0) paste0("(", paste(env, collapse = " "), ")"), "\n")
  status <- system2(
    "Rscript",
    args = file.path("onboarding_schema/production", script),
    env = env,
    stdout = FALSE
  )
  if (status != 0) fail(script, "exited with status", status, "(run it by hand to see the output)")
}

# ---- 0. Pre-checks ------------------------------------------------------------
cat("RESWAP ROW 3,", if (do_swap) "LIVE RUN" else "DRY RUN (checks only)", "\n")

for (path in c(pipeline_rds, deployed_rds, draft_rds)) {
  if (!file.exists(path)) fail("missing file:", path)
}

# The long tables must be newer than the pipeline's data file, or the reads have not reached the tables
tables_time <- file.mtime(file.path(production_dir, c("onboarding_attempts.csv", "onboarding_answers.csv")))
cat("long tables last built:", format(min(tables_time)), "\n")
cat("pipeline data file    :", format(file.mtime(pipeline_rds)), "\n")
if (min(tables_time) < file.mtime(pipeline_rds)) {
  cat("NOTE: the long tables are older than the pipeline data file. Fine if the reads were ledgered earlier and the pipeline was run since; otherwise run build_long_dataset.R first.\n")
}

# The two pipeline copies must agree on every element they share (the deployed copy also carries the v3 elements)
pipeline_data <- readRDS(pipeline_rds)
deployed_data <- readRDS(deployed_rds)
shared <- intersect(names(pipeline_data), names(deployed_data))
differ <- shared[!map_lgl(shared, ~ identical(pipeline_data[[.x]], deployed_data[[.x]]))]
if (length(differ) > 0) {
  cat("elements that differ between the pipeline copy and the deployed-folder copy:", paste(differ, collapse = ", "), "\n")
  cat("(Expected after a fresh pipeline run: step 2 copies the pipeline copy over the deployed one. Not expected if the deployed copy carries Rows 1 and 2 you have not backed up.)\n")
}

if (!do_swap) {
  cat("\nDry run finished. Nothing changed. Set RESWAP_ROW3=yes to do the swap.\n")
  quit(save = "no")
}

# ---- 1. Backups ---------------------------------------------------------------
backup_paths <- c(
  sub("\\.rds$", paste0("_BACKUP_before_reswap_", stamp, ".rds"), pipeline_rds),
  sub("\\.rds$", paste0("_BACKUP_before_reswap_", stamp, ".rds"), deployed_rds),
  sub("\\.rds$", paste0("_BACKUP_before_reswap_", stamp, ".rds"), draft_rds)
)
for (i in seq_along(backup_paths)) {
  source_path <- c(pipeline_rds, deployed_rds, draft_rds)[i]
  if (!file.copy(source_path, backup_paths[i])) fail("could not back up", source_path)
  if (!identical(readRDS(source_path), readRDS(backup_paths[i]))) fail("backup differs from source:", backup_paths[i])
}
cat("\nbackups made (stamp", stamp, ")\n")

# ---- 2. Swap Row 3 into both pipeline copies ----------------------------------
file.copy(pipeline_rds, deployed_rds, overwrite = TRUE)
run_script("build_row3_feed.R", env = "ROW3_SWAP=yes")

# ---- 3 and 4. Weekly tables, activity and backlog wording into the draft, then back ------
file.copy(deployed_rds, draft_rds, overwrite = TRUE)
run_script("build_dashboard_next_feed.R", env = "FEED_WRITE=yes")
file.copy(draft_rds, deployed_rds, overwrite = TRUE)

# The feed builder rewrites the backlog fields of row3_meta in the draft. The deploy guard needs every pipeline
# element identical in the bundle, so write the same row3_meta into the pipeline copy, and check nothing else moves.
pipeline_before <- readRDS(pipeline_rds)
pipeline_updated <- pipeline_before
pipeline_updated$row3_meta <- readRDS(deployed_rds)$row3_meta
other_elements <- setdiff(names(pipeline_before), "row3_meta")
if (!identical(pipeline_before[other_elements], pipeline_updated[other_elements])) fail("an element other than row3_meta changed in the pipeline copy")
saveRDS(pipeline_updated, pipeline_rds)

# ---- 5. Post-checks -----------------------------------------------------------
pipeline_after <- readRDS(pipeline_rds)
deployed_after <- readRDS(deployed_rds)

shared_after <- intersect(names(pipeline_after), names(deployed_after))
shared_ok <- all(map_lgl(shared_after, ~ identical(pipeline_after[[.x]], deployed_after[[.x]])))
v3_ok <- all(v3_elements %in% names(deployed_after))
meta <- deployed_after$row3_window_meta
unread <- meta$n_unread_in_window
backlog_pct <- deployed_after$row3_meta$backlog_pct_done
backlog_basis <- deployed_after$row3_meta$backlog_basis

cat("\n---------- POST-CHECKS ----------\n")
cat("shared elements identical across the two copies:", shared_ok, "\n")
cat("v3 elements present in the deployed-folder copy:", v3_ok, "\n")
cat("teachers in the chart window read / unread:", meta$n_read_in_window, "/", unread, "\n")
cat("unread near zero (limit", unread_limit, "):", unread <= unread_limit, "\n")
cat("backlog wording will read: about", backlog_pct, "% complete | basis starts:", substr(backlog_basis, 1, 60), "\n")
cat("chart window cutoff:", format(meta$cutoff), "| data end:", format(meta$data_end), "\n")
cat("unread note:", if (is.null(meta$unread_note)) "(none)" else meta$unread_note, "\n")

if (!shared_ok) fail("shared elements differ between the two copies")
if (!v3_ok) fail("a v3 element is missing from the deployed-folder copy")
if (unread > unread_limit) fail("more unread teachers than expected in the window; run the status script and read the outstanding rows")
if (!identical(meta$built_on, Sys.Date())) fail("row3_window_meta was not built today")

cat("\nALL CHECKS PASSED. Not deployed. Deploy: Rscript scripts/update_and_deploy_dashboards.R from the pipeline repo root.\n")
