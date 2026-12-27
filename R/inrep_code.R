#' Write an R script from a launch_study() call
#'
#' Writes an R script that contains the given \code{launch_study()} call,
#' \code{library()} calls, and the deparsed source of a fixed list of inrep
#' functions. The functions can be edited in the script. Everything they need
#' beyond that list is taken from the installed inrep package, so inrep must
#' be installed where the script runs.
#'
#' With \code{console_ready = TRUE} the script instead contains
#' \code{launch_study_compact()}, a small separate Shiny app (text
#' demographics, one radio-button page per item in bank order, mean response
#' at the end, no adaptive selection, no ability estimation and no data
#' saving). The \code{launch_study()} call in that script still refers to
#' inrep's \code{launch_study()}.
#'
#' @section Limitations:
#' Scripts longer than 50,000 characters trigger a message. R's console
#' limits the length of a single input line (4096 bytes), not of a pasted
#' multi-line script.
#'
#' @param expr The launch_study() call expression
#' @param output_file Optional file path to save the script. If NULL, returns script as string.
#'   Can be a filename (saves to current directory) or full path.
#' @param auto_run Logical. If TRUE, adds code to automatically run the assessment.
#'   If FALSE (default), user must uncomment the launch line.
#' @param console_ready Logical. If TRUE, writes the compact script described above.
#' @param minimal Logical. With \code{console_ready = TRUE}, loads fewer packages.
#' @return Character string containing the generated R script, invisibly if
#'   output_file is specified
#' @examples
#' \dontrun{
#' # Basic usage - returns script as string
#' config <- create_study_config(name = "My Study", model = "GRM")
#' script <- inrep_code(launch_study(config, bfi_items))
#' 
#' # Compact script (separate simple app, see Details)
#' console_script <- inrep_code(launch_study(config, bfi_items),
#'                              console_ready = TRUE)
#'
#' # Save to file
#' inrep_code(launch_study(config, bfi_items),
#'            output_file = "my_assessment.R")
#'
#' # Compact script with fewer packages
#' inrep_code(launch_study(config, bfi_items),
#'            console_ready = TRUE, minimal = TRUE)
#' }
#' @export
inrep_code <- function(expr, output_file = NULL, auto_run = FALSE, console_ready = FALSE, minimal = FALSE) {
  # Capture the user's launch_study call
  user_code <- deparse(substitute(expr))
  
  # Smart file naming if output_file is just a name without extension
  if (!is.null(output_file)) {
    if (!grepl("\\.", basename(output_file))) {
      output_file <- paste0(output_file, ".R")
    }
    if (!grepl("[/\\\\]", output_file)) {
      # Just a filename, save to current directory
      output_file <- file.path(getwd(), output_file)
    }
  }
  
  # CONSOLE-READY MODE: Generate compact, executable code
  if (console_ready) {
    compact_script <- generate_compact_script(user_code, auto_run, minimal)
    script_length <- nchar(compact_script)
    
    if (!is.null(output_file)) {
      writeLines(compact_script, output_file)
      message("Compact script saved to: ", basename(output_file))
      message("Script length: ", script_length, " characters")
      return(invisible(compact_script))
    }

    message("Compact script generated (", script_length, " characters)")
    return(compact_script)
  }

  # The file is written below, not inside generate_complete_script()
  complete_script <- generate_complete_script(user_code, auto_run, console_ready = console_ready, output_file = NULL)
  script_length <- nchar(complete_script)

  if (script_length > 50000) {
    message("Note: the generated script has ", script_length, " characters.")
  }
  
  if (!is.null(output_file)) {
    # Create directory if it doesn't exist
    output_dir <- dirname(output_file)
    if (!dir.exists(output_dir)) {
      dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
    }
    
    # Write the script to file
    tryCatch({
      writeLines(complete_script, output_file)
      message("Script saved to: ", basename(output_file))
      message("Script size: ", nchar(complete_script), " characters")
      message("Auto-run enabled: ", auto_run)
    }, error = function(e) {
      warning("Failed to write file: ", e$message)
      return(complete_script)
    })
    
    return(invisible(complete_script))
  }
  
  return(complete_script)
}

