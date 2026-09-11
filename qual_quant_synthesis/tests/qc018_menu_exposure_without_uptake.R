# QC-018 — menu exposure without course uptake among the demonstrably active
# Pre-registered spec: ai_led_analysis/qual_quant_synthesis/phase5_specs.csv, row QC-018
# Run from repo root: Rscript ai_led_analysis/qual_quant_synthesis/tests/qc018_menu_exposure_without_uptake.R

suppressMessages({
  library(data.table)
  library(dplyr)
})

out <- function(...) cat(..., "\n", sep = "")

# ---------------------------------------------------------------
# Step 1. Settle the exposure marker by inspecting direction first,
# exactly as the spec requires before the test runs.
# Clarification carried from the parent brief: exposure = the bot
# presenting the menu, so the exposure base is the Outgoing side.
# ---------------------------------------------------------------
msg <- fread(
  "data/nigeria/clean_message_data.csv",
  select = c("contact_id", "direction", "time_corrected", "select_course", "given_options"),
  showProgress = FALSE
)

out("== marker direction distribution ==")
print(table(msg$direction, msg$select_course, dnn = c("direction", "select_course")))
print(table(msg$direction, msg$given_options, dnn = c("direction", "given_options")))

# select_course is str_starts(message, "Course Selection") with no direction
# filter. It fires 1,061 times Incoming (the teacher's own button press) and
# only 5 times Outgoing. It cannot serve as an exposure marker.
# The spec's stated fallback therefore applies: use given_options.
exposure <- msg[given_options == 1 & direction == "Outgoing"]
out("\nexposure marker used: given_options (Outgoing)")
out("exposure messages: ", nrow(exposure))
out("exposed teachers: ", uniqueN(exposure$contact_id))

first_exposure <- exposure %>%
  group_by(contact_id) %>%
  summarise(
    first_exposure = min(time_corrected),
    .groups = "drop"
  )

rm(msg, exposure); invisible(gc())

# ---------------------------------------------------------------
# Step 2. Course uptake after first exposure, from the event schema.
# ---------------------------------------------------------------
ev <- fread("data/nigeria/event_schema.csv",
            select = c("contact_id", "event_type", "event_date"),
            showProgress = FALSE)

course_starts <- ev[event_type == "course_start"]

# ---------------------------------------------------------------
# Step 3. Subsequent teacher-initiated activity, from session data.
# ---------------------------------------------------------------
ses <- fread("data/nigeria/session_data.csv",
             select = c("contact_id", "session_id", "session_start", "start_direction"),
             showProgress = FALSE)

# ---------------------------------------------------------------
# Step 4. Collapse to one row per exposed teacher.
# ---------------------------------------------------------------
teacher <- first_exposure %>%
  left_join(
    course_starts %>%
      group_by(contact_id) %>%
      summarise(
        last_course_start = max(event_date),
        n_course_start = n(),
        .groups = "drop"
      ),
    by = "contact_id"
  ) %>%
  rowwise() %>%
  ungroup()

# any course_start strictly after first exposure
cs_after <- course_starts %>%
  inner_join(first_exposure, by = "contact_id") %>%
  filter(event_date > first_exposure) %>%
  group_by(contact_id) %>%
  summarise(
    started_course = TRUE,
    .groups = "drop"
  )

# teacher-initiated sessions strictly after first exposure
act_after <- ses %>%
  filter(start_direction == "Incoming") %>%
  inner_join(first_exposure, by = "contact_id") %>%
  filter(session_start > first_exposure) %>%
  group_by(contact_id) %>%
  summarise(
    n_incoming_after = n(),
    .groups = "drop"
  )

teacher <- first_exposure %>%
  left_join(cs_after, by = "contact_id") %>%
  left_join(act_after, by = "contact_id") %>%
  mutate(
    started_course = coalesce(started_course, FALSE),
    n_incoming_after = coalesce(n_incoming_after, 0L),
    remained_active = n_incoming_after >= 2
  )

# ---------------------------------------------------------------
# Step 5. Output — the cross-tabulation the spec asks for.
# ---------------------------------------------------------------
out("\n== teacher cross-tabulation: started-any-course x remained-active ==")
xt <- teacher %>%
  count(started_course, remained_active) %>%
  mutate(share_of_exposed = n / sum(n))
print(as.data.frame(xt))

n_exposed <- nrow(teacher)
n_never_active <- sum(!teacher$started_course & teacher$remained_active)
n_active <- sum(teacher$remained_active)

out("\nexposed teachers: ", n_exposed)
out("never started a course AND remained active (>=2 incoming sessions): ", n_never_active)
out("  share of all exposed: ", round(100 * n_never_active / n_exposed, 1), "%")
out("  share of exposed who remained active: ", round(100 * n_never_active / n_active, 1), "%")
out("never started a course at all: ", sum(!teacher$started_course),
    " (", round(100 * mean(!teacher$started_course), 1), "%)")
out("of the never-starters, share also inactive (<2 incoming sessions after): ",
    round(100 * mean(!teacher$remained_active[!teacher$started_course]), 1), "%")

out("\ndistribution of subsequent teacher-initiated sessions among never-starters:")
print(summary(teacher$n_incoming_after[!teacher$started_course]))

# ---------------------------------------------------------------
# Step 6. Pre-registered criterion.
# supports_if: "A majority of menu-exposed teachers never start any course
# while showing 2 or more subsequent teacher-initiated sessions."
# ---------------------------------------------------------------
out("\n== pre-registered criterion ==")
out("supports_if majority (>50%) of exposed never start while >=2 subsequent incoming sessions")
out("observed: ", round(100 * n_never_active / n_exposed, 1), "% -> ",
    ifelse(n_never_active / n_exposed > 0.5, "SUPPORTS", "does NOT meet supports_if"))
out("refutes_if most exposed go on to start a course, OR never-starters are also inactive")
out("  share of exposed starting a course: ", round(100 * mean(teacher$started_course), 1), "%")
out("  share of never-starters who are inactive: ",
    round(100 * mean(!teacher$remained_active[!teacher$started_course]), 1), "%")
