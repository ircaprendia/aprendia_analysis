# QC-040 — does session truncation recur, or concentrate at first use
# Pre-registered spec: ai_led_analysis/qual_quant_synthesis/phase5_specs.csv, row QC-040
# Run from repo root.
#
# ST-1 applies decisively: the 90-minute session boundary defines what counts as
# mid-flow. Everything here is computed fresh from the current definition and
# must never be set against published session figures.

suppressMessages({
  library(data.table)
  library(dplyr)
})

out <- function(...) cat(..., "\n", sep = "")
set.seed(20260903)

# ---------------------------------------------------------------
# Derive final-message direction. Not a stored column.
# session_id is a per-contact index, so the key is contact_id + session_id.
# ---------------------------------------------------------------
msg <- fread("data/nigeria/clean_message_data.csv",
             select = c("contact_id", "session_id", "direction", "time_corrected",
                        "message", "message_num"),
             showProgress = FALSE)

out("messages: ", nrow(msg), "; distinct contact+session: ",
    uniqueN(msg[, .(contact_id, session_id)]))

setorder(msg, contact_id, session_id, time_corrected, message_num)

sess_msg <- msg[, .(
  n_msg = .N,
  n_in = sum(direction == "Incoming"),
  last_direction = direction[.N],
  last_message = message[.N],
  first_time = time_corrected[1]
), by = .(contact_id, session_id)]

sess_msg[, truncated := last_direction == "Outgoing" & n_in >= 2]

out("\nsessions reconstructed from messages: ", nrow(sess_msg))
out("truncated sessions: ", sum(sess_msg$truncated),
    " (", round(100 * mean(sess_msg$truncated), 1), "% of all sessions)")

# ---------------------------------------------------------------
# Attach session_start from session_data so the ordinal is built on the
# pipeline's own session ordering.
# ---------------------------------------------------------------
ses <- fread("data/nigeria/session_data.csv",
             select = c("contact_id", "session_id", "session_start",
                        "start_direction"),
             showProgress = FALSE)

d <- merge(sess_msg, ses, by = c("contact_id", "session_id"), all.x = TRUE)
out("sessions with no session_data row: ", sum(is.na(d$session_start)))
d <- d[!is.na(session_start)]

setorder(d, contact_id, session_start)
d[, ordinal := seq_len(.N), by = contact_id]

# ---------------------------------------------------------------
# (a) Per-teacher truncation share.
# ---------------------------------------------------------------
teacher <- d[, .(
  n_sessions = .N,
  n_truncated = sum(truncated),
  trunc_share = mean(truncated)
), by = contact_id]

out("\n== (a) per-teacher truncation share ==")
out("teachers: ", nrow(teacher))
print(summary(teacher$trunc_share))
out("\ndecile distribution of per-teacher truncation share:")
print(round(quantile(teacher$trunc_share, probs = seq(0, 1, 0.1)), 3))
out("\nshare of teachers with truncation share >= 0.25: ",
    round(100 * mean(teacher$trunc_share >= 0.25), 1), "%")
out("share of teachers with truncation share >= 0.50: ",
    round(100 * mean(teacher$trunc_share >= 0.50), 1), "%")
out("share of teachers with zero truncated sessions: ",
    round(100 * mean(teacher$n_truncated == 0), 1), "%")

out("\nrestricted to teachers with >=5 sessions:")
t5 <- teacher[n_sessions >= 5]
out("  teachers: ", nrow(t5), "; mean share: ", round(mean(t5$trunc_share), 3),
    "; median: ", round(median(t5$trunc_share), 3))

# ---------------------------------------------------------------
# (b) Truncation share by session ordinal, with the teacher count
#     behind each point so a thin tail cannot drive it.
# ---------------------------------------------------------------
out("\n== (b) truncation share by session ordinal ==")
ord <- d[, .(
  teachers = .N,
  truncated = sum(truncated),
  trunc_share = round(mean(truncated), 3)
), by = ordinal][order(ordinal)]
print(as.data.frame(head(ord, 30)))

out("\nordinal bands:")
d[, band := cut(ordinal, breaks = c(0, 1, 2, 3, 5, 10, 20, 50, Inf),
                labels = c("1", "2", "3", "4-5", "6-10", "11-20", "21-50", "51+"))]
band <- d[, .(
  sessions = .N,
  teachers = uniqueN(contact_id),
  trunc_share = round(mean(truncated), 3)
), by = band][order(band)]
print(as.data.frame(band))

# ---------------------------------------------------------------
# untestable_if check. On a sample of truncated sessions, is the final
# bot message a question / menu / prompt, or a closing statement?
# ---------------------------------------------------------------
out("\n== untestable_if check: final bot message on 40 sampled truncated sessions ==")
samp <- d[truncated == TRUE][sample(.N, 40)]
samp[, tail_txt := substr(gsub("[\r\n]+", " ", last_message), 1, 160)]
samp[, ends_question := grepl("\\?[^A-Za-z0-9]{0,4}$", trimws(last_message))]
samp[, has_prompt := grepl("\\?|reply|type |choose|select|option|a\\)|1\\uFE0F\\u20E3|which|would you like",
                           last_message, ignore.case = TRUE)]
out("of 40 sampled: ends with a question mark: ", sum(samp$ends_question),
    "; contains a question/menu/prompt cue anywhere: ", sum(samp$has_prompt))
for (i in seq_len(15)) out("  [", i, "] ", samp$tail_txt[i])

# ---------------------------------------------------------------
# Pre-registered criterion.
# ---------------------------------------------------------------
out("\n== pre-registered criterion ==")
out("supports_if: truncation share flat or RISING across session ordinal")
out("            and non-trivial for a substantial share of teachers")
out("refutes_if: truncation concentrates in FIRST sessions and falls sharply")
out("\nordinal 1 share: ", ord$trunc_share[ord$ordinal == 1])
out("ordinal 2 share: ", ord$trunc_share[ord$ordinal == 2])
out("mean share over ordinals 6-10: ", band$trunc_share[band$band == "6-10"])
out("mean share over ordinals 21-50: ", band$trunc_share[band$band == "21-50"])
