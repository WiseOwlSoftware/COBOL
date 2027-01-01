# Wise Owl COBOL

Wise Owl COBOL compiles standard COBOL to .NET. It implements ISO/IEC 1989:2023 and supports the 1985, 2002 and 2014
editions, each with its own syntax and semantics. The compiler translates a program to typed-native C#, in which a
COBOL record is a .NET `record struct` and an elementary item is a native field, and Roslyn builds that C# into an
ordinary .NET assembly.

The standard is the specification. Every normative rule of ISO/IEC 1989:2023 is a row in a traceability inventory,
and a row closes only when a test derived from the standard proves the compiler conforms. Where the standard leaves a
choice to the implementor, the conformance statement ([docs/conformance/](docs/conformance/)) records the choice and its reasons.

## What you need

| Tool | Version | Why |
|---|---|---|
| .NET SDK | 11.0.100 or a later 11.0 release (`global.json`) | builds the solution; runs compiled programs |
| PowerShell | 7 or later (`pwsh`) | the build regenerates the ANTLR parser through a PowerShell step; the gate scripts |
| Java | 21 or later | runs the checked-in ANTLR 4.13.2 jar when a grammar changes |
| Python | 3.14 or later | the gate driver, the specification tools, the work register |
| Git | a current release | |

Windows and Linux both work as hosts. On Windows, WSL with Ubuntu lets you run the Linux legs of the test suite
before you push, and GnuCOBOL 3.2 inside WSL enables the differential comparison. Both are optional.

## Get the code and build it

```bash
git clone https://github.com/WiseOwlSoftware/COBOL.git
cd COBOL
git config merge.renormalize true
dotnet build WiseOwl.Cobol.sln
```

Every tracked text file is LF on every platform, and `.gitattributes` enforces it; the `merge.renormalize` setting
keeps a merge from reporting conflicts that are only line endings. The first build regenerates the parser from the
grammars under `src/WiseOwl.Cobol.Frontend`, so it takes a few minutes; later builds regenerate it only when a grammar
changes.

The build leaves the compiler in a folder of its own under `release/Debug/`; `python scripts/toolchain.py compiler` prints
its path. Build the whole solution, not one project: the tests run against the compiler the solution build produced.

## Compile and run a program

Put this in `hello.cob` (fixed reference format: code in columns 8 to 72):

```cobol
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HELLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GREETING PIC X(20) VALUE "Hello from COBOL".
       PROCEDURE DIVISION.
           DISPLAY GREETING
           STOP RUN.
```

Then compile it and run it:

```bash
cobol hello.cob -o hello.dll      # or: dotnet run --project src/WiseOwl.Cobol.Cli -- hello.cob -o hello.dll
dotnet hello.dll
```

The compiler writes five files: `hello.dll`, its debugging symbols `hello.pdb`, `hello.runtimeconfig.json`, the runtime library
`WiseOwl.Cobol.Runtime.dll`, and `hello.g.cs`, the C# it generated. Read the `.g.cs` file to see how your program maps
to .NET.

The default back end, `--backend csharp`, writes that C# and compiles it with Roslyn; `--backend srm` and `--backend cecil` write the
assembly's IL directly (`WISEOWL_COBOL_BACKEND` sets the default; see the command-line page of the manual).

The options you will use most:

| Option | Effect |
|---|---|
| `--run` | runs the program after a successful compile |
| `--std 85`, `2002`, `2014` or `2023` | selects the edition (default 2023); a construct newer than the edition is rejected, and so is one the edition removed unless it has no effect on the program |
| `--permissive` | accepts, with a warning at each place, every construct the targeted edition removed and source that breaks a rule and can hide a mistake; a construct newer than the edition is still rejected |
| `--compat gnucobol` | `--permissive`, and signed numbers stored as GnuCOBOL stores them: for programs written for GnuCOBOL |
| `--strict` | rejects every use of something the standard does not have: vendor extensions, constructs the edition removed, and source that breaks a rule and is otherwise accepted with a warning |
| `--source-format fixed`, `free` or `auto` | the reference format the source starts in (default fixed) |
| `--copy DIR` | a COPY library directory; repeat it for several |
| `--sign-encoding ibm` or `ascii` | the overpunched-sign convention for DISPLAY numerics (default ibm) |
| `--numeric-display decimal` or `digits` | how DISPLAY shows, and ACCEPT reads, a numeric item: with its decimal point and a leading sign, `00012.50` and `-00012.50` (default decimal), or as the digit image, `0001250` and `000125}`, which ACCEPT reads as a digit window (digits) |
| `--flag-extensions` | warns at every nonstandard extension the compiler accepts |
| `--repository-update on` or `off` | whether the module records its units' signatures in the external repository (default on), the state in which a later compilation's REPOSITORY paragraph binds against them; with `off` the module still runs and its host entries still work, but no later compilation can bind against it |
| `--nist [NAME]` | the NIST CCVS placeholder preprocessing; it makes 85 the default edition |

