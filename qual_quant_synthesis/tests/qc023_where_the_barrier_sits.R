# QC-023 — does non-uptake sit before content exposure or after it
# Pre-registered spec: ai_led_analysis/qual_quant_synthesis/phase5_specs.csv, row QC-023
# Same exposure population as QC-018. Run from repo root.

suppressMessages({
  library(data.table)
  library(dplyr)
})

out <- function(...) cat(..., "\n", sep = "")

cut_date <- as.POSIXct("2026-08-31 23:59:59", tz = "UTC")

# ---------------------------------------------------------------
# Exposure population, identical construction to QC-018.
# ---------------------------------------------------------------
msg <- fread(
  "data/nigeria/clean_message_data.csv",
  select = c("contact_id", "direction", "time_corrected", "given_options"),
  showProgress = FALSE
)

first_exposure <- msg[given_options == 1 & direction == "Outgoing"] %>%
  group_by(contact_id) %>%
  summarise(
    first_exposure = min(time_corrected),
    .groups = "drop"
  )

rm(msg); invisible(gc())

out("exposed teachers before restriction: ", nrow(first_exposure))

# Restriction: first exposed at least 60 days before the cut, so group (c)
# has time to appear.
first_exposure <- first_exposure %>%
  filter(first_exposure <= cut_date - 60 * 24 * 3600)

out("exposed teachers first exposed >=60 days before cut: ", nrow(first_exposure))

# ---------------------------------------------------------------
# Course start and progression evidence.
# ---------------------------------------------------------------
ev <- fread("data/nigeria/event_schema.csv",
            select = c("contact_id", "event_type", "event_date"),
            showProgress = FALSE)

started <- ev[event_type == "course_start"] %>%
  inner_join(first_exposure, by = "contact_id") %>%
  filter(event_date > first_exposure) %>%
  group_by(contact_id) %>%
  summarise(started_course = TRUE, .groups = "drop")

# progression signals, all restricted to after first exposure:
#  - 2 or more module_complete events
#  - any module_or_deepdive_complete / deep_dive_complete
#  - any session carrying module_number > 1
mod_ev <- ev[event_type %in% c("module_complete", "module_or_deepdive_complete",
                               "deep_dive_complete")] %>%
  inner_join(first_exposure, by = "contact_id") %>%
  filter(event_date > first_exposure) %>%
  group_by(contact_id) %>%
  summarise(
    n_module_complete = sum(event_type == "module_complete"),
    n_deepdive = sum(event_type != "module_complete"),
    .groups = "drop"
  )

ses <- fread("data/nigeria/session_data.csv",
             select = c("contact_id", "session_start", "module_number"),
             showProgress = FALSE)

mod_num <- ses %>%
  inner_join(first_exposure, by = "contact_id") %>%
  filter(session_start > first_exposure, !is.na(module_number)) %>%
  group_by(contact_id) %>%
  summarise(max_module_number = max(module_number), .groups = "drop")

# ---------------------------------------------------------------
# Three mutually exclusive groups.
# ---------------------------------------------------------------
teacher <- first_exposure %>%
  left_join(started, by = "contact_id") %>%
  left_join(mod_ev, by = "contact_id") %>%
  left_join(mod_num, by = "contact_id") %>%
  mutate(
    started_course = coalesce(started_course, FALSE),
    n_module_complete = coalesce(n_module_complete, 0L),
    n_deepdive = coalesce(n_deepdive, 0L),
    max_module_number = coalesce(max_module_number, 0L),
    progressed = n_module_complete >= 2 | n_deepdive >= 1 | max_module_number > 1,
    group = case_when(
      !started_course ~ "a_never_started",
      started_course & !progressed ~ "b_started_no_further",
      TRUE ~ "c_progressed_beyond_mod1"
    )
  )

out("\n== three-row teacher-count table ==")
tab <- teacher %>%
  count(group) %>%
  mutate(share = n / sum(n))
print(as.data.frame(tab))

n_a <- sum(teacher$group == "a_never_started")
n_b <- sum(teacher$group == "b_started_no_further")
n_c <- sum(teacher$group == "c_progressed_beyond_mod1")

out("\nratio a : (b + c) = ", round(n_a / (n_b + n_c), 3))
out("never-started share: ", round(100 * n_a / nrow(teacher), 1), "%")
out("started-then-abandoned share (group b): ", round(100 * n_b / nrow(teacher), 1), "%")
out("progressed share (group c): ", round(100 * n_c / nrow(teacher), 1), "%")

out("\n== pre-registered criterion ==")
out("supports_if: never-started share clearly exceeds started-then-abandoned share")
out("observed a = ", n_a, " vs b = ", n_b, " -> ",
    ifelse(n_a > n_b, "a exceeds b", "b exceeds or equals a"))
out("refutes_if: started-then-abandoned share dominates")
