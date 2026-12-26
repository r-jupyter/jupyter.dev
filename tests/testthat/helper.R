example_facts <- function(...) {
  dependency <- function(package, spec, requirement = package, ...) {
    utils::modifyList(
      list(
        package = package,
        spec = spec,
        requirement = requirement,
        on_conda_forge = TRUE,
        in_browser = TRUE,
        on_cran = TRUE
      ),
      list(...)
    )
  }
  facts <- list(
    package = "jupyter.example",
    repo = "r-jupyter/jupyter.example",
    version = "0.1.0",
    first = TRUE,
    noarch = TRUE,
    r_version = "4.6",
    on_conda_forge = FALSE,
    on_cran = FALSE,
    dependencies = list(
      dependency("cli", "r-cli"),
      dependency(
        "hera",
        "r-hera >=1.0.0",
        "hera >= 1.0.0",
        on_cran = FALSE
      )
    ),
    remotes = "r-jupyter/hera",
    extension = "jupyterlab-r-example",
    has_news = FALSE,
    has_site = FALSE,
    has_articles = FALSE,
    has_cran_comments = FALSE,
    has_copyright_holder = TRUE,
    bullets = character()
  )
  changes <- list(...)
  facts[names(changes)] <- changes
  facts
}

# The source of a package that nothing knows yet.
local_package <- function(..., .env = parent.frame()) {
  path <- withr::local_tempdir(.local_envir = .env)
  fields <- c(
    Package = "jupyter.example",
    Version = "0.0.0.9000",
    `Authors@R` = "person('A', 'B', email = 'a@b.org', role = c('aut', 'cre', 'cph'))",
    URL = "https://paon.science/jupyter.example/, https://github.com/r-jupyter/jupyter.example",
    Depends = "R (>= 4.6.0)",
    Imports = "cli, hera (>= 1.0.0), utils, V8",
    Remotes = "r-jupyter/hera",
    `Config/jupyter/extension` = "jupyterlab-r-example",
    ...
  )
  fields <- fields[!duplicated(names(fields), fromLast = TRUE)]
  write.dcf(
    t(fields),
    file.path(path, "DESCRIPTION"),
    keep.white = names(fields)
  )
  path
}

# Replaces the lookups: no test uses the network.
local_lookups <- function(..., .env = parent.frame()) {
  conda <- list(
    `r-cli` = list(version = "3.6.6", noarch = FALSE),
    `r-hera` = list(version = "1.0.0", noarch = TRUE),
    `r-v8` = list(version = "8.0.1", noarch = FALSE)
  )
  mocks <- list(
    conda_forge_package = function(name) conda[[name]],
    emscripten_packages = function() c("r-cli", "xeus-r"),
    # An older hera than the package needs.
    cran_packages = function() c(cli = "3.6.6", hera = "0.1.1", V8 = "8.0.1"),
    has_github_release = function(repo) FALSE,
    find_issue = function(repo, title) NULL,
    create_issue = function(...) stop("No issue should be created.")
  )
  local_mocked_bindings(
    !!!utils::modifyList(mocks, list(...)),
    .env = .env
  )
}
