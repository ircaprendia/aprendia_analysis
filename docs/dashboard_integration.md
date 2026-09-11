# Dashboard Integration - Session Classification

## Add These Charts

### 1. Top Courses Started (Bar Chart)

**Retired, 2026-09-08 (Phase 2, `docs/field_reliability_survey.md`) — do not build this as written.** `course_selected` (renamed `course_selected_legacy`) and `which_course` both match bot wording dead since November 2025, and `which_course` additionally keyword-matches the bot's own menu text rather than the teacher's actual choice. Build this off `data/nigeria/event_schema.csv`'s `course_start`/`course_selected` events instead — same intent, sourced from Bianca's actual templates rather than reconstructed from message text.

```r
classified_full %>%
  filter(course_selected == TRUE, !is.na(which_course)) %>%
  count(which_course) %>%
  # Chart: horizontal bars
```

### 2. Course Engagement Over Time (Area/Line Chart)
```r
classified_full %>%
  filter(session_type == "Module progression", !is.na(subtype)) %>%
  count(impl_week, subtype) %>%
  # Chart: stacked area or multi-line
```

### 3. Monthly Question Topics (Bar Chart - Update Monthly)
```r
classified_full %>%
  filter(asked_question == TRUE, 
         session_type %in% c("Question asking", "Quick question"),
         !is.na(subtype), subtype != "General question") %>%
  filter(impl_week >= current_month_start) %>%
  count(subtype, sort = TRUE) %>%
  # Chart: horizontal bars
```

## Data Source

**From:** `classified_full` (output of session_classifier_v2.1_FINAL.R)

**Pre-aggregate for performance:** Create monthly CSVs instead of reading full dataset

## Flags Available

- ~~`course_selected`, `which_course` - For course tracking~~ — retired 2026-09-08, use `event_schema.csv`'s `course_start`/`course_selected` events instead
- `asked_question` - For question behavior (more reliable than "Question asking" type) — fixed 2026-09-08 (fallback + word-boundary bugs), safe to use
- `completed_quiz` - For assessment completion — no diagnosed bug, but also unvalidated; not part of the gold-standard scope yet

---

**Cross-reference:** Classification rules v2.0, existing dashboard structure, churn chart implementation
