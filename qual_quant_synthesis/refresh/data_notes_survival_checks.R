# Data-note refresh — survival, reminder openers, active-day and cut-off checks
# Follow-ups to data_notes_sessions.R and data_notes_messages.R.
# Manifest items C-04/11 (median at published cut-offs), C-10/29/33 (survival),
# C-23 (bot openers, RM-1 campaign check), C-32 (current session/question taxonomy).
# Run from repo root with Rscript.

# ---- part 1: churn-flag survival ----
suppressMessages({library(data.table); library(tidyverse); library(survival)})

long <- fread("data/nigeria/session_data_long.csv",
  select=c("contact_id","group","session_start","churned","reactivated","gap_secs"),
  showProgress=FALSE) %>% as_tibble()

fc <- long %>%
  arrange(contact_id, session_start) %>%
  group_by(contact_id, group) %>%
  summarise(
    first_session = min(session_start),
    last_session  = max(session_start),
    any_churn = any(churned %in% TRUE),
    churn_time = if (any(churned %in% TRUE)) min(session_start[churned %in% TRUE]) else as.POSIXct(NA),
    .groups="drop") %>%
  mutate(time_days = if_else(any_churn,
      as.numeric(difftime(churn_time, first_session, units="days")),
      as.numeric(difftime(last_session, first_session, units="days")))) %>%
  filter(time_days >= 0)

cat("contacts:", nrow(fc), "events:", sum(fc$any_churn), "\n")
km <- survfit(Surv(time_days, any_churn) ~ 1, data=fc)
cat("\n-- overall KM --\n"); print(summary(km, times=c(7,14,21,30,45,60,70,90)))
cat("\n-- pilot KM --\n"); print(summary(survfit(Surv(time_days, any_churn) ~ 1, data=filter(fc, group=="Pilot")), times=c(7,14,30,60,70,90)))
cat("\n-- KM by group --\n"); print(summary(survfit(Surv(time_days, any_churn) ~ group, data=fc), times=c(14,30,70)))

# active-day survival by cluster (C-33): n active days before first churn
ct <- read_csv("data/nigeria/contacts_data.csv", show_col_types=FALSE) %>% select(contact_id, cluster_label)
ad <- long %>% mutate(day = as.Date(session_start)) %>%
  left_join(ct, by="contact_id") %>%
  group_by(contact_id, cluster_label, group) %>%
  summarise(active_days = n_distinct(day),
            any_churn = any(churned %in% TRUE), .groups="drop")
cat("\n-- survival on ACTIVE DAYS by cluster (all contacts) --\n")
print(summary(survfit(Surv(active_days, any_churn) ~ cluster_label, data=ad), times=c(1,2,5,10,20,56)))
cat("\n-- share of contacts with exactly 1 active day, by cluster --\n")
print(ad %>% group_by(cluster_label) %>% summarise(n=n(), pct_one_day=round(mean(active_days==1)*100,1)))

# ---- part 2: user-initiated active days, openers, taxonomy ----
suppressMessages({library(data.table); library(tidyverse); library(survival)})
s <- fread("data/nigeria/session_data.csv",
  select=c("contact_id","group","session_start","impl_week","start_direction",
           "in_msgs_per_session","first_message_text","cluster_label","session_type","subtype","which_course"),
  showProgress=FALSE) %>% as_tibble()

cat("=== top bot-started openers, full series ===\n")
s %>% filter(start_direction=="Outgoing") %>%
  mutate(op = str_sub(str_squish(first_message_text), 1, 70)) %>%
  count(op, sort=TRUE) %>% head(12) %>% print(width=Inf)

cat("\n=== 15:00-hour bot-started openers ===\n")
s %>% filter(start_direction=="Outgoing", format(session_start,"%H")=="15") %>%
  mutate(op = str_sub(str_squish(first_message_text), 1, 70)) %>%
  count(op, sort=TRUE) %>% head(8) %>% print(width=Inf)

cat("\n=== C-33 active days, USER-INITIATED sessions only ===\n")
ad <- s %>% filter(in_msgs_per_session > 0) %>%
  mutate(day = as.Date(session_start)) %>%
  group_by(contact_id, group, cluster_label) %>%
  summarise(active_days = n_distinct(day), .groups="drop")
ad %>% group_by(cluster_label) %>%
  summarise(n=n(), pct_one_active_day=round(mean(active_days==1)*100,1),
            median_days=median(active_days)) %>% print(width=Inf)
cat("\npilot only:\n")
ad %>% filter(group=="Pilot") %>% group_by(cluster_label) %>%
  summarise(n=n(), pct_one_active_day=round(mean(active_days==1)*100,1),
            median_days=median(active_days)) %>% print(width=Inf)

cat("\n=== C-10/C-29 KM on 14-day inactivity as of data end ===\n")
end_date <- max(s$session_start)
km_frame <- s %>% filter(in_msgs_per_session > 0) %>%
  group_by(contact_id, group) %>%
  summarise(first=min(session_start), last=max(session_start), .groups="drop") %>%
  mutate(days_since_last = as.numeric(difftime(end_date, last, units="days")),
         event = days_since_last > 14,
         time_days = as.numeric(difftime(last, first, units="days")))
cat("data end:", format(end_date), "| contacts:", nrow(km_frame), "| churn events:", sum(km_frame$event), "\n")
print(summary(survfit(Surv(time_days, event) ~ 1, data=km_frame), times=c(1,7,14,21,30,45,70,90,120)))
cat("\n-- pilot only, weeks 1-15 population (first session in wk<=15) --\n")
p <- km_frame %>% filter(group=="Pilot")
print(summary(survfit(Surv(time_days, event) ~ 1, data=p), times=c(1,7,14,30,70,90)))

cat("\n=== C-32 session/question types (current taxonomy) ===\n")
s %>% count(session_type, sort=TRUE) %>% print(n=20)
cat("\nquestion-type subtypes among 'question' session types:\n")
s %>% filter(str_detect(tolower(session_type), "question")) %>%
  count(session_type, subtype, sort=TRUE) %>% print(n=25)

# ---- part 3: median messages at the published cut-off dates ----
suppressMessages({library(data.table); library(tidyverse)})
m <- fread("data/nigeria/clean_message_data.csv", select=c("contact_id","date","impl_week"), showProgress=FALSE)
m[, d := as.Date(date)]
for (cut in as.Date(c("2025-10-07","2025-10-16","2025-10-23"))) {
  sub <- m[d <= cut]
  tot <- sub[, .N, by=contact_id]
  cat(format(as.Date(cut,origin="1970-01-01")), ": users", nrow(tot), "| median msgs", median(tot$N), "| total msgs", nrow(sub), "\n")
}
