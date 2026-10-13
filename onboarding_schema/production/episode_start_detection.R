# episode_start_detection.R
# Detects onboarding EPISODE START only — the boundary layer the rest of the
# onboarding_schema design depends on. Deliberately does not touch completion,
# abandonment, or per-question answer extraction; those are separate, later
# work that should sit on top of a validated boundary, not alongside it.
#
# Method: fixed-string match on the bot's own outgoing onboarding-opener text.
# Two template families cover the two generations, cleanly separated by the
# 2026-05-01 bot cutover already documented in
# event_schema/checks/onboarding_generation_and_pathways.R:
#   old (6q): "Let's get started! I have 6 questions about your classroom..."
#   new (5q): "Let's get started! I have 5 questions about your classroom..."
#
# v2 (2026-09-14): first validation round (20 agents, 100 contacts) found the
# raw trigger match alone isn't enough to call a match genuine or not — of 88
# flagged matches, most "false positive" calls from the first pass turned out,
# on manual re-check, to be genuine triggers that got interrupted (which
# counts as a real, aborted episode — Philip's call: only a WRONG match is a
# problem, a genuine trigger that gets rerouted still counts as an episode).
# Two matches were true wrong calls, each with an identifiable cause:
#   1. CT349c00ec… (msg 201) — the trigger fired while an EARLIER
#      episode (msg 10) was still open; the bot's own state treated it as a
#      resume ("Welcome back! You were at Step 3...") not a new episode.
#      Counting it separately would double-count one episode as two.
#   2. CTf6de7fce… (msg 83) — the exact trigger string got reused as
#      boilerplate INSIDE the unrelated "Solve a Challenge" flow, immediately
#      followed by a challenge menu, never Q1. The string isn't exclusively
#      onboarding-only copy.
# So this version classifies each match into three buckets by looking ahead
# up to 6 messages (any direction) instead of trusting the trigger alone:
#   - confirmed        : a real gender question appears in the lookahead
#                         window before any resume signal — genuine start.
#   - not_new_episode  : a "Welcome back... Step N" resume signal appears in
#                         the lookahead window before any gender question —
#                         this is bug type 1, excluded from episode_starts.
#   - unconfirmed       : neither appears in the window — could be bug type 2
#                         (reused boilerplate) OR a genuine trigger that got
#                         rerouted before Q1 (which still counts as an
#                         episode per Philip's rule). Kept in episode_starts
#                         but flagged, since only a human/agent check can
#                         tell those two apart — do not silently drop these.
#
# Out of scope for this pass (do not fix here — recall is a separate,
# already-scoped problem): the anchored (^) match still misses several
# confirmed phrasing variants (prefix variants, "Great! To help you best...",
# "Thank you for your eagerness to begin...", "Let's start by understanding
# a bit about your teaching context...") and an entire Hausa-language
# onboarding round. Fixing precision here should not be read as fixing
# recall too — that's still an open, documented gap.
#
# Read-only; writes nothing to data/. Outputs a table to the console / return
# value only, for the validation step (agent spot-check against raw chats)
# to consume.

suppressMessages(library(tidyverse))

cm <- read_csv("data/nigeria/clean_message_data.csv", show_col_types = FALSE)

# order by message_num, NOT time_sent — time_sent is NA for all incoming
# messages (found in the first validation round), which would silently
# scramble conversation order for any direction-mixed lookahead.
all_msgs <- cm %>%
  arrange(contact_id, message_num) %>%
  mutate(norm = message %>% str_to_lower() %>% str_remove_all("[*_]") %>% str_squish())

