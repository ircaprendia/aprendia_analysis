# Phase 2 — registry questions, "Now" priority batch (plus Q-012 and Q-037 close calls)
# Writes numbers consumed by findings/registry_now.md
# Nigeria only. Data refreshed 2026-08-31; event schema rebuilt 2026-09-03.

suppressMessages({
  library(data.table)
  library(dplyr)
})

options(width = 140)

# ---------------------------------------------------------------- load

ct <- fread("data/nigeria/contacts_data.csv")

ev <- fread("data/nigeria/event_schema.csv")

sd_cols <- c(
  "contact_id", "group", "session_id", "session_start", "session_end",
  "start_direction", "impl_week", "message_week", "message_day",
  "msgs_per_session", "in_msgs_per_session", "out_msgs_per_session",
  "session_length", "time_since_prev_session", "engagement_level",
  "session_type", "subtype", "module_number", "started_with_reminder",
  "course_selected", "which_course", "completed_quiz", "asked_question",
  "interaction_ratio", "cluster_label"
)

sd <- fread("data/nigeria/session_data.csv", select = sd_cols)

cat("### scope\n")
cat("contacts:", nrow(ct), " sessions:", nrow(sd), " events:", nrow(ev), "\n")
cat("session date range:", as.character(range(sd$session_start)), "\n\n")

# ================================================================ Q-001
# Did pilot teachers complete content before leaving, or drop early?
# Unit of analysis: teacher (Pilot cohort).

cat("\n================ Q-001 ================\n")

mod_cols <- c(
  paste0("classroom_mod", 1:4, "_start"),
  paste0("maths_mod", 1:5, "_start"),
  paste0("reading_mod", 1:5, "_start")
)

pilot <- ct %>%
  filter(group == "Pilot")

cat("pilot n:", nrow(pilot), "\n")

# highest module reached per course, per teacher
furthest <- function(df, prefix, n_mod) {
  cols <- paste0(prefix, "_mod", 1:n_mod, "_start")
  m <- as.matrix(df[, ..cols])
  apply(m, 1, function(r) {
    hit <- which(r > 0)
    if (length(hit) == 0) 0 else max(hit)
  })
}

pilot_dt <- as.data.table(pilot)
pilot_dt[, furthest_classroom := furthest(pilot_dt, "classroom", 4)]
pilot_dt[, furthest_maths := furthest(pilot_dt, "maths", 5)]
pilot_dt[, furthest_reading := furthest(pilot_dt, "reading", 5)]
pilot_dt[, furthest_any := pmax(furthest_classroom, furthest_maths, furthest_reading)]

cat("\nfurthest module reached (any course), Pilot teachers:\n")
print(pilot_dt[, .N, by = furthest_any][order(furthest_any)][
  , pct := round(100 * N / sum(N), 1)][])

cat("\nfurthest module by course (Pilot), share of that course's starters:\n")
for (cc in c("classroom", "maths", "reading")) {
  v <- pilot_dt[[paste0("furthest_", cc)]]
  cat(cc, ": started =", sum(v > 0), "; distribution of furthest module among starters:\n")
  print(table(v[v > 0]))
}

# corroboration from the event schema (completions, not starts)
ev_pilot <- ev[contact_id %in% pilot_dt$contact_id]
cat("\nPilot contacts in event schema:", uniqueN(ev_pilot$contact_id), "\n")
cat("Pilot course_start contacts:", uniqueN(ev_pilot[event_type == "course_start"]$contact_id), "\n")
cat("Pilot module_complete contacts:", uniqueN(ev_pilot[event_type == "module_complete"]$contact_id), "\n")
cat("Pilot course_complete contacts:", uniqueN(ev_pilot[event_type == "course_complete"]$contact_id), "\n")

# how long after their last module start did pilot teachers stay?
last_sess <- sd[group == "Pilot", .(last_session = max(session_start), n_sess = .N), by = contact_id]
cat("\nPilot teachers with >=1 module start:", sum(pilot_dt$furthest_any > 0), "\n")

