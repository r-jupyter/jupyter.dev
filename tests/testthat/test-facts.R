test_that("facts come from the source of the package", {
  local_lookups()
  facts <- release_facts(local_package())
  expect_identical(facts$package, "jupyter.example")
  expect_identical(facts$repo, "r-jupyter/jupyter.example")
  expect_identical(facts$version, "0.1.0")
  expect_identical(facts$r_version, "4.6")
  expect_identical(facts$extension, "jupyterlab-r-example")
  expect_identical(facts$remotes, "r-jupyter/hera")
  expect_true(facts$noarch)
  expect_true(facts$has_copyright_holder)
  expect_false(facts$has_news)
  expect_false(facts$has_articles)
})

test_that("compiled code, a website and articles are found", {
  local_lookups()
  path <- local_package()
  dir.create(file.path(path, "src"))
  dir.create(file.path(path, "vignettes", "articles"), recursive = TRUE)
  file.create(file.path(path, "vignettes", "articles", "a.Rmd"))
  file.create(file.path(path, c("_pkgdown.yml", "NEWS.md")))
  facts <- release_facts(path)
  expect_false(facts$noarch)
  expect_true(facts$has_site)
  expect_true(facts$has_articles)
  expect_true(facts$has_news)
})

test_that("dependencies are looked up where they are needed", {
  local_lookups()
  deps <- release_facts(local_package())$dependencies
  names(deps) <- vapply(deps, `[[`, "", "package")
  expect_named(deps, c("cli", "hera", "V8"))
  expect_identical(deps$hera$spec, "r-hera >=1.0.0")

  # Compiled, and on emscripten-forge.
  expect_true(deps$cli$in_browser)
  # noarch: JupyterLite takes it from conda-forge.
  expect_true(deps$hera$in_browser)
  # There, but too old.
  expect_false(deps$hera$on_cran)
  expect_identical(deps$hera$requirement, "hera >= 1.0.0")
  expect_true(deps$cli$on_cran)
  # Compiled, and only on conda-forge.
  expect_true(deps$V8$on_conda_forge)
  expect_false(deps$V8$in_browser)
})

test_that("a version that is too old is not there", {
  local_lookups()
  path <- local_package(Imports = "hera (>= 1.1.0)")
  dep <- release_facts(path)$dependencies[[1]]
  expect_false(dep$on_conda_forge)
  expect_false(dep$in_browser)
})

test_that("the extension comes along when it should", {
  local_lookups()
  path <- local_package(`Config/jupyter/extension-required` = "false")
  expect_null(release_facts(path)$extension)
  expect_identical(
    release_facts(path, extension = TRUE)$extension,
    "jupyterlab-r-example"
  )
  expect_null(release_facts(local_package(), extension = FALSE)$extension)

  local_mocked_bindings(has_github_release = function(repo) TRUE)
  expect_null(release_facts(local_package())$extension)
})

test_that("the next version is a minor one", {
  expect_identical(next_version("0.0.0.9000"), "0.1.0")
  expect_identical(next_version("0.1.0.9000"), "0.2.0")
  expect_identical(next_version("0.1.0"), "0.1.0")
})

test_that("problems are explained", {
  local_lookups()
  no_extension <- local_package()
  desc::desc_del("Config/jupyter/extension", file = no_extension)
  expect_snapshot(error = TRUE, {
    release_facts("nowhere")
    release_facts(local_package(URL = "https://paon.science"))
    release_facts(no_extension, extension = TRUE)
  })
})