# v4 (2026-09-14): added a second trigger family for the "long tail" of
# recall gaps. The original anchored phrase misses openers where the bot
# weaves a contextual lead-in around whatever the teacher was just discussing
# ("Great! To help you best with teaching nouns, I'll just need to ask a few
# questions about your classroom..."). The lead-in itself varies endlessly
# (topic-specific, looks LLM-generated) and can't be enumerated, but the
# payload underneath it converges on a stable shape: "a few / some (quick)
# questions (about|to help/support/understand) ... class(room)". Checked 24
# of 141 matching messages by hand — zero false positives, no collision with
# the two known lesson-plan-builder confounds (those say "could you tell me:
# 1. Which grade..." without ever using "questions about your class(room)").
# Recovers 36 contacts previously invisible to the detector. Not anchored
# with ^, since this phrase is never the first thing in the message — it
# always follows a contextual acknowledgment sentence.
trigger_pattern <- paste(
  "^(great! )?let's get started! i have (5|6) questions about your classroom",
  "(a few|a couple of|some) (quick )?questions (about|to (understand|know|support|help)).{0,20}(your )?class(room)?",
  "^thank you! let's get started! i have (5|6) questions about your classroom",
  "first, let's get to know your teaching context better",
  sep = "|"
)
# added 2026-09-14: "Thank you!" prefix variant (own outgoing message before
# "Let's get started!", so the ^-anchored pattern above misses it across the
# message split) and the "First, let's get to know your teaching context
# better" topic-lead-in opener. Checked for false positives/negatives: 3 and
# 1 hits respectively, all genuine onboarding starts, no boilerplate or
# confound collisions, 2 of 3 and 1 of 1 not otherwise caught.
# widened from gender-only (2026-09-14): CTd2e8d8c9… showed a fully
# genuine, complete onboarding flow (Female -> grade 7 -> 35 students ->
# materials -> level, all answered) where the bot never actually sent a
# literal "what is your gender?" message — confirmed via time_corrected that
# this isn't a Telerivet ordering artifact, the question just wasn't asked
# in words that time.
#
# CORRECTION (2026-09-14, same day): "how many students are in your class?"
# was added alongside grade-level as a second confirmation signal, on the
# assumption that widening confirmation signals is a pure recall gain with
# no precision cost, since it's an inclusion check not an exclusion one.
# That assumption was WRONG — round-3 validation found this exact phrase
# used VERBATIM by the separate lesson-plan-builder feature (curriculum
# help), eg "Thanks for your request! To make your section plan for TaRL...
# could you tell me: 1. Which grade or group is this for? 2. How many
# students are in your class?..." Same sentence, different feature. This
# isn't a wording problem fixable by tightening the regex — the phrase
# itself isn't unique to onboarding, so it's removed. "what grade level are
# your students" has NOT shown this problem in what's been checked so far
# (the lesson-plan-builder uses different wording, "which grade or group is
# this for") but only 6 cases were checked — treat this as provisionally
# safe, not proven, and re-check if the "confirmed" count looks off again.
confirm_pattern <- "what is your gender|what grade level are your students"
resume_pattern  <- "welcome back.*step"

# v3 (2026-09-14): known boilerplate-reuse signatures found in round-2
# validation (U2/U5/U6) — every confirmed wrong_match_boilerplate case had
# the trigger immediately followed by one of these menu strings, never a
# real onboarding question. This list is NOT exhaustive — it's discovered
# empirically from what's shown up so far. If the bot's copy changes (new
# campaigns, reworded menus), a new boilerplate string could appear that
# isn't here yet; it would land in "unconfirmed" (the safe failure mode),
# not get silently misclassified. Re-check the unconfirmed pile periodically
# for new repeat offenders — do not assume this list is ever "done."
boilerplate_pattern <- paste(
  "pick what.?s closest and solve a challenge",
  "choose what you need right now",
  "aprendia.*has been updated",
  "quick check so support fits your reality",
  sep = "|"
)

# widened from 6 to 10 (2026-09-14): sensitivity check showed not_new_episode
# stays flat (1-2) regardless of window size, while unconfirmed keeps
# shrinking as the window grows (541 at 2, 254 at 6, 221 at 10) — mostly
# reclassifying genuine-but-slow-to-confirm cases correctly, not manufacturing
# false confirmations. Confirmed-sanity was only directly validated at
# window=6; re-check a sample at window=10 before fully trusting it.
LOOKAHEAD <- 10

classify_matches <- function(df) {
  n <- nrow(df)
  is_trigger <- df$direction == "Outgoing" & str_detect(df$norm, trigger_pattern)
  trigger_idx <- which(is_trigger)
  if (length(trigger_idx) == 0) return(tibble())

  map_dfr(trigger_idx, function(i) {
    # include the trigger row itself — some bot messages combine the opener
    # and Q1 in one message ("Let's get started!...\n\nQ1: What is your
    # gender?"), which a lookahead starting at i+1 would always miss.
    window <- df[i:min(i + LOOKAHEAD, n), , drop = FALSE]
    confirm_pos     <- which(str_detect(window$norm, confirm_pattern))[1]
    resume_pos      <- which(str_detect(window$norm, resume_pattern))[1]
    boilerplate_pos <- which(str_detect(window$norm, boilerplate_pattern))[1]

    status <- if (!is.na(resume_pos) && (is.na(confirm_pos) || resume_pos < confirm_pos)) {
      "not_new_episode"
    } else if (!is.na(boilerplate_pos) && (is.na(confirm_pos) || boilerplate_pos < confirm_pos)) {
      "wrong_match_boilerplate"
    } else if (!is.na(confirm_pos)) {
      "confirmed"
    } else {
      "unconfirmed"
    }

    tibble(
      message_id = df$message_id[i],
      message_num = df$message_num[i],
      time_sent = df$time_sent[i],
      message = df$message[i],
      status = status
    )
  })
}

