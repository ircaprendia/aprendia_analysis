# q074_reminder_cessation.R
#
# Q-074 — the reminder-cessation natural experiment.
# Bespoke test under methodology §6a step 4, therefore the LOWER evidentiary class.
#
# Pre-registered specification: ai_led_analysis/qual_quant_synthesis/phase5_specs.csv, row Q-074.
# The spec was written before anyone looked at these data. It is executed here, not re-specified.
#
# ONE AUTHORISED AMENDMENT
# ------------------------
# The spec sets the clean post-window as 5 Apr - 3 May 2026 (four weeks).
# This script uses 6 Apr - 26 Apr 2026 inclusive (three weeks).
# Reason: cutover_dating.md establishes that the first new-generation feature
# (wellbeing_moment_delivered) appears on 27 Apr 2026. A window running to 3 May puts six days
# of a different product inside the after-period of a difference-in-differences. This is a
# correction to an error in the spec, not a change of design. cutover_dating.md anticipates it
# in its own closing section ("its clean post-window would need to close before 27 April").
# No other change is made to the spec.
#
# INSTRUMENT RULES OBSERVED
# -------------------------
#   RM-2  never use started_with_reminder. Broadcasts are identified by opener text on
#         start_direction == "Outgoing". The daily campaign is "Hi again!".
#   SI-1  session_id is a per-contact ordinal. No join is made on it alone.
#   CH-2  the churned flag supplies nothing here. The outcome is a zero-filled session count.
#   ST-1  sessions are on the current 90-minute definition and are re-baselined, never compared
#         with published session counts.
#   TZ    session_start is UTC; Lagos is UTC+1. Dates are taken in Lagos time.

suppressMessages({
  library(data.table)
  library(dplyr)
  library(stringr)
  library(fixest)
})

out_dir <- "ai_led_analysis/qual_quant_synthesis/tests"
results <- list()

add_result <- function(section, metric, value, note = "") {
  results[[length(results) + 1]] <<- data.frame(
    section = section,
    metric = metric,
    value = as.character(value),
    note = note,
    stringsAsFactors = FALSE
  )
}

# ---------------------------------------------------------------------------
# 1. Load. Only the columns the test needs.
# ---------------------------------------------------------------------------

sessions <- fread(
  "data/nigeria/session_data.csv",
  select = c("contact_id", "country", "group", "session_id", "session_start",
             "start_direction", "first_message_text", "in_msgs_per_session",
             "cluster_label")
)

sessions <- sessions %>%
  mutate(
    session_start_utc = as.POSIXct(session_start, tz = "UTC"),
    # Lagos is UTC+1. Take the calendar date as a teacher in Lagos experienced it.
    date_lagos = as.Date(session_start_utc + 3600),
    is_campaign = start_direction == "Outgoing" &
      str_detect(first_message_text, fixed("Hi again!")),
    is_teacher_initiated = start_direction == "Incoming"
  ) %>%
  as.data.table()

# ---------------------------------------------------------------------------
# 2. Verify the campaign instrument before using it.
#    QF-056 records 5,947 sends over 171 days, 14 Oct 2025 to 5 Apr 2026, at 15:00 Lagos.
# ---------------------------------------------------------------------------

camp <- sessions[is_campaign == TRUE]

cat("--- 'Hi again!' campaign, as identified by opener text ---\n")
cat("sends:", nrow(camp),
    " send days:", uniqueN(camp$date_lagos),
    " contacts:", uniqueN(camp$contact_id), "\n")
cat("first send:", format(min(camp$date_lagos)),
    " last send:", format(max(camp$date_lagos)), "\n")
cat("modal send hour (Lagos):",
    as.integer(names(sort(table(as.integer(format(camp$session_start_utc + 3600, "%H"))),
                          decreasing = TRUE))[1]), "\n\n")

add_result("instrument", "campaign_sends_total", nrow(camp), "opener-text identification, whole corpus")
add_result("instrument", "campaign_send_days", uniqueN(camp$date_lagos), "expected 171 per QF-056")
add_result("instrument", "campaign_first_send", format(min(camp$date_lagos)), "")
add_result("instrument", "campaign_last_send", format(max(camp$date_lagos)), "cessation date")

