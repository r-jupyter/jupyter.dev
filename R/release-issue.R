#' Open the issue of a release
#'
#' @description
#' `use_jupyter_release_issue()` writes the checklist of the next release of an
#' r-jupyter package, shows it, and opens it as an issue on GitHub if you say
#' yes. In a session that isn't interactive, it only shows it.
#'
#' It is to these packages what [usethis::use_release_issue()] is to packages
#' that go to CRAN first. Ours go to GitHub, then to conda-forge, where
#' JupyterLite takes them too, and to CRAN last.
#'
#' @details
#' The checklist has what is left to do for this package. It depends on:
#'
#' - whether it was released before, on GitHub, conda-forge and CRAN;
#' - its dependencies: which are on conda-forge, in the version it needs, which
#'   work in the browser, and which are on CRAN;
#' - its source: `NEWS.md`, website, articles, copyright holder, compiled code;
#' - its JupyterLab extension, declared in `Config/jupyter/extension`.
#'
#' A package can add its own items: when it is loaded, for example with
#' `devtools::load_all()`, and has a function `release_bullets()`, the strings
#' that it returns are items of the checklist.
#'
#' @param version The version to release. By default, the next minor version,
#'   such as 0.1.0 after 0.0.0.9000, or the version in `DESCRIPTION` when it is
#'   not one of development.
#' @param extension Whether the checklist covers the package's JupyterLab
#'   extension too. By default, it does for the first release of a package,
#'   unless `DESCRIPTION` has `Config/jupyter/extension-required: false`.
#' @param path The source of the package.
#'
#' @returns The checklist, as a string of Markdown, invisibly.
#' @export
#' @examples
#' \dontrun{
#' use_jupyter_release_issue()
#' }
use_jupyter_release_issue <- function(
  version = NULL,
  extension = NULL,
  path = "."
) {
  facts <- release_facts(path, version = version, extension = extension)
  title <- paste("Release", facts$package, facts$version)
  body <- release_checklist(facts)

  cli::cli_h1(title)
  cli::cat_line(body)
  cli::cli_rule()

  existing <- find_issue(facts$repo, title)
  if (!is.null(existing)) {
    cli::cli_inform(c("!" = "This issue is open already: {.url {existing}}"))
  } else if (!rlang::is_interactive()) {
    cli::cli_inform(c("i" = "Not interactive: no issue was opened."))
  } else if (confirm(facts$repo)) {
    url <- create_issue(facts$repo, title, body)
    cli::cli_inform(c("v" = "Opened {.url {url}}"))
  }
  invisible(body)
}

confirm <- function(repo) {
  question <- paste0("Open this issue on ", repo, "?")
  identical(utils::menu(c("Yes", "No"), title = question), 1L)
}

# The checklist, from the facts alone.
release_checklist <- function(facts) {
  sections <- c(
    checklist_prepare(facts),
    checklist_github(),
    checklist_conda_forge(facts),
    if (!is.null(facts$extension)) checklist_extension(facts),
    checklist_browser(facts),
    checklist_then(facts),
    checklist_cran(facts)
  )
  paste(sections, collapse = "\n")
}

todo <- function(text, when = TRUE, done = FALSE) {
  if (when) paste0("* [", if (done) "x" else " ", "] ", text)
}

section <- function(title, ...) {
  items <- c(...)
  if (length(items)) c(title, "", items, "")
}

code <- function(x) {
  paste0("`", x, "`")
}

enumerate <- function(x) {
  cli::format_inline("{x}", keep_whitespace = TRUE)
}

pick <- function(dependencies, field, value) {
  Filter(function(dependency) dependency[[field]] == value, dependencies)
}

specs <- function(dependencies) {
  enumerate(code(vapply(dependencies, `[[`, character(1), "spec")))
}

checklist_prepare <- function(facts) {
  minor <- is_minor(facts$version)
  section(
    "Prepare for release:",
    todo("Website, on paon.science", !facts$has_site),
    todo("Article with screenshots, and demo notebook", !facts$has_articles),
    todo("`usethis::use_news_md()`", !facts$has_news),
    todo(paste0("Pull request for ", facts$version, ": version and NEWS")),
    todo("`git pull`"),
    todo(
      "[Polish NEWS](https://style.tidyverse.org/news.html#news-release)"
    ),
    todo("`urlchecker::url_check()`"),
    todo("`devtools::check(remote = TRUE, manual = TRUE)`"),
    todo("`devtools::check_win_devel()`"),
    todo(
      paste0(
        "Draft blog post",
        if (!is.null(facts$extension)) ", for the package and the extension"
      ),
      minor
    ),
    unlist(lapply(facts$bullets, todo))
  )
}

checklist_github <- function() {
  section(
    "GitHub:",
    todo(
      "`usethis::use_github_release()`, for the tag that conda-forge builds
       from: a change after it needs a new version" |>
        one_line()
    ),
    todo("`usethis::use_dev_version(push = TRUE)`")
  )
}

