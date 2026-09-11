# reminder_recompute.R
#
# Re-derives every reminder figure in the qual/quant synthesis after RM-1.
#
# Why this script exists
# ----------------------
# `started_with_reminder` in session_data.csv is built by functions/session_classification.R:67
# as a regex over `all_messages` — the WHOLE session transcript, not the opener. It matches
# "hi again|ready to pick up where you left off|welcome back|i was having some technical issues".
# Two consequences follow, and both are defects:
#   (a) it fires on user-started sessions where the bot happens to say "welcome back" mid-exchange;
#   (b) it only knows the pre-May-2026 reminder copy, so it misses every later nudge campaign.
#
# The earlier correction restricted to "the 15:00 campaign" but two different hours were both
# being called 15:00. `session_start` is UTC; `hour_num` in the message data is Lagos (UTC+1).
# Verified here. 15:00 Lagos = 14:00 UTC = the "Hi again!" campaign.
# 15:00 UTC = 16:00 Lagos = the "*aprendIA* has been updated" broadcast. Different campaigns.
#
# This script identifies the reminder population from message copy and send behaviour instead
# of from the flag, and reports every figure under four competing definitions.

suppressMessages({
  library(data.table)
  library(dplyr)
  library(stringr)
})

# ---------------------------------------------------------------------------
# 1. Load. Both files are large, so read only the columns needed.
# ---------------------------------------------------------------------------

session_cols <- c(
  "contact_id", "country", "group", "session_id", "session_start",
  "start_direction", "first_message_text", "msgs_per_session",
  "in_msgs_per_session", "impl_week", "time_since_prev_session",
  "session_type", "started_with_reminder", "cluster_label"
)

sessions <- fread(
  "data/nigeria/session_data.csv",
  select = session_cols
)

messages <- fread(
  "data/nigeria/clean_message_data.csv",
  select = c("contact_id", "session_id", "time_corrected", "hour_num",
             "weekday", "direction", "message_num")
)

# ---------------------------------------------------------------------------
# 2. Recover the Lagos-corrected send hour of each session's first message.
#    hour_num is Lagos; session_start is UTC. Confirm the offset rather than assume it.
# ---------------------------------------------------------------------------

setorder(messages, contact_id, session_id, time_corrected, message_num)

first_msg <- messages[
  , .SD[1],
  by = .(contact_id, session_id),
  .SDcols = c("time_corrected", "hour_num", "weekday", "direction")
]

first_msg[, hour_utc := as.integer(format(as.POSIXct(time_corrected, tz = "UTC"), "%H"))]

cat("--- timezone check: hour_num minus UTC hour of the same message ---\n")
print(first_msg[, .N, by = .(offset = (hour_num - hour_utc) %% 24)][order(-N)])

sessions <- merge(
  sessions,
  first_msg[, .(contact_id, session_id, hour_num, weekday)],
  by = c("contact_id", "session_id"),
  all.x = TRUE
)

cat("sessions:", nrow(sessions), " unmatched on hour:", sum(is.na(sessions$hour_num)), "\n")

# ---------------------------------------------------------------------------
# 3. Derived fields.
# ---------------------------------------------------------------------------

sessions <- sessions %>%
  mutate(
    resp = in_msgs_per_session > 0,
    gap_days = time_since_prev_session / 86400,
    gap_bin = cut(
      gap_days,
      breaks = c(-Inf, 3, 7, 14, 21, 30, 45, 60, 90, Inf),
      labels = c("<3", "3-7", "7-14", "14-21", "21-30", "30-45", "45-60", "60-90", "90+"),
      right = FALSE
    )
  ) %>%
  as.data.table()

# ---------------------------------------------------------------------------
# 4. Identify the reminder campaigns empirically, from bot-started openers.
#    Every outbound-started opener sent to more than ~500 contacts is listed and
#    inspected, rather than assuming a single known string.
# ---------------------------------------------------------------------------

cat("\n--- bot-started (outbound) session openers, by volume ---\n")

opener_profile <- sessions[
  start_direction == "Outgoing",
  .(
    n = .N,
    flagged = sum(started_with_reminder),
    resp_pct = round(100 * mean(resp), 1),
    median_gap_days = round(median(gap_days, na.rm = TRUE), 1),
    send_days = uniqueN(as.Date(session_start)),
    first_send = as.Date(min(session_start)),
    last_send = as.Date(max(session_start)),
    modal_hour_lagos = as.integer(names(sort(table(hour_num), decreasing = TRUE))[1])
  ),
  by = .(opener = str_squish(str_sub(first_message_text, 1, 46)))
][order(-n)]

print(head(opener_profile, 18))

