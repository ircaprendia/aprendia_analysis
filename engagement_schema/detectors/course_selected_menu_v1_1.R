# course_selected_menu_v1_1: structural detector for course selections made from a
# course-list menu. Supersedes course_selected_menu_v1.R (kept for comparison).
#
# Changes from v1, each structural and none a wording list:
#   1. Menu recognition. A menu is either a single bot message naming 4+ courses, or
#      the prompt "respond to your choice to select a course" that ends a course list
#      sent as one message per course. For the second kind the menu order is read
#      from the single-course messages in the 8 rows before the prompt.
#   2. More than one pick per menu. After a menu, every incoming reply in the next 15
#      rows (until the next menu) is a candidate pick, so a contact who taps one
#      course and then changes their mind yields two events. Picks after the first
#      must be pick-like replies (a digit, a number word or a course name), so a plain
#      "Yes" to "ready to begin?" is not read as a new selection.
#   3. Digit inference. When the first reply after a menu is a single digit and the
#      bot's response names no course, the course is the one at that menu position
#      (`inferred_from_digit`).
#
# Developed after reading 7 missed menu picks from the first labelled wave (E1-E3). That
# wave is therefore no longer a clean test of this version. Score v1_1 on contacts it
# has not seen.
#
# Output: course_selected_menu_v1_1_events.rds in engagement_schema_output.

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
n_rows <- nrow(d)

course_patterns <- c(
  classroom_mgmt = "classroom management|healing classroom",
  reading = "building strong readers",
  maths = "math for every learner",
  active_inclusive = "active (&|and) inclusive",
  keeping_children_safe = "keeping children safe",
  wellbeing = "teacher wellbeing"
)
d[, n_courses := Reduce(`+`, lapply(course_patterns, function(p) as.integer(grepl(p, low))))]

# Course names in order of first appearance in a text
courses_in_order <- function(text) {
  starts <- vapply(course_patterns, function(p) {
    loc <- regexpr(p, text)
    if (loc[1] > 0) as.integer(loc[1]) else NA_integer_
  }, integer(1))
  names(sort(starts[!is.na(starts)]))
}
first_course <- function(text) {
  ord <- courses_in_order(text)
  if (length(ord)) ord[1] else NA_character_
}

# 1. Menu recognition
is_single_menu <- d$direction == "Outgoing" & d$n_courses >= 4
is_prompt_menu <- d$direction == "Outgoing" & grepl("respond to your choice to select a course", d$low)
menu_rows <- which(is_single_menu | is_prompt_menu)
cat("menus:", length(menu_rows), "| single-message:", sum(is_single_menu[menu_rows]),
    "| prompt-ended:", sum(is_prompt_menu[menu_rows] & !is_single_menu[menu_rows]), "\n")

# Menu order: from the menu text itself, or from the single-course messages just before the prompt
menu_order_of <- function(m) {
  if (is_single_menu[m]) return(courses_in_order(d$low[m]))
  js <- seq(max(1, m - 8), m - 1)
  js <- js[d$contact_id[js] == d$contact_id[m] & d$direction[js] == "Outgoing" & d$n_courses[js] == 1]
  unique(map_chr(d$low[js], first_course)) %>% discard(is.na)
}

not_selection_pattern <- paste(
  "hello! i.m aprendia", "chat history has been reset", "please answer using a valid option",
  "main menu", "welcome to the classroom toolkit", "which skill would you like to learn",
  "respond to your choice to select a course",
  sep = "|"
)
confirmation_pattern <- "you.?ve (selected|chosen|picked)|you (selected|chose|have chosen)|thank you for selecting|great choice|excellent choice|switching to"

# Next outgoing row within `within` rows of row i, same contact
next_outgoing <- function(i, within = 3) {
  js <- seq(i + 1, min(i + within, n_rows))
  js <- js[d$contact_id[js] == d$contact_id[i] & d$direction[js] == "Outgoing"]
  if (length(js)) js[1] else NA_integer_
}

