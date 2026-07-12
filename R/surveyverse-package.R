#' @keywords internal
"_PACKAGE"

## usethis namespace: start
#' @importFrom stats setNames
## usethis namespace: end

# Suppress R CMD check note
# Namespace in Imports field not imported from: PKG
#   All declared Imports should be used.
ignore_unused_imports <- function() {
  survey::svydesign
  srvyr::as_survey
  svrep::as_bootstrap_design
  svylme::svy2lme
  svyVGAM::svy_vglm
}

## mockable bindings: start
## mockable bindings: end
NULL
