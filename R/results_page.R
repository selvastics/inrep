# Parts of the built-in study: progress indicator, plots, table and PDF source
# of the results page. Called by launch_study().

progress_indicator <- function(percent, style, color) {
  if (identical(style, "none")) return(NULL)
  if (!identical(style, "circle")) {
    return(shiny::div(
      class = "progress-bar-container",
      style = "background: #e5e7eb;",
      shiny::div(class = "progress-bar-fill", style = sprintf("width: %d%%; background: %s;", percent, color))
    ))
  }

  # Arc from the top of a circle with radius 50 around (60, 60)
  angle <- max(0, min(percent, 100)) / 100 * 2 * pi
  arc <- if (angle == 0) {
    "M 60 10"
  } else {
    sprintf("M 60 10 A 50 50 0 %d 1 %f %f", as.integer(percent > 50),
      60 + 50 * sin(angle), 60 - 50 * cos(angle))
  }
  shiny::div(
    class = "progress-circle progress-circle-gradient",
    style = sprintf("--progress-color: %s;", color),
    shiny::tags$svg(
      width = "120", height = "120",
      shiny::tags$circle(cx = "60", cy = "60", r = "52", class = "tiny-full"),
      shiny::tags$circle(cx = "60", cy = "60", r = "50", class = "progress-bg"),
      shiny::tags$path(d = arc, class = "progress")
    ),
    shiny::span(sprintf("%d%%", percent))
  )
}

# Ability estimate after each item with a band of one standard error
plot_theta_history <- function(theta, se, color, labels, use_ggplot = TRUE) {
  n <- min(length(theta), length(se))
  data <- data.frame(Item = seq_len(n), Theta = theta[seq_len(n)], SE = se[seq_len(n)])
  if (use_ggplot) {
    return(
      ggplot2::ggplot(data, ggplot2::aes(x = Item, y = Theta)) +
        ggplot2::geom_line(color = color, linewidth = 1) +
        ggplot2::geom_ribbon(ggplot2::aes(ymin = Theta - SE, ymax = Theta + SE), alpha = 0.2, fill = color) +
        ggplot2::theme_minimal(base_size = 12) +
        ggplot2::labs(y = labels$proficiency, x = labels$item_number_axis, title = labels$ability_progression) +
        ggplot2::theme(
          plot.title = ggplot2::element_text(face = "bold", size = 14),
          axis.title = ggplot2::element_text(size = 12)
        )
    )
  }
  plot(data$Item, data$Theta, type = "l", col = color, lwd = 2,
    ylim = range(data$Theta - data$SE, data$Theta + data$SE),
    xlab = labels$item_number_axis, ylab = labels$proficiency, main = labels$ability_progression)
  polygon(c(data$Item, rev(data$Item)), c(data$Theta - data$SE, rev(data$Theta + data$SE)),
    col = paste0(color, "20"), border = NA)
  grid()
}

# Number of administered items per value of the column domain
plot_domains <- function(domain, labels) {
  data <- as.data.frame(table(domain))
  names(data) <- c("Domain", "Count")
  ggplot2::ggplot(data, ggplot2::aes(x = Domain, y = Count)) +
    ggplot2::geom_col(fill = "#2c3e50") +
    ggplot2::theme_minimal(base_size = 11) +
    ggplot2::labs(title = labels$domain_coverage, x = NULL, y = labels$items_axis)
}

# Difficulty of the items in the order they were given
plot_difficulty <- function(difficulty, labels) {
  data <- data.frame(Order = seq_along(difficulty), Difficulty = difficulty)
  ggplot2::ggplot(data, ggplot2::aes(x = Order, y = Difficulty)) +
    ggplot2::geom_line(color = "#2c3e50", linewidth = 1) +
    ggplot2::geom_point(color = "#2c3e50", size = 2) +
    ggplot2::theme_minimal(base_size = 11) +
    ggplot2::labs(title = labels$item_difficulty_trend, x = labels$item_number_axis, y = labels$item_difficulty)
}

