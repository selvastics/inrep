#' Deprecated functions
#'
#' inrep now has one way to do each of these jobs. The old functions are kept
#' for existing scripts and may be removed in a later version. The first call in
#' an R session names the replacement in the console.
#'
#' \tabular{ll}{
#'   \strong{Deprecated} \tab \strong{Use instead} \cr
#'   \code{inrep_ui()}, \code{create_response_ui()}, \code{create_demographics_ui()},
#'     \code{create_custom_demographic_ui()}, \code{validate_demographic_config()},
#'     \code{complete_ui()} \tab \code{\link{launch_study}}, which builds the pages \cr
#'   \code{create_custom_page_flow()}, \code{create_filter_page()} \tab a list of pages in
#'     \code{custom_page_flow} of \code{\link{create_study_config}} \cr
#'   \code{create_default_introduction_content()}, \code{create_default_briefing_content()},
#'     \code{create_default_consent_content()}, \code{create_default_gdpr_content()},
#'     \code{create_default_debriefing_content()} \tab a page of your own in
#'     \code{custom_page_flow} \cr
#'   \code{get_theme_config()}, \code{generate_theme_css()} \tab \code{\link{get_theme_css}} \cr
#'   \code{validate_session()}, \code{resume_session()} \tab
#'     \code{launch_study(save_data = TRUE)} and \code{\link{read_study_data}} \cr
#'   \code{initialize_logging()}, \code{log_print()} \tab the \code{logger} argument of
#'     \code{\link{launch_study}} \cr
#'   \code{reinstall_inrep()}, \code{force_detach_inrep()} \tab restart R, then
#'     \code{remotes::install_github("selvastics/inrep")} \cr
#'   \code{create_report_css()} \tab none, no report uses it \cr
#'   \code{generate_llm_prompt()}, \code{enable_llm_assistance()},
#'     \code{get_llm_assistance_settings()} \tab an assistant that can read the
#'     package repository, see below
#' }
#'
#' @section Writing studies with an AI assistant:
#' The three LLM functions no longer produce prompts: \code{generate_llm_prompt()}
#' returns \code{NULL}, and the other two only set and read an option. An
#' assistant gives better answers when it can read the package itself. We
#' recommend opening a copy of the repository
#' (\url{https://github.com/selvastics/inrep}) in Claude Code and describing the
#' study there. Test the resulting study before collecting data.
#'
#' \code{\link{launch_to_inrep_platform}} is deprecated too; use
#' \code{\link{prepare_shinyapps_deploy}}.
#'
#' @param type,item,response_ui_type,demographics,input_types,language,demographic_configs,theme,ui_labels,item_bank,current_item,responses,progress,phase,pages,input,theme_name,rv,config,webdav_url,password,share_token,file_path,path,assign_global,msg,level,restart,source,focus,enable,verbose
#'   Arguments of the old functions, unchanged.
#' @param ... Passed on to the installation function by \code{reinstall_inrep()}.
#' @return The same kind of value as before.
#' @name inrep-deprecated
NULL

# Message to the study author in the R console, once per session and text
.inrep_deprecated <- function(old, new) {
  .inrep_say_once(old, " is deprecated. ", new)
}

.inrep_no_effect <- function(fun, arguments, hint = NULL) {
  if (length(arguments) > 0) {
    .inrep_say_once("No effect in ", fun, "(): ", paste(arguments, collapse = ", "), ".",
                    if (!is.null(hint)) " ", hint)
  }
}

.inrep_say_once <- function(...) {
  text <- paste0(...)
  if (!text %in% .inrep_env$said) {
    .inrep_env$said <- c(.inrep_env$said, text)
    message(text)
  }
  invisible(NULL)
}

# Pages ----

#' @rdname inrep-deprecated
#' @export
inrep_ui <- function(type = c("assessment", "demographics"),
                     item = NULL,
                     response_ui_type = "radio",
                     demographics = NULL,
                     input_types = NULL,
                     language = "en") {
  .inrep_deprecated("inrep_ui()", "launch_study() builds the pages.")
  if (match.arg(type) == "assessment") {
    simple_item_input(item, response_ui_type, item$Question)
  } else {
    simple_demographics_form(demographics, input_types, language)
  }
}

#' @rdname inrep-deprecated
#' @export
create_response_ui <- function(item, response_ui_type) {
  .inrep_deprecated("create_response_ui()", "launch_study() builds the pages.")
  simple_item_input(item, response_ui_type, "Select response")
}

#' @rdname inrep-deprecated
#' @export
create_demographics_ui <- function(demographics, input_types) {
  .inrep_deprecated("create_demographics_ui()", "launch_study() builds the pages.")
  simple_demographics_form(demographics, input_types, "en")
}

simple_item_input <- function(item, response_ui_type, label) {
  choices <- as.character(item[grep("^Option[0-9]+$", names(item))])
  choices <- choices[!is.na(choices) & choices != ""]
  names(choices) <- choices
  switch(response_ui_type,
    "radio" = shiny::radioButtons("item_response", label, choices, selected = character(0)),
    "dropdown" = shiny::selectInput("item_response", label, c("", choices), selected = ""),
    "slider" = shiny::sliderInput("item_response", label, min = 1, max = length(choices),
                                  value = 1, step = 1),
    stop("Unsupported response_ui_type: ", response_ui_type)
  )
}

simple_demographics_form <- function(demographics, input_types, language) {
  inputs <- lapply(demographics, function(demo) {
    input_id <- paste0("demo_", demo)
    switch(as.list(input_types)[[demo]] %||% "text",
      "numeric" = shiny::numericInput(input_id, demo, value = NA, min = 0, max = 120),
      "select" = shiny::selectInput(input_id, demo, c("", "Male", "Female", "Other"), selected = ""),
      shiny::textInput(input_id, demo, value = "")
    )
  })
  start <- shiny::actionButton("start_test", get_language_labels(language)$start_button)
  if (is.null(demographics)) start else shiny::tagList(inputs, start)
}

#' @rdname inrep-deprecated
#' @export
create_custom_demographic_ui <- function(demographic_configs, theme = NULL, ui_labels = NULL) {
  .inrep_deprecated("create_custom_demographic_ui()", "launch_study() builds the pages.")
  if (is.null(demographic_configs)) return(NULL)

  session <- shiny::getDefaultReactiveDomain()
  language <- c(session$userData$language, getOption("inrep.language"), ui_labels$language, "de")
  language <- language[language %in% c("en", "de")][1]
  text_for <- function(config, key) {
    if (language == "en") config[[paste0(key, "_en")]] %||% config[[key]] else config[[key]] %||% config[[paste0(key, "_en")]]
  }

  fields <- lapply(names(demographic_configs), function(name) {
    config <- demographic_configs[[name]]
    if (!is_demographic_config(config)) {
      warning("Invalid demographic configuration for ", name)
      return(NULL)
    }
    html <- text_for(config, "html_content")
    if (!is.null(html)) {
      return(shiny::div(class = "demographic-field custom-html-content", shiny::HTML(html)))
    }
    skip_choice <- isTRUE(config$allow_skip) && config$input_type %in% c("select", "radio")
    if (skip_choice) {
      skip <- c("Prefer not to answer" = "skip")
      config$options <- c(config$options, skip)
      if (!is.null(config$options_en)) config$options_en <- c(config$options_en, skip)
    }
    shiny::div(
      class = "demographic-field",
      shiny::tags$label(config[[if (language == "en" && !is.null(config$question_en)) "question_en" else "question_text"]],
                        `for` = name),
      create_demographic_input(name, config, config$input_type, language = language,
                               demographic_name = name),
      if (isTRUE(config$allow_skip) && config$input_type %in% c("text", "numeric")) {
        shiny::checkboxInput(paste0(name, "_skip"), "Prefer not to answer", value = FALSE)
      }
    )
  })

  shiny::div(
    class = "demographic-section",
    shiny::h3(ui_labels$demo_title %||% "Demographic Information"),
    shiny::p(ui_labels$demographics_optional_info %||%
               "The following questions are optional and help us better understand our research population."),
    fields
  )
}

