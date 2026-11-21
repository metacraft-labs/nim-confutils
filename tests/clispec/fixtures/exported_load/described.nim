## Stands in for a program's ``repro.nim`` in the thin mode: it exports the
## ``{.dirty.}`` template ``<name>CliDescription(generator, T)`` that expands
## to ``generator(T, "<name>", exported = true): ...``, the shape the
## Clispec-Library spec gives for programs described in ``repro.nim``.

template tmCliDescription*(generator, T: untyped) {.dirty.} =
  generator(T, "tm", exported = true):
    flag width is int, default = 80, help = "Width"
