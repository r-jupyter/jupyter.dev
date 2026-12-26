# What the checklist of a release depends on, from the source of the package
# and from what is where.
release_facts <- function(
  path = ".",
  version = NULL,
  extension = NULL,
  call = rlang::caller_env()
) {
  if (!file.exists(file.path(path, "DESCRIPTION"))) {
    cli::cli_abort(
      "{.path {path}} is not the source of a package: it has no
       {.file DESCRIPTION}.",
      call = call
    )
  }
  desc <- desc::desc(file = file.path(path, "DESCRIPTION"))
  package <- desc$get_field("Package")
  repo <- github_repo(desc)
  if (is.null(repo)) {
    cli::cli_abort(
      "Can't find the GitHub repository of {.pkg {package}}: add it to
       {.field URL} or {.field BugReports} in {.file DESCRIPTION}.",
      call = call
    )
  }

  conda <- conda_forge_package(conda_name(package))
  cran <- cran_packages()
  first <- !has_github_release(repo)
  noarch <- !dir.exists(file.path(path, "src"))
  has <- function(...) file.exists(file.path(path, ...))

  list(
    package = package,
    repo = repo,
    version = version %||% next_version(desc$get_field("Version")),
    first = first,
    noarch = noarch,
    r_version = r_version(desc),
    on_conda_forge = !is.null(conda),
    on_cran = package %in% names(cran),
    dependencies = release_dependencies(desc, cran),
    remotes = desc$get_remotes(),
    extension = release_extension(desc, extension, first, call = call),
    has_news = has("NEWS.md"),
    has_site = any(has(c("_pkgdown.yml", "pkgdown/_pkgdown.yml"))),
    has_articles = length(list.files(
      file.path(path, "vignettes"),
      pattern = "[.](Rmd|qmd)$",
      recursive = TRUE
    )) >
      0,
    has_cran_comments = has("cran-comments.md"),
    has_copyright_holder = length(desc$get_author("cph")) > 0,
    bullets = release_bullets(package)
  )
}

# The version to release: 0.1.0 for a package that never had one, and the next
# minor version after that. A version without a development part is the one
# being released.
next_version <- function(version) {
  parts <- unlist(package_version(version))
  if (length(parts) < 4L) {
    return(version)
  }
  paste(parts[[1]], parts[[2]] + 1L, 0L, sep = ".")
}

# "owner/name", from the addresses in DESCRIPTION.
github_repo <- function(desc) {
  urls <- c(desc$get_urls(), desc$get_field("BugReports", default = ""))
  pattern <- "^https://github[.]com/([^/]+/[^/#]+?)(/.*|[.]git)?$"
  urls <- grep(pattern, urls, value = TRUE, perl = TRUE)
  if (length(urls)) sub(pattern, "\\1", urls[[1]], perl = TRUE)
}

r_version <- function(desc) {
  deps <- desc$get_deps()
  version <- deps$version[deps$package == "R"]
  if (length(version) && version[[1]] != "*") {
    sub("[.]0$", "", sub("^>= *", "", version[[1]]))
  }
}

conda_name <- function(package) {
  paste0("r-", tolower(package))
}

# The packages that the package can't do without, but for those of R itself,
# and where they are.
release_dependencies <- function(desc, cran) {
  deps <- desc$get_deps()
  base <- c("R", tools::standard_package_names()$base)
  deps <- deps[
    deps$type %in%
      c("Depends", "Imports", "LinkingTo") &
      !deps$package %in% base,
  ]
  deps <- deps[!duplicated(deps$package), ]
  if (!nrow(deps)) {
    return(list())
  }

  emscripten <- emscripten_packages()
  Map(
    function(package, version) {
      name <- conda_name(package)
      conda <- conda_forge_package(name)
      minimum <- if (version != "*") sub("^>= *", "", version)
      recent <- function(version) {
        is.null(minimum) || package_version(version) >= minimum
      }
      on_conda_forge <- !is.null(conda) && recent(conda$version)
      list(
        package = package,
        spec = paste0(name, if (!is.null(minimum)) paste0(" >=", minimum)),
        requirement = paste0(
          package,
          if (!is.null(minimum)) paste0(" >= ", minimum)
        ),
        on_conda_forge = on_conda_forge,
        # JupyterLite takes noarch packages from conda-forge.
        in_browser = name %in%
          emscripten ||
          (on_conda_forge && conda$noarch),
        on_cran = package %in% names(cran) && recent(cran[[package]])
      )
    },
    deps$package,
    deps$version,
    USE.NAMES = FALSE
  )
}

# The JupyterLab extension to release with the package. By default, the one
# that the package declares, the first time, unless the package does without.
release_extension <- function(
  desc,
  extension,
  first,
  call = rlang::caller_env()
) {
  if (isFALSE(extension)) {
    return(NULL)
  }
  field <- function(name) {
    desc$get_field(paste0("Config/jupyter/", name), default = NULL)
  }
  if (is.null(extension)) {
    optional <- identical(field("extension-required"), "false")
    return(if (first && !optional) field("extension"))
  }
  field("extension") %||%
    cli::cli_abort(
      "{.file DESCRIPTION} doesn't declare an extension, in
       {.field Config/jupyter/extension}.",
      call = call
    )
}

# What the package adds to its own checklists, as with usethis: the value of
# its function release_bullets(), when the package is loaded.
release_bullets <- function(package) {
  if (!isNamespaceLoaded(package)) {
    return(character())
  }
  bullets <- get0("release_bullets", asNamespace(package), mode = "function")
  if (is.null(bullets)) character() else bullets()
}