# ---------------------------------------------------------------------------
# 3. Windows.
#
#    Weeks are 7-day blocks anchored on Monday 6 Apr 2026, so that the cessation
#    (last send 5 Apr, a Sunday) falls exactly on a block boundary. These coincide
#    with ISO weeks: 9 Feb 2026 and 6 Apr 2026 are both Mondays.
#
#    pre        8 weeks, Mon 9 Feb - Sun 5 Apr 2026
#    post-clean 3 weeks, Mon 6 Apr - Sun 26 Apr 2026   [AMENDED, see header]
#    post-ext   to 31 Aug 2026, reported separately and labelled confounded
# ---------------------------------------------------------------------------

pre_start    <- as.Date("2026-02-09")
cess_date    <- as.Date("2026-04-05")
post_start   <- as.Date("2026-04-06")
post_end     <- as.Date("2026-04-26")   # amended from 2026-05-03
ext_end      <- as.Date("2026-08-31")
assign_start <- as.Date("2026-02-05")   # spec's literal arm-assignment window start

week_of <- function(d) as.Date(post_start + 7 * floor(as.numeric(d - post_start) / 7))

# ---------------------------------------------------------------------------
# 4. Arms. Assignment uses the spec's own window, 5 Feb - 5 Apr 2026.
# ---------------------------------------------------------------------------

in_assign <- sessions[date_lagos >= assign_start & date_lagos <= cess_date]

treated_ids <- unique(in_assign[is_campaign == TRUE, contact_id])

# Comparison: at least one teacher-initiated session in the same pre-window,
# and zero "Hi again!" sends in it.
active_ids  <- unique(in_assign[is_teacher_initiated == TRUE, contact_id])
control_ids <- setdiff(active_ids, treated_ids)

# The treated arm must also be observable as a panel: require presence in the corpus.
panel_ids <- union(treated_ids, control_ids)

cat("--- arm sizes ---\n")
cat("treated (>=1 'Hi again!' send 5 Feb - 5 Apr):", length(treated_ids), "\n")
cat("comparison (teacher-initiated, zero sends):  ", length(control_ids), "\n")
cat("campaign coverage of the active population:  ",
    round(100 * length(intersect(treated_ids, active_ids)) / length(active_ids), 1), "%\n\n")

add_result("arms", "n_treated", length(treated_ids), "at least one 'Hi again!' send in 5 Feb - 5 Apr 2026")
add_result("arms", "n_comparison", length(control_ids), "teacher-initiated in window, zero sends")
add_result("arms", "campaign_coverage_pct_of_active",
           round(100 * length(intersect(treated_ids, active_ids)) / length(active_ids), 1),
           "untestable_if clause: coverage near-total would sink the contrast")

# Treated teachers with no teacher-initiated session in the pre-window are still treated;
# the spec does not require them to have been active. Record how many, since they enter the
# panel as structural zeros.
treated_silent <- setdiff(treated_ids, active_ids)
add_result("arms", "n_treated_no_preperiod_activity", length(treated_silent),
           "treated but never teacher-initiated in the pre-window")

# ---------------------------------------------------------------------------
# 5. Panel. Teacher-initiated sessions per contact per week, zero-filled.
#
#    "Zero-filled within each teacher's observation window": a teacher contributes a zero for
#    a week only from the week of their first-ever session onward. Filling weeks before a
#    teacher existed would manufacture a fall that is really an entry pattern.
# ---------------------------------------------------------------------------

first_seen <- sessions[contact_id %in% panel_ids,
                       .(first_session = min(date_lagos)), by = contact_id]
first_seen[, first_week := week_of(first_session)]

week_grid <- data.table(week = seq(pre_start, post_end, by = "7 days"))
week_grid[, period := ifelse(week < post_start, "pre", "post")]
week_grid[, week_index := seq_len(.N) - 8L]   # -7 ... 0 pre, 1..3 post

panel <- CJ(contact_id = panel_ids, week = week_grid$week, unique = TRUE)
panel <- merge(panel, week_grid, by = "week")
panel <- merge(panel, first_seen, by = "contact_id")
panel <- panel[week >= first_week]