candidates <- all_msgs %>%
  group_by(contact_id) %>%
  group_modify(~ classify_matches(.x)) %>%
  ungroup()

cat("total candidate trigger matches:", nrow(candidates), "\n")
cat("by status:\n")
candidates %>% count(status) %>% print()

# episode_starts = confirmed + unconfirmed (excludes not_new_episode, the
# resume-conflict bug, AND wrong_match_boilerplate, the menu-reuse bug).
# unconfirmed rows stay IN, flagged, per Philip's rule that a
# rerouted-but-genuine trigger still counts as an episode.
episode_starts <- candidates %>%
  filter(!status %in% c("not_new_episode", "wrong_match_boilerplate")) %>%
  mutate(
    generation = case_when(
      str_detect(str_to_lower(message), "6 questions") ~ "old (6q)",
      str_detect(str_to_lower(message), "5 questions") ~ "new (5q)",
      TRUE ~ NA_character_
    )
  ) %>%
  arrange(contact_id, message_num) %>%
  group_by(contact_id) %>%
  mutate(
    # retry-collapse (2026-09-14): consecutive trigger fires for the same
    # contact are a genuine restart, or the bot resending the opener as a
    # nudge after an invalid answer within the SAME attempt (eg
    # CTa276f010…: 5 fires within minutes, one real episode). The gap
    # distribution is cleanly bimodal — 824 of 925 consecutive pairs are
    # >24h apart (genuine restarts), only 70 are under an hour (retries),
    # almost nothing in between — so a 60-minute cutoff cleanly separates
    # them without needing to split a fuzzy middle. Rows are never dropped
    # here, just numbered together — this only affects episode_number
    # labeling, not what stays in the table, since Philip's priority is
    # keeping episodes, not perfectly labeling which are "new."
    #
    # reset-override CONSIDERED AND REJECTED (2026-09-14): a "/reset"-based
    # forced-new-episode rule was drafted after the extraction pilot found
    # CT5b74ee57… collapsing 3 genuine attempts into one window. Before
    # implementing it, checked what "reset" actually does across 6 real
    # cases and found it is NOT one reliable signal: sometimes a genuine
    # restart, sometimes a menu-reset that explicitly RESUMES prior progress
    # (the bot's own text said "session is reset" then immediately offered
    # "Resume" and continued where the contact left off), and at least once
    # absorbed silently as free-text ANSWER content mid-onboarding (asked
    # "What grade level are your students?", got "Reset", the bot just moved
    # to the next question as if it were a real answer — no restart occurred
    # at all). Forcing a split on every occurrence would introduce new
    # precision errors to fix a rarer recall gap. Rejected — same disposition
    # as the "ready to pick up where you left off" and "one small step is
    # enough" candidates earlier: a word that means three different things
    # in context isn't a safe signal, however well-evidenced its frequency.
    gap_mins = as.numeric(difftime(time_sent, lag(time_sent), units = "mins")),
    is_retry = !is.na(gap_mins) & gap_mins <= 60,
    episode_number = cumsum(!is_retry)
  ) %>%
  ungroup() %>%
  select(contact_id, episode_number, generation, status, message_id, message_num, time_sent, message)

cat("\ntotal episode-start hits (excl. not_new_episode):", nrow(episode_starts), "\n")
cat("distinct contacts with >=1 episode start:", n_distinct(episode_starts$contact_id), "\n")
cat("of which 'unconfirmed' (needs human/agent review):",
    sum(episode_starts$status == "unconfirmed"), "\n\n")

cat("episodes per contact:\n")
episode_starts %>% count(contact_id, name = "n_episodes") %>% count(n_episodes) %>% print()

cat("\ngeneration split:\n")
episode_starts %>% count(generation) %>% print()

write_csv(episode_starts, "onboarding_schema/production/episode_starts_v2.csv")
cat("\nwritten: onboarding_schema/production/episode_starts_v2.csv\n")

