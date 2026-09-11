# Phase 2 — registry questions "Now" batch, part B
# Q-024, Q-041, Q-044, Q-062, plus close calls Q-012 and Q-037,
# plus a sensitivity check on the Q-010 restart definition.

suppressMessages({
  library(data.table)
})

options(width = 150)

ct <- fread("data/nigeria/contacts_data.csv")
ev <- fread("data/nigeria/event_schema.csv")

sd <- fread("data/nigeria/session_data.csv", select = c(
  "contact_id", "group", "session_id", "session_start", "start_direction",
  "impl_week", "message_week", "message_day", "msgs_per_session",
  "in_msgs_per_session", "out_msgs_per_session", "session_length",
  "time_since_prev_session", "session_type", "subtype", "module_number",
  "started_with_reminder", "which_course", "interaction_ratio", "cluster_label"
))

# ================================================================ Q-010 sensitivity
cat("\n================ Q-010 sensitivity ================\n")
mstart <- sd[!is.na(module_number) & !is.na(which_course)]
mstart <- mstart[order(contact_id, which_course, module_number, session_start)]
mstart[, start_seq := seq_len(.N), by = .(contact_id, which_course, module_number)]

cat("\nalternative definition — share of teacher x course x module pairs started more than once:\n")
pairs <- mstart[, .(starts = .N), by = .(contact_id, which_course, module_number)]
print(pairs[, .(pairs = .N, repeated = sum(starts > 1),
                pct_repeated = round(100 * mean(starts > 1), 1)), by = which_course][order(-pairs)])

cat("\nalternative definition — share of teachers in each course who ever repeated a module:\n")
print(pairs[, .(ever_repeat = as.integer(any(starts > 1))), by = .(contact_id, which_course)][
  , .(teachers = .N, repeaters = sum(ever_repeat),
      pct = round(100 * mean(ever_repeat), 1)), by = which_course][order(-teachers)])

# ================================================================ Q-041
cat("\n\n================ Q-041 ================\n")

q_narrow <- c("Question asking", "Quick question")
q_wide <- c("Question asking", "Quick question", "Lesson/Content request")

sd2 <- sd[order(contact_id, session_start)]
sd2[, sess_idx := seq_len(.N), by = contact_id]

first_mod <- sd2[session_type == "Module progression", .(first_mod_idx = min(sess_idx)), by = contact_id]
cat("teachers with at least one module-progression session:", nrow(first_mod), "\n")

sd2 <- merge(sd2, first_mod, by = "contact_id")

# what came immediately before the first module session
prev_sess <- sd2[sess_idx == first_mod_idx - 1, .(contact_id, prev_type = session_type)]
cat("\nteachers whose first module session was their very first session:",
    sum(first_mod$first_mod_idx == 1),
    "(", round(100 * mean(first_mod$first_mod_idx == 1), 1), "% )\n")

cat("\nsession type immediately preceding the first module-progression session:\n")
print(prev_sess[, .N, by = prev_type][order(-N)][, pct := round(100 * N / sum(N), 1)][])

# any question session anywhere before the first module session
before <- sd2[sess_idx < first_mod_idx]
any_q <- before[, .(
  any_q_narrow = any(session_type %in% q_narrow),
  any_q_wide = any(session_type %in% q_wide)
), by = contact_id]
any_q <- merge(first_mod[, .(contact_id)], any_q, by = "contact_id", all.x = TRUE)
any_q[is.na(any_q_narrow), `:=`(any_q_narrow = FALSE, any_q_wide = FALSE)]
cat("\nteachers with any question session before their first module session:\n")
cat("  narrow (Question asking / Quick question):", sum(any_q$any_q_narrow),
    "of", nrow(any_q), "=", round(100 * mean(any_q$any_q_narrow), 1), "%\n")
cat("  wide (incl. Lesson/Content request):", sum(any_q$any_q_wide),
    "=", round(100 * mean(any_q$any_q_wide), 1), "%\n")

cat("\nsame, split by cohort:\n")
aq <- merge(any_q, ct[, .(contact_id, group, cluster_label)], by = "contact_id")
print(aq[, .(teachers = .N,
             pct_question_first_narrow = round(100 * mean(any_q_narrow), 1),
             pct_question_first_wide = round(100 * mean(any_q_wide), 1)), by = group])
