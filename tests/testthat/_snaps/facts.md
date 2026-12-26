# problems are explained

    Code
      release_facts("nowhere")
    Condition
      Error:
      ! 'nowhere' is not the source of a package: it has no 'DESCRIPTION'.
    Code
      release_facts(local_package(URL = "https://paon.science"))
    Condition
      Error:
      ! Can't find the GitHub repository of jupyter.example: add it to URL or BugReports in 'DESCRIPTION'.
    Code
      release_facts(no_extension, extension = TRUE)
    Condition
      Error:
      ! 'DESCRIPTION' doesn't declare an extension, in Config/jupyter/extension.

