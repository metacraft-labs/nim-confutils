## A program whose description is declared and loaded in one module, without
## ``exported``, through the ``load`` overload that takes no ``argv``: the
## counterpart of ``relay.nim`` that does not depend on the export marker.

import ../../../../confutils/clispec_config

cliConfiguration(Local, "local"):
  flag count is int, default = 1, help = "Count"

let c = Local.load(CliSources())
echo "count=", c.count