events <- vector("list", length(menu_rows))
for (k in seq_along(menu_rows)) {
  m <- menu_rows[k]
  ord <- menu_order_of(m)
  next_menu <- menu_rows[menu_rows > m][1]
  window_end <- min(m + 15, if (is.na(next_menu)) n_rows else next_menu - 1, n_rows)
  js <- if (window_end > m) seq(m + 1, window_end) else integer(0)
  js <- js[d$contact_id[js] == d$contact_id[m]]
  inc <- js[d$direction[js] == "Incoming"]
  picks <- vector("list", length(inc))
  for (p in seq_along(inc)) {
    r <- inc[p]
    reply <- trimws(d$low[r])
    resp <- next_outgoing(r)
    if (is.na(resp)) next
    reply_type <- case_when(
      str_detect(reply, "^[1-9]$") ~ "single_digit",
      str_detect(reply, "^(number|menu number|option)? ?(one|two|three|four|five|six)$") ~ "number_word",
      !is.na(first_course(reply)) ~ "course_name",
      nchar(reply) <= 12 ~ "short_other",
      TRUE ~ "longer_text"
    )
    pick_like <- reply_type %in% c("single_digit", "number_word", "course_name")
    # Picks after the first reply must be pick-like
    if (p > 1 && !pick_like) next
    text <- d$low[resp]
    if (str_detect(text, not_selection_pattern) || d$n_courses[resp] > 3) next
    course <- first_course(text)
    inferred <- FALSE
    if (is.na(course) && p == 1 && reply_type == "single_digit") {
      kth <- as.integer(reply)
      if (kth <= length(ord)) { course <- ord[kth]; inferred <- TRUE }
    }
    if (is.na(course)) next
    # A digit after the first pick is often the answer to some other numbered prompt, so
    # accept it only when the named course is the one at that menu position
    if (p > 1 && reply_type == "single_digit") {
      kth_later <- as.integer(reply)
      if (!(kth_later <= length(ord) && ord[kth_later] == course)) next
    }
    picks[[p]] <- tibble(
      menu_row = m, response_row = resp, pick_index = p, reply_type = reply_type,
      course = course, inferred_from_digit = inferred,
      digit_agrees = if (reply_type == "single_digit") {
        kth2 <- as.integer(reply); kth2 <= length(ord) && ord[kth2] == course
      } else NA,
      confirmation_family = str_detect(text, confirmation_pattern)
    )
  }
  events[[k]] <- bind_rows(picks)
}

events <- bind_rows(events) %>%
  # The same response can be reached from overlapping windows; keep one
  distinct(response_row, .keep_all = TRUE) %>%
  mutate(
    contact_id = d$contact_id[response_row],
    menu_message_num = d$message_num[menu_row],
    event_message_num = d$message_num[response_row],
    date = d$date[response_row],
    era = if_else(str_sub(date, 1, 10) >= "2026-05-01", "current", "legacy")
  ) %>%
  select(
    contact_id, menu_message_num, event_message_num, date, era, course, pick_index,
    reply_type, confirmation_family, inferred_from_digit, digit_agrees
  )

cat("candidate selection events:", nrow(events), "| contacts:", n_distinct(events$contact_id), "\n")
cat("\nBy pick index (1 = first reply after the menu):\n"); print(count(events, pick_index = pmin(pick_index, 3)))
cat("\nInferred from digit (response named no course):", sum(events$inferred_from_digit), "\n")
cat("\nDigit self-check (single-digit replies): named/inferred course = course at that menu position\n")
events %>%
  filter(reply_type == "single_digit") %>%
  count(inferred_from_digit, digit_agrees) %>%
  print()
cat("\nContacts with 2+ events:", sum(table(events$contact_id) > 1), "of", n_distinct(events$contact_id), "\n")

saveRDS(events, file.path(output_dir, "course_selected_menu_v1_1_events.rds"))
cat("wrote", file.path(output_dir, "course_selected_menu_v1_1_events.rds"), "\n")