#' @rdname inrep-deprecated
#' @export
validate_demographic_config <- function(config) {
  .inrep_deprecated("validate_demographic_config()", "launch_study() reads demographic_configs itself.")
  is_demographic_config(config)
}

is_demographic_config <- function(config) {
  if (!is.null(config$html_content) || !is.null(config$html_content_en)) return(TRUE)
  all(c("field_name", "question_text", "input_type") %in% names(config)) &&
    config$input_type %in% c("text", "numeric", "select", "radio", "checkbox", "slider") &&
    !(config$input_type %in% c("select", "radio", "checkbox") && is.null(config$options))
}

#' @rdname inrep-deprecated
#' @export
create_custom_page_flow <- function(pages) {
  .inrep_deprecated("create_custom_page_flow()", "Give the list of pages to custom_page_flow directly.")
  # Validate page structure
  required_fields <- c("id", "type", "title")
  
  for (i in seq_along(pages)) {
    page <- pages[[i]]
    missing <- setdiff(required_fields, names(page))
    if (length(missing) > 0) {
      stop(sprintf("Page %d missing required fields: %s", i, paste(missing, collapse=", ")))
    }
  }
  
  structure(
    pages,
    class = c("custom_page_flow", "list")
  )
}

#' @rdname inrep-deprecated
#' @export
create_filter_page <- function(input, config, language = "de") {
  .inrep_deprecated("create_filter_page()", "Put your pages in custom_page_flow of create_study_config().")
  render_filter_page(input, language)
}

# Filter page of the Hildesheim study (Bachelor or Master in psychology); reads
# input$demo_Studiengang ("1" = Bachelor)
render_filter_page <- function(input, language) {
  # Get the selected study program
  studiengang <- input$demo_Studiengang

  if (is.null(studiengang) || studiengang == "") {
    labels <- get_language_labels(language)
    return(shiny::div(
      class = "assessment-card",
      shiny::h3("Filter", class = "card-header"),
      shiny::p(labels$please_select,
        style = "padding: 20px; color: #dc3545;")
    ))
  }

  # Create different content based on Bachelor/Master
  content <- if (studiengang == "1") {  # Bachelor
    shiny::div(
      style = "padding: 20px;",
      shiny::h4("Bachelor Psychologie", style = "color: #003366;"),
      shiny::p("Als Bachelor-Studierende/r werden Ihnen nun Fragen zu Ihrem Bildungshintergrund gestellt."),
      shiny::p("Diese Informationen helfen uns, die Heterogenit\u00E4t der Studierendenschaft besser zu verstehen."),
      shiny::div(
        class = "alert alert-info",
        style = "margin-top: 20px;",

        " Die folgenden Fragen beziehen sich auf Ihre schulischen Leistungen."
      )
    )
  } else {  # Master
    shiny::div(
      style = "padding: 20px;",
      shiny::h4("Master Psychologie", style = "color: #003366;"),
      shiny::p("Als Master-Studierende/r werden Ihnen nun Fragen zu Ihrem Bildungshintergrund gestellt."),
      shiny::p("Ihre vorherigen akademischen Erfahrungen sind f\u00FCr unsere Forschung von besonderem Interesse."),
      shiny::div(
        class = "alert alert-info",
        style = "margin-top: 20px;",

        " Die folgenden Fragen beziehen sich auf Ihre akademischen Leistungen."
      )
    )
  }

  shiny::div(
    class = "assessment-card",
    shiny::h3("Filter", class = "card-header"),
    content
  )
}

