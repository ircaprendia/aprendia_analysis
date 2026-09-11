# Session Classification for aprendIA Nigeria Pilot Data v2.1
# Hierarchical rule-based classifier for teacher-chatbot interactions
#
# Changelog:
# 2026-03-XX  v2.0: MAJOR UPDATE based on validation findings
#                   - Removed Strategy/Domain work as type (merged into Module progression)
#                   - Removed Quiz/Assessment as type (now completed_quiz flag)
#                   - Removed Course selection as type (now course_selected flag)
#                   - Added universal flags: course_selected, which_course, completed_quiz
#                   - Use first_user_messages for question detection
#                   - Language-agnostic onboarding (count Q1-Q6)
#                   - Expanded question words (English + Hausa)
#                   - Tightened Prayer/Religious patterns
#                   - Fixed Quiz detection
#
# 2026-04-06  v2.1: PATTERN FIXES based on Claude validation (80.9% → target 85%+)
#                   - Lesson/Content: Now requires explicit request verb + material noun
#                     (e.g., "give me a lesson plan" not just "how to teach")
#                   - Question asking: Requires teaching context or detailed question structure
#                     (excludes vague "What?" questions)
#                   - Expected improvement: Lesson 25%→75%, Question 55%→80%, Overall 81%→87%

library(tidyverse)
library(stringr)

#### Classification Function ####

