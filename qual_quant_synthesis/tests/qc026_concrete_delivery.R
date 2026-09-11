# QC-026 — do problem-bringing sessions end with a discrete deliverable
# Pre-registered spec: ai_led_analysis/qual_quant_synthesis/phase5_specs.csv, row QC-026
# Run from repo root.

suppressMessages({
  library(data.table)
  library(dplyr)
})

out <- function(...) cat(..., "\n", sep = "")

delivery_types <- c("energizer_delivered", "toolkit_content_delivered",
                    "challenge_delivered", "wellbeing_moment_delivered")

problem_subtypes <- c("Classroom management", "Student support")

# ---------------------------------------------------------------
# Confirm exact subtype labels before filtering, as the spec requires.
# ---------------------------------------------------------------
ses <- fread("data/nigeria/session_data.csv",
             select = c("contact_id", "session_id", "session_start", "subtype",
                        "start_direction"),
             showProgress = FALSE)

out("== subtype tabulation ==")
print(sort(table(ses$subtype), decreasing = TRUE))

# session_id is NOT globally unique - 279 distinct values over 56,950 sessions.
# It is a per-contact index. All joins therefore use contact_id + session_id.
out("\nsession_id distinct values: ", uniqueN(ses$session_id),
    " over ", nrow(ses), " sessions; contact_id+session_id distinct: ",
    uniqueN(ses[, .(contact_id, session_id)]))

problem_sessions <- ses %>%
  filter(subtype %in% problem_subtypes)

out("\nproblem-bringing sessions: ", nrow(problem_sessions))
out("teachers with >=1 problem-bringing session: ", n_distinct(problem_sessions$contact_id))

# ---------------------------------------------------------------
# Delivery events.
# ---------------------------------------------------------------
ev <- fread("data/nigeria/event_schema.csv",
            select = c("contact_id", "event_type", "event_date", "session_id"),
            showProgress = FALSE)

deliv <- ev %>%
  filter(event_type %in% delivery_types, !is.na(session_id))

out("\ndelivery events total: ", nrow(deliv))
print(table(deliv$event_type))
out("delivery events with a session_id: ", nrow(deliv))
out("first appearance by type:")
print(deliv %>% group_by(event_type) %>%
        summarise(first = min(event_date), last = max(event_date), .groups = "drop"))

# ---------------------------------------------------------------
# untestable_if check: do the detectors fire mostly OUTSIDE
# problem-bringing sessions?
# ---------------------------------------------------------------
deliv_ctx <- deliv %>%
  left_join(ses %>% select(contact_id, session_id, subtype),
            by = c("contact_id", "session_id"))

out("\n== subtype context of delivery events (untestable_if check) ==")
ctx <- deliv_ctx %>%
  mutate(subtype = ifelse(is.na(subtype) | subtype == "", "(unmatched/blank)", subtype)) %>%
  count(subtype, sort = TRUE) %>%
  mutate(share = round(100 * n / sum(n), 1))
print(as.data.frame(ctx))

share_in_problem <- deliv_ctx %>%
  summarise(s = mean(subtype %in% problem_subtypes, na.rm = FALSE)) %>%
  pull(s)
out("share of delivery events landing inside a problem-bringing session: ",
    round(100 * share_in_problem, 1), "%")

# ---------------------------------------------------------------
# Primary rate: teacher grain.
# ---------------------------------------------------------------
sessions_with_delivery <- problem_sessions %>%
  inner_join(deliv %>% distinct(contact_id, session_id) %>%
               mutate(has_delivery = TRUE),
             by = c("contact_id", "session_id"))

teachers_problem <- problem_sessions %>% distinct(contact_id)
teachers_delivered <- sessions_with_delivery %>% distinct(contact_id)

n_t <- nrow(teachers_problem)
n_td <- nrow(teachers_delivered)

out("\n== PRIMARY (teacher grain) ==")
out("teachers with >=1 problem-bringing session: ", n_t)
out("of whom >=1 concrete-delivery event inside such a session: ", n_td)
out("primary rate: ", round(100 * n_td / n_t, 1), "%")

# ---------------------------------------------------------------
# Secondary rate: session grain. Reported separately, never substituted.
# ---------------------------------------------------------------
n_s <- nrow(problem_sessions)
n_sd <- nrow(sessions_with_delivery)
out("\n== SECONDARY (session grain, reported as secondary) ==")
out("problem-bringing sessions: ", n_s)
out("of which carry a delivery event: ", n_sd)
out("secondary rate: ", round(100 * n_sd / n_s, 1), "%")

# ---------------------------------------------------------------
# Pre-registered criterion.
# ---------------------------------------------------------------
out("\n== pre-registered criterion ==")
out("supports_if: a MAJORITY of teachers who bring a classroom-management or")
out("student-support problem receive at least one concrete strategy event in such a session")
out("observed primary rate ", round(100 * n_td / n_t, 1), "% -> ",
    ifelse(n_td / n_t > 0.5, "SUPPORTS", "does NOT meet supports_if"))
out("refutes_if: concrete delivery is rare among problem-bringing sessions")
out("untestable_if: detectors fire mostly outside problem-bringing sessions")
out("  observed ", round(100 * share_in_problem, 1),
    "% of delivery events land inside a problem-bringing session")

# ---------------------------------------------------------------
# POST-HOC DIAGNOSTICS. These do not change the test or its verdict.
# They exist only to inform the spec's own untestable_if judgement,
# which asks whether the detectors capture pushed content rather than
# responses to requests. Recorded as diagnostics, not as results.
# ---------------------------------------------------------------
out("\n== post-hoc diagnostics (do not alter the verdict) ==")

# D1. Base rate. What share of ALL sessions are problem-bringing?
base_rate <- n_s / nrow(ses)
out("D1. problem-bringing sessions as a share of all sessions: ",
    round(100 * base_rate, 2), "%")
out("    delivery events landing in one: ", round(100 * share_in_problem, 2), "%")
out("    enrichment ratio (observed / base): ", round(share_in_problem / base_rate, 2))
out("    subtype is blank for ", round(100 * mean(is.na(ses$subtype) | ses$subtype == ""), 1),
    "% of all sessions - the classifier labels only a minority")

# D2. Temporal overlap. Three of the four detectors only exist from May 2026.
out("\nD2. problem-bringing sessions by month vs delivery-event window")
pm <- problem_sessions %>%
  mutate(mo = format(session_start, "%Y-%m")) %>%
  count(mo)
print(as.data.frame(pm))
out("    share of problem-bringing sessions on or after 2026-05-01: ",
    round(100 * mean(problem_sessions$session_start >=
                       as.POSIXct("2026-05-01", tz = "UTC")), 1), "%")