counts <- sessions[
  contact_id %in% panel_ids & is_teacher_initiated == TRUE &
    date_lagos >= pre_start & date_lagos <= post_end,
  .(n_sessions = .N),
  by = .(contact_id, week = week_of(date_lagos))
]

panel <- merge(panel, counts, by = c("contact_id", "week"), all.x = TRUE)
panel[is.na(n_sessions), n_sessions := 0]
panel[, treated := as.integer(contact_id %in% treated_ids)]
panel[, post := as.integer(period == "post")]

# Entry-timing balance. If one arm enters the panel later than the other, the zero-fill rule
# is doing work it should not be doing.
entry_balance <- panel[, .(complete_11_weeks = uniqueN(week) == 11L), by = contact_id]
entry_balance <- merge(entry_balance,
                       data.table(contact_id = panel_ids,
                                  treated = as.integer(panel_ids %in% treated_ids)),
                       by = "contact_id")
cat("--- panel entry balance (share observed in all 11 weeks) ---\n")
print(entry_balance[, .(n = .N, pct_full = round(100 * mean(complete_11_weeks), 1)), by = treated])

add_result("panel", "teacher_weeks", nrow(panel), "")
add_result("panel", "pct_full_11wk_treated",
           round(100 * mean(entry_balance[treated == 1]$complete_11_weeks), 1), "")
add_result("panel", "pct_full_11wk_comparison",
           round(100 * mean(entry_balance[treated == 0]$complete_11_weeks), 1), "")

# ---------------------------------------------------------------------------
# 6. The two-arm weekly series. This is the raw picture the spec asks for first.
# ---------------------------------------------------------------------------

weekly <- panel[, .(
  teachers = .N,
  total_sessions = sum(n_sessions),
  mean_sessions = round(mean(n_sessions), 3),
  pct_any = round(100 * mean(n_sessions > 0), 1)
), by = .(treated, week, week_index, period)][order(treated, week)]

cat("\n--- weekly series, comparison arm (treated = 0) ---\n")
print(weekly[treated == 0])
cat("\n--- weekly series, treated arm (treated = 1) ---\n")
print(weekly[treated == 1])

for (i in seq_len(nrow(weekly))) {
  r <- weekly[i]
  add_result(
    "weekly_series",
    paste0(ifelse(r$treated == 1, "treated", "comparison"), "_", format(r$week)),
    r$mean_sessions,
    paste0("period=", r$period, "; teachers=", r$teachers,
           "; total_sessions=", r$total_sessions, "; pct_any=", r$pct_any)
  )
}

# Raw pre/post means and the naive difference-in-differences, as a check on the regression.
cell <- panel[, .(mean_sessions = mean(n_sessions)), by = .(treated, post)]
did_raw <- (cell[treated == 1 & post == 1]$mean_sessions - cell[treated == 1 & post == 0]$mean_sessions) -
           (cell[treated == 0 & post == 1]$mean_sessions - cell[treated == 0 & post == 0]$mean_sessions)
cat("\n--- raw 2x2 cell means ---\n"); print(cell)
cat("raw DiD:", round(did_raw, 4), "\n")
add_result("did", "raw_2x2_did", round(did_raw, 4), "unweighted cell means, no fixed effects")

# ---------------------------------------------------------------------------
# 7. Difference-in-differences. Teacher and week fixed effects, treatment x post,
#    standard errors clustered on teacher.
# ---------------------------------------------------------------------------

did_fit <- feols(
  n_sessions ~ i(post, treated, ref = 0) | contact_id + week,
  data = panel,
  cluster = ~contact_id
)

cat("\n--- DiD, clean 3-week post-window ---\n")
print(summary(did_fit))

did_ct <- as.data.frame(coeftable(did_fit))
did_est <- did_ct[1, "Estimate"]
did_se  <- did_ct[1, "Std. Error"]
did_p   <- did_ct[1, "Pr(>|t|)"]
did_lo  <- did_est - 1.96 * did_se
did_hi  <- did_est + 1.96 * did_se

