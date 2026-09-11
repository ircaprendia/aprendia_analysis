suppressMessages(library(tidyverse))
cm <- read_csv("data/clean_message_data.csv", show_col_types = FALSE) %>% select(message_id, message)
df <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE)

fb <- df %>%
  filter(event_type == "quiz_question_feedback", value == "not_quite") %>%
  left_join(cm, by = c("source_message_id" = "message_id"))

new_openers <- "^\\s*(good try|good effort|nice try|close|almost there|not exactly)!"
fb <- fb %>% mutate(via_new = str_detect(message %||% "", regex(new_openers, ignore_case = TRUE)))

cat("not_quite total:", nrow(fb),
    "| via NEW openers:", sum(fb$via_new, na.rm = TRUE),
    "| via old:", sum(!fb$via_new, na.rm = TRUE), "\n\n")

set.seed(77)
samp <- fb %>% filter(via_new) %>%
  slice_sample(n = min(30, sum(fb$via_new, na.rm = TRUE))) %>%
  transmute(source_message_id, msg = str_squish(str_sub(message, 1, 220)))
write_csv(samp, "/private/tmp/claude-501/-Users-philipblue-Documents-RStudio-irc-aprendia/3a578a67-bf05-4193-b1ea-425eaf39cd70/scratchpad/qf1_recheck.csv")
cat("wrote", nrow(samp), "rows\n")