# Table of the results page: items, responses and times with translated column
# names, as a DT widget
response_table <- function(config, cat_result, item_bank, labels) {
  if (isTRUE(config$participant_report$use_enhanced_report)) {
    data <- create_response_report(config, cat_result, item_bank)
  } else {
    n <- min(length(cat_result$administered), length(cat_result$responses))
    items <- cat_result$administered[seq_len(n)]
    responses <- cat_result$responses[seq_len(n)]
    data <- data.frame(Number = seq_len(n), Item = item_bank$Question[items], Response = responses)
    if (config$model != "GRM") {
      data$Response <- ifelse(responses == 1, labels$feedback_correct, labels$feedback_incorrect)
      data$Correct <- item_bank$Answer[items]
    }
    data$Time <- round(cat_result$response_times[seq_len(n)], 1)
  }
  if (is.character(data$Response)) {
    data$Response <- ifelse(data$Response == "Correct", labels$feedback_correct,
      ifelse(data$Response == "Incorrect", labels$feedback_incorrect, data$Response))
  }
  titles <- c(Number = "", Item = labels$table_item, Response = labels$table_response,
    Response_Label = labels$table_response_label, Correct = labels$table_correct,
    Score = labels$proficiency, Time = labels$table_time)
  question <- match("Item", names(data)) - 1
  table <- DT::datatable(
    data,
    rownames = FALSE,
    colnames = unname(titles[names(data)]),
    options = list(dom = "t", paging = FALSE, searching = FALSE,
      columnDefs = list(list(width = "50%", targets = question)))
  )
  DT::formatStyle(table, columns = names(data), color = "var(--text-color)", fontFamily = "var(--font-family)")
}

# LaTeX source of the report with save_format = "pdf"
latex_report <- function(name, demographics, cat_result, item_bank, adaptive, recommendations) {
  escape <- function(x) {
    x <- gsub("\\", "\\textbackslash ", as.character(x), fixed = TRUE)
    gsub("([_%&#${}])", "\\\\\\1", x)
  }
  items <- cat_result$administered
  rows <- function(...) paste(paste(..., sep = " & "), collapse = " \\\\\n")
  itemize <- function(x) {
    if (length(x) == 0) return(NULL)
    c("\\begin{itemize}", paste("\\item", x), "\\end{itemize}")
  }
  demographics <- vapply(as.list(demographics), function(v) paste(ifelse(is.na(v), "-", v), collapse = "; "), "")
  times <- cat_result$response_times[seq_along(items)]
  c(
    "\\documentclass{article}",
    "\\usepackage[utf8]{inputenc}",
    "\\usepackage[margin=0.75in]{geometry}",
    "\\usepackage{booktabs,longtable}",
    sprintf("\\title{%s}", escape(name)),
    "\\author{}",
    sprintf("\\date{%s}", format(Sys.Date(), "%d %B %Y")),
    "\\begin{document}",
    "\\maketitle",
    if (length(demographics) > 0) c(
      "\\section*{Participant}",
      "\\begin{tabular}{ll}",
      rows(escape(names(demographics)), escape(demographics)),
      "\\end{tabular}"
    ),
    "\\section*{Results}",
    itemize(c(
      if (adaptive) c(
        sprintf("Trait score: %.2f", cat_result$theta),
        sprintf("Standard error: %.3f", cat_result$se)
      ),
      sprintf("Items administered: %d", length(items))
    )),
    "\\section*{Responses}",
    "\\begin{longtable}{p{10cm}lr}",
    "\\toprule Question & Response & Time (s) \\\\ \\midrule \\endhead",
    paste(rows(escape(item_bank$Question[items]), escape(cat_result$responses), sprintf("%.1f", times)), "\\\\"),
    "\\bottomrule",
    "\\end{longtable}",
    if (length(recommendations) > 0) c("\\section*{Recommendations}", itemize(escape(recommendations))),
    "\\end{document}"
  )
}