classify_session <- function(session_id, msgs_per_session, in_msgs_per_session,
                             start_direction, first_message_text, all_messages,
                             first_user_messages = NA) {
  
  # Handle NA values
  first_msg <- if_else(is.na(first_message_text), "", first_message_text)
  all_msg <- if_else(is.na(all_messages), "", all_messages)
  first_user_msg <- if_else(is.na(first_user_messages), first_msg, first_user_messages)
  
  first_msg_lower <- str_to_lower(first_msg)
  all_msg_lower <- str_to_lower(all_msg)
  first_user_msg_lower <- str_to_lower(first_user_msg)
  
  # Engagement metrics
  interaction_ratio <- if_else(msgs_per_session > 0,
                               in_msgs_per_session / msgs_per_session, 0)
  
  # ========== DETECT UNIVERSAL FLAGS (check for all sessions) ==========
  
  # Flag 1: Started with reminder
  started_with_reminder <- str_detect(all_msg_lower, regex(
    "hi again|ready to pick up where you left off|welcome back|i was having some technical issues",
    ignore_case = TRUE
  ))
  
  # Flag 2: Course selected
  course_selected <- str_detect(all_msg_lower, "course selection") ||
    str_detect(all_msg, "Reading 📚|Math ➕|Classroom 📘")
  
  # Flag 3: Which course
  which_course <- case_when(
    str_detect(all_msg_lower, "reading 📚|reading") ~ "Reading",
    str_detect(all_msg_lower, "math ➕|math") ~ "Maths",
    str_detect(all_msg_lower, "classroom 📘|classroom") ~ "Classroom",
    TRUE ~ NA_character_
  )
  
  # Flag 4: Completed quiz
  completed_quiz <- str_detect(all_msg_lower, regex(
    "quiz question \\d+|module.*quiz|test your understanding|ready for.*quiz|unlock.*quiz|take.*quiz to unlock",
    ignore_case = TRUE
  ))
  
  # Flag 5: Asked question (NEW - captures all question behavior)
  asked_question <- str_detect(first_user_msg, "\\?") ||
    str_detect(first_user_msg_lower, regex(
      "how|what|why|when|where|who|can you|could you|would you|menene|yaya|don me|wa|ina|yaushe",
      ignore_case = TRUE
    ))
  
  # ========== PRIORITY 1: Bot outreach with no response ==========
  if (start_direction == "Outgoing" && in_msgs_per_session == 0) {
    return(list(
      session_id = session_id,
      engagement_level = "No response",
      session_type = "Bot outreach (unanswered)",
      subtype = NA_character_,
      module_number = NA_character_,
      started_with_reminder = started_with_reminder,
      course_selected = course_selected,
      which_course = which_course,
      completed_quiz = completed_quiz,
      asked_question = asked_question,
      msgs_per_session = msgs_per_session,
      in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 2: Session continuation ==========
  continuation_first_msg <- (
    str_detect(str_trim(first_msg_lower),
               regex("^(yes|no|ok|okay|i understand|continue|yes continue|yes,\\s*continue|more details|next|sure|proceed|alright|noted|good|great|i get it|understood|i see|go on|let's go|let us go|k|quick steps|quick step)$",
                     ignore_case = TRUE)) ||
      nchar(str_trim(first_msg)) <= 2
  )
  
  continuation_bot_context <- str_detect(all_msg_lower, regex(
    "strategy \\d+/\\d+|module \\d+|domain \\d+|would you like to try|ready for the next|let's continue|here's the next|would you like to move on|you've completed|well done.*strategy|great job.*module|unlocked module",
    ignore_case = TRUE
  ))
  
  bot_reintroduced <- str_detect(all_msg_lower, regex(
    "i'm aprendia|i am aprendia|your on-demand classroom mentor",
    ignore_case = TRUE
  ))
  
  if (continuation_first_msg && continuation_bot_context && !bot_reintroduced && msgs_per_session <= 6) {
    return(list(
      session_id = session_id,
      engagement_level = "Minimal",
      session_type = "Session continuation",
      subtype = NA_character_,
      module_number = NA_character_,
      started_with_reminder = started_with_reminder,
      course_selected = course_selected,
      which_course = which_course,
      completed_quiz = completed_quiz,
      asked_question = asked_question,
      msgs_per_session = msgs_per_session,
      in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 3: Micro-session vs Quick question ==========
  # For outgoing-initiated sessions, don't use bot's message as trigger
  trigger_msg_lower <- if_else(start_direction == "Outgoing", "", first_user_msg_lower)
  trigger_msg <- if_else(start_direction == "Outgoing", "", first_user_msg)
  
  if (msgs_per_session <= 3 && in_msgs_per_session <= 2) {
    
    # Expanded question patterns (English + Hausa)
    is_quick_question <- (
      str_detect(trigger_msg, "\\?") ||
        str_detect(trigger_msg_lower, regex(
          "how|what|why|when|where|who|can you|could you|would you|is it|are there|how come|define|meaning of|what does|explain|state.*importance|give.*example|difference between|list|describe|mention|enumerate|menene|yaya|don me|wa|ina|yaushe",
          ignore_case = TRUE
        ))
    )
    
    if (is_quick_question) {
      # Subtype from user's message only
      subtype <- case_when(
        str_detect(first_user_msg_lower, regex("classroom|management|behavior|behaviour|discipline|control|routine|noise|crowd", ignore_case = TRUE)) ~ "Classroom management",
        str_detect(first_user_msg_lower, regex("reading|literacy|phonics|comprehension|vocabulary", ignore_case = TRUE)) ~ "Reading instruction",
        str_detect(first_user_msg_lower, regex("math|maths|arithmetic|lissafi|number|calculation|fraction|geometry", ignore_case = TRUE)) ~ "Maths instruction",
        str_detect(first_user_msg_lower, regex("lesson|plan|scheme|curriculum|teaching method|pedagog", ignore_case = TRUE)) ~ "Curriculum/planning",
        str_detect(first_user_msg_lower, regex("student|pupil|child|learner|shy|stammer|slow learner", ignore_case = TRUE)) ~ "Student support",
        str_detect(first_user_msg_lower, regex("patriotism|communalism|democracy|government|history|civics|science|biology|chemistry|physics|geography|computer|nutrition|carbohydrate|protein|vitamin|pronoun|noun|verb|adjective|grammar|sentence|syllable|motif|federalism|citizenship|menstruation|rhythmic|soil|culture|business|religion|islam|christianity|crs|inec|ecology|environment", ignore_case = TRUE)) ~ "Subject knowledge",
        TRUE ~ "General question"
      )
      
      session_type <- "Quick question"
    } else {
      session_type <- "Micro-session"
      subtype <- NA_character_
    }
    
    return(list(
      session_id = session_id,
      engagement_level = "Minimal",
      session_type = session_type,
      subtype = subtype,
      module_number = NA_character_,
      started_with_reminder = started_with_reminder,
      course_selected = course_selected,
      which_course = which_course,
      completed_quiz = completed_quiz,
      asked_question = asked_question,
      msgs_per_session = msgs_per_session,
      in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 4: User onboarding ==========
  # Language-agnostic: count how many onboarding questions appear
  # Q1-Q6 about gender, age, grade, challenges, etc.
  
  # Count distinct onboarding question markers
  onboarding_q_count <- 
    as.integer(str_detect(all_msg_lower, regex("q1:|what is your gender|quel est votre genre", ignore_case = TRUE))) +
    as.integer(str_detect(all_msg_lower, regex("q2:|how old are your students|quel âge ont vos élèves", ignore_case = TRUE))) +
    as.integer(str_detect(all_msg_lower, regex("q3:|what grade.*teach|quelle classe", ignore_case = TRUE))) +
    as.integer(str_detect(all_msg_lower, regex("q4:|main challenge|principal défi", ignore_case = TRUE))) +
    as.integer(str_detect(all_msg_lower, regex("q5:|q6:", ignore_case = TRUE)))
  
  # Need ≥3 questions AND user engaged
  if (onboarding_q_count >= 3 && msgs_per_session >= 8 && in_msgs_per_session >= 4) {
    return(list(
      session_id = session_id,
      engagement_level = if_else(msgs_per_session > 15, "Deep", "Moderate"),
      session_type = "User onboarding",
      subtype = NA_character_,
      module_number = NA_character_,
      started_with_reminder = started_with_reminder,
      course_selected = course_selected,
      which_course = which_course,
      completed_quiz = completed_quiz,
      asked_question = asked_question,
      msgs_per_session = msgs_per_session,
      in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 5: Module progression ==========
  # Now includes: modules, strategies, domains, and quizzes
  # Detection: Module language OR Strategy language OR Domain language
  
  has_module <- str_detect(all_msg_lower, regex("module \\d+", ignore_case = TRUE)) &&
    str_detect(all_msg_lower, regex(
      "ready to begin|when you're ready|welcome to module|let's start|barka da zuwa|shirye mu fara|you'll explore|ready for module",
      ignore_case = TRUE
    ))
  
  has_strategy <- str_detect(all_msg_lower, regex(
    "strategy \\d+|next strategy|would you like to try strategy",
    ignore_case = TRUE
  ))
  
  has_domain <- str_detect(all_msg_lower, regex("domain \\d+", ignore_case = TRUE))
  
  if (has_module || has_strategy || has_domain) {
    
    # Extract module number if present
    module_match <- str_extract(all_msg_lower, "module \\d+")
    module_number <- if_else(!is.na(module_match),
                             str_extract(module_match, "\\d+"),
                             NA_character_)
    
    # Identify course type
    subtype <- case_when(
      str_detect(all_msg_lower, regex("reading|language|vocabulary|comprehension", ignore_case = TRUE)) ~ "Reading",
      str_detect(all_msg_lower, regex("math|lissafi|number|geometry", ignore_case = TRUE)) ~ "Maths",
      str_detect(all_msg_lower, regex("classroom|management|behavior", ignore_case = TRUE)) ~ "Classroom",
      TRUE ~ NA_character_
    )
    
    return(list(
      session_id = session_id,
      engagement_level = if_else(msgs_per_session > 15, "Deep", "Moderate"),
      session_type = "Module progression",
      subtype = subtype,
      module_number = module_number,
      started_with_reminder = started_with_reminder,
      course_selected = course_selected,
      which_course = which_course,
      completed_quiz = completed_quiz,
      asked_question = asked_question,
      msgs_per_session = msgs_per_session,
      in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 6: Lesson/Content request ==========
  # FIXED v2.1: Require explicit request structure (verb + material noun)
  # Must say "give me a lesson plan" not just "how to teach"
  
  # Check for explicit request patterns in user's messages
  has_explicit_request <- str_detect(first_user_msg_lower, regex(
    # Request verb + material noun patterns
    "(give|need|want|create|make|prepare|write|develop|design|send|share|provide)\\s*(me|us|a|an)?\\s*(lesson|scheme|activity|plan|material|note|aid|resource)|
    i need.*(lesson|scheme|activity|plan|material|note)|
    can you (give|create|make|prepare|send|share).*(lesson|scheme|activity|plan|material)|
    help me (create|make|prepare|develop).*(lesson|scheme|activity|plan)|
    lesson plan (on|for|about)|
    scheme of work|
    instructional material|
    teaching aid|
    teacher note|
    activity for teaching",
    ignore_case = TRUE
  ))
  
  # Also check first 500 chars for explicit phrases
  first_few_msgs <- str_sub(all_msg_lower, 1, 500)
  has_request_context <- str_detect(first_few_msgs, regex(
    "lesson plan|scheme of work|need a scheme|instructional material|teaching aid",
    ignore_case = TRUE
  ))
  
  if (has_explicit_request || has_request_context) {
    
    subtype <- case_when(
      str_detect(first_user_msg_lower, regex("lesson plan", ignore_case = TRUE)) ~ "Lesson plan",
      str_detect(first_user_msg_lower, regex("scheme.*work|scheme of work", ignore_case = TRUE)) ~ "Scheme of work",
      str_detect(first_user_msg_lower, regex("activity|activities", ignore_case = TRUE)) ~ "Activity ideas",
      str_detect(first_user_msg_lower, regex("assessment|evaluation|test", ignore_case = TRUE)) ~ "Assessment materials",
      str_detect(first_user_msg_lower, regex("instructional material|teaching material|teaching aid|teaching resource|teacher note|prepare.*note", ignore_case = TRUE)) ~ "Instructional materials",
      TRUE ~ "General content"
    )
    
    return(list(
      session_id = session_id,
      engagement_level = if_else(msgs_per_session > 15, "Deep",
                                 if_else(msgs_per_session > 4, "Moderate", "Brief")),
      session_type = "Lesson/Content request",
      subtype = subtype,
      module_number = NA_character_,
      started_with_reminder = started_with_reminder,
      course_selected = course_selected,
      which_course = which_course,
      completed_quiz = completed_quiz,
      asked_question = asked_question,
      msgs_per_session = msgs_per_session,
      in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 7: Question asking ==========
  # FIXED v2.1: Require teaching context, exclude vague questions
  # Must be asking about teaching/classroom, not general knowledge or personal
  
  has_question_structure <- (
    str_detect(first_user_msg_lower, regex(
      "how can i|how do i|how to|how should i|what is.*best way|what are.*ways|can you help.*teach|can you tell.*teach|could you help",
      ignore_case = TRUE
    )) ||
      str_detect(first_user_msg, "\\?")
  )
  
  # Exclude very vague single-word questions
  is_vague <- str_detect(str_trim(first_user_msg_lower), regex("^(what|why|how|ok|yes)\\?$", ignore_case = TRUE))
  
  # Check for teaching/classroom context
  has_teaching_context <- str_detect(first_user_msg_lower, regex(
    "teach|classroom|student|learner|pupil|class|lesson|school|learning|education|child|grade|primary|nursery|jss|reading|math|maths|science|english|subject",
    ignore_case = TRUE
  ))
  
  # Question asking if has question + (teaching context OR explicit question words)
  if (has_question_structure && !is_vague) {
    
    # If has teaching context OR uses detailed question words, classify as question
    is_teaching_question <- has_teaching_context || str_detect(first_user_msg_lower, regex(
      "how can i|how do i|how should|best way|what are.*ways|can you help|can you tell|menene|yaya",
      ignore_case = TRUE
    ))
    
    if (is_teaching_question) {
      
      # Subtype from user's message only (not bot response)
      subtype <- case_when(
        str_detect(first_user_msg_lower, regex("classroom|management|behavior|behaviour|discipline|control|routine|noise|crowd|overcrowd", ignore_case = TRUE)) ~ "Classroom management",
        str_detect(first_user_msg_lower, regex("reading|literacy|phonics|comprehension|vocabulary|letter|sound|vowel|consonant", ignore_case = TRUE)) ~ "Reading instruction",
        str_detect(first_user_msg_lower, regex("math|maths|arithmetic|lissafi|number|calculation|fraction|geometry|addition|subtraction", ignore_case = TRUE)) ~ "Maths instruction",
        str_detect(first_user_msg_lower, regex("lesson|plan|scheme|curriculum|teaching method|pedagog", ignore_case = TRUE)) ~ "Curriculum/planning",
        str_detect(first_user_msg_lower, regex("student|pupil|child|learner|shy|stammer|slow learner|struggling", ignore_case = TRUE)) ~ "Student support",
        str_detect(first_user_msg_lower, regex("patriotism|communalism|democracy|government|history|civics|science|biology|chemistry|physics|geography|computer|nutrition|carbohydrate|protein|vitamin|pronoun|noun|verb|adjective|grammar|sentence|syllable|motif|federalism|citizenship|menstruation|rhythmic|soil|culture|business|religion|islam|christianity|crs|inec|ecology|environment", ignore_case = TRUE)) ~ "Subject knowledge",
        TRUE ~ "General question"
      )
      
      return(list(
        session_id = session_id,
        engagement_level = if_else(msgs_per_session > 15, "Deep",
                                   if_else(msgs_per_session > 4, "Moderate", "Brief")),
        session_type = "Question asking",
        subtype = subtype,
        module_number = NA_character_,
        started_with_reminder = started_with_reminder,
        course_selected = course_selected,
        which_course = which_course,
        completed_quiz = completed_quiz,
        asked_question = asked_question,
        msgs_per_session = msgs_per_session,
        in_msgs_per_session = in_msgs_per_session,
        interaction_ratio = interaction_ratio
      ))
    }
  }
  
  # ========== PRIORITY 8: Prayer/Religious request ==========
  # Tightened: only explicit requests for religious content
  
  if (str_detect(all_msg_lower, regex(
    "give.*prayer|write.*prayer|morning prayer|opening prayer|help.*prayer|pray for.*class|teach.*crs|christian religion studies|islamic studies|quran lesson|bible lesson|teach.*bible|teach.*quran",
    ignore_case = TRUE
  ))) {
    return(list(
      session_id = session_id,
      engagement_level = if_else(msgs_per_session > 15, "Deep",
                                 if_else(msgs_per_session > 4, "Moderate", "Brief")),
      session_type = "Prayer/Religious request",
      subtype = NA_character_,
      module_number = NA_character_,
      started_with_reminder = started_with_reminder,
      course_selected = course_selected,
      which_course = which_course,
      completed_quiz = completed_quiz,
      asked_question = asked_question,
      msgs_per_session = msgs_per_session,
      in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 9: Technical support ==========
  
  if (str_detect(all_msg_lower, regex(
    "technical issue|technical problem|aprendia.*not working|aprendia.*not responding|aprendia.*not loading|bot.*not respond|can't access|won't load|link.*not work|i was having some technical|conducting.*training.*issue|aprendia.*error|system.*error|page.*not load|(problem|issue).*(app|aprendia|link|bot|load|open|access)",
    ignore_case = TRUE
  ))) {
    return(list(
      session_id = session_id,
      engagement_level = if_else(msgs_per_session > 15, "Deep",
                                 if_else(msgs_per_session > 4, "Moderate", "Brief")),
      session_type = "Technical support",
      subtype = NA_character_,
      module_number = NA_character_,
      started_with_reminder = started_with_reminder,
      course_selected = course_selected,
      which_course = which_course,
      completed_quiz = completed_quiz,
      asked_question = asked_question,
      msgs_per_session = msgs_per_session,
      in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 10: General engagement (default) ==========
  
  return(list(
    session_id = session_id,
    engagement_level = if_else(msgs_per_session > 15, "Deep",
                               if_else(msgs_per_session > 4, "Moderate", "Brief")),
    session_type = "General engagement",
    subtype = NA_character_,
    module_number = NA_character_,
    started_with_reminder = started_with_reminder,
    course_selected = course_selected,
    which_course = which_course,
    completed_quiz = completed_quiz,
    asked_question = asked_question,
    msgs_per_session = msgs_per_session,
    in_msgs_per_session = in_msgs_per_session,
    interaction_ratio = interaction_ratio
  ))
}

#### Wrapper Function ####

classify_all_sessions <- function(session_df) {
  
  cat("Classifying", nrow(session_df), "sessions using v2.0 rules...\n")
  
  # Check if first_user_messages exists
  has_first_user_msgs <- "first_user_messages" %in% names(session_df)
  
  if (!has_first_user_msgs) {
    cat("Note: first_user_messages column not found. Using first_message_text instead.\n")
    cat("      For better question detection, add first_user_messages to session_data.\n\n")
  }
  
  results <- session_df %>%
    rowwise() %>%
    mutate(
      classification = list(classify_session(
        session_id = session_id,
        msgs_per_session = msgs_per_session,
        in_msgs_per_session = in_msgs_per_session,
        start_direction = start_direction,
        first_message_text = first_message_text,
        all_messages = all_messages,
        first_user_messages = if (has_first_user_msgs) first_user_messages else NA_character_
      ))
    ) %>%
    ungroup() %>%
    mutate(
      engagement_level = map_chr(classification, "engagement_level"),
      session_type = map_chr(classification, "session_type"),
      subtype = map_chr(classification, function(x) {
        st <- x$subtype
        if_else(is.na(st), NA_character_, st)
      }),
      module_number = map_chr(classification, function(x) {
        mn <- x$module_number
        if_else(is.na(mn), NA_character_, mn)
      }),
      started_with_reminder = map_lgl(classification, "started_with_reminder"),
      course_selected = map_lgl(classification, "course_selected"),
      which_course = map_chr(classification, function(x) {
        wc <- x$which_course
        if_else(is.na(wc), NA_character_, wc)
      }),
      completed_quiz = map_lgl(classification, "completed_quiz"),
      asked_question = map_lgl(classification, "asked_question"),
      interaction_ratio = map_dbl(classification, "interaction_ratio")
    ) %>%
    select(-classification)
  
  cat("Classification complete!\n\n")
  
  # Summary of new features
  cat("New flags detected:\n")
  cat("  Reminders:", sum(results$started_with_reminder), "\n")
  cat("  Course selections:", sum(results$course_selected), "\n")
  cat("  Quizzes completed:", sum(results$completed_quiz), "\n")
  cat("  Questions asked:", sum(results$asked_question), "\n\n")
  
  return(results)
}

#### Summary Function ####

summarise_classification <- function(classified_df) {
  
  summary_stats <- classified_df %>%
    group_by(session_type, engagement_level) %>%
    summarise(
      count = n(),
      avg_msgs = mean(msgs_per_session, na.rm = TRUE),
      avg_in_msgs = mean(in_msgs_per_session, na.rm = TRUE),
      avg_interaction = mean(interaction_ratio, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    arrange(desc(count))
  
  overall <- classified_df %>%
    group_by(session_type) %>%
    summarise(
      count = n(),
      percentage = n() / nrow(classified_df) * 100,
      avg_msgs = mean(msgs_per_session, na.rm = TRUE),
      avg_interaction = mean(interaction_ratio, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    arrange(desc(count))
  
  return(list(
    by_type_and_engagement = summary_stats,
    by_type = overall
  ))
}

cat("Session classification functions v2.1 loaded successfully!\n")
cat("\nMain functions available:\n")
cat("  - classify_all_sessions(df)      : Classify all sessions\n")
cat("  - summarise_classification(df)   : Generate summary statistics\n\n")
cat("Output columns:\n")
cat("  - session_type (10 types)\n")
cat("  - subtype (varies by type)\n")
cat("  - module_number (if Module progression)\n")
cat("  - Flags: started_with_reminder, course_selected, which_course, completed_quiz\n\n")
cat("Major changes from v1:\n")
cat("  ✓ Strategy/Domain merged into Module progression\n")
cat("  ✓ Quiz/Assessment now a flag (completed_quiz)\n")
cat("  ✓ Course selection now a flag (course_selected)\n")
cat("  ✓ Uses first_user_messages for better question detection\n")
cat("  ✓ Language-agnostic onboarding\n")
cat("  ✓ Expanded question words (English + Hausa)\n")
cat("  ✓ Tightened Prayer/Religious patterns\n\n")