# ================================================================ Q-006
# Full distribution of session types, cross-tabbed by user type / week / subject
# Unit of analysis: session.

cat("\n\n================ Q-006 ================\n")

st_overall <- sd[, .N, by = session_type][order(-N)][, pct := round(100 * N / sum(N), 1)][]
cat("\nsession type distribution (all Nigeria sessions, n =", nrow(sd), "):\n")
print(st_overall)

cat("\nsession type x cluster_label (column %):\n")
tab_cl <- dcast(sd[, .N, by = .(session_type, cluster_label)], session_type ~ cluster_label, value.var = "N", fill = 0)
tot_cl <- sd[, .N, by = cluster_label]
tab_cl_pct <- copy(tab_cl)
for (cl in setdiff(names(tab_cl), "session_type")) {
  tab_cl_pct[[cl]] <- round(100 * tab_cl[[cl]] / tot_cl[cluster_label == cl]$N, 1)
}
print(tab_cl_pct[order(-tab_cl_pct[["Power users"]])])
print(tot_cl)

cat("\nsession type x group (column %):\n")
tab_gp <- dcast(sd[, .N, by = .(session_type, group)], session_type ~ group, value.var = "N", fill = 0)
tot_gp <- sd[, .N, by = group]
tab_gp_pct <- copy(tab_gp)
for (g in setdiff(names(tab_gp), "session_type")) {
  tab_gp_pct[[g]] <- round(100 * tab_gp[[g]] / tot_gp[group == g]$N, 1)
}
print(tab_gp_pct)
print(tot_gp)

cat("\nsession type share by message_week band (row % within band):\n")
sd[, wk_band := cut(message_week, breaks = c(0, 1, 4, 8, 16, 32, Inf),
                    labels = c("wk1", "wk2-4", "wk5-8", "wk9-16", "wk17-32", "wk33+"))]
wkb <- sd[, .N, by = .(wk_band, session_type)]
wkb_tot <- sd[, .(tot = .N), by = wk_band]
wkb <- merge(wkb, wkb_tot, by = "wk_band")[, pct := round(100 * N / tot, 1)]
print(dcast(wkb, session_type ~ wk_band, value.var = "pct", fill = 0))
print(wkb_tot[order(wk_band)])

cat("\nsession type x which_course (course-linked sessions only):\n")
print(dcast(sd[!is.na(which_course), .N, by = .(session_type, which_course)],
            session_type ~ which_course, value.var = "N", fill = 0))

# ================================================================ Q-007
# What do teachers ask about most, and in which subjects?
# Unit of analysis: session, restricted to sessions carrying a subtype.

cat("\n\n================ Q-007 ================\n")

sub <- sd[!is.na(subtype)]
cat("sessions carrying a subtype:", nrow(sub), "of", nrow(sd),
    "(", round(100 * nrow(sub) / nrow(sd), 1), "% )\n")
cat("distinct teachers represented:", uniqueN(sub$contact_id), "\n\n")
print(sub[, .N, by = subtype][order(-N)][, pct := round(100 * N / sum(N), 1)][])

cat("\nsubtype within question-asking session types:\n")
q_types <- c("Question asking", "Quick question")
print(sub[session_type %in% q_types, .N, by = .(session_type, subtype)][order(-N)])

cat("\nsubtype within Lesson/Content request:\n")
print(sub[session_type == "Lesson/Content request", .N, by = subtype][order(-N)][
  , pct := round(100 * N / sum(N), 1)][])

cat("\nsubtype x which_course:\n")
print(dcast(sub[, .N, by = .(subtype, which_course)], subtype ~ which_course, value.var = "N", fill = 0))

cat("\nteacher-level: distinct teachers asking each subtype:\n")
print(sub[, .(teachers = uniqueN(contact_id), sessions = .N), by = subtype][order(-teachers)])

# ================================================================ Q-010
# Classroom 41-44% restart rate: friction or genuine re-engagement?
# Unit of analysis: module-start session.

