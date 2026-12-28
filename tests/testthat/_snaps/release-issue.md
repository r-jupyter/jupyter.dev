# the first release of a package comes with its extension

    Code
      cat(release_checklist(example_facts()))
    Output
      Prepare for release:
      
      * [ ] Website, on paon.science
      * [ ] Article with screenshots, and demo notebook
      * [ ] `usethis::use_news_md()`
      * [ ] Pull request for 0.1.0: version and NEWS
      * [ ] `git pull`
      * [ ] [Polish NEWS](https://style.tidyverse.org/news.html#news-release)
      * [ ] `urlchecker::url_check()`
      * [ ] `devtools::check(remote = TRUE, manual = TRUE)`
      * [ ] `devtools::check_win_devel()`
      * [ ] Draft blog post, for the package and the extension
      
      GitHub:
      
      * [ ] `usethis::use_github_release()`, for the tag that conda-forge builds from: a change after it needs a new version
      * [ ] `usethis::use_dev_version(push = TRUE)`
      
      conda-forge:
      
      * [ ] Submit `r-jupyter.example` to [staged-recipes](https://github.com/conda-forge/staged-recipes), `noarch`, built from the tag, for R >= 4.6, with `r-cli` and `r-hera >=1.0.0`
      * [ ] Once available, install it in a new environment with xeus-r, and run the demo notebook
      * [ ] README: installation
      
      The JupyterLab extension, [jupyterlab-r-example](https://github.com/r-jupyter/jupyterlab-r-example). It doesn't depend on `r-jupyter.example`, nor the other way around: they can go to conda-forge in any order.
      
      * [ ] README: installation from conda-forge
      * [ ] CHANGELOG
      * [ ] GitHub release, with the source archive and the wheel attached
      * [ ] Submit `jupyterlab-r-example` to staged-recipes, built from that source archive, with `xeus-r >=1.0.0`
      * [ ] Once available, check it in a new environment
      
      In the browser, with JupyterLite:
      
      * [ ] Demo notebook in [r-jupyter/notebooks](https://github.com/r-jupyter/notebooks), which takes `r-jupyter.example` from conda-forge, as it is `noarch`
      * [ ] Links at the top of the article, to open it in JupyterLite and in Notebook.link
      
      Then:
      
      * [ ] r-jupyter.github.io: say that it is released
      * [ ] Pixi environments of r-jupyter: take it from conda-forge
      * [ ] Finish & publish blog post
      * [ ] Add link to blog post in pkgdown news menu
      * [ ] Share on Bluesky
      * [ ] Share on LinkedIn
      * [ ] Share on Mastodon
      
      CRAN, once hera >= 1.0.0 is there:
      
      * [ ] `usethis::use_cran_comments()`
      * [ ] Proofread `Title:` and `Description:`
      * [ ] Check that all exported functions have `@returns` and `@examples` with `devtools::check_doc_fields()`
      * [x] Check that `Authors@R:` includes a copyright holder (role 'cph')
      * [ ] Review <https://github.com/DavisVaughan/extrachecks>
      * [ ] Remove `r-jupyter/hera` from `Remotes:`
      * [ ] Check the tag again, with win-builder
      * [ ] `devtools::submit_cran()`, from the tag
      * [ ] Approve email
      * [ ] Accepted :tada:

# a later release has less to do

    Code
      cat(release_checklist(facts))
    Output
      Prepare for release:
      
      * [ ] Pull request for 0.1.1: version and NEWS
      * [ ] `git pull`
      * [ ] [Polish NEWS](https://style.tidyverse.org/news.html#news-release)
      * [ ] `urlchecker::url_check()`
      * [ ] `devtools::check(remote = TRUE, manual = TRUE)`
      * [ ] `devtools::check_win_devel()`
      * [ ] Look at the peacock
      
      GitHub:
      
      * [ ] `usethis::use_github_release()`, for the tag that conda-forge builds from: a change after it needs a new version
      * [ ] `usethis::use_dev_version(push = TRUE)`
      
      conda-forge:
      
      * [ ] Merge the bot's pull request in [conda-forge/r-jupyter.example-feedstock](https://github.com/conda-forge/r-jupyter.example-feedstock), once its requirements are right: `r-cli` and `r-hera >=1.0.0`
      * [ ] Once available, install it in a new environment with xeus-r, and run the demo notebook
      
      In the browser, with JupyterLite:
      
      * [ ] `r-jupyter.example` on [emscripten-forge](https://github.com/emscripten-forge/recipes), as it has compiled code
      * [ ] Demo notebook in [r-jupyter/notebooks](https://github.com/r-jupyter/notebooks)
      * [ ] Links at the top of the article, to open it in JupyterLite and in Notebook.link
      
      CRAN, once hera >= 1.0.0 is there:
      
      * [ ] Check [current CRAN check results](https://cran.r-project.org/web/checks/check_results_jupyter.example.html)
      * [ ] `revdepcheck::revdep_check(num_workers = 4)`
      * [ ] Update `cran-comments.md`
      * [ ] Check the tag again, with win-builder
      * [ ] `devtools::submit_cran()`, from the tag
      * [ ] Approve email
      * [ ] Accepted :tada:

