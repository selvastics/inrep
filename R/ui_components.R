#' Stand-alone UI helpers
#'
#' Small Shiny UI builders for an item or a demographics form. They are not
#' used by \code{launch_study()}, which builds its own UI.
#'
#' @name ui_components
#' @keywords internal

NULL

# UI helpers ----

#' Item or demographics UI
#'
#' Returns the Shiny input for one item (\code{type = "assessment"}) or a
#' simple demographics form (\code{type = "demographics"}).
#'
#' @param type UI type: "assessment" or "demographics"
#' @param item Data frame row for assessment item (if type = "assessment")
#' @param response_ui_type UI type for assessment: "radio", "dropdown", "slider"
#' @param demographics Character vector of demographic fields (if type = "demographics")
#' @param input_types Named list of input types for demographics
#' @param language Language code for UI labels (default: "en")
#' @return Shiny UI element
#' @export
inrep_ui <- function(type = c("assessment", "demographics"),
                     item = NULL,
                     response_ui_type = "radio",
                     demographics = NULL,
                     input_types = NULL,
                     language = "en") {
  if (!requireNamespace("shiny", quietly = TRUE)) {
    stop("Package 'shiny' is required but not available. Please install it with: install.packages('shiny')")
  }
  
  # Get language labels
  ui_labels <- get_language_labels(language)
  get_label <- function(key) ui_labels[[key]] %||% key
  type <- match.arg(type)
  if (type == "assessment") {
    # Assessment item UI
    choices <- as.character(item[grep("^Option", names(item))])
    choices <- choices[!is.na(choices) & choices != ""]
    names(choices) <- choices
    if (response_ui_type == "radio") {
      return(radioButtons(
        inputId = "item_response",
        label = item$Question,
        choices = choices,
        selected = character(0)
      ))
    } else if (response_ui_type == "dropdown") {
      return(selectInput(
        inputId = "item_response",
        label = item$Question,
        choices = c("", choices),
        selected = ""
      ))
    } else if (response_ui_type == "slider") {
      return(sliderInput(
        inputId = "item_response",
        label = item$Question,
        min = 1,
        max = length(choices),
        value = 1,
        step = 1,
        ticks = TRUE
      ))
    } else {
      stop("Unsupported response_ui_type: ", response_ui_type)
    }
  } else if (type == "demographics") {
    # Demographics UI
    if (is.null(demographics)) {
      return(actionButton("start_test", get_label("start_button")))
    }
    inputs <- lapply(demographics, function(demo) {
      input_type <- input_types[[demo]]
      if (input_type == "numeric") {
        numericInput(
          inputId = paste0("demo_", demo),
          label = demo,
          value = NA,
          min = 0,
          max = 120
        )
      } else if (input_type == "select") {
        selectInput(
          inputId = paste0("demo_", demo),
          label = demo,
          choices = c("", "Male", "Female", "Other"),
          selected = ""
        )
      } else {
        textInput(
          inputId = paste0("demo_", demo),
          label = demo,
          value = ""
        )
      }
    })
    return(tagList(inputs, actionButton("start_test", get_label("start_button"))))
  }
}