#' @rdname inrep-deprecated
#' @export
complete_ui <- function(config, item_bank, current_item = 1, responses = NULL, progress = 0, phase = "introduction") {
  .inrep_deprecated("complete_ui()", "launch_study() builds the pages.")
  
  # Validate inputs
  if (is.null(config$name)) config$name <- "Cognitive Assessment Research Study"
  if (is.null(config$theme)) config$theme <- "professional"
  if (is.null(config$demographics)) config$demographics <- c("Age", "Gender", "Education")
  if (is.null(config$max_items)) config$max_items <- nrow(item_bank)
  if (is.null(config$language)) config$language <- "en"
  
  ui_labels <- get_language_labels(config$language %||% "en")

  total_items <- nrow(item_bank)
  progress_percent <- min(100, round((current_item / config$max_items) * 100, 1))
  current_item_data <- if (current_item <= nrow(item_bank) && current_item > 0) {
    item_bank[current_item, ]
  } else {
    list(Question = ui_labels$loading_question, ResponseCategories = "1,2,3,4,5")
  }

  shiny::fluidPage(
    shinyjs::useShinyjs(),
    shiny::tags$head(
      shiny::tags$link(rel = "stylesheet", href = "https://cdn.jsdelivr.net/npm/tailwindcss@2.2.19/dist/tailwind.min.css"),
      shiny::tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
      shiny::tags$style(type = "text/css", get_theme_css(config$theme %||% "Light"))
    ),
    shiny::div(class = "min-h-screen bg-white text-black flex items-center justify-center",
      shiny::div(class = "assessment-card max-w-lg w-full",
        

        
        # Introduction
        shiny::conditionalPanel(
          condition = "input.phase === 'introduction'",
          shiny::div(class = "text-center p-8",
            shiny::h1(class = "text-3xl font-bold mb-6 text-blue-600", config$name),
            shiny::div(class = "text-lg text-gray-700 mb-6", 
              if (!is.null(config$introduction_content)) {
                config$introduction_content
              } else {
                "Welcome to our cognitive assessment study. This research aims to understand individual differences in cognitive abilities and learning patterns."
              }
            ),
            shiny::div(class = "space-y-4",
              if (!is.null(config$show_introduction) && config$show_introduction) {
                shiny::actionButton("start_introduction", "Begin Introduction", 
                  class = "bg-blue-500 hover:bg-blue-700 text-white font-bold py-3 px-6 rounded-lg text-lg")
              },
              if (!is.null(config$show_consent) && config$show_consent) {
                shiny::actionButton("show_consent_form", "View Consent Form", 
                  class = "bg-green-500 hover:bg-green-700 text-white font-bold py-3 px-6 rounded-lg text-lg")
              },
              if (!is.null(config$show_briefing) && config$show_briefing) {
                shiny::actionButton("show_briefing_info", "Study Briefing", 
                  class = "bg-purple-500 hover:bg-purple-700 text-white font-bold py-3 px-6 rounded-lg text-lg")
              }
            )
          )
        ),
        
        # Consent
        shiny::conditionalPanel(
          condition = "input.phase === 'consent'",
          shiny::div(class = "text-center p-8",
            shiny::h2(class = "text-2xl font-bold mb-6 text-red-600", "Informed Consent"),
            shiny::div(class = "text-lg text-gray-700 mb-6 text-left max-h-96 overflow-y-auto",
              if (!is.null(config$consent_text)) {
                config$consent_text
              } else {
                "By participating in this study, you agree to the following terms..."
              }
            ),
            shiny::div(class = "space-y-4",
              shiny::checkboxInput("consent_given", "I have read and understood the consent form and agree to participate", 
                value = FALSE, width = "100%"),
              shiny::actionButton("proceed_after_consent", "I Agree and Continue", 
                class = "bg-green-500 hover:bg-green-700 text-white font-bold py-3 px-6 rounded-lg text-lg",
                disabled = "!input.consent_given")
            )
          )
        ),
        
        # Study information
        shiny::conditionalPanel(
          condition = "input.phase === 'info'",
          shiny::div(class = "text-center p-8",
            shiny::h2(class = "text-2xl font-bold mb-6 text-blue-600", "Study Information"),
            shiny::div(class = "text-lg text-gray-700 mb-6 text-left",
              if (!is.null(config$briefing_text)) {
                config$briefing_text
              } else {
                "This study will assess various cognitive abilities through a series of tasks..."
              }
            ),
            shiny::actionButton("proceed_to_demographics", "Continue to Demographics", 
              class = "bg-blue-500 hover:bg-blue-700 text-white font-bold py-3 px-6 rounded-lg text-lg")
          )
        ),
        
        # Instructions
        shiny::conditionalPanel(
          condition = "input.phase === 'instructions'",
          shiny::div(class = "text-center p-8",
            shiny::h2(class = "text-2xl font-bold mb-6 text-blue-600", "Instructions"),
            shiny::div(class = "text-lg text-gray-700 mb-6 text-left max-h-96 overflow-y-auto",
              if (!is.null(config$instructions$structure)) {
                config$instructions$structure
              } else {
                "Please read the following instructions carefully before beginning the assessment..."
              }
            ),
            shiny::actionButton("begin_test", "I Understand - Begin Assessment", 
              class = "bg-blue-500 hover:bg-blue-700 text-white font-bold py-3 px-6 rounded-lg text-lg")
          )
        ),
        
        # Demographics
        shiny::conditionalPanel(
          condition = "input.phase === 'demographics'",
          shiny::div(class = "text-center p-8",
            shiny::h2(class = "text-2xl font-bold mb-6 text-blue-600", "Demographic Information"),
            shiny::div(class = "text-lg text-gray-700 mb-6",
              "Please provide some basic information about yourself. This helps us understand the study population better."
            ),
            simple_demographics_form(config$demographics, config$input_types, "en"),
            shiny::actionButton("start_test", "Continue to Assessment", 
              class = "bg-blue-500 hover:bg-blue-700 text-white font-bold py-3 px-6 rounded-lg text-lg")
          )
        ),
        
        # Custom instructions page
        shiny::conditionalPanel(
          condition = "input.phase === 'custom_instructions'",
          shiny::div(class = "text-center p-8",
            shiny::h2(class = "text-2xl font-bold mb-6 text-blue-600", "Study Instructions"),
            shiny::div(class = "text-lg text-gray-700 mb-6 text-left max-h-96 overflow-y-auto",
              if (!is.null(config$custom_page_configs$instructions$content)) {
                config$custom_page_configs$instructions$content
              } else if (!is.null(config$instructions$structure)) {
                config$instructions$structure
              } else {
                "Please read the following instructions carefully before beginning the assessment..."
              }
            ),
            shiny::actionButton("proceed_from_custom_instructions", "I Understand - Continue", 
              class = "bg-blue-500 hover:bg-blue-700 text-white font-bold py-3 px-6 rounded-lg text-lg")
          )
        ),
        
        # Assessment
        shiny::conditionalPanel(
          condition = "input.phase === 'assessment'",
          shiny::div(class = "text-center p-8",
            # Progress bar
            shiny::div(class = "mb-6",
              shiny::div(class = "w-full bg-gray-200 rounded-full h-2.5",
                shiny::div(class = "bg-blue-600 h-2.5 rounded-full", 
                  style = paste0("width: ", progress_percent, "%"))
              ),
              shiny::p(class = "text-sm text-gray-600 mt-2", 
                paste("Question", current_item, "of", total_items, "(", progress_percent, "%)"))
            ),
            
            # Question display
            shiny::div(class = "mb-6 text-left",
              shiny::h3(class = "text-xl font-semibold mb-4 text-gray-800", 
                if (!is.null(current_item_data$Question)) current_item_data$Question else "Loading question..."),
              if (!is.null(current_item_data$Explanation)) {
                shiny::p(class = "text-gray-600 mb-4", current_item_data$Explanation)
              }
            ),
            
            # Response options
            shiny::div(class = "space-y-3",
              if (!is.null(current_item_data$ResponseCategories)) {
                response_categories <- strsplit(current_item_data$ResponseCategories, ",")[[1]]
                lapply(seq_along(response_categories), function(i) {
                  shiny::radioButtons(
                    inputId = paste0("response_", current_item),
                    label = NULL,
                    choices = setNames(as.list(i), trimws(response_categories[i])),
                    selected = character(0),
                    width = "100%"
                  )
                })
              } else {
                shiny::p("Response options loading...")
              }
            ),
            
            # Navigation buttons
            shiny::div(class = "flex justify-between mt-6",
              if (current_item > 1) {
                shiny::actionButton("prev_question", "Previous", 
                  class = "bg-gray-500 hover:bg-gray-700 text-white font-bold py-2 px-4 rounded")
              } else {
                shiny::div() # Empty div for spacing
              },
              if (current_item < total_items) {
                shiny::actionButton("next_question", "Next", 
                  class = "bg-blue-500 hover:bg-blue-700 text-white font-bold py-2 px-4 rounded")
              } else {
                shiny::actionButton("finish_assessment", "Finish Assessment", 
                  class = "bg-green-500 hover:bg-green-700 text-white font-bold py-2 px-4 rounded")
              }
            )
          )
        ),
        
        # Results
        shiny::conditionalPanel(
          condition = "input.phase === 'results'",
          shiny::div(class = "text-center p-8",
            shiny::h2(class = "text-2xl font-bold mb-6 text-green-600", "Assessment Complete!"),
            shiny::div(class = "text-lg text-gray-700 mb-6",
              "Thank you for participating in our study. Your responses have been recorded."
            ),
            
            # Output slots of one specific study (HilFo); no inrep server fills them
            if (is.character(config$theme) && tolower(config$theme) == "hildesheim") {
              shiny::div(class = "mt-8",
                shiny::h3(class = "text-xl font-bold mb-4 text-blue-600", "Hildesheim Psychologie Studie 2025 - Results"),
                
                # BFI-2 Radar Plot
                shiny::div(class = "mb-6 p-4 bg-gray-50 rounded-lg",
                  shiny::h4(class = "text-lg font-semibold mb-3 text-gray-800", "Big Five Personality Profile"),
                  shiny::plotOutput("bfi_radar_plot", height = "400px")
                ),
                
                # PSQ Stress Plot
                shiny::div(class = "mb-6 p-4 bg-gray-50 rounded-lg",
                  shiny::h4(class = "text-lg font-semibold mb-3 text-gray-800", "PSQ Stress Assessment"),
                  shiny::plotOutput("psq_stress_plot", height = "300px")
                ),
                
                # MWS Study Skills Plot
                shiny::div(class = "mb-6 p-4 bg-gray-50 rounded-lg",
                  shiny::h4(class = "text-lg font-semibold mb-3 text-gray-800", "MWS Study Skills Assessment"),
                  shiny::plotOutput("mws_skills_plot", height = "300px")
                ),
                
                # Statistics Confidence Plot
                shiny::div(class = "mb-6 p-4 bg-gray-50 rounded-lg",
                  shiny::h4(class = "text-lg font-semibold mb-3 text-gray-800", "Statistics Self-Efficacy"),
                  shiny::plotOutput("statistics_confidence_plot", height = "300px")
                ),
                
                # Summary Scores
                shiny::div(class = "mb-6 p-4 bg-blue-50 rounded-lg",
                  shiny::h4(class = "text-lg font-semibold mb-3 text-blue-800", "Summary Scores"),
                  shiny::div(class = "grid grid-cols-2 gap-4 text-left",
                    shiny::div(class = "p-3 bg-white rounded border",
                      shiny::h5(class = "font-semibold text-gray-700", "Personality Profile"),
                      shiny::textOutput("personality_summary")
                    ),
                    shiny::div(class = "p-3 bg-white rounded border",
                      shiny::h5(class = "font-semibold text-gray-700", "Stress Level"),
                      shiny::textOutput("stress_summary")
                    ),
                    shiny::div(class = "p-3 bg-white rounded border",
                      shiny::h5(class = "font-semibold text-gray-700", "Study Skills"),
                      shiny::textOutput("study_skills_summary")
                    ),
                    shiny::div(class = "p-3 bg-white rounded border",
                      shiny::h5(class = "font-semibold text-gray-700", "Statistics Confidence"),
                      shiny::textOutput("statistics_summary")
                    )
                  )
                )
              )
            },
            
            if (!is.null(config$results_processor)) {
              shiny::div(class = "mt-6",
                config$results_processor(responses, item_bank)
              )
            },
            shiny::actionButton("download_results", "Download Results", 
              class = "bg-blue-500 hover:bg-blue-700 text-white font-bold py-3 px-6 rounded-lg text-lg")
          )
        )
        
      )
    )
  )
}