# The nine broadcast campaigns. Each was read in full before inclusion; all nine are
# unsolicited bot outreach to a contact who was not mid-conversation.
campaign_strings <- c(
  "Hi again!",
  "aprendIA* has been updated",
  "Pick what's closest",
  "Choose what you need right now",
  "Solve a Challenge* works best",
  "If today is full",
  "Quick check so support fits",
  "If you started *Learn a Skill",
  "If your class feels restless"
)

sessions[, campaign := NA_character_]
for (pattern in campaign_strings) {
  sessions[
    start_direction == "Outgoing" & str_detect(first_message_text, fixed(pattern)),
    campaign := pattern
  ]
}

# ---------------------------------------------------------------------------
# 5. What the flag actually captures, and what it discards.
# ---------------------------------------------------------------------------

cat("\n--- the 6,951 flagged sessions, decomposed ---\n")
print(sessions[started_with_reminder == TRUE,
  .(n = .N, resp_pct = round(100 * mean(resp), 1)),
  by = .(is_campaign = !is.na(campaign), start_direction)][order(-n)])

cat("\n--- campaigns the flag misses entirely ---\n")
print(sessions[!is.na(campaign),
  .(n = .N, flagged = sum(started_with_reminder)),
  by = campaign][order(-n)])

# ---------------------------------------------------------------------------
# 6. Four competing population definitions. None is silently preferred.
#
#    A  — the "Hi again!" campaign only. The only daily campaign in the corpus
#         (171 send days). Single copy, wide gap range: the cleanest gradient test.
#    B  — all nine broadcast nudge campaigns, whole corpus.
#    C  — copy-agnostic behavioural cut: any bot-started session where the contact
#         had been silent 3+ days. Does not depend on knowing the copy.
#    D  — B intersected with the 3+ day dormancy condition.
# ---------------------------------------------------------------------------

pop_a <- sessions[campaign == "Hi again!"]
pop_b <- sessions[!is.na(campaign)]
pop_c <- sessions[start_direction == "Outgoing" & gap_days >= 3]
pop_d <- sessions[!is.na(campaign) & gap_days >= 3]

report_population <- function(dt, label) {
  cat("\n=====", label, "=====\n")
  cat("sends:", nrow(dt),
      " teachers:", uniqueN(dt$contact_id),
      " response:", round(100 * mean(dt$resp), 1), "%\n")
  print(dt[!is.na(gap_bin),
    .(n = .N, resp_pct = round(100 * mean(resp), 1)),
    by = gap_bin][order(gap_bin)])
}

report_population(pop_a, "A: Hi again! daily campaign")
report_population(pop_b, "B: all nine broadcast campaigns")
report_population(pop_c, "C: any bot-started send after 3+ days silence")
report_population(pop_d, "D: campaign send after 3+ days silence")

# ---------------------------------------------------------------------------
# 7. Is the residual gradient distinguishable from noise? Chi-square on A,
#    which is the only population with one copy across the full gap range.
# ---------------------------------------------------------------------------

gradient_tab <- pop_a %>%
  filter(!is.na(gap_bin), gap_bin %in% c("<3", "3-7", "7-14", "14-21", "21-30", "30-45", "45-60")) %>%
  mutate(gap_bin = droplevels(gap_bin)) %>%
  with(table(gap_bin, resp))

cat("\n--- A: response by gap bin, chi-square ---\n")
print(gradient_tab)
print(chisq.test(gradient_tab))

# Wilson intervals on the two endpoint bins, so the spread can be read against its uncertainty.
wilson <- function(k, n) {
  p <- k / n
  z <- 1.96
  denom <- 1 + z^2 / n
  centre <- (p + z^2 / (2 * n)) / denom
  half <- z * sqrt(p * (1 - p) / n + z^2 / (4 * n^2)) / denom
  round(100 * c(centre - half, centre + half), 1)
}

cat("\n--- A: 95% Wilson intervals by gap bin ---\n")
for (b in levels(droplevels(pop_a[!is.na(gap_bin)]$gap_bin))) {
  s <- pop_a[gap_bin == b]
  if (nrow(s) == 0) next
  ci <- wilson(sum(s$resp), nrow(s))
  cat(sprintf("%-7s n=%5d  %5.1f%%  [%.1f, %.1f]\n",
              b, nrow(s), 100 * mean(s$resp), ci[1], ci[2]))
}

# ---------------------------------------------------------------------------
# 8. Q-023: effectiveness by user type.
# ---------------------------------------------------------------------------

by_cluster <- function(dt, label) {
  cat("\n---", label, "by cluster ---\n")
  print(dt[, .(
    sends = .N,
    teachers = uniqueN(contact_id),
    resp_pct = round(100 * mean(resp), 1),
    median_msgs_if_responded = as.double(median(msgs_per_session[resp]))
  ), by = cluster_label][order(-sends)])
  cat("--- by cohort ---\n")
  print(dt[, .(sends = .N, resp_pct = round(100 * mean(resp), 1)), by = group])
  cat("--- gap x cluster ---\n")
  print(dt[!is.na(gap_bin),
    .(n = .N, resp_pct = round(100 * mean(resp), 1)),
    by = .(cluster_label, gap_bin)][order(cluster_label, gap_bin)])
}

