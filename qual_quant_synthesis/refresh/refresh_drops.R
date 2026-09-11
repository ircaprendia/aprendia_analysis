# Distilled drop reconstruction — phase 2, batch: drops (manifest C-85 to C-101)
# Nigeria only. Data refreshed 31 Aug 2026; event schema rebuilt 3 Sep 2026.

suppressMessages(library(tidyverse))

contacts <- read_csv("data/nigeria/contacts_data.csv", show_col_types = FALSE)
sessions <- read_csv("data/nigeria/session_data.csv", show_col_types = FALSE)
long     <- read_csv("data/session_data_long.csv", show_col_types = FALSE) %>%
  filter(country == "nigeria")
events   <- read_csv("data/nigeria/event_schema.csv", show_col_types = FALSE)

cat("\n===== C-101 dataset scope =====\n")
cat("contacts:", nrow(contacts), " pilot:", sum(contacts$group == "Pilot"),
    " scale-up:", sum(contacts$group == "Scale-up"), "\n")
cat("sessions:", nrow(sessions), " ever-active (>=1 session):",
    n_distinct(sessions$contact_id), "\n")
cat("date range:", format(min(sessions$session_start)), "to",
    format(max(sessions$session_start)), "\n")
cat("max impl_week:", max(sessions$impl_week, na.rm = TRUE), "\n")

# ---- C-85 / C-86: weekly active teachers by cohort ----
cat("\n===== C-85/C-86 weekly actives by cohort (calendar week) =====\n")
wk <- sessions %>%
  mutate(cal_week = floor_date(as.Date(session_start), "week", week_start = 1)) %>%
  group_by(group, cal_week) %>%
  summarise(active = n_distinct(contact_id), .groups = "drop")
pilot_wk <- wk %>% filter(group == "Pilot")
su_wk    <- wk %>% filter(group == "Scale-up")
cat("Pilot peak:", max(pilot_wk$active), "at",
    format(pilot_wk$cal_week[which.max(pilot_wk$active)]), "\n")
cat("Pilot mean weeks 1-15 of its own series:",
    round(mean(head(pilot_wk$active, 15)), 1), "\n")
cat("Pilot last 4 complete weeks:\n"); print(tail(pilot_wk, 5))
cat("Scale-up peak:", max(su_wk$active), "at",
    format(su_wk$cal_week[which.max(su_wk$active)]), "\n")
cat("Scale-up last 5 weeks:\n"); print(tail(su_wk, 5))

# Also on the drop's own clock: implementation week
cat("\n-- by impl_week --\n")
wk_impl <- sessions %>%
  group_by(group, impl_week) %>%
  summarise(active = n_distinct(contact_id), .groups = "drop")
print(wk_impl %>% filter(group == "Pilot", impl_week %in% c(1:15, 31:33, 53:55)) %>% as.data.frame())
print(wk_impl %>% filter(group == "Scale-up", impl_week %in% c(12:16, 53:55)) %>% as.data.frame())

# ---- C-87: churn vs reactivation balance ----
cat("\n===== C-87 churn / reactivation / new by impl_week =====\n")
new_users <- sessions %>%
  group_by(contact_id) %>% slice_min(session_start, n = 1, with_ties = FALSE) %>%
  ungroup() %>% count(impl_week, name = "new_users")
churn_wk <- long %>% filter(churned == 1) %>% count(impl_week, name = "churn_events")
react_wk <- long %>% filter(reactivated == 1) %>% count(impl_week, name = "reactivations")
bal <- new_users %>% full_join(churn_wk, by = "impl_week") %>%
  full_join(react_wk, by = "impl_week") %>% arrange(impl_week) %>%
  replace_na(list(new_users = 0, churn_events = 0, reactivations = 0)) %>%
  mutate(net = new_users + reactivations - churn_events,
         cum_net = cumsum(net))
print(as.data.frame(bal))
cat("total churn events:", sum(bal$churn_events),
    " total reactivations:", sum(bal$reactivations), "\n")
cat("contacts ever churned:", n_distinct(long$contact_id[long$churned == 1]),
    " ever reactivated:", n_distinct(long$contact_id[long$reactivated == 1]), "\n")

# ---- C-88: scale-up intake volume ----
cat("\n===== C-88 new contacts by impl_week, scale-up =====\n")
su_new <- sessions %>% filter(group == "Scale-up") %>%
  group_by(contact_id) %>% slice_min(session_start, n = 1, with_ties = FALSE) %>%
  ungroup() %>% count(impl_week, name = "new_users") %>% arrange(impl_week)
print(as.data.frame(su_new))
cat("weeks 22-24 total:", sum(su_new$new_users[su_new$impl_week %in% 22:24]), "\n")

# ---- C-89: repeat onboarding ----
cat("\n===== C-89 repeat onboarding =====\n")
onb_sess <- sessions %>% filter(session_type == "User onboarding") %>%
  count(contact_id, name = "n_onb")