# Script lines that load the packages that are installed
optional_libraries_code <- function(packages) {
  c(
    paste0("for (pkg in c(", paste0('"', packages, '"', collapse = ", "), ")) {"),
    "  if (requireNamespace(pkg, quietly = TRUE)) library(pkg, character.only = TRUE)",
    "}"
  )
}

# Generate compact script for console deployment
generate_compact_script <- function(user_code, auto_run, minimal) {
  
  # Minimal essential libraries
  libs <- if (minimal) {
    c("library(shiny)", optional_libraries_code(c("TAM", "magrittr")))
  } else {
    c("library(shiny)", optional_libraries_code(c("shinyjs", "shinyWidgets", "DT", "magrittr", "TAM", "jsonlite", "ggplot2")))
  }
  
  # Compact utility functions
  utils <- "
`%||%`<-function(x,y)if(is.null(x))y else x
logger<-function(m,l='INFO'){try(message(sprintf('[%s] %s: %s',Sys.time(),l,m)), silent=TRUE)}
"
  
  essential_code <- '
# Simple fixed-order questionnaire app (no adaptive selection, no ability
# estimation, no data saving). Not the same as inrep::launch_study().

launch_study_compact<-function(config,item_bank,webdav_url=NULL,password=NULL,save_format="json",study_key=NULL,...){
  if(is.null(item_bank)||nrow(item_bank)==0)stop("Item bank required")

  if(!"Question"%in%names(item_bank))stop("Item bank must have Question column")

  if(config$model=="GRM"&&!"ResponseCategories"%in%names(item_bank)){
    item_bank$ResponseCategories<-rep("1,2,3,4,5",nrow(item_bank))
  }

  # Simple UI
  ui<-fluidPage(
    tags$head(tags$style("body{font-family:Arial;margin:20px;}")),
    div(style="max-width:800px;margin:auto;",
        h2(config$name),
        uiOutput("main_ui")
    )
  )
  
  # Simple server
  server<-function(input,output,session){
    values<-reactiveValues(stage="demo",current_item=1,responses=c(),demo_data=list())
    
    output$main_ui<-renderUI({
      if(values$stage=="demo"){
        div(
          h3("Demographics"),
          lapply(config$demographics,function(d){
            textInput(paste0("demo_",d),d)
          }),
          actionButton("start_test","Start Assessment")
        )
      }else if(values$stage=="assessment"){
        if(values$current_item<=min(config$max_items,nrow(item_bank))){
          item<-item_bank[values$current_item,]
          
          # Ensure choices are always defined with fallback
          choices <- if("ResponseCategories"%in%names(item) && !is.na(item$ResponseCategories) && item$ResponseCategories != ""){
            cats<-as.numeric(strsplit(item$ResponseCategories,",")[[1]])
            if(length(cats) > 0 && !any(is.na(cats))) {
              setNames(cats,paste("Option",cats))
            } else {
              c("Strongly Disagree"=1,"Disagree"=2,"Neutral"=3,"Agree"=4,"Strongly Agree"=5)
            }
          } else {
            c("Strongly Disagree"=1,"Disagree"=2,"Neutral"=3,"Agree"=4,"Strongly Agree"=5)
          }
          
          # Ensure choices is not empty
          if(length(choices) == 0) {
            choices <- c("Strongly Disagree"=1,"Disagree"=2,"Neutral"=3,"Agree"=4,"Strongly Agree"=5)
          }
          
          div(
            h4(sprintf("Question %d of %d", values$current_item, min(config$max_items, nrow(item_bank)))),
            p(item$Question),
            radioButtons("response","Your answer:",choices),
            actionButton("next_item","Next")
          )
        }else{
          div(
            h3("Assessment Complete"),
            p("Thank you for participating!"),
            if(length(values$responses)>0)p(paste("Average response:",round(mean(values$responses),2))),
            actionButton("restart","Restart")
          )
        }
      }
    })
    
    observeEvent(input$start_test,{
      for(d in config$demographics){
        values$demo_data[[d]]<-input[[paste0("demo_",d)]]
      }
      values$stage<-"assessment"
    })
    
    observeEvent(input$next_item,{
      if(!is.null(input$response)){
        values$responses<-c(values$responses,as.numeric(input$response))
        values$current_item<-values$current_item+1
      }
    })
    
    observeEvent(input$restart,{
      values$stage<-"demo"
      values$current_item<-1
      values$responses<-c()
      values$demo_data<-list()
    })
  }
  
  message("Starting assessment at http://localhost:3838")
  shinyApp(ui,server)
}

# Note: Built-in datasets (bfi_items, cognitive_items, math_items) should be loaded with data() function
'
  
  # Execution code
  exec_code <- paste(
    if (auto_run) "# Auto-launch:" else "# To launch, run:",
    paste(user_code, collapse = "\n# ")
  )
  
  # Combine all parts
  final_script <- paste(
    "# Compact questionnaire script generated by inrep::inrep_code()",
    paste(libs, collapse = "\n"),
    utils,
    essential_code,
    exec_code,
    sep = "\n"
  )
  
  return(final_script)
}