# Placeholder texts ----
# launch_study() shows none of them

#' @rdname inrep-deprecated
#' @export
create_default_introduction_content <- function(ui_labels = NULL) {
  .inrep_deprecated("create_default_introduction_content()", "Studies do not show this text. Put your pages in custom_page_flow of create_study_config().")
  # Get default labels if none provided
  if (is.null(ui_labels)) {
    ui_labels <- list(
      study_overview = "Study Overview",
      what_to_expect = "What to Expect",
      important_notes = "Important Notes",
      voluntary_participation = "Voluntary Participation",
      data_protection = "Data Protection",
      technical_requirements = "Technical Requirements"
    )
  }
  
  paste0(
    '<div class="study-introduction">',
    '<h2 class="section-title">Welcome to Our Research Study</h2>',
    '<div class="introduction-content">',
    '<p class="lead">Thank you for your interest in participating in this research study. Your contribution will help advance our understanding of important psychological and behavioral factors.</p>',
    '<div class="study-overview">',
    paste0('<h3>', ui_labels$study_overview, '</h3>'),
    '<ul>',
    '<li>Duration: Approximately 15-30 minutes</li>',
    '<li>Format: Interactive online questionnaire</li>',
    '<li>Purpose: Academic research and scientific publication</li>',
    '<li>Privacy: Please avoid entering identifying information</li>',
    '</ul>',
    '</div>',
    '<div class="what-to-expect">',
    paste0('<h3>', ui_labels$what_to_expect, '</h3>'),
    '<p>This study consists of several sections:</p>',
    '<ol>',
    '<li>Brief introduction and study information</li>',
    '<li>Informed consent and data protection information</li>',
    '<li>Optional demographic questions</li>',
    '<li>Main questionnaire with interactive questions</li>',
    '<li>Debriefing and results summary</li>',
    '</ol>',
    '</div>',
    '<div class="participation-notes">',
    paste0('<h3>', ui_labels$important_notes, '</h3>'),
    paste0('<p><strong>', ui_labels$voluntary_participation, ':</strong> Your participation is completely voluntary. You may withdraw at any time without consequences.</p>'),
    paste0('<p><strong>', ui_labels$data_protection, ':</strong> Data protection information is provided in this study. Please review the details below.</p>'),
    paste0('<p><strong>', ui_labels$technical_requirements, ':</strong> This study works best with modern web browsers and stable internet connection.</p>'),
    '</div>',
    '</div>',
    '</div>'
  )
}

#' @rdname inrep-deprecated
#' @export
create_default_briefing_content <- function(ui_labels = NULL) {
  .inrep_deprecated("create_default_briefing_content()", "Studies do not show this text. Put your pages in custom_page_flow of create_study_config().")
  # Get default labels if none provided
  if (is.null(ui_labels)) {
    ui_labels <- list(
      research_details = "Research Details",
      principal_investigator = "Principal Investigator",
      institution = "Institution",
      study_procedures = "Study Procedures",
      during_study_you_will = "During this study, you will:",
      answer_questions_experiences = "Answer questions about your experiences and opinions",
      provide_optional_demographics = "Provide optional demographic information",
      complete_interactive_questionnaire = "Complete an interactive questionnaire",
      receive_personalized_feedback = "Receive personalized feedback on your responses",
      risks_and_benefits = "Risks and Benefits",
      confidentiality = "Confidentiality",
      contact_information = "Contact Information"
    )
  }
  
  paste0(
    '<div class="study-briefing">',
    '<h2 class="section-title">Study Briefing</h2>',
    '<div class="briefing-content">',
    '<div class="research-details">',
    paste0('<h3>', ui_labels$research_details, '</h3>'),
    paste0('<p><strong>', ui_labels$principal_investigator, ':</strong> Research Team</p>'),
    paste0('<p><strong>', ui_labels$institution, ':</strong> [Institution]</p>'),
    '<p><strong>Study Purpose:</strong> This research examines psychological factors and their relationships to behavior and decision-making.</p>',
    '<p><strong>Publication:</strong> Results may be published in peer-reviewed academic journals.</p>',
    '</div>',
    '<div class="procedures">',
            paste0('<h3>', ui_labels$study_procedures, '</h3>'),
            paste0('<p>', ui_labels$during_study_you_will, '</p>'),
    '<ul>',
            paste0('<li>', ui_labels$answer_questions_experiences, '</li>'),
            paste0('<li>', ui_labels$provide_optional_demographics, '</li>'),
            paste0('<li>', ui_labels$complete_interactive_questionnaire, '</li>'),
            paste0('<li>', ui_labels$receive_personalized_feedback, '</li>'),
    '</ul>',
    '</div>',
    '<div class="risks-benefits">',
    paste0('<h3>', ui_labels$risks_and_benefits, '</h3>'),
    '<p><strong>Risks:</strong> [Describe the risks of this study.]</p>',
    '<p><strong>Benefits:</strong> You will contribute to scientific knowledge and may gain insights about the topic area.</p>',
    '</div>',
    '<div class="confidentiality">',
    paste0('<h3>', ui_labels$confidentiality, '</h3>'),
    '<p>This study does not request:</p>',
    '<ul>',
    '<li>Your name or email address</li>',
    '<li>Direct identifiers unless you enter them into free-text fields</li>',
    '</ul>',
    '<p>Depending on hosting, technical server logs may be recorded outside of this application. Review and edit this text to match your study.</p>',
    '</div>',
    '<div class="contact-info">',
    paste0('<h3>', ui_labels$contact_information, '</h3>'),
    '<p>If you have questions about this study, please contact:</p>',
    '<p><strong>Research Team:</strong> [email]</p>',
    '<p><strong>Ethics Committee:</strong> [email]</p>',
    '</div>',
    '</div>',
    '</div>'
  )
}

