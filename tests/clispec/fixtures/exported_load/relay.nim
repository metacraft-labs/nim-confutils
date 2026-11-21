## A program that loads the exported description ``Relay`` of
## ``relay_cli.nim`` from its own command line and environment, through the
## ``load`` overload that takes no ``argv``, and prints the result. A usage
## error exits 2 with the message on stderr, as a real program's would.

import ./relay_cli

try:
  let c = Relay.load(CliSources(env: cliProcessEnv()))
  echo "port=", c.port, " quiet=", c.quiet
except CliUsageError as e:
  stderr.writeLine(e.msg)
  quit(2)