# Generate complete script for file deployment  
generate_complete_script <- function(user_code, auto_run, console_ready = FALSE, output_file = NULL) {
  
  # Essential libraries - ordered by dependency
  libraries <- c(
    "library(shiny)",
    "library(inrep)",
    optional_libraries_code(c("shinyjs", "shinyWidgets", "DT", "magrittr", "TAM", "jsonlite", "ggplot2", "uuid", "logr")),
    "# Optional but recommended:",
    "# library(pdftools)",
    "# library(knitr)", 
    "# library(kableExtra)",
    "# library(tinytex)"
  )
  
  # Extract all essential functions from inrep namespace
  essential_functions <- c(
    # Core configuration and validation
    "create_study_config",
    "validate_model",
    "validate_item_bank",
    "validate_session",
    "validate_demographic_config",
    "validate_theme",
    
    # Assessment engine
    "launch_study",
    "estimate_ability", 
    "select_next_item",
    "item_parameters",
    "item_information",
    "fill_thresholds",
    "own_thresholds",
    "threshold_columns",
    "response_category_count",
    "grid_weights",
    "graded_responses",
    "coded_from_zero",
    "parameter_notes",
    "adaptive_setting_notes",
    
    # UI components
    "generate_theme_css",
    "get_theme_config",
    "create_response_ui",
    "create_demographics_ui",
    "inrep_ui",
    
    # Session management  
    "init_reactive_values",
    "save_session_to_cloud",
    "webdav_upload",
    ".webdav_body",
    ".webdav_content_type",
    ".webdav_targets",
    ".webdav_parse_share",
    ".webdav_user_kind",
    ".webdav_reason",
    ".webdav_status_hint",
    "resume_session",
    
    # Utilities
    "generate_uuid",
    "initialize_logging",
    "log_open",

    # Optional hooks used by launch_study (safe no-ops unless enabled)
    "update_page_start_time",
    "log_page_time",
    "log_action",
    "initialize_session_dataset",
    "get_session_dataset",
    "update_session_dataset",
    
    # Study flow helpers
    "create_default_introduction_content",
    "create_default_briefing_content", 
    "create_default_consent_content",
    "create_default_gdpr_content",
    "create_default_debriefing_content",
    "create_default_demographic_configs",
    "create_custom_demographic_ui",
    
    # Validation and response mapping
    "validate_response_mapping",
    
    # Reporting
    "create_response_report"
  )
  
  # Extract function definitions
  essential_functions <- Filter(function(fn_name) {
    exists(fn_name, envir = asNamespace("inrep"), mode = "function", inherits = FALSE)
  }, essential_functions)
  function_code <- vapply(essential_functions, function(fn_name) {
    fn_obj <- get(fn_name, envir = asNamespace("inrep"))
    paste0(fn_name, " <- ", paste(deparse(fn_obj), collapse = "\n"))
  }, character(1), USE.NAMES = FALSE)

  # The copies call each other, and the installed package for the rest
  function_code <- c(function_code, paste0(
    "# These copies call each other; all other functions come from inrep\n",
    "inrep_copies <- new.env(parent = asNamespace(\"inrep\"))\n",
    "for (fn_name in c(", paste0('"', essential_functions, '"', collapse = ",\n  "), ")) {\n",
    "  fn_copy <- get(fn_name)\n",
    "  environment(fn_copy) <- inrep_copies\n",
    "  assign(fn_name, fn_copy, envir = inrep_copies)\n",
    "  assign(fn_name, fn_copy)\n",
    "}"
  ))
  
  # Extract built-in datasets that might be referenced
  data_extraction <- "
# ============================================================================
# BUILT-IN DATASETS
# ============================================================================

# Note: Built-in datasets should be loaded with data() function
# data(bfi_items)  # Load Big Five Inventory items
# data(cognitive_items)  # Load cognitive assessment items
# data(math_items)  # Load mathematics assessment items

# Note: Built-in datasets should be loaded with data() function

# Note: Built-in datasets should be loaded with data() function
"

  # Theme CSS extraction - get all built-in themes
  theme_css_code <- "
# ============================================================================  
# THEME SYSTEM
# ============================================================================

# Built-in theme CSS content
theme_css_library <- list(
  light = '
:root {
  --primary-color: #007bff;
  --secondary-color: #6c757d;
  --background-color: #ffffff;
  --text-color: #212529;
  --border-radius: 6px;
  --font-family: \"Inter\", -apple-system, BlinkMacSystemFont, \"Segoe UI\", sans-serif;
  --error-color: #dc3545;
  --success-color: #28a745;
  --progress-bg-color: #e9ecef;
}
body { background: var(--background-color); color: var(--text-color); }
',
  
  midnight = '
:root {
  --primary-color: #6366f1;
  --secondary-color: #4f46e5;
  --background-color: #1e1b4b;
  --text-color: #e2e8f0;
  --border-radius: 8px;
  --font-family: \"Inter\", sans-serif;
  --error-color: #ef4444;
  --success-color: #10b981;
  --progress-bg-color: #374151;
}
body { background: var(--background-color); color: var(--text-color); }
',
  
  sunset = '
:root {
  --primary-color: #ff6f61;
  --secondary-color: #ff8a80;
  --background-color: #fff3e0;
  --text-color: #5d4037;
  --border-radius: 12px;
  --font-family: \"Inter\", sans-serif;
  --error-color: #d32f2f;
  --success-color: #388e3c;
  --progress-bg-color: #ffcc02;
}
body { background: var(--background-color); color: var(--text-color); }
',
  
  hildesheim = '
:root {
  --primary-color: #e8041c;
  --secondary-color: #c62828;
  --background-color: #ffffff;
  --text-color: #212121;
  --border-radius: 4px;
  --font-family: \"Roboto\", sans-serif;
  --error-color: #d32f2f;
  --success-color: #388e3c;
  --progress-bg-color: #f5f5f5;
}
body { background: var(--background-color); color: var(--text-color); }
'
)

# Simplified theme system functions for standalone operation
get_theme_css_standalone <- function(theme = \"light\", custom_css = NULL) {
  theme <- tolower(theme)
  css_content <- theme_css_library[[theme]] %||% theme_css_library[[\"light\"]]
  if (!is.null(custom_css)) {
    css_content <- paste0(css_content, \"\\n\", custom_css)
  }
  return(css_content)
}

get_builtin_themes_standalone <- function() {
  names(theme_css_library)
}
"

  # Utility operators and helpers
  utility_code <- "
# ============================================================================
# UTILITY FUNCTIONS AND OPERATORS
# ============================================================================

# Null coalescing operator
`%||%` <- function(x, y) if (is.null(x)) y else x

# Simple logging function for standalone operation
logger <- function(message, level = 'INFO') {
  timestamp <- format(Sys.time(), '%Y-%m-%d %H:%M:%S')
  message(sprintf('[%s] %s: %s', timestamp, level, message))
}

# Simplified UUID generation
generate_uuid_standalone <- function() {
    # Fallback UUID generation
    paste0(sample(c(letters, 0:9), 32, replace = TRUE), collapse = '')
}
"

  # Extract any variables referenced in the user code
  variable_extraction <- "
# ============================================================================
# VARIABLE EXTRACTION AND SETUP
# ============================================================================

# Note: Make sure to define any variables referenced in your launch_study() call
# Examples:
# config <- create_study_config(...)
# webdav_url <- 'https://your-cloud-storage.com/path'
# password <- 'your-password'
# study_key <- 'STUDY_2025_001'

# If using data() calls, uncomment and modify as needed:
# data(bfi_items)
# data(cognitive_items) 
# data(math_items)
"

  # Error handling wrapper
  error_handling <- "
# ============================================================================
# ERROR HANDLING AND DIAGNOSTICS
# ============================================================================

# Check for required packages
required_packages <- c('shiny', 'TAM', 'magrittr', 'jsonlite', 'DT', 'ggplot2')
missing_packages <- required_packages[!sapply(required_packages, requireNamespace, quietly = TRUE)]

if (length(missing_packages) > 0) {
  message('Warning: Missing required packages: ', paste(missing_packages, collapse = ', '))
  message('Install with: install.packages(c(', paste(paste0('\"', missing_packages, '\"'), collapse = ', '), '))')
}

# Runtime diagnostics
message('')
message('=== Package check ===')
message('R Version: ', R.version.string)
message('Platform: ', R.version$platform)
message('Required packages status:')
for (pkg in required_packages) {
  status <- if (requireNamespace(pkg, quietly = TRUE)) 'OK' else 'MISSING'
  message(' -', pkg, ': ', status)
}
message('==========================================')
message('')
"

  # Smart execution section based on parameters
  execution_section <- if (auto_run) {
    paste(
      "# ============================================================================",
      "# AUTOMATIC EXECUTION",
      "# ============================================================================",
      "",
      "message('')",
      "message('Starting the study...')",
      "message('')",
      "",
      "# Auto-launch the assessment:",
      paste(user_code, collapse = "\n"),
      "",
      sep = "\n"
    )
  } else {
    paste(
      "# ============================================================================",
      "# MANUAL EXECUTION",
      "# ============================================================================",
      "",
      "message('')",
      "message('Script loaded. To start the study, uncomment and run the call below.')",
      "message('')",
      "",
      "# Uncomment to launch the study:",
      paste(paste("#", user_code), collapse = "\n"),
      "",
      sep = "\n"
    )
  }
  
  # Console-ready formatting
  console_formatting <- if (console_ready) {
    paste(
      "",
      "# ============================================================================",
      "# CONSOLE DEPLOYMENT INSTRUCTIONS",
      "# ============================================================================",
      "#",
      "# COPY-PASTE DEPLOYMENT:",
      "# 1. Select and copy this entire script",
      "# 2. Paste directly into your R console",
      "# 3. Press Enter to execute",
      "# 4. Your assessment will be ready to launch!",
      "#",
      "# QUICK LAUNCH:",
      "# After pasting this script, run:",
      paste(paste("# ", user_code), collapse = "\n"),
      "#",
      "# ============================================================================",
      "",
      sep = "\n"
    )
  } else {
    ""
  }
  # Compose the script
  complete_script <- paste(
    "# ============================================================================",
    "# INREP ASSESSMENT SCRIPT",
    "# ============================================================================",
    "#",
    "# Generated by inrep_code(). It contains copies of some inrep functions and",
    "# takes all others from the installed inrep package.",
    "#",
    paste("# Generated on:", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
    paste("# Original call:", paste(user_code, collapse = " ")),
    paste("# Auto-run enabled:", auto_run),
    paste("# Console-ready:", console_ready),
    "#",
    "# ============================================================================",
    console_formatting,
    "",
    "# ============================================================================",
    "# REQUIRED LIBRARIES",
    "# ============================================================================",
    paste(libraries, collapse = "\n"),
    "",
    error_handling,
    "",
    utility_code,
    "",
    theme_css_code,
    "",
    data_extraction,
    "",
    variable_extraction,
    "",
    "# ============================================================================",
    "# CORE INREP FUNCTIONS",
    "# ============================================================================",
    "",
    paste(function_code, collapse = "\n\n"),
    "",
    "# ============================================================================",
    "# USER APPLICATION CODE",
    "# ============================================================================",
    "",
    "# Original launch_study call (run below only when auto_run = TRUE):",
    paste(paste("#", user_code), collapse = "\n"),
    "",
    execution_section,
    "",
    "# ============================================================================",
    "# END OF SCRIPT",
    "# ============================================================================",
    sep = "\n"
  )
  
  # Add helpful usage comments
  usage_info <- paste(
    "",
    "# ============================================================================",
    "# USAGE INSTRUCTIONS",
    "# ============================================================================",
    "#",
    if (auto_run) {
      "# AUTO-RUN MODE: This script will automatically launch your assessment!"
    } else {
      "# MANUAL MODE: Uncomment the launch_study() call to start your assessment"
    },
    "#",
    "# DEPLOYMENT OPTIONS:",
    "# 1. Save this script to a file (e.g., 'my_assessment.R')",
    "# 2. Install required packages if missing", 
    "# 3. Define any missing variables (config, data, etc.)",
    if (auto_run) {
      "# 4. Run the script - it will auto-launch!"
    } else {
      "# 4. Uncomment and run the launch_study() call"
    },
    "# 5. Access the assessment at the displayed URL",
    "#",
    if (console_ready) {
      paste(
        "# The script can be pasted into the R console or run with source().",
        "#",
        sep = "\n"
      )
    } else {
      ""
    },
    "# For cloud storage, make sure webdav_url and password are defined",
    "# For custom data, make sure your item_bank data.frame is defined",
    "#",
    "# ============================================================================",
    sep = "\n"
  )
  
  final_script <- paste(complete_script, usage_info, sep = "\n")
  
  # Smart file handling
  if (!is.null(output_file)) {
    # Create directory if it doesn't exist
    output_dir <- dirname(output_file)
    if (!dir.exists(output_dir)) {
      dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
    }
    
    # Write the script to file
    tryCatch({
      writeLines(final_script, output_file)
      message("Script saved to: ", output_file)
      message("Script size: ", nchar(final_script), " characters")
      message("Auto-run enabled: ", auto_run)
      message("Console-ready: ", console_ready)
      
      if (auto_run) {
        message("")
        message("READY TO USE: Just run the saved script file!")
        message("   source('", basename(output_file), "')")
      } else {
        message("")
        message("READY TO USE: Uncomment the launch_study() call in the saved file")
      }
      
      if (console_ready) {
        message("")
        message("CONSOLE DEPLOYMENT: Open the file and copy-paste the contents")
      }
      
    }, error = function(e) {
      warning("Failed to write file: ", e$message)
      message("File write failed, returning script as string instead")
      return(final_script)
    })
    
    # Return script invisibly when file is written
    return(invisible(final_script))
  }
  
  message("Script generated (", nchar(final_script), " characters). ",
          "Save with: writeLines(result, 'filename.R')")
  return(final_script)
}
