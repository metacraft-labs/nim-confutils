## The descriptions ``test_cs_exported_load_from_another_module`` and the
## fixture program ``relay.nim`` import: two configurations declared with
## ``exported = true`` through confutils (``cliConfiguration``), so the
## module that loads them is not the module that declares them.

import ../../../../confutils/clispec_config

export clispec_config

cliConfiguration(Relay, "relay", exported = true):
  help "Relays a message"
  flag port is int, default = 8080, env = ["RELAY_PORT"], help = "Port"
  boolFlag quiet is bool, short = 'q', help = "Print less"

cliConfiguration(Beacon, "beacon", exported = true):
  flag level is int, default = 1, help = "Level"