`cobol --help` lists them all. `cobol check-batch manifest.tsv` parses, edition-checks and binds many sources in one
process without emitting code; the manifest is a tab-separated file of `source`, `std`, `nist-name` and `permissive`
fields, one entry per line. `cobol points-batch` prints the parse nodes of many sources, the conformance suite's
coverage measure. `cobol serve` answers many compile requests in one warm process (JSON lines on standard
input and output), which the conformance harness uses. The user manual, in [docs/manual](docs/manual/index.md), covers installing the compiler,
every option, the editions, .NET interoperability and migration from other COBOL compilers.

## Run the tests

The gate builds the solution and runs the tests in an order that puts the ones your change is most likely to break
first:

```bash
pwsh scripts/build-local.ps1      # or: bash scripts/build-local.sh
```

It builds the solution, runs the Unit and Conformance tests, the document audits and the work-register check, and
prints `=== BUILD-LOCAL: GREEN ===` or names the red steps. The whole population runs in CI, on Windows and Linux,
for every pull request in the merge queue.

To run one test project yourself, build the solution first, then test with `--no-build`:

```bash
dotnet build WiseOwl.Cobol.sln
dotnet test tests/WiseOwl.Cobol.Tests.Unit --no-build
dotnet test tests/WiseOwl.Cobol.Tests.Conformance --no-build --filter "FullyQualifiedName~NistDifferentialTests"
```

CI's merge group runs the whole Linux population; to chase a Linux-only red locally, build and test under WSL.

The test populations:

- `tests/WiseOwl.Cobol.Tests.Conformance` over `conformance-suite/`: the per-edition conformance suites, programs
  derived from the standard with their expected output in a folder per ISO clause, and the programs Wise Owl must
  refuse (the folder is a private submodule: `git submodule update --init conformance-suite`); the NIST CCVS suite under `tests/nist/`; and the version matrix, which compiles one corpus at all four editions.
- `tests/WiseOwl.Cobol.Tests.Unit`: the runtime and compiler units, and the drift tests that keep two copies of one rule
  from diverging.
- `tests/WiseOwl.Cobol.Tests.Characterization`: snapshots of diagnostics and emitted C# over a fixed corpus.
- `tests/differential/`: the committed goldens of the Conformance project's `*DifferentialTests` classes, compared on
  every gate and CI run (recorded once, from an oracle since retired).
- `tests/external/`: the GnuCOBOL differential, run once per batch against the pinned GnuCOBOL 3.2 test corpus.

`tests/WiseOwl.Cobol.Tests.TerminalDriver` is the process the Unit tests of the screen facility run in a pseudo-terminal.
`tests/WiseOwl.Cobol.Tests.KeyedFileText` shows what a relative or indexed file holds: `dotnet run --project tests/WiseOwl.Cobol.Tests.KeyedFileText FILE`.
`tests/WiseOwl.Cobol.Tests.OptimizeAll` is the process in which the Unit tests have the .NET just-in-time compiler optimize every method of the compiler.
Two more projects in the solution measure rather than test. `tests/WiseOwl.Cobol.ArchOracle` runs the architecture
review's behavior-neutrality oracle outside xunit: `scripts/arch/capture_oracle.py` captures the C# and the diagnostics
of every compile the file-driven suites perform (with `--parse`, their token streams and parse-tree shapes, the oracle
of a grammar change), and `scripts/arch/compare_oracle.py` compares a tree's capture with one it makes on demand of the
tree's own base commit, so a restructuring proves it changed no behavior and nothing is committed. `tests/WiseOwl.Cobol.Benchmarks` is the BenchmarkDotNet harness. No test asserts a time.

