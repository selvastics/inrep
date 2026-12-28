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

  # Add the extension and the current folder if they are missing
  if (!is.null(output_file)) {
    if (!grepl("\\.", basename(output_file))) {
      output_file <- paste0(output_file, ".R")
    }
    if (!grepl("[/\\\\]", output_file)) {
      output_file <- file.path(getwd(), output_file)
    }
  }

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

  complete_script <- generate_complete_script(user_code, auto_run)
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

# Script with a small separate questionnaire app (console_ready = TRUE)
generate_compact_script <- function(user_code, auto_run, minimal) {

  libs <- if (minimal) {
    c("library(shiny)", optional_libraries_code(c("TAM", "magrittr")))
  } else {
    c("library(shiny)", optional_libraries_code(c("shinyjs", "shinyWidgets", "DT", "magrittr", "TAM", "jsonlite", "ggplot2")))
  }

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

          div(
            h4(sprintf("Question %d of %d", values$current_item, min(config$max_items, nrow(item_bank)))),
            p(item$Question),
            radioButtons("response","Your answer:",choices),
            actionButton("next_item","Next")
          )
        }else{
          div(
            h3("Assessment Complete"),
            p("Thank you for participating."),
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

  exec_code <- paste(
    if (auto_run) "# Auto-launch:" else "# To launch, run:",
    paste(user_code, collapse = "\n# ")
  )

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

# Generate the complete script
generate_complete_script <- function(user_code, auto_run) {

  libraries <- c(
    "library(shiny)",
    "library(inrep)",
    optional_libraries_code(c("shinyjs", "shinyWidgets", "DT", "magrittr", "TAM", "jsonlite", "ggplot2"))
  )

  # Functions that are copied into the script
  essential_functions <- c(
    "create_study_config",
    "validate_model",
    "validate_item_bank",
    "validate_theme",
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
    "generate_uuid",
    "initialize_session_dataset",
    "get_session_dataset",
    "update_session_dataset",
    "create_default_demographic_configs",
    "validate_response_mapping",
    "create_response_report"
  )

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

  variable_notes <- "# Define here every object that the launch_study() call below uses, for example
# config <- create_study_config(...)
# Item banks that come with inrep are loaded with data(bfi_items),
# data(cognitive_items) or data(math_items)."

  call_section <- if (auto_run) {
    user_code
  } else {
    c("# To start the study, uncomment and run:", paste("#", user_code))
  }

  final_script <- paste(c(
    "# Generated by inrep::inrep_code(). The script contains copies of some inrep",
    "# functions and takes all others from the installed inrep package.",
    paste("# Generated on:", format(Sys.time(), "%Y-%m-%d %H:%M:%S")),
    "",
    "# Packages ----",
    "",
    libraries,
    "",
    "`%||%` <- function(x, y) if (is.null(x)) y else x",
    "",
    "# Study objects ----",
    "",
    variable_notes,
    "",
    "# Copied inrep functions ----",
    "",
    paste(function_code, collapse = "\n\n"),
    "",
    "# Study ----",
    "",
    call_section
  ), collapse = "\n")

  message("Script generated (", nchar(final_script), " characters). ",
          "Save with: writeLines(result, 'filename.R')")
  final_script
}
