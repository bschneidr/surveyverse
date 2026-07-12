.onAttach <- function(...) {
  if (is_loading_for_tests()) {
    return(invisible())
  }

  attached <- surveyverse_attach()
  inform_startup(surveyverse_attach_message(attached))

  if (is_attached("conflicted")) {
    return(invisible())
  }

  conflicts <- surveyverse_conflicts()
  inform_startup(surveyverse_conflict_message(conflicts))

  inform_startup(surveyverse_citation_message())
}

is_attached <- function(x) {
  paste0("package:", x) %in% search()
}

is_loading_for_tests <- function() {
  !interactive() && identical(Sys.getenv("DEVTOOLS_LOAD"), "surveyverse")
}