print(aq[, .(teachers = .N,
             pct_question_first_narrow = round(100 * mean(any_q_narrow), 1)), by = cluster_label])

# ================================================================ Q-044 / Q-012
cat("\n\n================ Q-044 / Q-012 ================\n")

sd2[, cal_week := as.Date(cut(as.Date(session_start), "week"))]
sd2[, cal_month := format(as.Date(session_start), "%Y-%m")]

wk <- sd2[, .(
  teachers = uniqueN(contact_id),
  sessions = .N,
  user_started = sum(start_direction == "Incoming"),
  in_msgs = sum(in_msgs_per_session)
), by = cal_week][order(cal_week)]
cat("\nweekly series, all Nigeria (calendar week starting Monday):\n")
print(wk, nrows = 100)

cat("\nmonthly series, all Nigeria:\n")
print(sd2[, .(teachers = uniqueN(contact_id), sessions = .N,
              user_started = sum(start_direction == "Incoming"),
              in_msgs = sum(in_msgs_per_session)), by = cal_month][order(cal_month)], nrows = 40)

cat("\nmonthly series, Pilot only (a cohort with a full year of history):\n")
print(sd2[group == "Pilot", .(teachers = uniqueN(contact_id), sessions = .N,
                              user_started = sum(start_direction == "Incoming")),
          by = cal_month][order(cal_month)], nrows = 40)

cat("\nQ-012: Pilot weekly active teachers by implementation week (message_week), weeks 1-40:\n")
pw <- sd2[group == "Pilot" & message_week <= 40,
          .(teachers = uniqueN(contact_id), sessions = .N,
            user_started = sum(start_direction == "Incoming")), by = message_week][order(message_week)]
print(pw, nrows = 45)

cat("\nQ-012: Pilot weekly active teachers by message_week and cluster:\n")
print(dcast(sd2[group == "Pilot" & message_week <= 40, .(teachers = uniqueN(contact_id)),
                by = .(message_week, cluster_label)],
            message_week ~ cluster_label, value.var = "teachers", fill = 0), nrows = 45)

cat("\nQ-012: what calendar dates do Pilot message_weeks 14-20 fall in?\n")
print(sd2[group == "Pilot" & message_week %in% 12:22,
          .(first_date = min(as.Date(session_start)), last_date = max(as.Date(session_start))),
          by = message_week][order(message_week)])

cat("\nQ-012: Pilot weekly actives by calendar week around Nov 2025 - Feb 2026:\n")
print(sd2[group == "Pilot" & cal_week >= as.Date("2025-10-01") & cal_week <= as.Date("2026-03-01"),
          .(teachers = uniqueN(contact_id), sessions = .N,
            user_started = sum(start_direction == "Incoming")), by = cal_week][order(cal_week)], nrows = 30)

# ================================================================ Q-062
cat("\n\n================ Q-062 ================\n")

g_ev <- ev[event_type == "gender_reported" & !is.na(value) & value != ""]
gender <- g_ev[, .(gender = value[.N]), by = contact_id]   # last reported value
cat("teachers with an event-level gender:", nrow(gender), "of", nrow(ct), "contacts\n")
print(gender[, .N, by = gender][order(-N)])

gg <- merge(ct, gender, by = "contact_id", all.x = TRUE)
gg[, gender_grp := fifelse(is.na(gender), "not reported", gender)]

cat("\ncross-check against the binary `female` flag in contacts_data:\n")
print(table(event_gender = gg$gender_grp, female_flag = gg$female, useNA = "ifany"))

gb <- gg[gender %in% c("female", "male")]
cat("\nanalysis population (event-level female or male):", nrow(gb), "\n")

cat("\nreach by cohort and gender:\n")
print(dcast(gb[, .N, by = .(group, gender)], group ~ gender, value.var = "N", fill = 0))
print(gg[, .(n = .N, pct_reported = round(100 * mean(!is.na(gender)), 1)), by = group])

