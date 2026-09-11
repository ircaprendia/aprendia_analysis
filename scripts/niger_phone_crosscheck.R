# niger_phone_crosscheck.R
# One-off: cross-check Jo's list of Niger phone numbers against aprendIA bot users.
# Question (Jo, 2026-07): are Niger teachers enrolled on the NIGERIA bot by mistake?
#
# RUN IN RSTUDIO on the work/data machine — reads the raw Telerivet repository
# (phone numbers = PII), which is sandbox-blocked from Claude Code. Phone numbers
# stay on this machine: the written output is DE-IDENTIFIED (row index into Jo's
# list + contact_id + bot), so nothing PII lands in the repo or git.
#
# Method: raw repository gives phone -> contact_id; processed contacts_data gives
# each contact's bot (`country`) and phone-country. Match Jo's numbers to a
# contact_id, then read off which bot that contact is on.

suppressMessages({
  library(tidyverse)
  library(janitor)
})

# ============================ CONFIG — EDIT THESE ============================
jo_list_path   <- "PATH/TO/jo_niger_numbers.csv"  # <-- Jo's list (one phone per row)
jo_phone_col   <- NULL          # column name holding the number; NULL = use first column
jo_has_header  <- TRUE          # FALSE if the file is a bare list with no header row
jo_default_cc  <- "227"         # assumed country code for Jo's numbers if they omit it (Niger = 227)
raw_phone_col  <- NULL          # phone column in the raw repository; NULL = auto-detect
out_path       <- "outputs/niger_phone_crosscheck_result.csv"   # de-identified output
# ===========================================================================

# ---- phone normalisation → canonical international-digits key ----
# TWO cases, deliberately different:
#  - raw repository numbers are already E.164 (+227…/+234…) → just digits, strip 00.
#    Do NOT force a country code, or Nigeria's +234 numbers get corrupted.
#  - Jo's list may be bare national Niger numbers → ensure the 227 code is present.
# last-8-digits key is a fallback so suffix-only near-matches are SEEN, not auto-accepted.
digits_only <- function(x) str_remove(str_remove_all(as.character(x), "\\D"), "^00")
norm_raw <- function(x) digits_only(x)                       # already international
norm_jo  <- function(x, cc = jo_default_cc) {                # ensure country code
  d <- digits_only(x)
  if_else(str_starts(d, cc), d, paste0(cc, str_remove(d, "^0")))
}
last8 <- function(d) str_sub(d, -8)

# ---- load Jo's list ----
stopifnot(file.exists(jo_list_path))
jo_raw <- read_csv(jo_list_path, col_names = jo_has_header, show_col_types = FALSE) %>% clean_names()
if (is.null(jo_phone_col)) jo_phone_col <- names(jo_raw)[1]
jo <- jo_raw %>%
  transmute(jo_row = row_number(),
            phone_key = norm_jo(.data[[jo_phone_col]]),
            key8 = last8(phone_key)) %>%
  filter(!is.na(phone_key), phone_key != "")
cat("Jo's list:", nrow(jo), "numbers (", n_distinct(jo$phone_key), "distinct)\n")

# ---- load raw repository (PII, this machine only) ----
raw_path <- file.path(Sys.getenv("aprendia_data_path"), "aprendia_message_repository.csv")
stopifnot(file.exists(raw_path))
raw <- read_csv(raw_path, show_col_types = FALSE) %>% clean_names()

if (is.null(raw_phone_col)) {
  cand <- names(raw)[str_detect(names(raw), "phone|from_number|^from$|msisdn|number")]
  cat("auto-detected phone column candidates:", paste(cand, collapse = ", "), "\n")
  stopifnot("no phone column auto-detected — set raw_phone_col in CONFIG" = length(cand) >= 1)
  raw_phone_col <- cand[1]
}
cat("using raw phone column:", raw_phone_col, "\n")

# one row per contact: its phone key(s)
raw_map <- raw %>%
  transmute(contact_id = as.character(contact_id),
            phone_key = norm_raw(.data[[raw_phone_col]]),
            key8 = last8(phone_key)) %>%
  filter(!is.na(phone_key), phone_key != "") %>%
  distinct(contact_id, phone_key, key8)

# ---- bot + phone-country per contact, from PROCESSED data (non-PII) ----
cd <- read_csv("data/contacts_data.csv", show_col_types = FALSE) %>%
  mutate(contact_id = as.character(contact_id)) %>%
  select(contact_id, bot = country, user_phone_country)

# ---- match Jo's numbers -> contact_id (exact international key) ----
matched <- jo %>%
  left_join(raw_map, by = "phone_key", relationship = "many-to-many") %>%
  left_join(cd, by = "contact_id")

result <- matched %>%
  group_by(jo_row) %>%
  summarise(
    found_in_data = any(!is.na(contact_id)),
    contact_ids   = paste(na.omit(unique(contact_id)), collapse = ";"),
    bots          = paste(sort(unique(na.omit(bot))), collapse = ";"),
    on_nigeria_bot = any(bot == "nigeria", na.rm = TRUE),
    on_niger_bot   = any(bot == "niger", na.rm = TRUE),
    .groups = "drop"
  )

# ---- headline (printed, not written) ----
cat("\n================ RESULT ================\n")
cat("Jo numbers total          :", nrow(result), "\n")
cat("  found in aprendIA data  :", sum(result$found_in_data), "\n")
cat("  NOT found anywhere       :", sum(!result$found_in_data), "\n")
cat("  on the NIGER bot         :", sum(result$on_niger_bot), "\n")
cat("  on the NIGERIA bot (!)   :", sum(result$on_nigeria_bot), "  <- erroneous-usage candidates\n")
cat("  on BOTH bots             :", sum(result$on_niger_bot & result$on_nigeria_bot), "\n")

# suffix-only near-matches that the exact key missed — surfaced, not auto-accepted
exact_keys <- raw_map$phone_key
near <- jo %>%
  filter(!phone_key %in% exact_keys, key8 %in% raw_map$key8) %>%
  nrow()
cat("\nunmatched-but-last-8-digits-match (check normalisation):", near, "\n")

# ---- write DE-IDENTIFIED output (no phone numbers) ----
if (!dir.exists(dirname(out_path))) dir.create(dirname(out_path), recursive = TRUE)
write_csv(result, out_path)
cat("\nwritten (de-identified, keyed by jo_row):", out_path, "\n")
cat("rejoin to Jo's list on jo_row locally if you need the numbers themselves.\n")