add_result("did", "did_estimate", round(did_est, 4), "sessions per teacher per week")
add_result("did", "did_se_clustered", round(did_se, 4), "clustered on contact_id")
add_result("did", "did_ci_low", round(did_lo, 4), "95%")
add_result("did", "did_ci_high", round(did_hi, 4), "95%")
add_result("did", "did_p_value", signif(did_p, 3), "")
add_result("did", "ci_excludes_zero", ifelse(did_lo > 0 | did_hi < 0, "yes", "no"),
           "supports_if requires a negative estimate whose CI excludes zero")

# ---------------------------------------------------------------------------
# 8. Pre-trend test. The honesty check. Treatment interacted with each week,
#    reference = the final pre-week (week ending 5 Apr, index 0).
# ---------------------------------------------------------------------------

panel[, week_index_f := factor(week_index)]

es_fit <- feols(
  n_sessions ~ i(week_index, treated, ref = 0) | contact_id + week,
  data = panel,
  cluster = ~contact_id
)

cat("\n--- event study: treatment x week, reference = final pre-week ---\n")
print(summary(es_fit))

es_ct <- as.data.frame(coeftable(es_fit))
es_ct$term <- rownames(es_ct)
es_ct$week_index <- as.integer(str_extract(es_ct$term, "-?\\d+"))

for (i in seq_len(nrow(es_ct))) {
  r <- es_ct[i, ]
  add_result(
    ifelse(r$week_index < 0, "pre_trend", "event_study_post"),
    paste0("week_index_", r$week_index),
    round(r$Estimate, 4),
    paste0("se=", round(r$`Std. Error`, 4),
           "; ci=[", round(r$Estimate - 1.96 * r$`Std. Error`, 4), ", ",
           round(r$Estimate + 1.96 * r$`Std. Error`, 4), "]",
           "; p=", signif(r$`Pr(>|t|)`, 3))
  )
}

# Joint test that all seven pre-week interactions are zero.
pre_terms <- es_ct$term[es_ct$week_index < 0]
wald_pre <- wald(es_fit, keep = paste0("week_index::", es_ct$week_index[es_ct$week_index < 0], ":treated"))
cat("\n--- joint Wald test on the pre-week interactions ---\n")
print(wald_pre)

add_result("pre_trend", "joint_wald_stat", round(wald_pre$stat, 3), "H0: all pre-week interactions zero")
add_result("pre_trend", "joint_wald_p", signif(wald_pre$p, 4),
           "p < 0.05 means pre-trends are NOT flat, which triggers untestable_if")
add_result("pre_trend", "n_individually_significant",
           sum(es_ct$`Pr(>|t|)`[es_ct$week_index < 0] < 0.05),
           paste0("of ", sum(es_ct$week_index < 0), " pre-week interactions"))

# Linear pre-trend slope: treatment x continuous week, pre-period only.
pre_only <- panel[period == "pre"]
slope_fit <- feols(n_sessions ~ treated:week_index | contact_id + week,
                   data = pre_only, cluster = ~contact_id)
slope_ct <- as.data.frame(coeftable(slope_fit))
add_result("pre_trend", "linear_slope_estimate", round(slope_ct[1, "Estimate"], 4),
           "treated-minus-comparison change in sessions per week, pre-period")
add_result("pre_trend", "linear_slope_p", signif(slope_ct[1, "Pr(>|t|)"], 3), "")
cat("\n--- linear pre-trend slope ---\n"); print(summary(slope_fit))

# ---------------------------------------------------------------------------
# 9. Extended, confounded window. Reported separately, never as a result.
# ---------------------------------------------------------------------------

ext_grid <- data.table(week = seq(pre_start, week_of(ext_end), by = "7 days"))
ext_grid[, period := ifelse(week < post_start, "pre", "post")]

panel_ext <- CJ(contact_id = panel_ids, week = ext_grid$week, unique = TRUE)
panel_ext <- merge(panel_ext, ext_grid, by = "week")
panel_ext <- merge(panel_ext, first_seen, by = "contact_id")
panel_ext <- panel_ext[week >= first_week]

counts_ext <- sessions[
  contact_id %in% panel_ids & is_teacher_initiated == TRUE &
    date_lagos >= pre_start & date_lagos <= ext_end,
  .(n_sessions = .N),
  by = .(contact_id, week = week_of(date_lagos))
]
panel_ext <- merge(panel_ext, counts_ext, by = c("contact_id", "week"), all.x = TRUE)
panel_ext[is.na(n_sessions), n_sessions := 0]
panel_ext[, treated := as.integer(contact_id %in% treated_ids)]
panel_ext[, post := as.integer(period == "post")]