#' Create Response UI Component for Assessment Items
#'
#' @description
#' Generates Shiny UI components for collecting a response to one item.
#' Supports multiple response formats (radio buttons, dropdown, slider).
#'
#' @param item A data frame row containing complete item details including
#'   question text and response options. Expected columns include:
#'   \code{Question}, \code{Option1}, \code{Option2}, \code{Option3}, \code{Option4}.
#'   Additional options (Option5, Option6, etc.) are supported.
#' @param response_ui_type Character string specifying the type of response
#'   interface. Options: \code{"radio"} for radio buttons, \code{"slider"} for
#'   slider input, \code{"dropdown"} for dropdown selection.
#'
#' @details
#' The returned UI element is intended to be used inside the study UI where the
#' server code reads the value from \code{input$item_response}.
#' Radio buttons and the dropdown return the option text; the slider returns
#' the position (1 to the number of options). The dropdown starts with an
#' empty choice so that a missing response can be detected.
#'
#' @return A Shiny UI element (\code{radioButtons}, \code{sliderInput}, or \code{selectInput}).
#'
#' @examples
#' \dontrun{
#' # Personality item with radio buttons
#' personality_item <- data.frame(
#'   Question = "I enjoy meeting new people",
#'   Option1 = "Strongly Disagree",
#'   Option2 = "Disagree",
#'   Option3 = "Neutral",
#'   Option4 = "Agree",
#'   Option5 = "Strongly Agree"
#' )
#' 
#' radio_ui <- create_response_ui(personality_item, "radio")
#' 
#' # Cognitive item with dropdown
#' cognitive_item <- data.frame(
#'   Question = "What is the next number in the sequence: 2, 4, 6, ?",
#'   Option1 = "7",
#'   Option2 = "8",
#'   Option3 = "9",
#'   Option4 = "10"
#' )
#' 
#' dropdown_ui <- create_response_ui(cognitive_item, "dropdown")
#' 
#' # Attitude scale with slider
#' attitude_item <- data.frame(
#'   Question = "How satisfied are you with your current job?",
#'   Option1 = "Very Dissatisfied",
#'   Option2 = "Dissatisfied",
#'   Option3 = "Neutral",
#'   Option4 = "Satisfied",
#'   Option5 = "Very Satisfied"
#' )
#' 
#' slider_ui <- create_response_ui(attitude_item, "slider")
#' 
#' # Dynamic UI creation in assessment
#' current_item <- item_bank[selected_item_index, ]
#' response_interface <- create_response_ui(current_item, config$response_ui_type)
#' }
#'
#' @seealso
#' \code{\link{create_demographics_ui}},
#' \code{\link{launch_study}} for the full study workflow
#'
#' @export
create_response_ui <- function(item, response_ui_type) {
  if (!requireNamespace("shiny", quietly = TRUE)) {
    stop("Package 'shiny' is required but not available. Please install it with: install.packages('shiny')")
  }

  choices <- as.character(item[grep("^Option[0-9]+$", names(item))])
  choices <- choices[!is.na(choices) & choices != ""]
  names(choices) <- choices
  
  if (response_ui_type == "radio") {
    radioButtons(
      inputId = "item_response",
      label = "Select response",
      choices = choices,
      selected = character(0)
    )
  } else if (response_ui_type == "dropdown") {
    selectInput(
      inputId = "item_response",
      label = "Select response",
      choices = c("", choices),
      selected = ""
    )
  } else if (response_ui_type == "slider") {
    sliderInput(
      inputId = "item_response",
      label = "Select response",
      min = 1,
      max = length(choices),
      value = 1,
      step = 1
    )
  } else {
    stop("Unsupported response_ui_type: ", response_ui_type)
  }
}

#' Create Demographics UI Interface for Assessment Workflow
#'
#' @description
#' Generates Shiny UI components for demographic data collection as part of the
#' assessment workflow.
#'
#' @param demographics A character vector specifying demographic fields to
#'   collect (e.g., \code{c("Age", "Gender", "Education")}). If \code{NULL},
#'   returns a "Start Test" button to proceed directly to assessment.
#' @param input_types A named list specifying input types for each demographic
#'   field. Names should match \code{demographics} vector, values should be
#'   \code{"numeric"}, \code{"select"}, or \code{"text"}. Example:
#'   \code{list(Age = "numeric", Gender = "select", Education = "text")}.
#'
#' @details
#' If \code{demographics} is \code{NULL}, the function returns only the start
#' button to proceed directly to the assessment.
#' Numeric fields accept 0 to 120. Every \code{"select"} field offers the same
#' fixed choices ("Male", "Female", "Other"), whatever the field is, so it is
#' only suitable for gender. No input is validated or required.
#'
#' @return A Shiny \code{tagList} with one input per field and a start button
#'   (\code{inputId = "start_test"}). If \code{demographics} is \code{NULL},
#'   only the start button.
#'
#' @examples
#' \dontrun{
#' # Demographics collection
#' demographics <- c("Age", "Gender", "Education", "Experience")
#' input_types <- list(
#'   Age = "numeric",
#'   Gender = "select", 
#'   Education = "select",
#'   Experience = "text"
#' )
#' 
#' demo_ui <- create_demographics_ui(demographics, input_types)
#' 
#' # Minimal demographics (age only)
#' minimal_demo_ui <- create_demographics_ui(
#'   demographics = c("Age"),
#'   input_types = list(Age = "numeric")
#' )
#' 
#' # Skip demographics entirely
#' no_demo_ui <- create_demographics_ui(NULL, NULL)
#' 
#' # Research study with extensive demographics
#' research_demographics <- c("Age", "Gender", "Education", "Income", "Occupation")
#' research_types <- list(
#'   Age = "numeric",
#'   Gender = "select",
#'   Education = "select", 
#'   Income = "select",
#'   Occupation = "text"
#' )
#' 
#' research_ui <- create_demographics_ui(research_demographics, research_types)
#' }
#'
#' @seealso
#' \code{\link{create_response_ui}} for assessment item interfaces,
#' \code{\link{launch_study}} for complete assessment workflow,
#' \code{\link{create_study_config}} for demographic configuration setup
#'
#' @export
create_demographics_ui <- function(demographics, input_types) {
  if (!requireNamespace("shiny", quietly = TRUE)) {
    stop("Package 'shiny' is required but not available. Please install it with: install.packages('shiny')")
  }
  
  if (is.null(demographics)) {
    return(actionButton("start_test", get_label("start_button")))
  }
  
  inputs <- lapply(demographics, function(demo) {
    # Fields without a type are text fields
    input_type <- as.list(input_types)[[demo]] %||% "text"
    if (input_type == "numeric") {
              numericInput(
          inputId = paste0("demo_", demo),
          label = demo,
          value = NA,
          min = 0,
          max = 120
        )
    } else if (input_type == "select") {
      selectInput(
        inputId = paste0("demo_", demo),
        label = demo,
        choices = c("", "Male", "Female", "Other"),
        selected = ""
      )
    } else {
      textInput(
        inputId = paste0("demo_", demo),
        label = demo,
        value = ""
      )
    }
  })
  
  tagList(inputs, actionButton("start_test", get_label("start_button")))
}