checklist_conda_forge <- function(facts) {
  name <- code(conda_name(facts$package))
  missing <- pick(facts$dependencies, "on_conda_forge", FALSE)
  needs <- if (length(facts$dependencies)) {
    paste0(", with ", specs(facts$dependencies))
  }
  submit <- paste0(
    "Submit ",
    name,
    " to [staged-recipes](https://github.com/conda-forge/staged-recipes)",
    if (facts$noarch) ", `noarch`",
    ", built from the tag",
    if (!is.null(facts$r_version)) paste0(", for R >= ", facts$r_version),
    needs
  )
  feedstock <- paste0("conda-forge/", conda_name(facts$package), "-feedstock")
  update <- paste0(
    "Merge the bot's pull request in [",
    feedstock,
    "](https://github.com/",
    feedstock,
    "), once its requirements are right",
    if (length(facts$dependencies)) {
      paste0(": ", specs(facts$dependencies))
    }
  )
  section(
    "conda-forge:",
    if (length(missing)) {
      todo(paste("First, what it needs and isn't there:", specs(missing)))
    },
    todo(if (facts$on_conda_forge) update else submit),
    todo(
      "Once available, install it in a new environment with xeus-r, and run
       the demo notebook" |>
        one_line()
    ),
    todo("README: installation", !facts$on_conda_forge)
  )
}

checklist_extension <- function(facts) {
  extension <- facts$extension
  section(
    paste0(
      "The JupyterLab extension, [",
      extension,
      "](https://github.com/",
      sub("/.*", "", facts$repo),
      "/",
      extension,
      "). It doesn't depend on ",
      code(conda_name(facts$package)),
      ", nor the other way around: they can go to conda-forge in any order."
    ),
    todo("README: installation from conda-forge"),
    todo("CHANGELOG"),
    todo("GitHub release, with the source archive and the wheel attached"),
    todo(paste0(
      "Submit ",
      code(extension),
      " to staged-recipes, built from that source archive, with ",
      "`xeus-r >=1.0.0`"
    )),
    todo("Once available, check it in a new environment")
  )
}

checklist_browser <- function(facts) {
  name <- code(conda_name(facts$package))
  missing <- pick(facts$dependencies, "in_browser", FALSE)
  section(
    "In the browser, with JupyterLite:",
    if (length(missing)) {
      todo(paste("What it needs and isn't there:", specs(missing)))
    },
    todo(
      paste0(
        name,
        " on [emscripten-forge](https://github.com/emscripten-forge/recipes),",
        " as it has compiled code"
      ),
      !facts$noarch
    ),
    todo(paste0(
      "Demo notebook in ",
      "[r-jupyter/notebooks](https://github.com/r-jupyter/notebooks)",
      if (facts$noarch) {
        paste0(", which takes ", name, " from conda-forge, as it is `noarch`")
      }
    )),
    todo(
      "Links at the top of the article, to open it in JupyterLite and in
       Notebook.link" |>
        one_line()
    )
  )
}

checklist_then <- function(facts) {
  minor <- is_minor(facts$version)
  section(
    "Then:",
    todo("r-jupyter.github.io: say that it is released", facts$first),
    todo(
      "Pixi environments of r-jupyter: take it from conda-forge",
      facts$first
    ),
    todo("Finish & publish blog post", minor),
    todo("Add link to blog post in pkgdown news menu", minor),
    todo("Share on Bluesky", minor),
    todo("Share on LinkedIn", minor),
    todo("Share on Mastodon", minor)
  )
}

checklist_cran <- function(facts) {
  missing <- pick(facts$dependencies, "on_cran", FALSE)
  waits <- enumerate(vapply(missing, `[[`, character(1), "requirement"))
  results <- paste0(
    "https://cran.r-project.org/web/checks/check_results_",
    facts$package,
    ".html"
  )
  section(
    paste0(
      "CRAN",
      if (length(missing)) {
        paste(
          ", once",
          waits,
          if (length(missing) > 1) "are" else "is",
          "there"
        )
      },
      ":"
    ),
    todo(
      paste0("Check [current CRAN check results](", results, ")"),
      facts$on_cran
    ),
    todo("`revdepcheck::revdep_check(num_workers = 4)`", facts$on_cran),
    todo("`usethis::use_cran_comments()`", !facts$has_cran_comments),
    todo("Update `cran-comments.md`", facts$has_cran_comments),
    if (!facts$on_cran) {
      c(
        todo("Proofread `Title:` and `Description:`"),
        todo(
          "Check that all exported functions have `@returns` and `@examples`
           with `devtools::check_doc_fields()`" |>
            one_line()
        ),
        todo(
          "Check that `Authors@R:` includes a copyright holder (role 'cph')",
          done = facts$has_copyright_holder
        ),
        todo("Review <https://github.com/DavisVaughan/extrachecks>")
      )
    },
    if (length(facts$remotes)) {
      todo(paste("Remove", enumerate(code(facts$remotes)), "from `Remotes:`"))
    },
    todo("Check the tag again, with win-builder"),
    todo("`devtools::submit_cran()`, from the tag"),
    todo("Approve email"),
    todo("Accepted :tada:")
  )
}

# Whether a version is more than a patch.
is_minor <- function(version) {
  parts <- unlist(package_version(version))
  length(parts) < 3L || parts[[3]] == 0L
}

one_line <- function(x) {
  gsub("\\s+", " ", x)
}
