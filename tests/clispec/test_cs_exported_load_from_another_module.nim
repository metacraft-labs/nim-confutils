## test_cs_exported_load_from_another_module: the ``load`` overload that
## takes no ``argv`` (``T.load(sources, options)``, which parses the
## process's own arguments) compiles and parses for a description declared
## with ``cliConfiguration(..., exported = true)``: loaded from another
## module, loaded in the declaring module, and instantiated from a
## ``<name>CliDescription(generator, T)`` template as the Clispec-Library
## spec has programs described in ``repro.nim`` do; and for a description
## that is not exported.
##
## The generated procedures take a ``typedesc``, so their bodies are checked
## only where a module calls them: a description that is never loaded
## without ``argv`` does not show a broken body. This module calls that
## overload of the imported descriptions (in ``relayOwnCommandLine`` and
## ``beaconOwnCommandLine``, compiled and not run, since this process's own
## command line is the test runner's), and builds and runs the fixture
## programs under ``fixtures/exported_load/`` with real command lines and
## environments. The fixtures sit in a subdirectory so that
## ``test_cs_m9_combine_signature_checked``, which checks every
## ``fixtures/*.nim``, does not take them for its own. Inside a codetracer
## checkout ``tests/clispec/config.nims`` passes the pinned dependency
## paths as ``confutilsTestPaths``, and the fixtures are built with them.
## Nothing is mocked.

import std/[os, osproc, strutils, tempfiles, unittest]

import ./fixtures/exported_load/relay_cli

const
  testsDir = currentSourcePath().parentDir()
  repoDir = testsDir.parentDir().parentDir()
  fixturesDir = testsDir / "fixtures" / "exported_load"
  confutilsTestPaths {.strdefine.} = ""
    ## ``|``-separated dependency directories, set by ``config.nims`` in a
    ## checkout that pins them (empty: Nimble resolves the dependencies).

proc compilerExe(): string =
  result = getCurrentCompilerExe()
  if not fileExists(result):
    result = findExe("nim")

proc relayOwnCommandLine(): Relay {.used.} =
  ## Compiled, not run: instantiates the no-``argv`` ``load`` of the
  ## imported, exported description in this module.
  Relay.load(CliSources())

proc beaconOwnCommandLine(): Beacon {.used.} =
  ## The same for the second description the fixture module exports, with
  ## the options argument given.
  Beacon.load(CliSources(), CliOptions())

var scratch = ""

proc build(name: string): string =
  ## The fixture program ``name`` compiled into the scratch directory.
  if scratch.len == 0:
    scratch = createTempDir("confutils_exported_load_", "")
  result = scratch / addFileExt(name, ExeExt)
  var args = @[compilerExe(), "c", "--hints:off", "--skipParentCfg",
    "--skipUserCfg", "--path:" & repoDir]
  if confutilsTestPaths.len > 0:
    args.add("--noNimblePath")
    for dir in confutilsTestPaths.split('|'):
      args.add("--path:" & dir)
  for flag in getEnv("NIMFLAGS").splitWhitespace():
    args.add(flag)
  args.add(["--nimcache:" & (scratch / ("nimcache_" & name)),
    "-o:" & result, fixturesDir / (name & ".nim")])
  let (output, code) = execCmdEx(quoteShellCommand(args))
  checkpoint(output)
  doAssert code == 0, "the fixture " & name & " does not compile:\n" & output

proc run(exe: string; args: openArray[string];
         env: openArray[(string, string)] = []): tuple[output: string;
    code: int] =
  var cmd = quoteShellCommand(@[exe] & @args)
  if env.len > 0:
    var assignments: seq[string] = @[]
    for (k, v) in env:
      assignments.add(k & "=" & quoteShell(v))
    cmd = "env " & assignments.join(" ") & " " & cmd
  let (output, code) = execCmdEx(cmd, options = {poStdErrToStdOut,
    poEvalCommand, poUsePath})
  (output.strip(), code)

suite "test_cs_exported_load_from_another_module":

  test "the importing module loads the exported description from argv":
    let c = Relay.load(@["--port=9", "-q"], CliSources())
    check c.port == 9
    check c.quiet

  test "two exported descriptions of one module load as their own types":
    check Beacon.load(@["--level=3"], CliSources()).level == 3
    check Beacon.load(newSeq[string](), CliSources()).level == 1
    expect CliUsageError:
      discard Beacon.load(@["--port=9"], CliSources())

  test "an exported description is loaded from the program's own arguments":
    let relay = build("relay")
    check run(relay, []) == ("port=8080 quiet=false", 0)
    check run(relay, ["-q", "--port", "7"]) == ("port=7 quiet=true", 0)
    check run(relay, [], {"RELAY_PORT": "11"}) == ("port=11 quiet=false", 0)
    check run(relay, ["--port=12"], {"RELAY_PORT": "11"}) ==
      ("port=12 quiet=false", 0)
    let bad = run(relay, ["--port=no"])
    check bad.code == 2
    check "port" in bad.output

  test "an exported description is loaded in the module that declares it":
    let here = build("exported_here")
    check run(here, []) == ("jobs=4", 0)
    check run(here, ["--jobs=6"]) == ("jobs=6", 0)

  test "a description instantiated from a CliDescription template loads":
    let templated = build("templated")
    check run(templated, []) == ("width=80", 0)
    check run(templated, ["--width", "100"]) == ("width=100", 0)

  test "a description that is not exported is loaded the same way":
    let local = build("local")
    check run(local, []) == ("count=1", 0)
    check run(local, ["--count", "3"]) == ("count=3", 0)

if scratch.len > 0:
  removeDir(scratch)