## Find your way around

```
src/
  WiseOwl.Cobol.Cli/                 the cobol command
  WiseOwl.Cobol.Frontend/            reference format, COPY and REPLACE, directives, the ANTLR grammars and parser
  WiseOwl.Cobol.Model/               the data model, the bound tree, the back-end contract
  WiseOwl.Cobol.Compiler/            the driver, the binder, validation
  WiseOwl.Cobol.Compiler.SourceGen/  the source generators: the bound-tree and emit-tree visitors, the CIL catalogue
  WiseOwl.Cobol.Analyzers/           the build's own Roslyn analyzers, run over every src project (one decider of a message's words by edition)
  WiseOwl.Cobol.Editions/            the construct registry and per-edition gating
  WiseOwl.Cobol.Runtime/             the library every compiled program runs on
tests/                               the populations above
specs/ISO_COBOL_2023.md                   the standard, transcribed to Markdown and searchable
docs/DESIGN.md                       the design, with one deep-dive document per subsystem beside it
docs/conformance/                    the conformance statement, one file per entry (its README says how to read it as one document)
kb/Work/                             the work register: one note per defect, analysis or decision
conformance-suite/gnucobol/          GnuCOBOL's known faults: one record each, and one register per edition of the standard
scripts/                             the gate, the specification tools, the generators
```

Start with [docs/DOC_INDEX.md](docs/DOC_INDEX.md), the map of every document.
[docs/rearchitecture/DESIGN-test-build-ci.md](docs/rearchitecture/DESIGN-test-build-ci.md) describes the gate and CI.

The pipeline:

```
COBOL source
  → Preprocessor      reference format, COPY / REPLACE, compiler directives
  → Lexer / Parser    ANTLR4, one grammar per subsystem
  → Binder            names, types, storage, every syntax and general rule
  → Bound tree        the backend-neutral program
  → Emit tree         lowered once; the default back end, auto, prints it as C# (and, as construct families are lowered, as IL)
  → Roslyn            a .NET assembly, linked to the typed-native runtime
```

## How work is done here

- **The standard decides.** Settle every question of syntax, semantics or output from `specs/ISO_COBOL_2023.md`, cite
  the clause and rule, and check the citation: `python scripts/spec/cite.py --check 14.9.25.3 "<quoted text>"`.
  Other compilers and test suites are evidence, never authority.
- **Work lives in `kb/Work/`.** `python scripts/spec/work.py next` ranks what to fix next by what a defect does to a
  user's program. A new defect becomes a note there before anything else.
- **Every change ships with its tests and its documents.** A behavior change adds a test to `conformance-suite/cases/`
  with expected output derived from the standard, and a refused program for each earlier edition that must reject
  it. The documents that describe the behavior change in the same pull request.
- **One pull request per branch, through the merge queue.** `main` is protected, and the `ci-gate` check must pass.
  Your first pull request asks you to sign the [Contributor License Agreement](CLA.md) once.

[CONTRIBUTING.md](CONTRIBUTING.md) has the complete rules, including what a pull request needs.

## Status

Every normative rule of ISO/IEC 1989:2023 is a row of the traceability inventory,
`tests/version-matrix/inventory/` (one JSON file per row), and a row closes only when a test derived from the standard proves
the compiler conforms. The open rows are the project's one progress number, and the checkout computes it:
`python scripts/session_probe.py` prints the rows, the open rows and the corpus sizes for the commit you are on, and
the gate's verdict line prints the tests it ran.

What the compiler declines is documented as §2023:4.2.6 and §2023:4.2.7 require, in the conformance statement ([docs/conformance/](docs/conformance/)):
its §2 dispositions every processor-dependent element of Annex A.3, its §5 every optional module of Annex A.4, and its
§4 the facilities declined whole. Every element those two tables do not claim in full is named below by its Annex
item, and a documentation audit (`scripts/doc_audits.py`, `scripts/docchecks/register.py`) fails when this list and the tables disagree:

