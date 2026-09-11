# Phase 2 — registry questions "Now" batch, part C
# Q-062 (remainder), Q-037, Q-024. Split from part B after a type fault.

suppressMessages(library(data.table))
options(width = 150)

ct <- fread("data/nigeria/contacts_data.csv")
ev <- fread("data/nigeria/event_schema.csv")

# ================================================================ Q-062
cat("\n================ Q-062 ================\n")

g_ev <- ev[event_type == "gender_reported" & !is.na(value) & value != ""]
gender <- g_ev[, .(gender = value[.N]), by = contact_id]
gg <- merge(ct, gender, by = "contact_id", all.x = TRUE)
gb <- gg[gender %in% c("female", "male")]

cat("\nengagement within cohort, by gender:\n")
print(gb[, .(teachers = .N,
             median_sessions = as.numeric(median(num_sessions)),
             median_msgs = as.numeric(median(num_messages)),
             pct_power = round(100 * mean(cluster_label == "Power users"), 1),
             pct_returned_within_week = round(100 * mean(returned_within_week, na.rm = TRUE), 1)),
         by = .(group, gender)][order(group, gender)])

cat("\nweek-one behaviour by gender:\n")
print(gb[, .(teachers = .N,
             median_wk1_msgs = as.numeric(median(week_one_message_count)),
             median_wk1_sessions = as.numeric(median(week_one_session_count)),
             pct_asked_q_wk1 = round(100 * mean(asked_question_week_one > 0), 1),
             pct_selected_course_wk1 = round(100 * mean(selected_course_week_one > 0), 1)),
         by = gender])

cat("\nquiz flag and module engagement by gender (contacts_data):\n")
print(gb[, .(teachers = .N,
             pct_ever_completed_quiz = round(100 * mean(ever_completed_quiz > 0), 1),
             pct_any_module_start = round(100 * mean((classroom_modules + maths_modules + reading_modules) > 0), 1)),
         by = gender])

cat("\ncourse funnel by gender (event schema, teacher grain):\n")
fun <- ev[, .(
  course_start = any(event_type == "course_start"),
  quiz = any(event_type %in% c("quiz_interaction", "quiz_question_feedback")),
  mod_complete = any(event_type == "module_complete"),
  course_complete = any(event_type == "course_complete")
), by = contact_id]
fun <- merge(fun, gender, by = "contact_id", all.x = TRUE)
fun[, gender_grp := fifelse(is.na(gender), "not reported", gender)]

print(fun[, .(
  teachers = .N,
  starters = sum(course_start),
  pct_start = round(100 * mean(course_start), 1),
  reach_quiz = sum(quiz & course_start),
  pct_quiz_of_starters = round(100 * sum(quiz & course_start) / sum(course_start), 1),
  mod_complete = sum(mod_complete & course_start),
  pct_modcomp_of_starters = round(100 * sum(mod_complete & course_start) / sum(course_start), 1),
  course_complete = sum(course_complete & course_start),
  pct_coursecomp_of_starters = round(100 * sum(course_complete & course_start) / sum(course_start), 1)
), by = gender_grp][order(-teachers)])

cat("\ngender reporting rate is itself an outcome — who reports a gender?\n")
gg[, reported := !is.na(gender)]
print(gg[, .(teachers = .N, pct_reporting_gender = round(100 * mean(reported), 1),
             median_sessions = as.numeric(median(num_sessions))), by = .(group, cluster_label)])

# ================================================================ Q-037
cat("\n\n================ Q-037 ================\n")

qf <- ev[event_type == "quiz_question_feedback"]
cat("quiz_question_feedback events:", nrow(qf),
    "; distinct teachers:", uniqueN(qf$contact_id),
    "; distinct sessions:", uniqueN(paste(qf$contact_id, qf$session_id)), "\n")
cat("rows with no session_id:", sum(is.na(qf$session_id) | qf$session_id == ""), "\n")

cat("\noverall outcome distribution:\n")
print(qf[, .N, by = value][order(-N)][, pct := round(100 * N / sum(N), 1)][])

qf[, sess_key := paste(contact_id, session_id)]
qf <- qf[order(contact_id, session_id, event_date)]
qf[, q_index := seq_len(.N), by = sess_key]
qf[, q_total := .N, by = sess_key]

cat("\nquiz length — questions answered per quiz sitting (contact x session):\n")
len <- qf[, .(n_questions = .N), by = sess_key]
print(len[, .N, by = n_questions][order(n_questions)][, pct := round(100 * N / sum(N), 1)][])
cat("sittings:", nrow(len), " median questions:", median(len$n_questions),
    " mean:", round(mean(len$n_questions), 2),
    " share of sittings with only 1 question:", round(100 * mean(len$n_questions == 1), 1), "%\n")

cat("\ndifficulty by question position within the sitting:\n")
print(qf[q_index <= 6, .(n = .N,
                         pct_correct = round(100 * mean(value == "correct"), 1),
                         pct_almost = round(100 * mean(value == "almost"), 1),
                         pct_not_quite = round(100 * mean(value == "not_quite"), 1)),
         by = q_index][order(q_index)])

cat("\nprobability a question is the last in its sitting, by outcome (abandonment test):\n")
qf[, is_last := q_index == q_total]
print(qf[, .(n = .N, pct_last_in_sitting = round(100 * mean(is_last), 1)), by = value][order(-n)])

cat("\nsame, restricted to sittings of 2+ questions:\n")
print(qf[q_total >= 2, .(n = .N, pct_last_in_sitting = round(100 * mean(is_last), 1)), by = value][order(-n)])

