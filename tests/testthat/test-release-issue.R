test_that("the first release of a package comes with its extension", {
  expect_snapshot(cat(release_checklist(example_facts())))
})

test_that("a later release has less to do", {
  facts <- example_facts(
    version = "0.1.1",
    first = FALSE,
    noarch = FALSE,
    on_conda_forge = TRUE,
    on_cran = TRUE,
    extension = NULL,
    remotes = character(),
    has_news = TRUE,
    has_site = TRUE,
    has_articles = TRUE,
    has_cran_comments = TRUE,
    bullets = "Look at the peacock"
  )
  expect_snapshot(cat(release_checklist(facts)))
})

test_that("a package may need nothing", {
  text <- release_checklist(example_facts(dependencies = list()))
  expect_no_match(text, ", with `r-")
  expect_match(text, "\nCRAN:\n", fixed = TRUE)
})

test_that("nothing is opened without a yes", {
  local_lookups()
  path <- local_package()

  rlang::local_interactive(FALSE)
  output <- capture.output(
    expect_message(
      use_jupyter_release_issue(path = path),
      "no issue was opened"
    ) |>
      suppressMessages()
  )
  expect_match(output, "Submit `r-jupyter.example`", fixed = TRUE, all = FALSE)

  rlang::local_interactive(TRUE)
  local_mocked_bindings(confirm = function(repo) FALSE)
  expect_no_error(suppressMessages(capture.output(
    use_jupyter_release_issue(path = path)
  )))
})

test_that("a yes opens the issue, once", {
  created <- NULL
  local_lookups(create_issue = function(repo, title, body) {
    created <<- list(repo = repo, title = title, body = body)
    "https://github.com/r-jupyter/jupyter.example/issues/1"
  })
  local_mocked_bindings(confirm = function(repo) TRUE)
  rlang::local_interactive(TRUE)
  path <- local_package()

  output <- capture.output(
    expect_message(
      body <- use_jupyter_release_issue(path = path),
      "issues/1"
    ) |>
      suppressMessages()
  )
  expect_identical(created$repo, "r-jupyter/jupyter.example")
  expect_identical(created$title, "Release jupyter.example 0.1.0")
  expect_identical(created$body, body)

  created <- NULL
  local_mocked_bindings(find_issue = function(repo, title) "https://there")
  output <- capture.output(
    expect_message(use_jupyter_release_issue(path = path), "open already") |>
      suppressMessages()
  )
  expect_null(created)
})