cat("\nengagement and retention by gender:\n")
print(gb[, .(
  teachers = .N,
  median_msgs = median(num_messages),
  mean_msgs = round(mean(num_messages), 1),
  median_sessions = median(num_sessions),
  pct_power = round(100 * mean(cluster_label == "Power users"), 1),
  median_churn = median(churn_count),
  pct_ever_reactivated = round(100 * mean(reactivate_count > 0), 1),
  pct_returned_within_week = round(100 * mean(returned_within_week, na.rm = TRUE), 1)
), by = gender])

cat("\nsame, within cohort:\n")
print(gb[, .(teachers = .N, median_sessions = median(num_sessions),
             pct_power = round(100 * mean(cluster_label == "Power users"), 1)),
         by = .(group, gender)][order(group, gender)])

cat("\ncourse funnel by gender (event schema, teacher grain):\n")
fun <- ev[, .(
  course_start = any(event_type == "course_start"),
  quiz = any(event_type %in% c("quiz_interaction", "quiz_question_feedback")),
  mod_complete = any(event_type == "module_complete"),
  course_complete = any(event_type == "course_complete")
), by = contact_id]
fun <- merge(fun, gender, by = "contact_id", all.x = TRUE)
fun[, gender_grp := fifelse(is.na(gender), "not reported", gender)]
print(fun[gender %in% c("female", "male"), .(
  teachers = .N,
  starters = sum(course_start),
  pct_start = round(100 * mean(course_start), 1),
  reach_quiz = sum(quiz),
  pct_quiz_of_starters = round(100 * sum(quiz & course_start) / sum(course_start), 1),
  mod_complete = sum(mod_complete),
  pct_modcomp_of_starters = round(100 * sum(mod_complete & course_start) / sum(course_start), 1),
  course_complete = sum(course_complete),
  pct_coursecomp_of_starters = round(100 * sum(course_complete & course_start) / sum(course_start), 1)
), by = gender])

cat("\nfunnel for the not-reported group, for comparison:\n")
print(fun[gender_grp == "not reported", .(
  teachers = .N, starters = sum(course_start),
  pct_quiz_of_starters = round(100 * sum(quiz & course_start) / sum(course_start), 1))])

# ================================================================ Q-037
cat("\n\n================ Q-037 ================\n")

qf <- ev[event_type == "quiz_question_feedback"]
cat("quiz_question_feedback events:", nrow(qf),
    "; distinct teachers:", uniqueN(qf$contact_id),
    "; distinct sessions:", uniqueN(paste(qf$contact_id, qf$session_id)), "\n")

cat("\noverall outcome distribution:\n")
print(qf[, .N, by = value][order(-N)][, pct := round(100 * N / sum(N), 1)][])

qf[, sess_key := paste(contact_id, session_id)]
qf <- qf[order(contact_id, session_id, event_date)]
qf[, q_index := seq_len(.N), by = sess_key]
qf[, q_total := .N, by = sess_key]

cat("\nquiz length — questions answered per quiz sitting (session):\n")
len <- qf[, .(n_questions = .N), by = sess_key]
print(len[, .N, by = n_questions][order(n_questions)][, pct := round(100 * N / sum(N), 1)][])
cat("median questions per sitting:", median(len$n_questions),
    " mean:", round(mean(len$n_questions), 2), "\n")

cat("\ndifficulty by question position within the sitting:\n")
print(qf[q_index <= 6, .(n = .N,
                         pct_correct = round(100 * mean(value == "correct"), 1),
                         pct_not_quite = round(100 * mean(value == "not_quite"), 1)),
         by = q_index][order(q_index)])

cat("\nis a wrong answer followed by abandonment? probability the question is the last in the sitting:\n")
qf[, is_last := q_index == q_total]
print(qf[, .(n = .N, pct_last_in_sitting = round(100 * mean(is_last), 1)), by = value][order(-n)])

cat("\nteacher-level difficulty: share correct per teacher\n")
tl <- qf[, .(q = .N, pct_correct = 100 * mean(value == "correct")), by = contact_id]
print(summary(tl$pct_correct))
cat("teachers answering >=3 questions:", sum(tl$q >= 3), "\n")
print(tl[q >= 3, .(median_pct_correct = round(median(pct_correct), 1))])