cat("session-based, >=3 onboarding sessions:", sum(onb_sess$n_onb >= 3),
    " >=2:", sum(onb_sess$n_onb >= 2), " contacts with any:", nrow(onb_sess), "\n")
onb_ev <- events %>%
  filter(event_type %in% c("class_size_reported","materials_tier_reported",
                           "learner_level_reported","gender_reported",
                           "grade_level_reported","main_challenge_reported",
                           "subject_taught_reported","years_teaching_reported",
                           "school_type_reported")) %>%
  filter(!is.na(session_id)) %>%
  distinct(contact_id, session_id) %>% count(contact_id, name = "n_onb_sess")
cat("event-based, onboarding answered in >=3 distinct sessions:",
    sum(onb_ev$n_onb_sess >= 3), " of", nrow(onb_ev), "\n")

# ---- C-90: mod1 -> mod2 by unique teachers ----
cat("\n===== C-90 mod1->mod2, unique teachers =====\n")
f <- function(m1, m2, nm) {
  a <- sum(contacts[[m1]] > 0, na.rm = TRUE); b <- sum(contacts[[m2]] > 0, na.rm = TRUE)
  cat(sprintf("%-10s mod1 %5d -> mod2 %4d (%.1f%%)\n", nm, a, b, 100 * b / a))
}
f("classroom_mod1_start", "classroom_mod2_start", "Classroom")
f("reading_mod1_start",   "reading_mod2_start",   "Reading")
f("maths_mod1_start",     "maths_mod2_start",     "Maths")
cat("Pilot only:\n")
cp <- contacts %>% filter(group == "Pilot")
for (crs in list(c("classroom_mod1_start","classroom_mod2_start","Classroom"),
                 c("reading_mod1_start","reading_mod2_start","Reading"),
                 c("maths_mod1_start","maths_mod2_start","Maths"))) {
  a <- sum(cp[[crs[1]]] > 0, na.rm = TRUE); b <- sum(cp[[crs[2]]] > 0, na.rm = TRUE)
  cat(sprintf("%-10s mod1 %5d -> mod2 %4d (%.1f%%)\n", crs[3], a, b, 100 * b / a))
}

# ---- C-91: course selection vs module progression ----
cat("\n===== C-91 course-linked sessions and module progression by course =====\n")
cat("all sessions with a which_course value:\n")
print(sessions %>% filter(!is.na(which_course)) %>% count(which_course, sort = TRUE) %>%
        mutate(pct = round(100 * n / sum(n), 1)))
cat("\nmodule-progression sessions by course:\n")
print(sessions %>% filter(session_type == "Module progression", !is.na(which_course)) %>%
        count(which_course, sort = TRUE) %>% mutate(pct = round(100 * n / sum(n), 1)))
cat("\ncourse_selected sessions by course:\n")
print(sessions %>% filter(course_selected == 1 | course_selected == TRUE) %>%
        count(which_course, sort = TRUE))

# ---- C-93: question type distribution on the drop's denominator ----
cat("\n===== C-93 question sessions, drop-02 denominator =====\n")
q <- sessions %>% filter(session_type %in% c("Question asking", "Quick question"))
cat("n =", nrow(q), "\n")
print(q %>% count(subtype, sort = TRUE) %>% mutate(pct = round(100 * n / sum(n), 1)))

# ---- C-98: scale-up occasional session floor and inter-message gap ----
cat("\n===== C-98 scale-up occasional plateau =====\n")
so <- sessions %>% filter(group == "Scale-up", cluster_label == "Occasional users")
spw <- so %>% group_by(message_week) %>%
  summarise(sess = n(), active = n_distinct(contact_id),
            per_active = round(n() / n_distinct(contact_id), 2), .groups = "drop")
print(as.data.frame(head(spw, 20)))
cat("median time_since_prev_session (days), scale-up occasional:",
    round(median(so$time_since_prev_session, na.rm = TRUE) / 86400, 2), "\n")
cat("median gap_secs from long file (days):",
    round(median(long$gap_secs[long$group == "Scale-up"], na.rm = TRUE) / 86400, 2), "\n")

# ---- C-100: power-user durability by cohort ----
cat("\n===== C-100 power users active at message_week 38 =====\n")
pw <- sessions %>% filter(cluster_label == "Power users")
denom <- pw %>% distinct(contact_id, group) %>% count(group, name = "n_power")
reach <- pw %>% group_by(contact_id, group) %>%
  summarise(max_wk = max(message_week, na.rm = TRUE), .groups = "drop")
print(denom)
print(reach %>% group_by(group) %>%
        summarise(median_max_wk = median(max_wk),
                  pct_reach_17 = round(100 * mean(max_wk >= 17), 1),
                  pct_reach_38 = round(100 * mean(max_wk >= 38), 1), .groups = "drop"))