#' @rdname inrep-deprecated
#' @export
create_default_consent_content <- function(ui_labels = NULL) {
  .inrep_deprecated("create_default_consent_content()", "Studies do not show this text. Put your pages in custom_page_flow of create_study_config().")
  # Get default labels if none provided
  if (is.null(ui_labels)) {
    ui_labels <- list(
      consent_to_participate = "Consent to Participate",
      data_use_and_storage = "Data Use and Storage",
      right_to_withdraw = "Right to Withdraw"
    )
  }
  
  paste0(
    '<div class="consent-form">',
    '<h2 class="section-title">Informed Consent</h2>',
    '<div class="consent-content">',
    '<div class="consent-statement">',
    '<p class="lead">Please read the following information carefully before deciding whether to participate in this research study.</p>',
    '</div>',
    '<div class="consent-details">',
    paste0('<h3>', ui_labels$consent_to_participate, '</h3>'),
    '<p>By providing your consent below, you acknowledge that:</p>',
    '<ul>',
    '<li>You have read and understood the study information</li>',
    '<li>You understand that participation is voluntary</li>',
    '<li>You know you can withdraw at any time without consequences</li>',
    '<li>You understand how your data will be used and protected</li>',
    '<li>You are at least 18 years old</li>',
    '</ul>',
    '</div>',
    '<div class="data-use">',
    paste0('<h3>', ui_labels$data_use_and_storage, '</h3>'),
    '<p>Your responses will be:</p>',
    '<ul>',
    '<li>Stored on systems used to run the study (review and edit for your deployment)</li>',
    '<li>Used for the purposes described in the study information</li>',
    '<li>Summarized in reports or publications</li>',
    '<li>Shared in aggregate form where possible</li>',
    '<li>Retained according to the study\'s retention plan</li>',
    '</ul>',
    '</div>',
    '<div class="withdrawal">',
    paste0('<h3>', ui_labels$right_to_withdraw, '</h3>'),
    '<p>You have the right to:</p>',
    '<ul>',
    '<li>Withdraw from the study at any time</li>',
    '<li>Skip any questions you prefer not to answer</li>',
    '<li>Contact the research team with concerns</li>',
    '</ul>',
    '</div>',
    '</div>',
    '</div>'
  )
}

#' @rdname inrep-deprecated
#' @export
create_default_gdpr_content <- function(ui_labels = NULL) {
  .inrep_deprecated("create_default_gdpr_content()", "Studies do not show this text. Put your pages in custom_page_flow of create_study_config().")
  # Get default labels if none provided
  if (is.null(ui_labels)) {
    ui_labels <- list(
      data_controller = "Data Controller",
      legal_basis_for_processing = "Legal Basis for Processing",
      article_6_gdpr = "Article 6(1)(a) GDPR: Your explicit consent",
      article_9_gdpr = "Article 9(2)(a) GDPR: Explicit consent for special categories of data (if applicable)",
      legitimate_interest = "Legitimate interest: Scientific research purposes",
      categories_of_data = "Categories of Data",
      we_may_process_data = "We may process the following categories of data:",
      response_data_questionnaires = "Response data from questionnaires",
      optional_demographics = "Optional demographic information",
      technical_data = "Technical data (browser type, response times)",
      no_personal_identifiers = "No personal identifiers",
      data_retention = "Data Retention",
      your_rights_under_gdpr = "Your Rights Under GDPR",
      access = "Access",
      rectification = "Rectification",
      erasure = "Erasure",
      portability = "Portability",
      restriction = "Restriction",
      objection = "Objection",
      complaint = "Complaint",
      data_sharing = "Data Sharing",
      contact_for_data_protection = "Contact for Data Protection"
    )
  }
  
  paste0(
    '<div class="gdpr-compliance">',
    '<h2 class="section-title">Data Protection Information (GDPR/DSGVO)</h2>',
    '<div class="gdpr-content">',
    '<div class="gdpr-intro">',
    '<p class="lead">This is a template for data protection information (GDPR/DSGVO). Adapt it to your study, jurisdiction, and hosting environment.</p>',
    '</div>',
    '<div class="data-controller">',
    paste0('<h3>', ui_labels$data_controller, '</h3>'),
    '<p><strong>Institution:</strong> [Institution]</p>',
    '<p><strong>Address:</strong> [Institution Address]</p>',
    '<p><strong>Email:</strong> [email]</p>',
    '<p><strong>Data Protection Officer:</strong> [email]</p>',
    '</div>',
    '<div class="legal-basis">',
    paste0('<h3>', ui_labels$legal_basis_for_processing, '</h3>'),
    '<p>Data processing is based on:</p>',
    '<ul>',
            paste0('<li><strong>', ui_labels$article_6_gdpr, '</strong></li>'),
            paste0('<li><strong>', ui_labels$article_9_gdpr, '</strong></li>'),
            paste0('<li><strong>', ui_labels$legitimate_interest, '</strong></li>'),
    '</ul>',
    '</div>',
    '<div class="data-categories">',
            paste0('<h3>', ui_labels$categories_of_data, '</h3>'),
            paste0('<p>', ui_labels$we_may_process_data, '</p>'),
    '<ul>',
            paste0('<li>', ui_labels$response_data_questionnaires, '</li>'),
            paste0('<li>', ui_labels$optional_demographics, '</li>'),
            paste0('<li>', ui_labels$technical_data, '</li>'),
            paste0('<li>', ui_labels$no_personal_identifiers, '</li>'),
    '</ul>',
    '</div>',
    '<div class="retention-period">',
    paste0('<h3>', ui_labels$data_retention, '</h3>'),
    '<p>Data will be retained for:</p>',
    '<ul>',
    '<li>Active research period: [duration]</li>',
    '<li>Publication requirements: As required by journals</li>',
    '<li>Legal obligations: As required by law</li>',
    '</ul>',
    '</div>',
    '<div class="gdpr-rights">',
    paste0('<h3>', ui_labels$your_rights_under_gdpr, '</h3>'),
    '<p>You have the right to:</p>',
    '<ul>',
    paste0('<li><strong>', ui_labels$access, '</strong></li>'),
    paste0('<li><strong>', ui_labels$rectification, '</strong></li>'),
            paste0('<li><strong>', ui_labels$erasure, '</strong></li>'),
            paste0('<li><strong>', ui_labels$portability, '</strong></li>'),
            paste0('<li><strong>', ui_labels$restriction, '</strong></li>'),
            paste0('<li><strong>', ui_labels$objection, '</strong></li>'),
            paste0('<li><strong>', ui_labels$complaint, '</strong></li>'),
    '</ul>',
    '</div>',
    '<div class="data-sharing">',
    paste0('<h3>', ui_labels$data_sharing, '</h3>'),
    '<p>Anonymous data may be shared with:</p>',
    '<ul>',
    '<li>Research collaborators</li>',
    '<li>Academic journals for publication</li>',
    '<li>Open science repositories</li>',
    '<li>No data sharing with commercial entities</li>',
    '</ul>',
    '</div>',
    '<div class="contact-gdpr">',
    paste0('<h3>', ui_labels$contact_for_data_protection, '</h3>'),
    '<p>For questions about data protection:</p>',
    '<p><strong>Data Protection Officer:</strong> [email]</p>',
    '<p><strong>Supervisory Authority:</strong> [Local Data Protection Authority]</p>',
    '</div>',
    '</div>',
    '</div>'
  )
}