cat("\nquiz reach vs course starts (teacher grain, event schema):\n")
cat("course starters:", uniqueN(ev[event_type == "course_start"]$contact_id), "\n")
cat("teachers with any quiz_interaction:", uniqueN(ev[event_type == "quiz_interaction"]$contact_id), "\n")
cat("teachers with any quiz_question_feedback:", uniqueN(qf$contact_id), "\n")
cat("teachers with a module_complete:", uniqueN(ev[event_type == "module_complete"]$contact_id), "\n")

cat("\ndo teachers who answer questions go on to complete a module?\n")
qc <- merge(qf[, .(q = .N, pct_correct = mean(value == "correct")), by = contact_id],
            ev[event_type == "module_complete", .(mod = 1L), by = contact_id],
            by = "contact_id", all.x = TRUE)
qc[is.na(mod), mod := 0L]
qc[, correct_band := cut(pct_correct, c(-Inf, 0.5, 0.8, Inf), labels = c("<50%", "50-80%", ">80%"))]
print(qc[, .(teachers = .N, pct_module_complete = round(100 * mean(mod == 1), 1)), by = correct_band][order(correct_band)])

cat("\nquiz sittings per teacher:\n")
print(qf[, .(sittings = uniqueN(sess_key)), by = contact_id][, .N, by = sittings][order(sittings)])

# ================================================================ Q-024
cat("\n\n================ Q-024 ================\n")

msg <- fread("data/nigeria/clean_message_data.csv",
             select = c("contact_id", "session_id", "direction", "hour_num", "weekday", "time_corrected"))
cat("messages read:", nrow(msg), "\n")
print(msg[, .N, by = direction])

cat("\ncalibration: overall message volume by hour (Lagos-corrected):\n")
print(msg[, .N, by = hour_num][order(hour_num)])
cat("\nincoming messages by hour:\n")
print(msg[direction == "Incoming", .N, by = hour_num][order(hour_num)])

msg <- msg[order(contact_id, session_id, time_corrected)]
first_msg <- msg[, .SD[1], by = .(contact_id, session_id),
                 .SDcols = c("direction", "hour_num", "weekday", "time_corrected")]
setnames(first_msg, c("direction", "hour_num", "weekday"),
         c("first_direction", "first_hour", "first_weekday"))

sess_key <- merge(sd[, .(contact_id, session_id, started_with_reminder, cluster_label, group,
                         in_msgs_per_session, msgs_per_session, session_length)],
                  first_msg, by = c("contact_id", "session_id"))
cat("\nsessions matched between message data and session data:", nrow(sess_key),
    "of", nrow(sd), "\n")
print(table(sess_key$started_with_reminder, sess_key$first_direction))

rem <- sess_key[started_with_reminder == TRUE]
rem[, responded := in_msgs_per_session > 0]
cat("\nreminder-started sessions matched:", nrow(rem),
    " overall response rate:", round(100 * mean(rem$responded), 1), "%\n")

cat("\nresponse rate by hour of send:\n")
print(rem[, .(reminders = .N, response_rate = round(100 * mean(responded), 1),
              median_msgs_if_responded = median(msgs_per_session[responded])),
          by = first_hour][order(first_hour)])

cat("\nresponse rate by weekday of send:\n")
print(rem[, .(reminders = .N, response_rate = round(100 * mean(responded), 1))
         , by = first_weekday][order(-reminders)])

cat("\nresponse rate by hour band:\n")
rem[, hour_band := cut(first_hour, breaks = c(-1, 5, 8, 11, 14, 17, 20, 23),
                       labels = c("00-05", "06-08", "09-11", "12-14", "15-17", "18-20", "21-23"))]
print(rem[, .(reminders = .N, response_rate = round(100 * mean(responded), 1)),
          by = hour_band][order(hour_band)])

cat("\nresponse rate by hour band and cluster:\n")
print(dcast(rem[, .(rate = round(100 * mean(responded), 1)), by = .(hour_band, cluster_label)],
            hour_band ~ cluster_label, value.var = "rate"))
print(dcast(rem[, .N, by = .(hour_band, cluster_label)],
            hour_band ~ cluster_label, value.var = "N", fill = 0))

cat("\nfor contrast, when do teachers start their own sessions (incoming-first sessions) by hour:\n")
print(sess_key[first_direction == "Incoming", .N, by = first_hour][order(first_hour)])

cat("\n\n### part B complete\n")