# Single-page UI ----

#' Single-page study UI (not used by launch_study)
#'
#' Returns a \code{fluidPage} with one \code{conditionalPanel} per study phase
#' (introduction, consent, information, instructions, demographics,
#' assessment, results). The panels are switched by \code{input.phase}, which
#' no inrep server function sets, so the function only produces a static
#' layout. \code{launch_study()} does not use it. The page loads Tailwind CSS
#' and the Inter font from external CDNs (jsdelivr, Google Fonts), which sends
#' participants' IP addresses to those providers.
#'
#' @param config Study configuration object
#' @param item_bank Item bank data frame
#' @param current_item Current item being displayed
#' @param responses Current responses
#' @param progress Progress percentage
#' @param phase Current phase ("introduction", "demographics", "assessment", "results")
#' @return Complete Shiny UI object
#' @export
#' @examples
#' \dontrun{
#' config <- create_study_config(name = "Test", theme = "dyslexia-friendly")
#' ui <- complete_ui(config, bfi_items)
#' }
complete_ui <- function(config, item_bank, current_item = 1, responses = NULL, progress = 0, phase = "introduction") {
  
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
      shiny::tags$link(href = "https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap", rel="stylesheet"),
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
            create_demographics_ui(config$demographics, config$input_types),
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


#' JavaScript that lets participants take back a single-choice answer
#'
#' Used by \code{launch_study()} when \code{config$allow_deselect} is
#' \code{TRUE}. A click on the option that is already selected clears the
#' question. The second click of a double click (within 0.5 s of selecting)
#' keeps the answer, so a habitual double click does not take it back.
#' Keyboard navigation is unchanged. The script installs itself
#' once per page, so studies that bring their own copy do not toggle twice.
#'
#' @return A character string with the script.
#' @keywords internal
#' @noRd
inrep_deselect_js <- function() {
  "
  (function() {
    if (window.inrepDeselectInstalled) return;
    window.inrepDeselectInstalled = true;
    var groups = '.shiny-input-radiogroup, .radioGroupButtons';

    function radioOf(target) {
      if (!target || !target.closest) return null;
      if (target.matches('input[type=radio]')) return target;
      var holder = target.closest('label, .btn');
      if (!holder) return null;
      var r = holder.querySelector('input[type=radio]');
      if (!r && holder.htmlFor) r = document.getElementById(holder.htmlFor);
      return r;
    }

    // Remember whether the option was selected before the click changes it
    function remember(e) {
      var r = radioOf(e.target);
      if (r && r.closest(groups)) r.setAttribute('data-inrep-was', r.checked ? '1' : '0');
    }
    document.addEventListener('mousedown', remember, true);
    document.addEventListener('touchstart', remember, {capture: true, passive: true});

    document.addEventListener('click', function(e) {
      var r = e.target;
      if (!r || !r.matches || !r.matches('input[type=radio]')) return;
      var was = r.getAttribute('data-inrep-was');
      r.removeAttribute('data-inrep-was');
      if (!r.closest(groups)) return;
      var now = Date.now();
      if (was !== '1') { r.setAttribute('data-inrep-selected-at', String(now)); return; }
      var selectedAt = parseInt(r.getAttribute('data-inrep-selected-at') || '0', 10);
      if (now - selectedAt < 500) return;
      setTimeout(function() {
        r.checked = false;
        var holder = r.closest('label, .btn');
        if (holder) holder.classList.remove('active');
        if (window.jQuery) window.jQuery(r).trigger('change');
        else r.dispatchEvent(new Event('change', {bubbles: true}));
      }, 0);
    }, true);
  })();
  "
}