#' @rdname inrep-deprecated
#' @export
create_default_debriefing_content <- function(ui_labels = NULL) {
  .inrep_deprecated("create_default_debriefing_content()", "Studies do not show this text. Put your pages in custom_page_flow of create_study_config().")
  # Get default labels if none provided
  if (is.null(ui_labels)) {
    ui_labels <- list(
      study_purpose = "Study Purpose",
      research_methodology = "Research Methodology",
      research_implications = "Research Implications",
      next_steps = "Next Steps",
      additional_resources = "Additional Resources",
      support_and_concerns = "Support and Concerns"
    )
  }
  
  paste0(
    '<div class="study-debriefing">',
    '<h2 class="section-title">Study Debriefing</h2>',
    '<div class="debriefing-content">',
    '<div class="thank-you">',
    '<p class="lead">Thank you for participating in this research study.</p>',
    '</div>',
    '<div class="study-purpose">',
    paste0('<h3>', ui_labels$study_purpose, '</h3>'),
    '<p>This study examined psychological factors and their relationships to behavior, attitudes, and decision-making processes. Your responses help us understand:</p>',
    '<ul>',
    '<li>Individual differences in psychological characteristics</li>',
    '<li>Relationships between different psychological measures</li>',
    '<li>Factors that influence behavior and decision-making</li>',
    '</ul>',
    '</div>',
    '<div class="methodology">',
    paste0('<h3>', ui_labels$research_methodology, '</h3>'),
    '<p>[Describe the instruments used in this study and, if applicable, whether items were selected adaptively and whether feedback was given.]</p>',
    '</div>',
    '<div class="implications">',
    paste0('<h3>', ui_labels$research_implications, '</h3>'),
    '<p>The results of this study may contribute to:</p>',
    '<ul>',
    '<li>Better understanding of psychological processes</li>',
    '<li>Development of improved assessment tools</li>',
    '<li>Evidence-based interventions and treatments</li>',
    '<li>Educational and training programs</li>',
    '</ul>',
    '</div>',
    '<div class="next-steps">',
    paste0('<h3>', ui_labels$next_steps, '</h3>'),
    '<p>Following this study:</p>',
    '<ul>',
    '<li>Data will be analyzed as described in the study information</li>',
    '<li>Results will be prepared for publication in academic journals</li>',
    '<li>Findings will be presented at scientific conferences</li>',
    '<li>Summary results may be made available to participants</li>',
    '</ul>',
    '</div>',
    '<div class="resources">',
    paste0('<h3>', ui_labels$additional_resources, '</h3>'),
    '<p>If you are interested in learning more about this topic area:</p>',
    '<ul>',
    '<li>Visit our research website: [website]</li>',
    '<li>Follow our research on social media: [social media]</li>',
    '<li>Contact us for research updates: [email]</li>',
    '</ul>',
    '</div>',
    '<div class="support">',
    paste0('<h3>', ui_labels$support_and_concerns, '</h3>'),
    '<p>If you have any concerns or questions about this study:</p>',
    '<ul>',
    '<li>Contact the research team: [email]</li>',
    '<li>Contact the ethics committee: [email]</li>',
    '<li>If you experienced any distress, consider contacting support services</li>',
    '</ul>',
    '</div>',
    '</div>',
    '</div>'
  )
}

# Themes ----

#' @rdname inrep-deprecated
#' @export
generate_theme_css <- function(theme_name = "light") {
  .inrep_deprecated("generate_theme_css()", "Use get_theme_css().")
  theme_name <- tolower(theme_name %||% "light")
  if (theme_name %in% get_available_themes()) {
    get_theme_css(theme_name)
  } else {
    get_theme_css(theme_colours(theme_name))
  }
}

#' @rdname inrep-deprecated
#' @export
get_theme_config <- function(theme_name = "light") {
  .inrep_deprecated("get_theme_config()", "Use get_theme_css().")
  theme_colours(theme_name)
}

