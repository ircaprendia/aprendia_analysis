# Build module_catalogue_v4.csv: one row per module in the v4 bot source,
# parsed from each module file's metadata block, with a comparison against the
# v3 snapshot. Read-only on the bot source. Re-run when bot_versions/ changes.

suppressMessages(library(tidyverse))

pipeline_dir <- "/Users/philipblue/Documents/RStudio/irc_aprendia_pipeline/bot_versions"
v4_dir <- file.path(pipeline_dir, "version_4")
v3_dir <- file.path(pipeline_dir, "version_3")
out_path <- "/Users/philipblue/Documents/RStudio/irc_aprendia_analysis/research/course_taxonomy/module_catalogue_v4.csv"

# Commit the v4 source was cloned at, recorded so the table can state its provenance
v4_commit <- system2(
  command = "git",
  args = c("-C", v4_dir, "log", "-1", "--format='%h %ad'", "--date=short"),
  stdout = TRUE
)

# Pull one "key: value" line out of a file's metadata block, dropping trailing comments
get_field <- function(lines, key) {
  hit <- lines %>% str_subset(paste0("^", key, ":"))
  if (length(hit) == 0) return(NA_character_)
  hit[1] %>%
    str_remove(paste0("^", key, ":\\s*")) %>%
    str_remove("\\s+#.*$") %>%
    str_trim()
}

# Parse every module and deep dive file in the v4 source
module_files <- list.files(
  v4_dir,
  pattern = "^(module_|deep_dive_).*\\.md$",
  full.names = FALSE
)

modules <- module_files %>%
  map_dfr(function(file_name) {
    lines <- read_lines(file.path(v4_dir, file_name))
    tibble(
      module_id = get_field(lines, "module_id"),
      title = get_field(lines, "title"),
      duration_target = get_field(lines, "duration_target"),
      unlock_requires = get_field(lines, "unlock_requires"),
      unlocks = get_field(lines, "unlocks"),
      quiz_pass = get_field(lines, "quiz_pass"),
      source_file = file_name
    )
  })

# Course and module position come from the id (eg "AIL_M3_ALEC": course AIL, module 3)
course_lookup <- tribble(
  ~id_prefix, ~lineage_id, ~course_name, ~module_label, ~core_modules,
  "HC", "classroom_sel", "Classroom Management / Healing Classrooms", "Module", 2,
  "READING", "reading", "Building Strong Readers", "Module", 2,
  "MATH", "maths", "Math for Every Learner", "Lesson", 2,
  "AIL", "active_inclusive", "Active & Inclusive Learning", "Module", 3,
  "SAFEGUARDING", "keeping_children_safe", "Keeping Children Safe", "Module", 3,
  "TWB", "wellbeing", "Teacher Wellbeing", "Module", 4
)

catalogue <- modules %>%
  mutate(
    id_prefix = str_extract(module_id, "^[A-Z]+"),
    module_number = str_extract(module_id, "(?<=_M)[0-9]+") %>% as.integer()
  ) %>%
  left_join(course_lookup, by = "id_prefix") %>%
  mutate(
    # Core = must be done in order. The rest are deep dives, unlocked in any order
    tier = if_else(module_number <= core_modules, "core", "deep_dive"),
    # Does the same file exist in v3, and is it byte-identical?
    in_v3 = file.exists(file.path(v3_dir, source_file)),
    identical_to_v3 = map2_lgl(
      source_file,
      in_v3,
      ~ .y && unname(tools::md5sum(file.path(v4_dir, .x))) == unname(tools::md5sum(file.path(v3_dir, .x)))
    ),
    source_commit = v4_commit
  ) %>%
  arrange(lineage_id, module_number) %>%
  select(
    lineage_id, course_name, module_id, module_label, module_number, title, tier,
    duration_target, unlock_requires, unlocks, quiz_pass,
    in_v3, identical_to_v3, source_file, source_commit
  )

# Checks before writing: 31 modules, no duplicate ids, no missing ids or titles
stopifnot(
  nrow(catalogue) == length(module_files),
  n_distinct(catalogue$module_id) == nrow(catalogue),
  !any(is.na(catalogue$module_id)),
  !any(is.na(catalogue$title)),
  !any(is.na(catalogue$lineage_id))
)

write_csv(catalogue, out_path)
cat("wrote", nrow(catalogue), "rows to", out_path, "\n")
catalogue %>%
  count(lineage_id, tier, name = "n_modules") %>%
  print()
catalogue %>%
  count(in_v3, identical_to_v3, name = "n_modules") %>%
  print()