cat("\n\n================ Q-010 ================\n")

mstart <- sd[!is.na(module_number) & !is.na(which_course)]
cat("module-numbered sessions with a course:", nrow(mstart), "\n")

mstart <- mstart[order(contact_id, which_course, module_number, session_start)]
mstart[, start_seq := seq_len(.N), by = .(contact_id, which_course, module_number)]
mstart[, is_restart := start_seq > 1]

restart_by_course <- mstart[, .(
  starts = .N,
  restarts = sum(is_restart),
  restart_rate = round(100 * mean(is_restart), 1),
  teachers = uniqueN(contact_id)
), by = which_course][order(-starts)]
cat("\nrestart rate by course (restart = repeat start of a module the teacher already started):\n")
print(restart_by_course)

cat("\nrestart rate by course and module number:\n")
print(dcast(mstart[, .(rate = round(100 * mean(is_restart), 1)), by = .(which_course, module_number)],
            which_course ~ module_number, value.var = "rate"))

# gap preceding a restart vs preceding a first start
mstart[, gap_days := time_since_prev_session / 86400]
cat("\ngap (days) since previous session, restart vs first start:\n")
print(mstart[!is.na(gap_days), .(
  n = .N,
  median_gap_days = round(median(gap_days), 2),
  mean_gap_days = round(mean(gap_days), 2),
  pct_gap_under_1day = round(100 * mean(gap_days < 1), 1),
  pct_gap_over_14days = round(100 * mean(gap_days > 14), 1)
), by = is_restart])

cat("\nsame, Classroom only:\n")
print(mstart[which_course == "Classroom" & !is.na(gap_days), .(
  n = .N,
  median_gap_days = round(median(gap_days), 2),
  pct_gap_under_1day = round(100 * mean(gap_days < 1), 1),
  pct_gap_under_7days = round(100 * mean(gap_days < 7), 1),
  pct_gap_over_14days = round(100 * mean(gap_days > 14), 1)
), by = is_restart])

cat("\nsame-day restarts (gap < 6h) as share of all Classroom restarts:\n")
cr <- mstart[which_course == "Classroom" & is_restart == TRUE & !is.na(gap_days)]
cat("n restarts with a gap:", nrow(cr),
    "; share with gap < 6h:", round(100 * mean(cr$gap_days < 0.25), 1), "%\n")

# ================================================================ Q-020
# Can Day-1 / Week-1 behaviour predict a power user?
# Unit of analysis: teacher.

cat("\n\n================ Q-020 ================\n")

w1_vars <- c("day_one_message_count", "day_one_session_count", "week_one_message_count",
             "week_one_session_count", "week_one_days_active", "first_session_length",
             "asked_question_week_one", "selected_course_week_one",
             "avg_interaction_ratio_week_one")

mod_dt <- ct[, c("contact_id", "group", "female", "cluster_label", w1_vars), with = FALSE]
mod_dt[, power := as.integer(cluster_label == "Power users")]
cat("teachers:", nrow(mod_dt), " power:", sum(mod_dt$power),
    "(", round(100 * mean(mod_dt$power), 1), "% )\n")
cat("\nmissingness in week-one block:\n")
print(sapply(mod_dt[, ..w1_vars], function(x) sum(is.na(x))))

