# What is where. The only functions that use the network.

emscripten_channel <- "https://prefix.dev/emscripten-forge/6x"

# The latest version of a conda-forge package, and whether it is noarch, or
# NULL when it isn't there.
conda_forge_package <- function(name) {
  url <- paste0("https://api.anaconda.org/package/conda-forge/", name)
  info <- read_json(url)
  if (is.null(info)) {
    return(NULL)
  }
  subdirs <- vapply(
    info$files,
    function(file) file$attrs$subdir %||% "",
    character(1)
  )
  list(version = info$latest_version, noarch = "noarch" %in% subdirs)
}

# The names of the packages compiled for the browser.
emscripten_packages <- function() {
  names <- lapply(c("noarch", "emscripten-wasm32"), function(subdir) {
    index <- read_json(paste0(
      emscripten_channel,
      "/",
      subdir,
      "/repodata.json"
    ))
    packages <- c(index$packages, index$packages.conda)
    vapply(packages, function(package) package$name, character(1))
  })
  unique(unlist(names, use.names = FALSE))
}

# The versions on CRAN, named by package.
cran_packages <- function() {
  utils::available.packages(repos = "https://cloud.r-project.org")[, "Version"]
}

# Whether the repository, "owner/name", has a release.
has_github_release <- function(repo) {
  length(gh::gh("GET /repos/{repo}/releases", repo = I(repo), .limit = 1)) > 0
}

# The address of the open issue with this title, or NULL.
find_issue <- function(repo, title) {
  issues <- gh::gh(
    "GET /repos/{repo}/issues",
    repo = I(repo),
    state = "open",
    .limit = Inf
  )
  for (issue in issues) {
    if (identical(issue$title, title)) {
      return(issue$html_url)
    }
  }
  NULL
}

create_issue <- function(repo, title, body) {
  issue <- gh::gh(
    "POST /repos/{repo}/issues",
    repo = I(repo),
    title = title,
    body = body
  )
  issue$html_url
}

# JSON from the web, or NULL when the page doesn't exist. Anything else that
# goes wrong is an error, so that a checklist never says that a package is
# missing when we could not look.
read_json <- function(url, call = rlang::caller_env()) {
  response <- curl::curl_fetch_memory(url)
  if (response$status_code == 404L) {
    return(NULL)
  }
  if (response$status_code != 200L) {
    cli::cli_abort(
      "Can't read {.url {url}}: HTTP status {response$status_code}.",
      call = call
    )
  }
  jsonlite::fromJSON(rawToChar(response$content), simplifyVector = FALSE)
}
