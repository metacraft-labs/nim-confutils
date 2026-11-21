## A program that declares an exported description and loads it in the same
## module, through the ``load`` overload that takes no ``argv``.

import ../../../../confutils/clispec_config

cliConfiguration(Here, "here", exported = true):
  flag jobs is int, default = 4, help = "Jobs"

let c = Here.load(CliSources())
echo "jobs=", c.jobs