cat("\nteacher-level share correct:\n")
tl <- qf[, .(q = .N, pct_correct = 100 * mean(value == "correct")), by = contact_id]
print(summary(tl$pct_correct))
cat("teachers answering >=3 questions:", sum(tl$q >= 3),
    " their median share correct:", round(median(tl[q >= 3]$pct_correct), 1), "%\n")

cat("\nquiz reach vs course starts (teacher grain, event schema):\n")
cat("course starters:", uniqueN(ev[event_type == "course_start"]$contact_id), "\n")
cat("teachers with any quiz_interaction:", uniqueN(ev[event_type == "quiz_interaction"]$contact_id), "\n")
cat("teachers with any quiz_question_feedback:", uniqueN(qf$contact_id), "\n")
cat("teachers with a module_complete:", uniqueN(ev[event_type == "module_complete"]$contact_id), "\n")

cat("\ndoes doing badly on quiz questions predict not completing a module?\n")
qc <- merge(tl, ev[event_type == "module_complete", .(mod = 1L), by = contact_id],
            by = "contact_id", all.x = TRUE)
qc[is.na(mod), mod := 0L]
qc[, correct_band := cut(pct_correct, c(-Inf, 50, 80, Inf), labels = c("<50%", "50-80%", ">80%"))]
print(qc[, .(teachers = .N, pct_module_complete = round(100 * mean(mod == 1), 1)), by = correct_band][order(correct_band)])

cat("\nquiz sittings per teacher:\n")
print(qf[, .(sittings = uniqueN(sess_key)), by = contact_id][, .N, by = sittings][order(sittings)])

cat("\nQI-2 exposure check — how many quiz feedback events sit in a session the classifier\n")
cat("did NOT call Module progression (a proxy for out-of-course quiz-shaped exchanges)?\n")
sdq <- fread("data/nigeria/session_data.csv",
             select = c("contact_id", "session_id", "session_type", "which_course", "module_number"))
qj <- merge(qf, sdq, by = c("contact_id", "session_id"), all.x = TRUE)
print(qj[, .N, by = session_type][order(-N)])
cat("share of quiz feedback events outside Module progression sessions:",
    round(100 * mean(qj$session_type != "Module progression", na.rm = TRUE), 1), "%\n")

# ================================================================ Q-024
cat("\n\n================ Q-024 ================\n")

msg <- fread("data/nigeria/clean_message_data.csv",
             select = c("contact_id", "session_id", "direction", "hour_num", "weekday", "time_corrected"))
cat("messages read:", nrow(msg), "\n")
print(msg[, .N, by = direction])

cat("\ncalibration: incoming message volume by hour (Lagos-corrected):\n")
print(msg[direction == "Incoming", .N, by = hour_num][order(hour_num)])

msg <- msg[order(contact_id, session_id, time_corrected)]
first_msg <- msg[, .SD[1], by = .(contact_id, session_id),
                 .SDcols = c("direction", "hour_num", "weekday")]
setnames(first_msg, c("direction", "hour_num", "weekday"),
         c("first_direction", "first_hour", "first_weekday"))
rm(msg); gc()

sd <- fread("data/nigeria/session_data.csv",
            select = c("contact_id", "group", "session_id", "started_with_reminder",
                       "cluster_label", "in_msgs_per_session", "msgs_per_session", "session_length"))
sess_key <- merge(sd, first_msg, by = c("contact_id", "session_id"))
cat("\nsessions matched between message data and session data:", nrow(sess_key), "of", nrow(sd), "\n")
print(table(reminder = sess_key$started_with_reminder, first_direction = sess_key$first_direction))

rem <- sess_key[started_with_reminder == TRUE]
rem[, responded := in_msgs_per_session > 0]
cat("\nreminder-started sessions matched:", nrow(rem),
    " overall response rate:", round(100 * mean(rem$responded), 1), "%\n")

cat("\nresponse rate by hour of send:\n")
print(rem[, .(reminders = .N, response_rate = round(100 * mean(responded), 1),
              median_msgs_if_responded = as.numeric(median(msgs_per_session[responded]))),
          by = first_hour][order(first_hour)])

cat("\nresponse rate by weekday of send:\n")
print(rem[, .(reminders = .N, response_rate = round(100 * mean(responded), 1)), by = first_weekday][order(-reminders)])

rem[, hour_band := cut(first_hour, breaks = c(-1, 5, 8, 11, 14, 17, 20, 23),
                       labels = c("00-05", "06-08", "09-11", "12-14", "15-17", "18-20", "21-23"))]
cat("\nresponse rate by hour band:\n")
print(rem[, .(reminders = .N, response_rate = round(100 * mean(responded), 1)), by = hour_band][order(hour_band)])

cat("\nresponse rate by hour band and cluster:\n")
print(dcast(rem[, .(rate = round(100 * mean(responded), 1)), by = .(hour_band, cluster_label)],
            hour_band ~ cluster_label, value.var = "rate"))
print(dcast(rem[, .N, by = .(hour_band, cluster_label)],
            hour_band ~ cluster_label, value.var = "N", fill = 0))

cat("\nwhen do teachers start their own sessions (incoming-first sessions), by hour:\n")
print(sess_key[first_direction == "Incoming", .N, by = first_hour][order(first_hour)])

cat("\nwhen do teachers start their own sessions, by weekday:\n")
print(sess_key[first_direction == "Incoming", .N, by = first_weekday][order(-N)])

cat("\n\n### part C complete\n")