theme_colours <- function(theme_name = "light") {
  
  # Validate theme name
  if (!is.null(theme_name)) {
    theme_name <- tolower(as.character(theme_name))
  } else {
    theme_name <- "light"
  }
  
  themes <- list(
    clean = list(
      name = "Clean",
      description = "Dark blue-grey on white",
      colors = list(
        primary = "#2C3E50",
        secondary = "#34495E", 
        success = "#27AE60",
        info = "#3498DB",
        warning = "#F39C12",
        danger = "#E74C3C",
        background = "#FFFFFF",
        surface = "#F8F9FA",
        text = "#2C3E50",
        text_secondary = "#7F8C8D",
        border = "#DEE2E6"
      ),
      fonts = list(
        heading = "system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif",
        body = "system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif",
        mono = "'SF Mono', Monaco, 'Cascadia Code', monospace"
      ),
      spacing = list(
        base = "1rem",
        compact = "0.5rem",
        comfortable = "1.5rem",
        spacious = "2rem"
      ),
      borders = list(
        radius = "8px",
        width = "1px",
        style = "solid"
      ),
      shadows = list(
        small = "0 1px 3px rgba(0,0,0,0.12)",
        medium = "0 4px 6px rgba(0,0,0,0.1)",
        large = "0 10px 20px rgba(0,0,0,0.15)"
      )
    ),
    
    # Default theme - alias for clean
    default = list(
      name = "Default",
      description = "Default theme (same as clean)",
      colors = list(
        primary = "#2C3E50",
        secondary = "#34495E",
        success = "#27AE60",
        info = "#3498DB",
        warning = "#F39C12",
        danger = "#E74C3C",
        background = "#FFFFFF",
        surface = "#F8F9FA",
        text = "#2C3E50",
        text_secondary = "#7F8C8D",
        border = "#DEE2E6"
      ),
      fonts = list(
        heading = "system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif",
        body = "system-ui, -apple-system, 'Segoe UI', Roboto, sans-serif",
        mono = "'SF Mono', Monaco, 'Cascadia Code', monospace"
      )
    ),
    
    # Minimal theme
    minimal = list(
      name = "Minimal",
      description = "Minimalist black and white theme",
      colors = list(
        primary = "#000000",
        secondary = "#333333",
        success = "#000000",
        info = "#666666",
        warning = "#333333",
        danger = "#000000",
        background = "#FFFFFF",
        surface = "#FAFAFA",
        text = "#000000",
        text_secondary = "#666666",
        border = "#E0E0E0"
      ),
      fonts = list(
        heading = "Georgia, serif",
        body = "Georgia, serif",
        mono = "Courier, monospace"
      )
    ),
    
    # Light theme
    light = list(
      name = "Light",
      description = "Bright and airy theme",
      colors = list(
        primary = "#4A90E2",
        secondary = "#7BB3EC",
        success = "#7ED321",
        info = "#50E3C2",
        warning = "#F5A623",
        danger = "#D0021B",
        background = "#FFFFFF",
        surface = "#F7F9FC",
        text = "#333333",
        text_secondary = "#828282",
        border = "#E1E8ED"
      )
    ),
    
    # Dark theme
    dark = list(
      name = "Dark",
      description = "Light text on a dark background",
      colors = list(
        primary = "#BB86FC",
        secondary = "#03DAC6",
        success = "#00C853",
        info = "#2196F3",
        warning = "#FFB300",
        danger = "#CF6679",
        background = "#121212",
        surface = "#1E1E1E",
        text = "#FFFFFF",
        text_secondary = "#B3B3B3",
        border = "#333333"
      )
    ),
    
    # Midnight theme
    midnight = list(
      name = "Midnight",
      description = "Deep blue dark theme",
      colors = list(
        primary = "#5E72E4",
        secondary = "#825EE4",
        success = "#2DCE89",
        info = "#11CDEF",
        warning = "#FB6340",
        danger = "#F5365C",
        background = "#0B1929",
        surface = "#172B4D",
        text = "#E9ECEF",
        text_secondary = "#ADB5BD",
        border = "#2B3553"
      )
    ),
    
    # Modern theme
    modern = list(
      name = "Modern",
      description = "Contemporary design with gradients",
      colors = list(
        primary = "#667EEA",
        secondary = "#764BA2",
        success = "#48BB78",
        info = "#4299E1",
        warning = "#ED8936",
        danger = "#F56565",
        background = "#F7FAFC",
        surface = "#FFFFFF",
        text = "#2D3748",
        text_secondary = "#718096",
        border = "#E2E8F0"
      )
    ),
    
    # Professional theme
    professional = list(
      name = "Professional",
      description = "Business-appropriate theme",
      colors = list(
        primary = "#003366",
        secondary = "#336699",
        success = "#006600",
        info = "#0066CC",
        warning = "#FF9900",
        danger = "#CC0000",
        background = "#F5F5F5",
        surface = "#FFFFFF",
        text = "#333333",
        text_secondary = "#666666",
        border = "#CCCCCC"
      )
    ),
    
    # Clinical theme
    clinical = list(
      name = "Clinical",
      description = "Medical/clinical setting theme",
      colors = list(
        primary = "#0077B5",
        secondary = "#00A8E1",
        success = "#00B74A",
        info = "#17A2B8",
        warning = "#FFC107",
        danger = "#DC3545",
        background = "#FAFBFC",
        surface = "#FFFFFF",
        text = "#212529",
        text_secondary = "#6C757D",
        border = "#DEE2E6"
      )
    ),
    
    # Educational theme
    educational = list(
      name = "Educational",
      description = "Friendly educational theme",
      colors = list(
        primary = "#4CAF50",
        secondary = "#8BC34A",
        success = "#689F38",
        info = "#03A9F4",
        warning = "#FF9800",
        danger = "#F44336",
        background = "#FAFAFA",
        surface = "#FFFFFF",
        text = "#424242",
        text_secondary = "#757575",
        border = "#E0E0E0"
      )
    ),
    
    # Research theme
    research = list(
      name = "Research",
      description = "Academic research theme",
      colors = list(
        primary = "#1E3A8A",
        secondary = "#3B82F6",
        success = "#10B981",
        info = "#06B6D4",
        warning = "#F59E0B",
        danger = "#EF4444",
        background = "#F9FAFB",
        surface = "#FFFFFF",
        text = "#111827",
        text_secondary = "#6B7280",
        border = "#E5E7EB"
      )
    ),
    
    # Corporate theme
    corporate = list(
      name = "Corporate",
      description = "Corporate professional theme",
      colors = list(
        primary = "#1B365D",
        secondary = "#4A6FA5",
        success = "#57A773",
        info = "#5DADE2",
        warning = "#F4D03F",
        danger = "#E74C3C",
        background = "#F8F9FA",
        surface = "#FFFFFF",
        text = "#2C3E50",
        text_secondary = "#7F8C8D",
        border = "#D5DBDB"
      )
    ),
    
    # Hildesheim theme (custom)
    hildesheim = list(
      name = "Hildesheim",
      description = "University of Hildesheim theme",
      colors = list(
        primary = "#003560",
        secondary = "#0066A1",
        success = "#6BA644",
        info = "#00A9E0",
        warning = "#FFB81C",
        danger = "#E4002B",
        background = "#F5F5F5",
        surface = "#FFFFFF",
        text = "#003560",
        text_secondary = "#5C6670",
        border = "#D0D3D4"
      )
    ),
    
    # Colorful themes
    sunset = list(
      name = "Sunset",
      description = "Warm sunset colors",
      colors = list(
        primary = "#FF6B6B",
        secondary = "#4ECDC4",
        success = "#95E77E",
        info = "#45B7D1",
        warning = "#FDCB6E",
        danger = "#EE5A24",
        background = "#FFF5F5",
        surface = "#FFFFFF",
        text = "#2C3E50",
        text_secondary = "#7F8C8D",
        border = "#FFE0E0"
      )
    ),
    
    forest = list(
      name = "Forest",
      description = "Natural forest colors",
      colors = list(
        primary = "#2E7D32",
        secondary = "#558B2F",
        success = "#689F38",
        info = "#00ACC1",
        warning = "#FFB300",
        danger = "#C62828",
        background = "#F1F8E9",
        surface = "#FFFFFF",
        text = "#1B5E20",
        text_secondary = "#558B2F",
        border = "#C8E6C9"
      )
    ),
    
    ocean = list(
      name = "Ocean",
      description = "Deep ocean blues",
      colors = list(
        primary = "#006994",
        secondary = "#0288D1",
        success = "#00BFA5",
        info = "#00ACC1",
        warning = "#FFB300",
        danger = "#D32F2F",
        background = "#E0F7FA",
        surface = "#FFFFFF",
        text = "#004D66",
        text_secondary = "#00838F",
        border = "#B2EBF2"
      )
    ),
    
    berry = list(
      name = "Berry",
      description = "Rich berry tones",
      colors = list(
        primary = "#8E24AA",
        secondary = "#D81B60",
        success = "#43A047",
        info = "#1E88E5",
        warning = "#FB8C00",
        danger = "#E53935",
        background = "#FCE4EC",
        surface = "#FFFFFF",
        text = "#4A148C",
        text_secondary = "#7B1FA2",
        border = "#F8BBD0"
      )
    )
  )
  
  # Return requested theme or default to light
  theme <- themes[[theme_name]]
  if (is.null(theme)) {
    message(sprintf(
      "Theme '%s' not found. Using 'light' theme instead.",
      theme_name
    ))
    theme <- themes[["light"]]
  }
  
  return(theme)
}

# Sessions and messages ----

#' @rdname inrep-deprecated
#' @export
validate_session <- function(rv, config, webdav_url = NULL, password = NULL, share_token = NULL) {
  .inrep_deprecated("validate_session()", "launch_study(save_data = TRUE) stores the answers, read_study_data() reads them.")
  if (!is.list(rv) || !is.list(config)) {
    message("Invalid rv or config, initializing new reactive values")
    return(init_reactive_values(config))
  }
  
  # Check session timeout
  if (!is.null(rv$session_start) && is.numeric(config$max_session_duration)) {
    session_duration <- as.numeric(difftime(Sys.time(), rv$session_start, units = "mins"))
    if (session_duration > config$max_session_duration) {
      message("Session timed out, resetting reactive values")
      return(init_reactive_values(config))
    }
  }
  
  # Validate rv structure
  if (is.null(rv$administered)) rv$administered <- integer(0)
  if (is.null(rv$responses)) rv$responses <- list()
  if (is.null(rv$current_ability) || !is.numeric(rv$current_ability) || is.na(rv$current_ability)) {
    rv$current_ability <- config$theta_prior[1] %||% 0
  }
  if (is.null(rv$current_se) || !is.numeric(rv$current_se) || is.na(rv$current_se)) {
    rv$current_se <- config$theta_prior[2] %||% 1
  }
  if (is.null(rv$item_info_cache)) rv$item_info_cache <- list()
  if (is.null(rv$item_counter)) rv$item_counter <- 0
  if (!is.null(config$demographics) && is.null(rv$demographics)) {
    rv$demographics <- setNames(vector("list", length(config$demographics)), config$demographics)
  }
  if (is.null(rv$session_start)) rv$session_start <- Sys.time()
  if (is.null(rv$stage)) rv$stage <- if (is.null(config$demographics)) "assessment" else "demographics"
  if (is.null(rv$response_times)) rv$response_times <- numeric(0)
  if (is.null(rv$theta_history)) rv$theta_history <- numeric(0)
  if (is.null(rv$se_history)) rv$se_history <- numeric(0)
  if (is.null(rv$loading)) rv$loading <- FALSE
  
  # Save to cloud if session is complete
  if (!is.null(rv$cat_result) && isTRUE(config$session_save)) {
    save_session_to_cloud(rv, config, webdav_url, password, share_token = share_token)
  }
  
  message("Session validated successfully")
  return(rv)
}