did_ext <- feols(n_sessions ~ i(post, treated, ref = 0) | contact_id + week,
                 data = panel_ext, cluster = ~contact_id)
ext_ct <- as.data.frame(coeftable(did_ext))
cat("\n--- DiD, EXTENDED window to 31 Aug 2026. CONFOUNDED by the bot transition. ---\n")
print(summary(did_ext))

add_result("did_extended_confounded", "did_estimate", round(ext_ct[1, "Estimate"], 4),
           "CONFOUNDED by the 5 Apr - 18 May bot transition. Not a result.")
add_result("did_extended_confounded", "did_ci_low",
           round(ext_ct[1, "Estimate"] - 1.96 * ext_ct[1, "Std. Error"], 4), "95%")
add_result("did_extended_confounded", "did_ci_high",
           round(ext_ct[1, "Estimate"] + 1.96 * ext_ct[1, "Std. Error"], 4), "95%")

# ---------------------------------------------------------------------------
# 10. Heterogeneity by user type. Not in the spec; reported as an exploratory addition,
#     flagged as such, because it bears on the programme-compliance persona.
#
#     Two definitions, because neither alone is safe:
#       (a) pre-window teacher-initiated volume, split at the treated arm's median.
#           Circular in the same way QF-057 is: volume defines the split and is the outcome.
#           Mean reversion alone would push heavy users down. The triple difference against
#           the comparison arm's own heavy users is what removes that.
#       (b) cluster_label, the pipeline's own engagement clustering.
# ---------------------------------------------------------------------------

pre_vol <- panel[period == "pre", .(pre_sessions = sum(n_sessions)), by = contact_id]
med_treated <- median(pre_vol[contact_id %in% treated_ids]$pre_sessions)
pre_vol[, user_type := ifelse(pre_sessions > med_treated, "heavy", "occasional")]
add_result("heterogeneity", "median_pre_sessions_treated", med_treated, "split point, volume definition")

panel_h <- merge(panel, pre_vol[, .(contact_id, pre_sessions, user_type)], by = "contact_id")

cat("\n--- arm x user type cell sizes (teachers) ---\n")
print(panel_h[, .(teachers = uniqueN(contact_id)), by = .(treated, user_type)])

for (ut in c("heavy", "occasional")) {
  sub <- panel_h[user_type == ut]
  n_t <- uniqueN(sub[treated == 1]$contact_id)
  n_c <- uniqueN(sub[treated == 0]$contact_id)
  if (n_t < 20 || n_c < 20) {
    add_result("heterogeneity", paste0("did_", ut), NA, "cells too small to estimate")
    next
  }
  fit <- feols(n_sessions ~ i(post, treated, ref = 0) | contact_id + week,
               data = sub, cluster = ~contact_id)
  ct <- as.data.frame(coeftable(fit))
  cat("\n--- DiD within", ut, "users ---\n"); print(summary(fit))
  add_result("heterogeneity", paste0("did_", ut), round(ct[1, "Estimate"], 4),
             paste0("se=", round(ct[1, "Std. Error"], 4),
                    "; ci=[", round(ct[1, "Estimate"] - 1.96 * ct[1, "Std. Error"], 4), ", ",
                    round(ct[1, "Estimate"] + 1.96 * ct[1, "Std. Error"], 4), "]",
                    "; p=", signif(ct[1, "Pr(>|t|)"], 3),
                    "; n_treated=", n_t, "; n_comparison=", n_c))

  # pre-trend within the subgroup, so a heterogeneous result is not read off a broken design
  es_sub <- feols(n_sessions ~ i(week_index, treated, ref = 0) | contact_id + week,
                  data = sub, cluster = ~contact_id)
  es_sub_ct <- as.data.frame(coeftable(es_sub))
  es_sub_ct$wi <- as.integer(str_extract(rownames(es_sub_ct), "-?\\d+"))
  w <- wald(es_sub, keep = paste0("week_index::", es_sub_ct$wi[es_sub_ct$wi < 0], ":treated"))
  add_result("heterogeneity", paste0("pretrend_wald_p_", ut), signif(w$p, 4),
             "flat pre-trends required before reading the subgroup DiD")
}

