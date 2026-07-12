inform_startup <- function(msg, ...) {
  if (is.null(msg)) {
    return()
  }
  if (isTRUE(getOption("surveyverse.quiet"))) {
    return()
  }

  rlang::inform(msg, ..., class = "packageStartupMessage")
}

#' List all packages in the surveyverse
#'
#' @param include_self Include surveyverse in the list?
#' @param core_only Whether to include only the core packages
#' @export
#' @return A character vector of package names
#' @examples
#' surveyverse_packages()
surveyverse_packages <- function(include_self = TRUE, core_only = TRUE) {
  raw <- utils::packageDescription("surveyverse")$Imports
  imports <- strsplit(raw, ",")[[1]]
  parsed <- gsub("^\\s+|\\s+$", "", imports)
  names <- vapply(strsplit(parsed, "\\s+"), "[[", 1, FUN.VALUE = character(1))
  names <- setdiff(names, c("cli", "rlang", "stats"))
  if (core_only) {
    names <- core
  }
  if (include_self) {
    names <- c(names, "surveyverse")
  }

  names
}

invert <- function(x) {
  if (length(x) == 0) {
    return()
  }
  stacked <- utils::stack(x)
  tapply(as.character(stacked$ind), stacked$values, list)
}