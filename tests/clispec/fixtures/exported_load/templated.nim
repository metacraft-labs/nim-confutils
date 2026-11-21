## A program that instantiates the description template of ``described.nim``
## with confutils' generator, ``tmCliDescription(cliConfiguration, Tm)``,
## and loads the result from its own command line and environment.

import ../../../../confutils/clispec_config
import ./described

tmCliDescription(cliConfiguration, Tm)

let c = Tm.load(CliSources(env: cliProcessEnv()))
echo "width=", c.width
