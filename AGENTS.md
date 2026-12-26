# AGENTS.md

Instructions for coding agents and contributors.

## What this is

The R package `jupyter.dev`: tools to develop and release the packages of
r-jupyter, in the manner of usethis. Design:
[r-jupyter/roadmap#33](https://github.com/r-jupyter/roadmap/issues/33).

- `R/release-issue.R`: `use_jupyter_release_issue()`, and the text of the
  checklist, from the facts about a package.
- `R/facts.R`: those facts, from the source of the package.
- `R/lookup.R`: what is on conda-forge, emscripten-forge, CRAN and GitHub.

## Build and check

```r
devtools::document()
devtools::test()
devtools::check()
```

Format with [Air](https://posit-dev.github.io/air/) (`air format .`); CI
checks it.

## Invariants

- Nothing is written to GitHub without a yes from the person at the keyboard:
  a session that isn't interactive only prints.
- Only `R/lookup.R` uses the network. Tests replace its functions.
- `release_checklist()` depends on the facts only, so that snapshots show
  the text.
- An R package never depends on its extension, nor the extension on the
  package: each checklist says what each needs.
