# The legacy byte engine — archive pointer

The CobolSharp byte engine is not on `main`. Owner decision R69 (`kb/Work/R69.md`) removed it from `main`. This page says where it is preserved and how to run it. History lives in `DEVLOG/`.

## Where it is

The annotated git tag **`legacy-byte-engine-final`** is in the project's private archive repository,
`WiseOwlSoftware/COBOL-archive`; this repository does not carry it. It marks the last commit there that contains the
engine. At that tag the tree holds:

| Path | What it is |
|---|---|
| `src/CobolSharp.Compiler/` | the legacy compiler: front end bindings, byte-engine semantics, the Cecil IL emitter |
| `src/CobolSharp.Runtime/` | the byte `ProgramState` runtime its programs call |
| `src/CobolSharp.CLI/` | the `cobolsharp` command-line driver |
| `tests/CobolSharp.Tests.Unit/` | its unit tests |
| `tests/CobolSharp.Tests.Integration/` | its integration tests |

All five are members of `CobolSharp.sln` at the tag. The shared front end (`src/Cobol.Net.Frontend`) and the editions
leaf (`src/Cobol.Net.Editions`) at the tag are the ones the engine builds against.

This page names the tree AS IT IS AT THE TAG, so it keeps the names the tag holds; it is history, and the one current
page that may (`scripts/rename_retired_names.py`, `EXCEPT`). Everywhere else the product's earlier names are retired
(kb/Work PB3837): the work register and the documents call these projects `Legacy.Compiler`, `Legacy.Runtime`,
`Legacy.CLI` and `Legacy.Tests.*` (`src/Legacy.*`), and the driver `legacy.dll`; the front end and the editions leaf are
`src/WiseOwl.Cobol.Frontend` and `src/WiseOwl.Cobol.Editions` on `main`.

## How to run it (WSL or Linux)

```bash
git clone https://github.com/WiseOwlSoftware/COBOL-archive.git cobol-legacy
cd cobol-legacy
git checkout legacy-byte-engine-final
dotnet build CobolSharp.sln
# compile: writes PROG.dll, its runtimeconfig and a copy of the runtime library beside it
dotnet src/CobolSharp.CLI/bin/Debug/net10.0/cobolsharp.dll -o out/PROG.dll prog.cbl
dotnet out/PROG.dll
```

`cobolsharp --help` lists the options at the tag: `--standard default|cobol85|cobol2002|cobol2014|cobol2023` and
`--nist [name]` for the NIST CCVS placeholders. The guard scripts at the tag drive `cobol`, not the engine, so a spot check against the engine runs its CLI directly as above.

## What it is for

Nothing in the build, the tests or CI depends on it. It is evidence for a question about what the engine did, never
an authority on what COBOL means: the ISO standard decides (CLAUDE.md rule 1).
