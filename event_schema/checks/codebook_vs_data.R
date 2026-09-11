suppressMessages(library(tidyverse))

files <- c(
  "data/clean_message_data.csv","data/session_data.csv","data/session_data_long.csv",
  "data/contacts_data.csv","data/nigeria/contacts_data.csv","data/nigeria/session_data.csv",
  "data/nigeria/event_schema.csv")
actual_cols <- files %>% map(~ names(read_csv(.x, show_col_types=FALSE, n_max=1))) %>%
  unlist() %>% unique()

cb <- read_lines("research/aprendia_codebook_v1.md")
# all backtick-wrapped snake_case tokens mentioned anywhere in the codebook
documented <- str_extract_all(paste(cb, collapse="\n"), "`[a-z][a-z0-9_]{2,}`") %>%
  unlist() %>% str_remove_all("`") %>% unique()

cat("Actual distinct columns across all tables:", length(actual_cols), "\n")
cat("Backtick tokens in codebook:", length(documented), "\n\n")

undocumented <- setdiff(actual_cols, documented)
cat("=== ACTUAL COLUMNS NOT MENTIONED ANYWHERE IN CODEBOOK (", length(undocumented), ") ===\n")
cat(paste(sort(undocumented), collapse=", "), "\n\n")

# event types: codebook vs actual
es <- read_csv("data/nigeria/event_schema.csv", show_col_types=FALSE)
actual_events <- sort(unique(es$event_type))
cat("=== ACTUAL event_type values (", length(actual_events), ") ===\n")
cat(paste(actual_events, collapse=", "), "\n\n")
cat("=== which actual event_types are NOT named in codebook? ===\n")
not_in_cb <- actual_events[!map_lgl(actual_events, ~ any(str_detect(cb, fixed(.x))))]
cat(if(length(not_in_cb)) paste(not_in_cb, collapse=", ") else "(all named)", "\n\n")
cat("=== event_type strings the codebook names but that DON'T exist in data ===\n")
cb_events <- str_extract_all(paste(cb,collapse="\n"), "`[a-z_]+_(reported|selected|complete|delivered|start|changed|interaction|feedback|generated|viewed|attempt|pass|fail)`") %>%
  unlist() %>% str_remove_all("`") %>% unique()
cat(if(length(setdiff(cb_events, actual_events))) paste(sort(setdiff(cb_events, actual_events)), collapse=", ") else "(none)", "\n")