# ============================================================================
# EPISODE END — light-touch cascade (2026-09-14, same day as start)
# ============================================================================
# Philip's proposed design: (1) an explicit completion message -> outcome =
# "completed"; (2) failing that, the start of the contact's NEXT episode
# closes this one -> outcome = "interrupted" (we don't know how far they got,
# just that something else started); (3) neither -> outcome = "open". Never
# forced closed just to have a tidy row — "open" is a legitimate value (per
# docs/episode_model_design.md), not missing data.
#
# completion_pattern covers THREE known phrasings. The first two mirror
# episode_start's two-family structure (found the old-gen one, "Now I can
# support you...", by searching before trusting the new-gen one Philip
# proposed — it's nearly 3x more common, 1,292 vs 451 hits, and would have
# been silently undercounted). The third ("Thank you for sharing about your
# classroom...") turned up during a spot-check of "open" episodes.
#
# ACCEPTED LIMITATION (2026-09-14): completion detection has a much bigger,
# messier long tail than episode_start did. A proper open-ended check (what
# follows the LAST valid answer to the final question, across 2,460
# contacts) found 1,215 (49%) matching none of the known phrases, fragmented
# across 1,069 near-unique variants — mostly free-form clarification/retry
# text for the final question (the bot doesn't reuse a fixed retry string
# here the way it does for start's "please answer using a valid option"),
# with a genuine completion mixed in only occasionally. Some flows also have
# NO separate completion message at all — the bot goes straight from the
# last valid answer into personalized content (eg a "quick transition
# activity" tip), which no phrase-list can catch; that would need a
# structural "did this conversation move from Q&A into content/menu"
# signal, not more strings. Decision: don't chase this tail. The three-phrase
# detector is accepted as high-precision-but-incomplete, the same trade
# start's original two-phrase version made before its own tail got chased.
#
# THIS CHANGES WHAT outcome == "open" MEANS: read it as "no known completion
# phrase found", not "this episode is definitely still unresolved" — some
# open episodes are real completions under untracked wording. Don't treat
# the completed/open split as a true completion rate without this caveat.
completion_pattern <- paste(
  "thanks for sharing. i.?ll tailor support to your classroom",
  "thanks for sharing. now i can support you in many ways",
  "thank you for sharing about your classroom",
  sep = "|"
)

# collapse episode_starts (one row per raw trigger occurrence, including
# retries sharing an episode_number) down to one row per actual episode.
# status = the STARTING trigger's own classification (confirmed/unconfirmed),
# not dropped — a downstream consumer needs to know which episodes are
# high-confidence vs flagged-for-review. episode_starts is already sorted by
# message_num within contact, so first(status) is the earliest occurrence's.
episodes <- episode_starts %>%
  group_by(contact_id, episode_number) %>%
  summarise(
    generation = first(generation),
    status = first(status),
    start_message_num = min(message_num),
    start_time = min(time_sent),
    .groups = "drop"
  ) %>%
  arrange(contact_id, episode_number)

find_ends_for_contact <- function(ep_rows, key) {
  n <- nrow(ep_rows)
  contact_msgs <- all_msgs %>%
    filter(contact_id == key$contact_id, direction == "Outgoing")

  map_dfr(seq_len(n), function(i) {
    range_start <- ep_rows$start_message_num[i]
    range_end <- if (i < n) ep_rows$start_message_num[i + 1] - 1 else max(contact_msgs$message_num)
    window <- contact_msgs %>% filter(message_num > range_start, message_num <= range_end)
    completion_pos <- which(str_detect(window$norm, completion_pattern))[1]

    end_cols <- if (!is.na(completion_pos)) {
      tibble(
        ended_at = window$time_sent[completion_pos],
        ended_message_num = window$message_num[completion_pos],
        outcome = "completed",
        boundary_method = "completion_text"
      )
    } else if (i < n) {
      tibble(
        ended_at = ep_rows$start_time[i + 1],
        ended_message_num = ep_rows$start_message_num[i + 1],
        outcome = "interrupted",
        boundary_method = "next_episode_start"
      )
    } else {
      tibble(
        ended_at = as.POSIXct(NA),
        ended_message_num = NA_real_,
        outcome = "open",
        boundary_method = "none"
      )
    }
    # bind the original episode row's own columns back in explicitly —
    # group_modify only auto-restores the grouping key (contact_id), not
    # other columns from ep_rows, since find_ends_for_contact's return value
    # is what determines the output columns.
    bind_cols(ep_rows[i, c("episode_number", "generation", "status", "start_message_num", "start_time")], end_cols)
  })
}

episodes <- episodes %>%
  group_by(contact_id) %>%
  group_modify(find_ends_for_contact) %>%
  ungroup() %>%
  select(contact_id, episode_number, generation, status, start_message_num, start_time,
         ended_message_num, ended_at, outcome, boundary_method)

cat("\n\n=== episode outcomes ===\n")
cat("NOTE: 'open' means no known completion phrase was found, NOT 'definitely\n")
cat("still unresolved' — completion detection has a known, undercounted long\n")
cat("tail (see comment above completion_pattern). Do not read completed/open\n")
cat("as a true completion rate without that caveat.\n\n")
episodes %>% count(outcome) %>% mutate(pct = round(100 * n / sum(n), 1)) %>% print()

cat("\nby boundary_method:\n")
episodes %>% count(boundary_method) %>% print()

write_csv(episodes, "onboarding_schema/production/episodes_with_end_v1.csv")
cat("\nwritten: onboarding_schema/production/episodes_with_end_v1.csv\n")
