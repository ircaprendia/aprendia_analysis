################################################################################
# CLASSIFIER FUNCTION
################################################################################

library(tidyverse)
library(stringr)
library(viridis)

#### Classification Function ####

classify_session <- function(
    session_id, msgs_per_session, in_msgs_per_session, start_direction, first_message_text, all_messages,
    first_user_messages = NA
  ) {
  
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
  
  # ========== DETECT UNIVERSAL FLAGS ==========
  
  started_with_reminder <- str_detect(all_msg_lower, regex(
    "hi again|ready to pick up where you left off|welcome back|i was having some technical issues",
    ignore_case = TRUE
  ))
  
  course_selected <- str_detect(all_msg_lower, "course selection") ||
    str_detect(all_msg, "Reading 📚|Math ➕|Classroom 📘")
  
  which_course <- case_when(
    str_detect(all_msg_lower, "reading 📚|reading") ~ "Reading",
    str_detect(all_msg_lower, "math ➕|math") ~ "Maths",
    str_detect(all_msg_lower, "classroom 📘|classroom") ~ "Classroom",
    TRUE ~ NA_character_
  )
  
  completed_quiz <- str_detect(all_msg_lower, regex(
    "quiz question \\d+|module.*quiz|test your understanding|ready for.*quiz|unlock.*quiz|take.*quiz to unlock",
    ignore_case = TRUE
  ))
  
  # ========== PRIORITY 1: Bot outreach (unanswered) ==========
  if (start_direction == "Outgoing" && in_msgs_per_session == 0) {
    return(list(
      session_id = session_id, engagement_level = "No response",
      session_type = "Bot outreach (unanswered)", subtype = NA_character_,
      module_number = NA_character_, started_with_reminder = started_with_reminder,
      course_selected = course_selected, which_course = which_course,
      completed_quiz = completed_quiz, msgs_per_session = msgs_per_session,
      in_msgs_per_session = in_msgs_per_session, interaction_ratio = interaction_ratio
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
      session_id = session_id, engagement_level = "Minimal",
      session_type = "Session continuation", subtype = NA_character_,
      module_number = NA_character_, started_with_reminder = started_with_reminder,
      course_selected = course_selected, which_course = which_course,
      completed_quiz = completed_quiz, msgs_per_session = msgs_per_session,
      in_msgs_per_session = in_msgs_per_session, interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 3: Micro-session vs Quick question ==========
  trigger_msg_lower <- if_else(start_direction == "Outgoing", "", first_user_msg_lower)
  trigger_msg <- if_else(start_direction == "Outgoing", "", first_user_msg)
  
  if (msgs_per_session <= 3 && in_msgs_per_session <= 2) {
    
    is_quick_question <- (
      str_detect(trigger_msg, "\\?") ||
        str_detect(trigger_msg_lower, regex(
          "how|what|why|when|where|who|can you|could you|would you|is it|are there|how come|define|meaning of|what does|explain|state.*importance|give.*example|difference between|list|describe|mention|enumerate|menene|yaya|don me|wa|ina|yaushe",
          ignore_case = TRUE
        ))
    )
    
    if (is_quick_question) {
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
      session_id = session_id, engagement_level = "Minimal",
      session_type = session_type, subtype = subtype, module_number = NA_character_,
      started_with_reminder = started_with_reminder, course_selected = course_selected,
      which_course = which_course, completed_quiz = completed_quiz,
      msgs_per_session = msgs_per_session, in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 4: User onboarding ==========
  # Language-agnostic: count distinct onboarding questions
  onboarding_q_count <- 
    as.integer(str_detect(all_msg_lower, regex("q1:|what is your gender|quel est votre genre", ignore_case = TRUE))) +
    as.integer(str_detect(all_msg_lower, regex("q2:|how old are your students|quel âge ont vos élèves", ignore_case = TRUE))) +
    as.integer(str_detect(all_msg_lower, regex("q3:|what grade.*teach|quelle classe", ignore_case = TRUE))) +
    as.integer(str_detect(all_msg_lower, regex("q4:|main challenge|principal défi", ignore_case = TRUE))) +
    as.integer(str_detect(all_msg_lower, regex("q5:|q6:", ignore_case = TRUE)))
  
  if (onboarding_q_count >= 3 && msgs_per_session >= 8 && in_msgs_per_session >= 4) {
    return(list(
      session_id = session_id, engagement_level = if_else(msgs_per_session > 15, "Deep", "Moderate"),
      session_type = "User onboarding", subtype = NA_character_, module_number = NA_character_,
      started_with_reminder = started_with_reminder, course_selected = course_selected,
      which_course = which_course, completed_quiz = completed_quiz,
      msgs_per_session = msgs_per_session, in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 5: Module progression ==========
  # Now includes modules, strategies, domains, and quizzes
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
    module_match <- str_extract(all_msg_lower, "module \\d+")
    module_number <- if_else(!is.na(module_match),
                             str_extract(module_match, "\\d+"),
                             NA_character_)
    
    subtype <- case_when(
      str_detect(all_msg_lower, regex("reading|language|vocabulary|comprehension", ignore_case = TRUE)) ~ "Reading",
      str_detect(all_msg_lower, regex("math|lissafi|number|geometry", ignore_case = TRUE)) ~ "Maths",
      str_detect(all_msg_lower, regex("classroom|management|behavior", ignore_case = TRUE)) ~ "Classroom",
      TRUE ~ NA_character_
    )
    
    return(list(
      session_id = session_id, engagement_level = if_else(msgs_per_session > 15, "Deep", "Moderate"),
      session_type = "Module progression", subtype = subtype, module_number = module_number,
      started_with_reminder = started_with_reminder, course_selected = course_selected,
      which_course = which_course, completed_quiz = completed_quiz,
      msgs_per_session = msgs_per_session, in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 6: Lesson/Content request ==========
  first_few_msgs <- str_sub(all_msg_lower, 1, 500)
  
  if (str_detect(first_user_msg_lower, regex(
    "lesson|teach.*about|topic|plan|scheme.*work|curriculum|activity for|instructional material|teaching material|teaching aid|teaching resource|prepare.*note|teacher note|note on",
    ignore_case = TRUE
  )) || str_detect(first_few_msgs, regex(
    "lesson plan|teaching plan|need a scheme|activity for|teach me about|instructional material|teacher note",
    ignore_case = TRUE
  ))) {
    
    subtype <- case_when(
      str_detect(first_user_msg_lower, regex("lesson plan", ignore_case = TRUE)) ~ "Lesson plan",
      str_detect(first_user_msg_lower, regex("scheme.*work|scheme of work", ignore_case = TRUE)) ~ "Scheme of work",
      str_detect(first_user_msg_lower, regex("activity|activities", ignore_case = TRUE)) ~ "Activity ideas",
      str_detect(first_user_msg_lower, regex("assessment|evaluation|test", ignore_case = TRUE)) ~ "Assessment materials",
      str_detect(first_user_msg_lower, regex("instructional material|teaching material|teaching aid|teaching resource|teacher note|prepare.*note", ignore_case = TRUE)) ~ "Instructional materials",
      TRUE ~ "General content"
    )
    
    return(list(
      session_id = session_id, engagement_level = if_else(msgs_per_session > 15, "Deep",
                                                          if_else(msgs_per_session > 4, "Moderate", "Brief")),
      session_type = "Lesson/Content request", subtype = subtype, module_number = NA_character_,
      started_with_reminder = started_with_reminder, course_selected = course_selected,
      which_course = which_course, completed_quiz = completed_quiz,
      msgs_per_session = msgs_per_session, in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 7: Question asking ==========
  if (str_detect(first_user_msg_lower, regex(
    "how can i|what is|why|when should|where|who|can you help|can you tell|how do i|what are|how to|could you|would you|is it|are there|how come|define|meaning of|what does|explain|state.*importance|give.*example|difference between|list|describe|mention|enumerate|menene|yaya|don me|wa|ina|yaushe",
    ignore_case = TRUE
  )) || str_detect(first_user_msg, "\\?")) {
    
    subtype <- case_when(
      str_detect(first_user_msg_lower, regex("classroom|management|behavior|behaviour|discipline|control|routine|noise|crowd", ignore_case = TRUE)) ~ "Classroom management",
      str_detect(first_user_msg_lower, regex("reading|literacy|phonics|comprehension|vocabulary", ignore_case = TRUE)) ~ "Reading instruction",
      str_detect(first_user_msg_lower, regex("math|maths|arithmetic|lissafi|number|calculation|fraction|geometry", ignore_case = TRUE)) ~ "Maths instruction",
      str_detect(first_user_msg_lower, regex("lesson|plan|scheme|curriculum|teaching method|pedagog", ignore_case = TRUE)) ~ "Curriculum/planning",
      str_detect(first_user_msg_lower, regex("student|pupil|child|learner|shy|stammer|slow learner", ignore_case = TRUE)) ~ "Student support",
      str_detect(first_user_msg_lower, regex("patriotism|communalism|democracy|government|history|civics|science|biology|chemistry|physics|geography|computer|nutrition|carbohydrate|protein|vitamin|pronoun|noun|verb|adjective|grammar|sentence|syllable|motif|federalism|citizenship|menstruation|rhythmic|soil|culture|business|religion|islam|christianity|crs|inec|ecology|environment", ignore_case = TRUE)) ~ "Subject knowledge",
      TRUE ~ "General question"
    )
    
    return(list(
      session_id = session_id, engagement_level = if_else(msgs_per_session > 15, "Deep",
                                                          if_else(msgs_per_session > 4, "Moderate", "Brief")),
      session_type = "Question asking", subtype = subtype, module_number = NA_character_,
      started_with_reminder = started_with_reminder, course_selected = course_selected,
      which_course = which_course, completed_quiz = completed_quiz,
      msgs_per_session = msgs_per_session, in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 8: Prayer/Religious request ==========
  if (str_detect(all_msg_lower, regex(
    "give.*prayer|write.*prayer|morning prayer|opening prayer|help.*prayer|pray for.*class|teach.*crs|christian religion studies|islamic studies|quran lesson|bible lesson|teach.*bible|teach.*quran",
    ignore_case = TRUE
  ))) {
    return(list(
      session_id = session_id, engagement_level = if_else(msgs_per_session > 15, "Deep",
                                                          if_else(msgs_per_session > 4, "Moderate", "Brief")),
      session_type = "Prayer/Religious request", subtype = NA_character_, module_number = NA_character_,
      started_with_reminder = started_with_reminder, course_selected = course_selected,
      which_course = which_course, completed_quiz = completed_quiz,
      msgs_per_session = msgs_per_session, in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 9: Technical support ==========
  if (str_detect(all_msg_lower, regex(
    "technical issue|technical problem|aprendia.*not working|aprendia.*not responding|aprendia.*not loading|bot.*not respond|can't access|won't load|link.*not work|i was having some technical|conducting.*training.*issue|aprendia.*error|system.*error|page.*not load|(problem|issue).*(app|aprendia|link|bot|load|open|access)",
    ignore_case = TRUE
  ))) {
    return(list(
      session_id = session_id, engagement_level = if_else(msgs_per_session > 15, "Deep",
                                                          if_else(msgs_per_session > 4, "Moderate", "Brief")),
      session_type = "Technical support", subtype = NA_character_, module_number = NA_character_,
      started_with_reminder = started_with_reminder, course_selected = course_selected,
      which_course = which_course, completed_quiz = completed_quiz,
      msgs_per_session = msgs_per_session, in_msgs_per_session = in_msgs_per_session,
      interaction_ratio = interaction_ratio
    ))
  }
  
  # ========== PRIORITY 10: General engagement (default) ==========
  return(list(
    session_id = session_id, engagement_level = if_else(msgs_per_session > 15, "Deep",
                                                        if_else(msgs_per_session > 4, "Moderate", "Brief")),
    session_type = "General engagement", subtype = NA_character_, module_number = NA_character_,
    started_with_reminder = started_with_reminder, course_selected = course_selected,
    which_course = which_course, completed_quiz = completed_quiz,
    msgs_per_session = msgs_per_session, in_msgs_per_session = in_msgs_per_session,
    interaction_ratio = interaction_ratio
  ))
}

#### Wrapper Function ####

classify_all_sessions <- function(session_df) {
  
  cat("Classifying", nrow(session_df), "sessions using v2.0 rules...\n")
  
  has_first_user_msgs <- "first_user_messages" %in% names(session_df)
  
  if (!has_first_user_msgs) {
    cat("Note: first_user_messages not found. Using first_message_text.\n\n")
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
      subtype = map_chr(classification, ~if_else(is.na(.x$subtype), NA_character_, .x$subtype)),
      module_number = map_chr(classification, ~if_else(is.na(.x$module_number), NA_character_, .x$module_number)),
      started_with_reminder = map_lgl(classification, "started_with_reminder"),
      course_selected = map_lgl(classification, "course_selected"),
      which_course = map_chr(classification, ~if_else(is.na(.x$which_course), NA_character_, .x$which_course)),
      completed_quiz = map_lgl(classification, "completed_quiz"),
      interaction_ratio = map_dbl(classification, "interaction_ratio")
    ) %>%
    select(-classification)
  
  cat("Classification complete!\n")
  cat("Flags: Reminders =", sum(results$started_with_reminder), 
      "| Courses =", sum(results$course_selected),
      "| Quizzes =", sum(results$completed_quiz), "\n\n")
  
  return(results)
}

summarise_classification <- function(classified_df) {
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
  
  by_engagement <- classified_df %>%
    group_by(session_type, engagement_level) %>%
    summarise(count = n(), .groups = "drop") %>%
    arrange(desc(count))
  
  return(list(by_type = overall, by_type_and_engagement = by_engagement))
}
