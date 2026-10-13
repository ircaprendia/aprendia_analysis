# course_selected_menu_v1: structural detector for course selections made from a
# course-list menu.
#
# Rule: the bot sends a menu naming 4+ courses -> the contact replies (within 6
# messages) -> the bot's next message (within 3 rows of the reply) names a course
# and is not itself a menu, a welcome replay or the toolkit welcome. That bot message
# is the candidate selection event.
#
# The rule does not depend on the bot's exact wording, so it is not tuned to any
# labelled sample. It covers the MENU route only. Typed-topic routing, "Suggest a
# Course" and resume prompts do not pass through a menu and need other rules.
#
# Recall-first: events whose response names a course in non-canonical wording are
# kept, flagged by `confirmation_family`, so precision can be checked per tier.
# Self-check: when the reply is a single digit, the course the bot names should be
# the course at that position in the menu (`digit_agrees`).
#
# Output: course_selected_menu_v1_events.rds in engagement_schema_output.

suppressMessages(library(tidyverse))
suppressMessages(library(data.table))

output_dir <- Sys.getenv("engagement_schema_output", unset = "")
if (output_dir == "") stop("Set engagement_schema_output to a directory outside the repo first.")

d <- fread(
  "data/nigeria/clean_message_data.csv",
  select = c("contact_id", "direction", "message", "message_num", "date")
)
d <- d[!is.na(message)][order(contact_id, message_num)]
d[, low := tolower(message)]

# One canonical key per course, in a fixed order
course_patterns <- c(
  classroom_mgmt = "classroom management|healing classroom",
  reading = "building strong readers",
  maths = "math for every learner",
  active_inclusive = "active (&|and) inclusive",
  keeping_children_safe = "keeping children safe",
  wellbeing = "teacher wellbeing"
)

# Number of distinct courses named in each message
d[, n_courses := Reduce(`+`, lapply(course_patterns, function(p) as.integer(grepl(p, low))))]

# Menu = outgoing message naming 4+ courses
d[, is_menu := direction == "Outgoing" & n_courses >= 4]
menu_rows <- which(d$is_menu)

# First course named in a text, as a key (NA if none)
first_course <- function(text) {
  starts <- vapply(course_patterns, function(p) {
    loc <- regexpr(p, text)
    if (loc[1] > 0) as.integer(loc[1]) else NA_integer_
  }, integer(1))
  if (all(is.na(starts))) NA_character_ else names(which.min(starts))
}

# Course order as listed in a menu (position 1 = first course named)
menu_order <- function(text) {
  starts <- vapply(course_patterns, function(p) {
    loc <- regexpr(p, text)
    if (loc[1] > 0) as.integer(loc[1]) else NA_integer_
  }, integer(1))
  names(sort(starts[!is.na(starts)]))
}

# Next row in the same contact, of a given direction, within `within` rows
next_row <- function(i, dir, within) {
  js <- seq(i + 1, min(i + within, nrow(d)))
  js <- js[d$contact_id[js] == d$contact_id[i]]
  js <- js[d$direction[js] == dir]
  if (length(js)) js[1] else NA_integer_
}

# Messages that are not selections even when they name a course
not_selection_pattern <- paste(
  "hello! i.m aprendia", "chat history has been reset", "please answer using a valid option",
  "main menu", "welcome to the classroom toolkit", "which skill would you like to learn",
  sep = "|"
)
# Canonical selection-confirmation wording (a tier flag, not a requirement)
confirmation_pattern <- "you.?ve (selected|chosen|picked)|you (selected|chose|have chosen)|thank you for selecting|great choice|switching to"

reply_row <- vapply(menu_rows, next_row, integer(1), dir = "Incoming", within = 6)
response_row <- vapply(
  seq_along(menu_rows),
  function(k) if (is.na(reply_row[k])) NA_integer_ else next_row(reply_row[k], "Outgoing", 3),
  integer(1)
)

events <- tibble(menu_row = menu_rows, reply_row = reply_row, response_row = response_row) %>%
  filter(!is.na(response_row)) %>%
  mutate(
    contact_id = d$contact_id[response_row],
    menu_message_num = d$message_num[menu_row],
    reply_message_num = d$message_num[reply_row],
    event_message_num = d$message_num[response_row],
    date = d$date[response_row],
    reply_text = trimws(d$low[reply_row]),
    response_text = d$low[response_row],
    n_courses_response = d$n_courses[response_row],
    course = map_chr(response_text, first_course),
    reply_type = case_when(
      str_detect(reply_text, "^[1-9]$") ~ "single_digit",
      str_detect(reply_text, "^(number|menu number|option)? ?(one|two|three|four|five|six)$") ~ "number_word",
      map_lgl(reply_text, ~ !is.na(first_course(.x))) ~ "course_name",
      nchar(reply_text) <= 12 ~ "short_other",
      TRUE ~ "longer_text"
    ),
    confirmation_family = str_detect(response_text, confirmation_pattern),
    excluded_non_selection = str_detect(response_text, not_selection_pattern),
    era = if_else(str_sub(date, 1, 10) >= "2026-05-01", "current", "legacy")
  ) %>%
  # Keep responses that name 1-3 courses and are not menu / welcome / toolkit text
  filter(!is.na(course), n_courses_response <= 3, !excluded_non_selection) %>%
  mutate(
    # Self-check for digit replies: the named course should be at that menu position
    menu_course_order = map(menu_row, ~ menu_order(d$low[.x])),
    digit_agrees = if_else(
      reply_type == "single_digit",
      map2_lgl(reply_text, seq_along(reply_text), function(rep, i) {
        ord <- menu_course_order[[i]]
        k <- as.integer(rep)
        k <= length(ord) && ord[k] == course[i]
      }),
      NA
    )
  ) %>%
  select(
    contact_id, menu_message_num, reply_message_num, event_message_num, date, era,
    course, reply_type, confirmation_family, digit_agrees, n_courses_response
  )

cat("candidate selection events:", nrow(events), "| contacts:", n_distinct(events$contact_id), "\n")
cat("\nBy tier (confirmation wording or not), and reply type:\n")
events %>% count(confirmation_family, reply_type) %>% print()
cat("\nDigit self-check (single-digit replies only): course named = course at that menu position\n")
events %>%
  filter(reply_type == "single_digit") %>%
  count(confirmation_family, digit_agrees) %>%
  group_by(confirmation_family) %>%
  mutate(pct = round(100 * n / sum(n), 1)) %>%
  print()

saveRDS(events, file.path(output_dir, "course_selected_menu_v1_events.rds"))
cat("\nwrote", file.path(output_dir, "course_selected_menu_v1_events.rds"), "\n")