auc_fun <- function(score, label) {
  ok <- !is.na(score) & !is.na(label)
  score <- score[ok]; label <- label[ok]
  r <- rank(score)
  n1 <- sum(label == 1); n0 <- sum(label == 0)
  (sum(r[label == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0)
}

cat("\nunivariate AUC of each week-one feature for power-user membership:\n")
for (v in w1_vars) {
  cat(sprintf("  %-32s AUC = %.3f\n", v, auc_fun(mod_dt[[v]], mod_dt$power)))
}

# day-1 model
d1 <- glm(power ~ day_one_message_count + day_one_session_count,
          data = mod_dt, family = binomial)
mod_dt[, p_d1 := predict(d1, newdata = mod_dt, type = "response")]
cat("\nDay-1 model AUC:", round(auc_fun(mod_dt$p_d1, mod_dt$power), 3), "\n")

f_w1 <- as.formula(paste("power ~", paste(w1_vars, collapse = " + ")))
w1m <- glm(f_w1, data = mod_dt, family = binomial)
mod_dt[, p_w1 := predict(w1m, newdata = mod_dt, type = "response")]
cat("Week-1 model AUC:", round(auc_fun(mod_dt$p_w1, mod_dt$power), 3), "\n")
cat("\nWeek-1 model coefficients (odds ratios):\n")
print(round(exp(coef(w1m)), 3))

# binary accuracy / kappa at the prevalence-matched threshold
kappa_fun <- function(pred, obs) {
  tp <- sum(pred == 1 & obs == 1); tn <- sum(pred == 0 & obs == 0)
  fp <- sum(pred == 1 & obs == 0); fn <- sum(pred == 0 & obs == 1)
  n <- tp + tn + fp + fn
  po <- (tp + tn) / n
  pe <- ((tp + fp) * (tp + fn) + (fn + tn) * (fp + tn)) / n^2
  (po - pe) / (1 - pe)
}
thr <- quantile(mod_dt$p_w1, 1 - mean(mod_dt$power), na.rm = TRUE)
pred_w1 <- as.integer(mod_dt$p_w1 >= thr)
cat("\nWeek-1 model at prevalence-matched threshold: kappa =",
    round(kappa_fun(pred_w1, mod_dt$power), 3), "\n")
cat("sensitivity (power correctly flagged):",
    round(100 * sum(pred_w1 == 1 & mod_dt$power == 1) / sum(mod_dt$power), 1), "%\n")
cat("specificity (occasional correctly flagged):",
    round(100 * sum(pred_w1 == 0 & mod_dt$power == 0) / sum(mod_dt$power == 0), 1), "%\n")

# cumulative-window AUC / kappa, weeks 1..12, built from session data
cat("\ncumulative-window discrimination, built from session data:\n")
sdw <- sd[, .(contact_id, message_week, msgs_per_session, session_length, interaction_ratio, message_day)]
pw_lab <- ct[, .(contact_id, power = as.integer(cluster_label == "Power users"))]
res <- data.table()
for (w in c(1, 2, 4, 6, 7, 8, 10, 12)) {
  feats <- sdw[message_week <= w, .(
    n_sess = .N,
    n_msgs = sum(msgs_per_session),
    days_active = uniqueN(message_day),
    avg_len = mean(session_length),
    avg_ratio = mean(interaction_ratio, na.rm = TRUE)
  ), by = contact_id]
  feats <- merge(pw_lab, feats, by = "contact_id", all.x = TRUE)
  for (cc in c("n_sess", "n_msgs", "days_active", "avg_len", "avg_ratio")) {
    set(feats, which(is.na(feats[[cc]])), cc, 0)
  }
  m <- glm(power ~ n_sess + n_msgs + days_active + avg_len + avg_ratio,
           data = feats, family = binomial)
  p <- predict(m, type = "response")
  a <- auc_fun(p, feats$power)
  th <- quantile(p, 1 - mean(feats$power))
  k <- kappa_fun(as.integer(p >= th), feats$power)
  res <- rbind(res, data.table(week = w, auc = round(a, 3), kappa = round(k, 3)))
}
print(res)

# ================================================================ Q-021
# Does clustering on the first 2-4 weeks reproduce the full-history typology?
# Unit of analysis: teacher.

cat("\n\n================ Q-021 ================\n")

early_cluster <- function(w) {
  feats <- sd[message_week <= w, .(
    n_sess = .N,
    n_msgs = sum(msgs_per_session),
    n_in_msgs = sum(in_msgs_per_session),
    days_active = uniqueN(message_day),
    avg_len = mean(session_length),
    avg_msgs = mean(msgs_per_session),
    avg_ratio = mean(interaction_ratio, na.rm = TRUE)
  ), by = contact_id]
  feats <- feats[complete.cases(feats)]
  X <- scale(as.matrix(feats[, -1]))
  set.seed(42)
  km <- kmeans(X, centers = 2, nstart = 50)
  feats[, k := km$cluster]
  # label the higher-volume centroid as "power"
  hi <- feats[, .(m = mean(n_msgs)), by = k][order(-m)][1]$k
  feats[, early_power := as.integer(k == hi)]
  merge(feats[, .(contact_id, early_power)],
        ct[, .(contact_id, full_power = as.integer(cluster_label == "Power users"))],
        by = "contact_id")
}

for (w in c(1, 2, 4)) {
  cmp <- early_cluster(w)
  tb <- table(early = cmp$early_power, full = cmp$full_power)
  cat("\n--- window: weeks 1 to", w, " (n =", nrow(cmp), ") ---\n")
  print(tb)
  agree <- sum(diag(tb)) / sum(tb)
  cat("raw agreement:", round(100 * agree, 1), "%  kappa:",
      round(kappa_fun(cmp$early_power, cmp$full_power), 3), "\n")
  cat("early cluster flags", sum(cmp$early_power), "as power;",
      "full history has", sum(cmp$full_power), "\n")
  cat("sensitivity (full-power caught early):",
      round(100 * sum(cmp$early_power == 1 & cmp$full_power == 1) / sum(cmp$full_power), 1), "%\n")
  cat("precision (early-power that are truly power):",
      round(100 * sum(cmp$early_power == 1 & cmp$full_power == 1) / max(sum(cmp$early_power), 1), 1), "%\n")
}

# ================================================================ Q-022 / Q-023
# Optimal inactivity gap before a reminder; does effectiveness differ by user type?
# Unit of analysis: reminder-started session.

cat("\n\n================ Q-022 / Q-023 ================\n")

rem <- sd[started_with_reminder == TRUE]
cat("sessions started with a reminder:", nrow(rem),
    "; distinct teachers:", uniqueN(rem$contact_id), "\n")
rem[, responded := in_msgs_per_session > 0]
cat("overall response rate:", round(100 * mean(rem$responded), 1), "%\n")

rem[, gap_days := time_since_prev_session / 86400]
cat("reminders with a measurable preceding gap:", sum(!is.na(rem$gap_days)), "\n")

rem[, gap_bin := cut(gap_days,
                     breaks = c(-Inf, 1, 3, 7, 14, 30, 60, Inf),
                     labels = c("<1d", "1-3d", "3-7d", "7-14d", "14-30d", "30-60d", "60d+"))]

cat("\nresponse rate by inactivity gap at time of reminder:\n")
print(rem[!is.na(gap_bin), .(
  reminders = .N,
  response_rate = round(100 * mean(responded), 1),
  median_msgs_if_responded = as.numeric(median(msgs_per_session[responded])),
  median_session_len_min = round(as.numeric(median(session_length[responded])) / 60, 1)
), by = gap_bin][order(gap_bin)])

cat("\nQ-023: response rate by gap and cluster:\n")
print(dcast(rem[!is.na(gap_bin), .(rate = round(100 * mean(responded), 1)), by = .(gap_bin, cluster_label)],
            gap_bin ~ cluster_label, value.var = "rate"))
cat("\nQ-023: reminder counts by gap and cluster:\n")
print(dcast(rem[!is.na(gap_bin), .N, by = .(gap_bin, cluster_label)],
            gap_bin ~ cluster_label, value.var = "N", fill = 0))

cat("\nQ-023: overall by cluster:\n")
print(rem[, .(reminders = .N, teachers = uniqueN(contact_id),
              response_rate = round(100 * mean(responded), 1),
              median_msgs_if_responded = as.numeric(median(msgs_per_session[responded])),
              median_len_min_if_responded = round(as.numeric(median(session_length[responded])) / 60, 1)),
          by = cluster_label])

cat("\nQ-023: overall by group:\n")
print(rem[, .(reminders = .N, response_rate = round(100 * mean(responded), 1)), by = group])

# depth of response, not just whether they replied
cat("\nQ-023: among responded reminders, share reaching a substantive session (>=6 msgs):\n")
print(rem[responded == TRUE, .(n = .N, pct_substantive = round(100 * mean(msgs_per_session >= 6), 1)),
          by = cluster_label])

saveRDS(list(restart = restart_by_course, rem_summary = rem[, .N, by = cluster_label]),
        file.path(tempdir(), "reg_now_partial.rds"))

cat("\n\n### section 1 complete\n")

# ================================================================ Q-022 / Q-023, campaign-restricted
# The `started_with_reminder` flag over-captures: reminders sent outside the daily
# 15:00 campaign show a 92-96% response rate and are almost certainly bot messages
# inside a live conversation. Restricting to the campaign is what makes the gap
# analysis interpretable. Send hour is recovered from the message data.

cat("\n\n================ Q-022 / Q-023 campaign-restricted ================\n")

msg_h <- fread("data/nigeria/clean_message_data.csv",
               select = c("contact_id", "session_id", "direction", "hour_num", "time_corrected"))
msg_h <- msg_h[order(contact_id, session_id, time_corrected)]
first_h <- msg_h[, .SD[1], by = .(contact_id, session_id), .SDcols = c("direction", "hour_num")]
setnames(first_h, c("direction", "hour_num"), c("first_direction", "first_hour"))
rm(msg_h); gc()

rem2 <- merge(sd[started_with_reminder == TRUE], first_h, by = c("contact_id", "session_id"))
rem2[, responded := in_msgs_per_session > 0]
rem2[, gap_days := time_since_prev_session / 86400]
rem2[, gap_bin2 := cut(gap_days, breaks = c(-Inf, 3, 7, 14, 21, 30, 45, 60, 90, Inf),
                       labels = c("<3d", "3-7d", "7-14d", "14-21d", "21-30d",
                                  "30-45d", "45-60d", "60-90d", "90d+"))]

cat("reminder sends by hour:\n")
print(rem2[, .N, by = first_hour][order(-N)][1:5])

camp <- rem2[first_hour == 15]
cat("\nbulk-campaign reminders (15:00 sends):", nrow(camp),
    " teachers:", uniqueN(camp$contact_id),
    " response rate:", round(100 * mean(camp$responded), 1), "%\n")

cat("\nWITHIN the campaign - response rate by inactivity gap (Q-022):\n")
print(camp[!is.na(gap_bin2), .(reminders = .N,
                               response_rate = round(100 * mean(responded), 1),
                               median_msgs_if_responded = as.numeric(median(msgs_per_session[responded]))),
           by = gap_bin2][order(gap_bin2)])

cat("\nWITHIN the campaign - by gap and cluster (Q-023):\n")
print(dcast(camp[!is.na(gap_bin2), .(rate = round(100 * mean(responded), 1)), by = .(gap_bin2, cluster_label)],
            gap_bin2 ~ cluster_label, value.var = "rate"))
print(dcast(camp[!is.na(gap_bin2), .N, by = .(gap_bin2, cluster_label)],
            gap_bin2 ~ cluster_label, value.var = "N", fill = 0))

cat("\nWITHIN the campaign - overall by cluster and cohort (Q-023):\n")
print(camp[, .(reminders = .N, teachers = uniqueN(contact_id),
               response_rate = round(100 * mean(responded), 1),
               median_msgs_if_responded = as.numeric(median(msgs_per_session[responded]))),
           by = cluster_label])
print(camp[, .(reminders = .N, response_rate = round(100 * mean(responded), 1)), by = group])

cat("\nnon-campaign reminders by cluster - the over-capture evidence:\n")
print(rem2[first_hour != 15, .(reminders = .N,
                               response_rate = round(100 * mean(responded), 1)), by = cluster_label])
print(rem2[, .N, by = .(h15 = first_hour == 15, session_type)][order(-N)][1:6])

cat("\n\n### registry_now.R complete\n")
