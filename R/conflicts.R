#' Conflicts between the surveyverse and other packages
#'
#' Lists all conflicts between surveyverse packages and other packages that
#' you have loaded. Conflicts are only reported for functions; identical
#' implementations in different packages are silently ignored.
#'
#' Use the \href{https://conflicted.r-lib.org/}{conflicted} package to turn
#' all conflicts into errors.
#'
#' @param only Optionally restrict to conflicts with a specific character
#'   vector of package names.
#' @return An object of class `surveyverse_conflicts`, listing specific conflicts
#' between surveyverse packages and other packages.
#' @export
#' @examples
#' surveyverse_conflicts()
surveyverse_conflicts <- function(only = NULL) {
  envs <- grep("^package:", search(), value = TRUE)
  envs <- setNames(envs, envs)

  if (!is.null(only)) {
    only <- union(only, core)
    envs <- envs[names(envs) %in% paste0("package:", only)]
  }

  objs <- invert(lapply(envs, ls_env))

  conflicts <- Filter(function(x) length(x) > 1, objs)

  tidy_names <- paste0("package:", surveyverse_packages())
  conflicts <- Filter(function(pkg) any(pkg %in% tidy_names), conflicts)

  conflict_funs <- Map(confirm_conflict, conflicts, names(conflicts))
  conflict_funs <- Filter(Negate(is.null), conflict_funs)

  class(conflict_funs) <- "surveyverse_conflicts"
  conflict_funs
}

#' @export
print.surveyverse_conflicts <- function(x, ...) {
  cli::cat_line(surveyverse_conflict_message(x))
  invisible(x)
}

surveyverse_conflict_message <- function(x) {
  if (length(x) == 0) {
    return(NULL)
  }

  header <- cli::rule(
    left = cli::style_bold("Conflicts"),
    right = "surveyverse_conflicts()"
  )

  pkgs <- lapply(x, function(pkg) gsub("^package:", "", pkg))
  winner <- vapply(pkgs, `[[`, character(1), 1)
  others <- lapply(pkgs, `[`, -1)

  other_calls <- mapply(
    function(pkg, fn) {
      paste0(cli::col_blue(pkg), "::", fn, "()", collapse = ", ")
    },
    others,
    names(others),
    SIMPLIFY = TRUE
  )

  funs <- format(paste0(
    cli::col_blue(winner),
    "::",
    cli::col_green(paste0(names(x), "()"))
  ))

  bullets <- paste0(
    cli::col_red(cli::symbol$cross), " ",
    funs, " masks ", other_calls,
    collapse = "\n"
  )

  conflicted_tip <- paste0(
    cli::col_cyan(cli::symbol$info), " ",
    "Use the conflicted package to force all conflicts to become errors"
  )

  paste0(header, "\n", bullets, "\n", conflicted_tip)
}

confirm_conflict <- function(packages, name) {
  # Only report conflicts for functions, not data objects
  objs <- setNames(
    lapply(packages, function(pkg) get(name, pos = pkg)),
    packages
  )
  objs <- Filter(is.function, objs)

  if (length(objs) <= 1) {
    return(NULL)
  }

  # Silently ignore conflicts where all implementations are identical
  objs <- objs[!duplicated(objs)]
  if (length(objs) <= 1) {
    return(NULL)
  }

  names(objs)
}

ls_env <- function(env) {
  ls(pos = env)
}
