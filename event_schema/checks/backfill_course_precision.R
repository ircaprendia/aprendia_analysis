suppressMessages(library(tidyverse))
source("functions/event_detection.R")   # module_pattern, module_title_lookup
cm <- read_csv("data/clean_message_data.csv", show_col_types = FALSE) %>% select(message_id, message)
df <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE)

comp <- df %>%
  filter(event_type %in% c("module_complete", "deep_dive_complete"), !is.na(source_version_id)) %>%
  left_join(cm, by = c("source_message_id" = "message_id")) %>%
  mutate(inferred = str_remove(source_version_id, "_v2_current$"))

# "backfilled" = the message names no recognised module title (so the course tag came from
# session context, not the message itself)
comp <- comp %>% mutate(has_title = str_detect(message %||% "", regex(module_pattern, ignore_case = TRUE)))
bf <- comp %>% filter(!has_title)
cat("tagged completions:", nrow(comp), "| backfilled (no title in message):", nrow(bf), "\n\n")

# independent topic signal from the completion message itself
topic <- function(m) {
  m <- m %||% ""
  cl <- str_detect(m, regex("sense of control|belonging|positively framed|positive.{0,12}rule|routines?|safety and predictab|self-worth|healing classroom|co-create", ignore_case = TRUE))
  ma <- str_detect(m, regex("number sense|geometry|operations|measurement|manipulative|place value|math|counting|domain", ignore_case = TRUE))
  re <- str_detect(m, regex("phonolog|phonic|syllable|vocabulary|reading|decod|fluency|comprehension", ignore_case = TRUE))
  we <- str_detect(m, regex("wellbeing|breath|stress|resilience|tension|relax", ignore_case = TRUE))
  hits <- c(classroom_sel = cl, maths = ma, reading = re, wellbeing = we)
  n <- sum(hits)
  if (n == 0) return("none")
  if (n > 1) return("multi")
  names(hits)[which(hits)]
}
bf <- bf %>% rowwise() %>% mutate(topic = topic(message)) %>% ungroup()

cat("=== message-topic vs inferred course (backfilled rows) ===\n")
judge <- bf %>% filter(!topic %in% c("none","multi")) %>% mutate(agree = topic == inferred)
cat("judgeable (single clear topic):", nrow(judge),
    "| agree:", sum(judge$agree), "| disagree:", sum(!judge$agree),
    sprintf(" (%.1f%%)\n", 100*mean(judge$agree)))
cat("unjudgeable — no topic word in message:", sum(bf$topic=="none"),
    "| multi-topic:", sum(bf$topic=="multi"), "\n\n")
cat("=== disagreements (topic -> inferred) ===\n")
judge %>% filter(!agree) %>% count(topic, inferred, sort=TRUE) %>% print()