# Triple difference: does the treated-comparison gap itself differ between heavy and occasional?
panel_h[, heavy := as.integer(user_type == "heavy")]
ddd_fit <- feols(n_sessions ~ post:treated + post:heavy + post:treated:heavy | contact_id + week,
                 data = panel_h, cluster = ~contact_id)
cat("\n--- triple difference: post x treated x heavy ---\n")
print(summary(ddd_fit))
ddd_ct <- as.data.frame(coeftable(ddd_fit))
if ("post:treated:heavy" %in% rownames(ddd_ct)) {
  r <- ddd_ct["post:treated:heavy", ]
  add_result("heterogeneity", "ddd_treated_x_heavy", round(r$Estimate, 4),
             paste0("se=", round(r$`Std. Error`, 4), "; p=", signif(r$`Pr(>|t|)`, 3),
                    "; negative means heavy users fell further when prompting stopped"))
}

# Cluster-label definition, as a second cut.
cl <- unique(sessions[contact_id %in% panel_ids & !is.na(cluster_label) & cluster_label != "",
                      .(contact_id, cluster_label)])
cl <- cl[, .SD[1], by = contact_id]
cat("\n--- cluster_label distribution by arm ---\n")
cl2 <- merge(cl, data.table(contact_id = panel_ids,
                            treated = as.integer(panel_ids %in% treated_ids)), by = "contact_id")
print(dcast(cl2[, .N, by = .(treated, cluster_label)], cluster_label ~ treated, value.var = "N"))

for (i in seq_len(nrow(cl2[, .N, by = cluster_label]))) {
  lab <- cl2[, .N, by = cluster_label]$cluster_label[i]
  sub <- merge(panel, cl2[cluster_label == lab, .(contact_id)], by = "contact_id")
  n_t <- uniqueN(sub[treated == 1]$contact_id); n_c <- uniqueN(sub[treated == 0]$contact_id)
  if (n_t < 20 || n_c < 20) {
    add_result("heterogeneity_cluster", paste0("did_", lab), NA,
               paste0("cells too small: n_treated=", n_t, ", n_comparison=", n_c))
    next
  }
  fit <- feols(n_sessions ~ i(post, treated, ref = 0) | contact_id + week,
               data = sub, cluster = ~contact_id)
  ct <- as.data.frame(coeftable(fit))
  add_result("heterogeneity_cluster", paste0("did_", lab), round(ct[1, "Estimate"], 4),
             paste0("se=", round(ct[1, "Std. Error"], 4),
                    "; p=", signif(ct[1, "Pr(>|t|)"], 3),
                    "; n_treated=", n_t, "; n_comparison=", n_c))
}

# ---------------------------------------------------------------------------
# 11. Balance. Is the comparison arm like the treated arm before cessation?
# ---------------------------------------------------------------------------

bal <- panel[period == "pre", .(
  pre_sessions = sum(n_sessions),
  weeks_observed = .N,
  any_week = mean(n_sessions > 0)
), by = .(contact_id, treated)]

bal_tab <- bal[, .(
  teachers = .N,
  mean_pre_sessions = round(mean(pre_sessions), 2),
  median_pre_sessions = median(pre_sessions),
  pct_zero_pre = round(100 * mean(pre_sessions == 0), 1),
  mean_active_week_rate = round(mean(any_week), 3)
), by = treated]
cat("\n--- pre-window balance ---\n"); print(bal_tab)

for (i in seq_len(nrow(bal_tab))) {
  r <- bal_tab[i]
  arm <- ifelse(r$treated == 1, "treated", "comparison")
  add_result("balance", paste0(arm, "_mean_pre_sessions"), r$mean_pre_sessions, "8 pre-weeks")
  add_result("balance", paste0(arm, "_median_pre_sessions"), r$median_pre_sessions, "")
  add_result("balance", paste0(arm, "_pct_zero_pre"), r$pct_zero_pre, "")
  add_result("balance", paste0(arm, "_teachers"), r$teachers, "")
}