- ARITHMETIC IS STANDARD-BINARY (A.3 item 2) is refused (COBOL0806).
- FLOAT-BINARY-128 (A.3 item 17) and the standard decimal floating-point usages (A.3 items 19, 20 and 21) have no conforming .NET type and are refused (COBOL1564); the
  FLOAT-DECIMAL clause (A.3 item 13) compiles with a warning (COBOL2424).
- The RECORD DELIMITER clause (A.3 item 26) compiles with a warning (COBOL1778).
- No reel or unit device backs the CLOSE and OPEN phrases that name one (A.3 items 28, 29, 30 and 33): they are accepted,
  act as on a file that is not on a unit, and report I-O status '07'.
- CODE-SET (A.3 item 27) converts the identity code sets and EBCDIC; an alphabet no device encodes (a literal-phrase
  alphabet, or UTF-8 or UCS-4 as the medium's encoding) is refused (COBOL1672).
- Of the object-orientation optional items (A.4.10), method overloading (COBOL0822, and so the parametric
  polymorphism of A.3 item 45) is refused; multiple class inheritance (an imported class is copied only from a module compiled with
  `--repository-definitions on`, COBOL9467) and
  multiple interface inheritance are supported.

The compiler is on NuGet as the .NET tool `WiseOwl.COBOL`, which installs the `cobol` command:
`dotnet tool install --global WiseOwl.COBOL --prerelease`. On Linux, if the shell does not find `cobol`, put the .NET tools on
your path: `export PATH="$PATH:$HOME/.dotnet/tools"`. The manual is at https://www.wiseowlsoftware.com/cobol/docs/next/.

**Found a problem?** [Open an issue](https://github.com/WiseOwlSoftware/COBOL/issues/new/choose) with the program, the command and the
output of `cobol --version`.

## What it covers

- **All four editions**, COBOL-85, 2002, 2014 and 2023, each with its own syntax and semantics, and a diagnostic
  wherever an edition lacks a construct.
- **The language**, with the standing of each rule recorded in the conformance statement ([docs/conformance/](docs/conformance/)): the
  Identification, Environment, Data and Procedure divisions, the compiler directing facility and conditional
  compilation, COPY and REPLACE, national and boolean data, dynamic-capacity tables, typed and strongly-typed items,
  exception handling (declaratives and the `EC-` exception conditions), sequential, relative and indexed files, SORT
  and MERGE, the report writer, inter-program communication (CALL, nested and recursive programs, program and
  function prototypes), user-defined functions, object orientation (classes, interfaces, methods, properties,
  factories), locales and culturally sensitive collation, and every intrinsic function of Clause 15.
- **Arithmetic:** native, and standard-decimal with decimal128 intermediates, as the OPTIONS paragraph selects.

## Community

- [Contributing](CONTRIBUTING.md) · [Code of Conduct](CODE_OF_CONDUCT.md) · [Security policy](SECURITY.md)
- Report wrong output, compiler crashes and conformance findings with the issue forms.

## License

Wise Owl COBOL is open source under the [Apache License 2.0](LICENSE): free to use, change and distribute, for any
purpose. Copyright (c) 2026 Brent Rector.

**Your programs are yours.** We claim no rights in a program you compile, or in the C# the compiler generates for it. A
compiled program runs with the runtime library, so when you give the program to others, include `LICENSE`, `NOTICE` and
`THIRD-PARTY-NOTICES.txt`.

The repository also holds material of others. It stays under its own terms, not under our Apache License:

- the text of the COBOL standards in [specs/](specs/README.md), and the passages quoted from it;
- the NIST COBOL 85 test suite in [tests/nist/](tests/nist/NOTICE.md);
- the Unicode and CLDR data in `data/unicode/` ([license](data/unicode/LICENSE-UNICODE.txt)), and the runtime's tables made from it;
- the ANTLR tool ([license](src/WiseOwl.Cobol.Frontend/ANTLR4/LICENSE-ANTLR.txt)), and our build of its runtime in `nuget-feed/`;
- the railroad diagram generator in `tools/rr/` ([license](tools/rr/LICENSE/LICENSE.txt), [its parts](tools/rr/LICENSE/THIRD-PARTY-NOTICES.txt)); the
  source of its part Saxon-HE, which is under the Mozilla Public License 2.0, is at https://github.com/Saxonica/Saxon-HE.
