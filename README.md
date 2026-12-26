# jupyter.dev

Tools to develop and release the R packages of
[r-jupyter](https://github.com/r-jupyter), and the JupyterLab extensions that
go with them.

> [!NOTE]
> For r-jupyter's own packages for now, and only on GitHub: it isn't meant for
> CRAN or conda-forge. Tools for authors of other extensions may follow, see
> [r-jupyter/roadmap#33](https://github.com/r-jupyter/roadmap/issues/33).

## Installation

```r
pak::pak("r-jupyter/jupyter.dev")
```

## The issue of a release

From the source of a package:

```r
jupyter.dev::use_jupyter_release_issue()
```

writes the checklist of its next release, shows it, and opens it as an issue
on GitHub once you say yes.

It is to r-jupyter's packages what `usethis::use_release_issue()` is to
packages that go to CRAN first. Ours go to GitHub, then to conda-forge, where
JupyterLite takes them too, and to CRAN last, often with a JupyterLab extension
on the side. The checklist has what is left to do for this package: it looks
up which dependencies are on conda-forge, in the browser and on CRAN, and
whether the package has a website, articles and a `NEWS.md`.
