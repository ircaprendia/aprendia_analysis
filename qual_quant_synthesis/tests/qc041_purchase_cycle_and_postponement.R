# QC-041 — do returns after a gap key to the calendar month, and do gaps resolve
# Pre-registered spec: ai_led_analysis/qual_quant_synthesis/phase5_specs.csv, row QC-041
# Run from repo root.
#
# CH-2 applies: the churned flag is NOT used. Terminal status is derived directly
# from each teacher's last observed session against the 31 Aug 2026 cut.
# ST-1 applies: the session definition determines what counts as a gap, so this is
# computed fresh and never compared with published session figures.

suppressMessages({
  library(data.table)
  library(dplyr)
})

out <- function(...) cat(..., "\n", sep = "")

cut_date <- as.POSIXct("2026-08-31 23:59:59", tz = "UTC")
gap_secs <- 7 * 24 * 3600

ses <- fread("data/nigeria/session_data.csv",
             select = c("contact_id", "session_id", "session_start",
                        "start_direction", "time_since_prev_session"),
             showProgress = FALSE)

# Day-of-month is a local-calendar concept for Nigerian teachers, and
# session_start is stored in UTC. Lagos is UTC+1. Computed in Lagos time.
ses[, start_lagos := session_start + 3600]
ses[, dom := as.integer(format(start_lagos, "%d"))]
ses[, wday := format(start_lagos, "%a")]
ses[, mon := format(start_lagos, "%Y-%m")]
ses[, moy := format(start_lagos, "%m")]

inc <- ses[start_direction == "Incoming"]
out("teacher-initiated sessions: ", nrow(inc), " over ", uniqueN(inc$contact_id), " teachers")
out("time_since_prev_session is in seconds; NA for a teacher's first session: ",
    sum(is.na(inc$time_since_prev_session)))

inc[, is_return := !is.na(time_since_prev_session) & time_since_prev_session >= gap_secs]
out("returns after a gap of 7+ days: ", sum(inc$is_return),
    " (", round(100 * mean(inc$is_return), 1), "% of teacher-initiated sessions)")
out("contributing teachers: ", uniqueN(inc[is_return == TRUE]$contact_id))

# ---------------------------------------------------------------
# (a) Periodicity — day-of-month of returns against the all-session baseline.
# ---------------------------------------------------------------
out("\n== (a) day-of-month ratio series ==")
base_tab <- inc[, .(base_n = .N), by = dom][order(dom)]
ret_tab  <- inc[is_return == TRUE, .(ret_n = .N, teachers = uniqueN(contact_id)),
                by = dom][order(dom)]
dm <- merge(base_tab, ret_tab, by = "dom", all.x = TRUE)
dm[is.na(ret_n), `:=`(ret_n = 0L, teachers = 0L)]
dm[, base_p := base_n / sum(base_n)]
dm[, ret_p := ret_n / sum(ret_n)]
dm[, ratio := round(ret_p / base_p, 3)]
print(as.data.frame(dm[, .(dom, base_n, ret_n, teachers, ratio)]))

expected <- dm$base_p * sum(dm$ret_n)
cs <- chisq.test(x = dm$ret_n, p = dm$base_p, rescale.p = TRUE)
out("\nchi-square against the all-session day-of-month baseline:")
out("  X2 = ", round(cs$statistic, 2), ", df = ", cs$parameter,
    ", p = ", format.pval(cs$p.value, digits = 3))

# opening week of the calendar month
inc[, opening_week := dom <= 7]
p_ret_open <- mean(inc[is_return == TRUE]$opening_week)
p_base_open <- mean(inc$opening_week)
out("\nshare of returns falling in days 1-7: ", round(100 * p_ret_open, 1), "%")
out("share of all teacher-initiated sessions in days 1-7: ", round(100 * p_base_open, 1), "%")
out("opening-week ratio: ", round(p_ret_open / p_base_open, 3))

# ---------------------------------------------------------------
# Spec's own robustness requirement: control weekday, exclude month-of-year.
# ---------------------------------------------------------------
out("\n== (a) robustness: weekday controlled, month-of-year excluded ==")
m_raw <- glm(is_return ~ opening_week, data = inc, family = binomial())
m_wd  <- glm(is_return ~ opening_week + factor(wday), data = inc, family = binomial())
m_full <- glm(is_return ~ opening_week + factor(wday) + factor(mon),
              data = inc, family = binomial())

showco <- function(m, label) {
  co <- summary(m)$coefficients
  r <- co["opening_weekTRUE", ]
  out(label, ": log-odds = ", round(r[1], 4),
      ", OR = ", round(exp(r[1]), 3),
      ", 95% CI = [", round(exp(r[1] - 1.96 * r[2]), 3), ", ",
      round(exp(r[1] + 1.96 * r[2]), 3), "]",
      ", p = ", format.pval(r[4], digits = 3))
}
showco(m_raw, "raw")
showco(m_wd, "weekday controlled")
showco(m_full, "weekday + calendar-month fixed effects")

# December and July troughs sit near month boundaries — drop them
inc_nodt <- inc[!(moy %in% c("12", "07"))]
m_nodt <- glm(is_return ~ opening_week + factor(wday), data = inc_nodt, family = binomial())
showco(m_nodt, "Dec and Jul excluded, weekday controlled")

# ---------------------------------------------------------------
# (b) Postpone versus abandon.
# CH-2: terminal status derived from the teacher's own last session.
# ---------------------------------------------------------------
out("\n== (b) resolved versus terminal, by gap length ==")

setorder(ses, contact_id, session_start)
last_sess <- ses[, .(last_session = max(session_start)), by = contact_id]

gaps <- inc[is_return == TRUE, .(contact_id, session_start, time_since_prev_session)]
# A gap "opens" at the end of the previous session; approximated by the return
# time minus the gap length, which is the previous session's start.
gaps[, gap_open := session_start - time_since_prev_session]
gaps[, gap_days := time_since_prev_session / 86400]

# Every observed 7-day-plus gap that produced a return is by construction resolved.
# The terminal cases are the open-ended gaps: each teacher's final session, where
# no return has happened by the cut.
terminal <- last_sess[, .(contact_id, gap_open = last_session)]
terminal[, gap_days := as.numeric(difftime(cut_date, gap_open, units = "days"))]
terminal <- terminal[gap_days >= 7]

# 60-day restriction so terminal status has time to be observed.
restrict <- cut_date - 60 * 24 * 3600
gaps_r <- gaps[gap_open <= restrict]
term_r <- terminal[gap_open <= restrict]

out("resolved gaps (>=7d, opening >=60d before cut): ", nrow(gaps_r),
    " over ", uniqueN(gaps_r$contact_id), " teachers")
out("terminal gaps (>=7d open at cut, opening >=60d before cut): ", nrow(term_r),
    " over ", uniqueN(term_r$contact_id), " teachers")

band_of <- function(x) cut(x, breaks = c(7, 14, 30, 60, 90, Inf),
                           labels = c("7-14d", "14-30d", "30-60d", "60-90d", "90d+"),
                           right = FALSE)
gaps_r[, band := band_of(gap_days)]
term_r[, band := band_of(gap_days)]

tab <- merge(
  gaps_r[, .(resolved = .N), by = band],
  term_r[, .(terminal = .N), by = band],
  by = "band", all = TRUE
)
tab[is.na(resolved), resolved := 0L][is.na(terminal), terminal := 0L]
tab[, resolved_share := round(resolved / (resolved + terminal), 3)]
print(as.data.frame(tab[order(band)]))
out("\nCONSTRUCTION ARTEFACT, stated not corrected: the spec's 60-day restriction")
out("is applied to the gap-OPEN date, so any terminal gap in this sample has been")
out("open for at least 60 days by definition. The 7-14d, 14-30d and 30-60d bands")
out("therefore show 100% resolved by construction, not by finding. Only the")
out("60-90d and 90d+ bands carry a meaningful resolved-versus-terminal contrast.")

tot_res <- nrow(gaps_r); tot_term <- nrow(term_r)
out("\ntotal resolved: ", tot_res, "; total terminal: ", tot_term,
    "; resolved share = ", round(100 * tot_res / (tot_res + tot_term), 1), "%")

# Teacher-grain profile, which is the spec's stated unit for (b).
tp <- merge(
  gaps_r[, .(n_resolved = .N), by = contact_id],
  term_r[, .(n_terminal = .N), by = contact_id],
  by = "contact_id", all = TRUE
)
tp[is.na(n_resolved), n_resolved := 0L][is.na(n_terminal), n_terminal := 0L]
out("\nteacher-grain profile (teachers with at least one 7d+ gap):")
out("  teachers: ", nrow(tp))
out("  ever resolved a gap: ", sum(tp$n_resolved > 0),
    " (", round(100 * mean(tp$n_resolved > 0), 1), "%)")
out("  ended on a terminal gap: ", sum(tp$n_terminal > 0),
    " (", round(100 * mean(tp$n_terminal > 0), 1), "%)")

# ---------------------------------------------------------------
# Pre-registered criterion.
# ---------------------------------------------------------------
out("\n== pre-registered criterion ==")
out("supports_if: returns over-represented in the opening week of the calendar")
out("            month against the all-session baseline, AND resolved share")
out("            substantially exceeds terminal share")
out("refutes_if: the day-of-month distribution of returns matches the baseline")
out("\nopening-week ratio: ", round(p_ret_open / p_base_open, 3),
    " (1.00 = no over-representation)")
out("resolved share: ", round(100 * tot_res / (tot_res + tot_term), 1), "%")