# ---------------------------------------------------------------------------
# 12. Adjudication against the pre-registered clauses. Quoted, not paraphrased,
#     and evaluated in the order the spec sets: untestable_if is checked first,
#     because it is a condition on whether the design identifies anything at all.
# ---------------------------------------------------------------------------

pretrend_flat <- wald_pre$p >= 0.05
entry_gap <- abs(mean(entry_balance[treated == 1]$complete_11_weeks) -
                 mean(entry_balance[treated == 0]$complete_11_weeks))

untestable <- (!pretrend_flat) ||
  (length(control_ids) < 100) ||
  (abs(bal_tab[treated == 0]$mean_pre_sessions - bal_tab[treated == 1]$mean_pre_sessions) > 0.5)

verdict <- if (untestable) {
  "untestable"
} else if (did_est < 0 && did_hi < 0) {
  "supports"
} else if (did_est >= 0) {
  "refutes"
} else {
  "inconclusive"
}

add_result("verdict", "untestable_if_clause",
           "Pre-trends are not flat, so the arms were already diverging before cessation; or campaign coverage was near-total, leaving a comparison arm too small or too unlike the treated arm to support the contrast; or the bot cutover date cannot be pinned to a week",
           "quoted from phase5_specs.csv")
add_result("verdict", "pre_trends_flat", ifelse(pretrend_flat, "yes", "NO"),
           paste0("joint Wald p = ", signif(wald_pre$p, 3)))
add_result("verdict", "comparison_arm_adequate",
           ifelse(length(control_ids) >= 100, "size yes", "size no"),
           paste0("n = ", length(control_ids), " against ", length(treated_ids), " treated; ",
                  "campaign coverage ",
                  round(100 * length(intersect(treated_ids, active_ids)) / length(active_ids), 1),
                  "% of the active population"))
add_result("verdict", "arms_alike",
           ifelse(abs(bal_tab[treated == 0]$mean_pre_sessions -
                      bal_tab[treated == 1]$mean_pre_sessions) <= 0.5, "yes", "NO"),
           "comparison arm is defined on having been active; the treated arm is not, so the imbalance is structural to the spec's own arm definitions")
add_result("verdict", "panel_entry_imbalance", round(100 * entry_gap, 1),
           "percentage-point gap in the share of each arm observed for all 11 weeks")
add_result("verdict", "VERDICT", verdict,
           "evaluated against the pre-registered clauses, untestable_if checked first")

cat("\n=========================================\n")
cat("VERDICT:", toupper(verdict), "\n")
cat("pre-trends flat:", pretrend_flat, " (joint Wald p =", signif(wald_pre$p, 3), ")\n")
cat("=========================================\n")

# ---------------------------------------------------------------------------
# 13. Write results.
# ---------------------------------------------------------------------------

res <- do.call(rbind, results)

meta <- data.frame(
  section = "meta",
  metric = c("claim_id", "test_class", "spec_source", "amendment", "amendment_reason",
             "pre_window", "post_window_clean", "post_window_extended",
             "outcome", "broadcast_identification", "run_date"),
  value = c("Q-074",
            "bespoke (methodology 6a step 4) - LOWER evidentiary class",
            "phase5_specs.csv row Q-074",
            "clean post-window shortened from 5 Apr - 3 May 2026 to 6 Apr - 26 Apr 2026",
            "cutover_dating.md: wellbeing_moment_delivered first appears 27 Apr 2026, so a window to 3 May puts six days of a different product inside the after-period",
            "2026-02-09 to 2026-04-05 (8 weeks)",
            "2026-04-06 to 2026-04-26 (3 weeks)",
            "2026-04-06 to 2026-08-31 (confounded)",
            "teacher-initiated sessions (start_direction == Incoming) per contact per week, zero-filled",
            "opener text 'Hi again!' on start_direction == Outgoing; started_with_reminder NEVER used (RM-2)",
            format(Sys.Date())),
  note = "",
  stringsAsFactors = FALSE
)

res <- rbind(meta, res)
fwrite(res, file.path(out_dir, "q074_results.csv"))
cat("\nwritten:", file.path(out_dir, "q074_results.csv"), "-", nrow(res), "rows\n")