#' @rdname inrep-deprecated
#' @export
resume_session <- function(file_path) {
  .inrep_deprecated("resume_session()", "launch_study(save_data = TRUE) stores the answers, read_study_data() reads them.")
  tryCatch({
    raw_text <- paste(readLines(file_path, warn = FALSE, encoding = "UTF-8"), collapse = "\n")

    # Prefer plain JSON; fall back to base64-decoding for legacy files.
    session_data <- tryCatch({
      jsonlite::fromJSON(raw_text)
    }, error = function(e) {
      if (!requireNamespace("base64enc", quietly = TRUE)) {
        stop("Failed to parse as JSON and 'base64enc' is not available for legacy decoding")
      }
      json_data <- rawToChar(base64enc::base64decode(raw_text))
      jsonlite::fromJSON(json_data)
    })
    message("Session successfully restored.")
    session_data
  }, error = function(e) {
    message(sprintf("Error restoring session: %s", e$message))
    NULL
  })
}

#' @rdname inrep-deprecated
#' @export
initialize_logging <- function(path = NULL, assign_global = FALSE) {
  .inrep_deprecated("initialize_logging()", "Use the logger argument of launch_study().")
  new_path <- if (is.null(path)) {
    file.path(tempdir(), "adaptive_test_default.log")
  } else {
    path
  }

  if (isTRUE(assign_global)) {
    warning("initialize_logging(assign_global=TRUE) is deprecated and ignored; use log_print() instead.")
  }

  if (!log_open(new_path)) {
    message("Failed to initialize logging, using console output.")
    .inrep_env$log_path <- NULL
    .inrep_env$log_print <- function(msg, level = "INFO") {
      message(sprintf("[%s] %s", level, msg))
    }
    return(list(success = FALSE, path = NULL, message = "Failed to initialize logging"))
  }
  .inrep_env$log_path <- new_path
  .inrep_env$log_print <- function(msg, level = "INFO") {
    cat(sprintf("[%s] %s\n", level, msg), file = .inrep_env$log_path, append = TRUE)
  }
  message("Logging initialized successfully")
  list(success = TRUE, path = new_path, message = "Logging initialized successfully")
}

#' @rdname inrep-deprecated
#' @export
log_print <- function(msg, level = "INFO") {
  .inrep_deprecated("log_print()", "Use the logger argument of launch_study().")
  if (!exists(".inrep_env", envir = asNamespace("inrep"), inherits = FALSE)) {
    message(sprintf("[%s] %s", level, msg))
    return(invisible(FALSE))
  }

  lp <- tryCatch(.inrep_env$log_print, error = function(e) NULL)
  if (is.null(lp) || !is.function(lp)) {
    message(sprintf("[%s] %s", level, msg))
    return(invisible(FALSE))
  }

  lp(msg, level = level)
  invisible(TRUE)
}

log_open <- function(path) {
  con <- try(file(path, open = "a"), silent = TRUE)
  if (inherits(con, "try-error")) return(FALSE)
  success <- try({
    writeLines(sprintf("[LOG START] %s", Sys.time()), con)
    close(con)
    TRUE
  }, silent = TRUE)
  if (inherits(success, "try-error")) return(FALSE)
  return(TRUE)
}

# Installation ----

#' @rdname inrep-deprecated
#' @export
force_detach_inrep <- function(restart = FALSE) {
  .inrep_deprecated("force_detach_inrep()", "Restart R instead.")
  detach_inrep(restart)
}

detach_inrep <- function(restart = FALSE) {
  pkg_name <- "inrep"
  
  # Check if package is loaded
  if (pkg_name %in% loadedNamespaces()) {
    # Try to detach if attached
    if (paste0("package:", pkg_name) %in% search()) {
      try(detach(paste0("package:", pkg_name), unload = TRUE, character.only = TRUE), silent = TRUE)
    }
    
    # Unload namespace
    try(unloadNamespace(pkg_name), silent = TRUE)
    
    # Force cleanup
    cleanup_package_state()
    clean_temp_files()
    
    message("Package 'inrep' has been detached and unloaded.")
    
    if (restart) {
      message("Please restart R to complete the cleanup.")
      if (interactive() && requireNamespace("rstudioapi", quietly = TRUE) && rstudioapi::isAvailable()) {
        rstudioapi::restartSession()
      }
    }
  } else {
    message("Package 'inrep' is not currently loaded.")
  }
  
  invisible(NULL)
}

#' @rdname inrep-deprecated
#' @export
reinstall_inrep <- function(source = "github", ...) {
  .inrep_deprecated("reinstall_inrep()", "Restart R and run remotes::install_github(\"selvastics/inrep\").")
  # First detach the package
  detach_inrep(restart = FALSE)
  
  # Wait a moment for cleanup
  Sys.sleep(1)
  
  # Reinstall based on source
  switch(source,
    github = {
      if (!requireNamespace("remotes", quietly = TRUE)) {
        install.packages("remotes")
      }
      remotes::install_github("selvastics/inrep", ...)
    },
    local = {
      args <- list(...)
      path <- args$path %||% "."
      args$path <- NULL
      do.call(utils::install.packages,
              c(list(pkgs = path, repos = NULL, type = "source"), args))
    },
    cran = {
      install.packages("inrep", ...)
    },
    stop("Unknown source. Use 'github', 'local', or 'cran'")
  )
  
  # Reload the package
  library(inrep)
  
  message("Package 'inrep' has been reinstalled and loaded.")
  invisible(NULL)
}

# Reports and prompts ----

#' @rdname inrep-deprecated
#' @export
create_report_css <- function() {
  .inrep_deprecated("create_report_css()", "No report uses it.")
  return(c(
    "body {",
    "  font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;",
    "  line-height: 1.6;",
    "  color: #333;",
    "}",
    "",
    "h1, h2, h3, h4, h5, h6 {",
    "  color: #2c3e50;",
    "  margin-top: 1.5em;",
    "  margin-bottom: 0.5em;",
    "}",
    "",
    "h1 {",
    "  border-bottom: 3px solid #3498db;",
    "  padding-bottom: 10px;",
    "}",
    "",
    "h2 {",
    "  border-bottom: 2px solid #ecf0f1;",
    "  padding-bottom: 5px;",
    "}",
    "",
    "table {",
    "  border-collapse: collapse;",
    "  width: 100%;",
    "  margin: 1em 0;",
    "}",
    "",
    "th, td {",
    "  border: 1px solid #ddd;",
    "  padding: 8px;",
    "  text-align: left;",
    "}",
    "",
    "th {",
    "  background-color: #f2f2f2;",
    "  font-weight: bold;",
    "}",
    "",
    ".highlight {",
    "  background-color: #fff3cd;",
    "  border: 1px solid #ffeaa7;",
    "  padding: 10px;",
    "  border-radius: 4px;",
    "  margin: 10px 0;",
    "}",
    "",
    "img {",
    "  max-width: 100%;",
    "  height: auto;",
    "  display: block;",
    "  margin: 0 auto;",
    "}"
  ))
}

.inrep_llm_hint <- paste(
  "Give the package repository (https://github.com/selvastics/inrep) to an assistant",
  "such as Claude Code instead; see ?`inrep-deprecated`."
)

#' @rdname inrep-deprecated
#' @export
generate_llm_prompt <- function(config = NULL, focus = "general", item_bank = NULL) {
  .inrep_deprecated("generate_llm_prompt()", .inrep_llm_hint)
  invisible(NULL)
}

#' @rdname inrep-deprecated
#' @export
enable_llm_assistance <- function(enable = TRUE, verbose = TRUE) {
  if (!is.logical(enable)) stop("enable must be TRUE or FALSE")
  .inrep_deprecated("enable_llm_assistance()", .inrep_llm_hint)
  invisible(options(inrep.llm_assistance = enable)[[1]] %||% FALSE)
}

#' @rdname inrep-deprecated
#' @export
get_llm_assistance_settings <- function() {
  .inrep_deprecated("get_llm_assistance_settings()", .inrep_llm_hint)
  getOption("inrep.llm_assistance", FALSE)
}