by_cluster(pop_a, "A")
by_cluster(pop_b, "B")

# ---------------------------------------------------------------------------
# 9. Q-024: send timing. Hour is confounded with campaign identity, so report
#    how many distinct campaigns sit in each hour before reading anything into it.
# ---------------------------------------------------------------------------

cat("\n--- B: send hour (Lagos) x campaign confound ---\n")
print(pop_b[, .(
  n = .N,
  resp_pct = round(100 * mean(resp), 1),
  distinct_campaigns = uniqueN(campaign)
), by = hour_num][order(-n)])

cat("\n--- weekday, A (daily campaign: weekday is genuinely varied) ---\n")
print(pop_a[, .(n = .N, resp_pct = round(100 * mean(resp), 1)), by = weekday][order(-resp_pct)])

cat("\n--- weekday, B (each campaign fires on 1-3 days: weekday = campaign) ---\n")
print(pop_b[, .(n = .N, resp_pct = round(100 * mean(resp), 1),
                distinct_campaigns = uniqueN(campaign)), by = weekday][order(-n)])

cat("\n--- A: weekday chi-square ---\n")
print(chisq.test(with(pop_a, table(weekday, resp))))

# ---------------------------------------------------------------------------
# 10. TMP-DN-14: the data-note openers, to end of Week 13 and full series.
#     Restricted to bot-started sessions, which the original refresh did not do.
# ---------------------------------------------------------------------------

note_openers <- c(
  "hi_again" = "Hi again!",
  "technical_issues" = "I was having some technical issues",
  "missed_message" = "I missed your last message",
  "eyes_emoji" = "\U0001F440"
)

opener_stats <- function(pattern, week_cap = NULL) {
  dt <- sessions[start_direction == "Outgoing" & str_detect(first_message_text, fixed(pattern))]
  if (!is.null(week_cap)) dt <- dt[impl_week <= week_cap]
  data.table(
    sends = nrow(dt),
    resp_pct = if (nrow(dt)) round(100 * mean(dt$resp), 1) else NA_real_,
    median_msgs = if (nrow(dt)) as.double(median(dt$msgs_per_session)) else NA_real_
  )
}

cat("\n--- TMP-DN-14 openers, to end of Week 13 ---\n")
print(rbindlist(lapply(note_openers, opener_stats, week_cap = 13), idcol = "opener"))

cat("\n--- TMP-DN-14 openers, full series ---\n")
print(rbindlist(lapply(note_openers, opener_stats), idcol = "opener"))

cat("\n--- the timezone error in the previous DN-14 caveat, shown both ways ---\n")
sessions[, hour_utc := as.integer(format(session_start, "%H"))]
cat("bot-started sessions at hour 15 UTC:\n")
print(sessions[start_direction == "Outgoing" & hour_utc == 15,
  .N, by = .(opener = str_squish(str_sub(first_message_text, 1, 40)))][order(-N)][1:4])
cat("bot-started sessions at hour 15 Lagos (hour_num):\n")
print(sessions[start_direction == "Outgoing" & hour_num == 15,
  .N, by = .(opener = str_squish(str_sub(first_message_text, 1, 40)))][order(-N)][1:4])

# ---------------------------------------------------------------------------
# 11. TMP-DR-14: does the 7-day reminder threshold have any support?
#     Test the 7-day neighbourhood in fine bins on population A and D.
# ---------------------------------------------------------------------------

fine_bin <- function(g) {
  cut(g, breaks = c(3, 5, 6, 7, 8, 9, 10, 14),
      labels = c("3-5", "5-6", "6-7", "7-8", "8-9", "9-10", "10-14"), right = FALSE)
}

cat("\n--- fine gap bins around the 7-day threshold ---\n")
for (nm in c("pop_a", "pop_d")) {
  dt <- get(nm)
  cat("\n", nm, ":\n", sep = "")
  print(dt[gap_days >= 3 & gap_days < 14,
    .(n = .N, resp_pct = round(100 * mean(resp), 1)),
    by = .(bin = fine_bin(gap_days))][order(bin)])
}

cat("\n--- scale-up occasional users: sessions per active teacher, and gap ---\n")
so <- sessions[group == "Scale-up" & cluster_label == "Occasional users"]
cat("median time_since_prev_session (days):", round(median(so$gap_days, na.rm = TRUE), 2), "\n")
cat("mean (days):", round(mean(so$gap_days, na.rm = TRUE), 2), "\n")

cat("\ndone.\n")
