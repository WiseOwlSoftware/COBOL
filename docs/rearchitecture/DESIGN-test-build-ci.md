# DESIGN — Test, Build & CI Architecture

Status: AS BUILT. Scope: the test projects and their harnesses, the NIST and characterization nets, the
verdict-evidence rules every harness obeys, the test hosts and their parallelism, the compiled-program cache, the
precompiled runtime and compiler, and CI. How a change is gated locally and landed is not this document's subject
(DESIGN-landing-pipeline.md, the `gate` skill).

Section numbers are anchors. Code, workflows and tests cite them (`DESIGN-test-build-ci.md §3.14.4`), so nothing
renumbers: a section that was retired leaves its number unused.

---

## 0. THE PIPELINE AS IT IS

The goal is the compiler (CLAUDE.md): CI exists to build it and run the tests that prove its behavior, and nothing else
runs in it.

1. **The tests that prove the compiler** are the Conformance, Unit and Characterization assemblies (§1.1): programs
   compiled and run against committed goldens, diagnostics checked against expectations, and emitted-C# and diagnostic
   snapshots (§3.0).
2. **CI's merge group is the run of the merged tree, of Linux and of Release** (`.github/workflows/build-and-test.yml`,
   §1.4): sixteen Linux and eight Windows weighted shards build the solution and run the test assemblies, Linux
   re-running the NIST goldens at `--std 2023 --permissive`; `ci-gate` checks their union against one listing per OS and
   assembly (§3.14.4). Linux runs every target in Release. Windows runs Debug, and runs a target only when the build
   store's ref holds no pass for it at the merged tree's key (§3.14.14).
3. **A test is not retried inside a run.**
4. **The nightly runs the compiler tests too slow for every merge** (`.github/workflows/nightly.yml`, §1.4a): the CLI
   NIST guard, the 1985 suite against its record and the GnuCOBOL differential. It blocks nothing.
5. **The comprehensive battery** (`scripts/battery.sh`) runs the whole population in a worktree of its own.

---

## 1. Current state

### 1.1 Test projects
| Project | Role |
|---|---|
| `tests/WiseOwl.Cobol.Tests.Conformance` | End-to-end program behavior against COMMITTED goldens only: the differential feature tests (`*DifferentialTests.cs`), `NistDifferentialTests` (the corpus goldens, `[MemberData]` over `corpus.tsv`, §3.2), `VersionMatrixTests`, `ConformanceSuiteTests` (the one runner of `conformance-suite/cases`), `EditionHarness`, `CompilerUnderTest`/`CutRunner`. The theory-heavy families are PARTITIONED across xUnit collections (§3.11). |
| `tests/WiseOwl.Cobol.Tests.Unit` | Runtime kernels, `CheckOnlyCompileTests`, the CLI parser, `EditionContextTests`, the construct and reserved-word registries. |
| `tests/WiseOwl.Cobol.Tests.Characterization` | The behavior-neutrality harness (§3.3): diagnostic and emitted-C# snapshots over `tests/characterization/`. |

Every one runs under the shared test framework `GateTestFramework` (§3.14.3).

### 1.2 The differential goldens
`CompilerUnderTest.cs` defines `WiseOwlCobolCompiler` (drives `CompilerDriver`) and `CutRunner`. The `*DifferentialTests.cs`
compile each source and compare its normalized stdout (`CutRunner.Normalize`: the host's newline, CR LF or LF, as LF,
per-line trailing-trim, trailing line ends dropped; a lone CR, a form feed, NEL, LS and PS are output and stay; the conformance suite's `run.py` `normalize()` is the same rule, both held to
`conformance-suite/harness/normalization-fixture.json`) with a committed golden under `tests/differential/`
(`DifferentialGolden.Assert`). There is no
second compiler to compare against, so a new golden is spec-derived and never baked from another engine.

`NistDifferentialTests` compares output to the committed goldens `tests/nist/valid/*.txt`. Its program set and every
chain's predecessors come from `tests/nist/corpus.tsv` through `CorpusManifest`; the guard derives its population from the
same file (`scripts/guard-population.sh#guard_nist_population`: the asserted rows plus their declared chain predecessors),
so the two NIST runners run one population by construction.

Both runners compare a report on ONE acceptance basis, written in two languages by nature: `NistRunner.Normalize` (C#) and
`scripts/guard-verdict.sh#guard_normalize_into` (shell). Lines end at LF; every CR goes with the spaces before it (a CR
LF golden, and the overprint `marker   \rtext` of a WRITE … ADVANCING 0); the spaces before a form feed go and the form
feed stays, because a page eject is not a line advance; each line loses its trailing spaces; the COMPUTED= operand is
masked; trailing empty lines and the final line end go. NEL, LS, PS and a vertical tab are characters. Both arms are
graded on the cases of `tests/nist/normalization-cases.json` (`NistWrittenFilesTests` for the C# arm).

Both runners run a program in ONE environment, written once as data: `tests/nist/run-environment.tsv` (`NAME<TAB>VALUE`
lines, `{run-directory}` the program's own run directory), read by `NistRunEnvironment` (C#) and by
`scripts/guard-run-group.sh#guard_run_environment` (shell), each refusing a malformed line or a repeated name, loudly.
It declares external SWITCH-1 ON, the default locales pinned to `INVARIANT` and the MCS directory, the same variables
`CutRunner.RunExit` sets for a program, so the CLI runner, which has only the file, gives its programs the environment the
C# runner's get. And both read the exit status BEFORE the report: a run
that did not exit zero is never a match, however its report reads (`NistRunner.Run` fails it;
`guard-verdict.sh#guard_output_verdict` scores a matched report from such a run `RUN FAILED — REGRESSION!`, or a RUN
NO-VERDICT when it timed out, was killed or gave no diagnostic); a row `corpus.tsv` declares TERMINATES is scored by
its termination instead.

### 1.3 Guard scripts (bash, Linux, over the `cobol` CLI)
⛔ **The NIST leg drives `cobol` (`src/WiseOwl.Cobol.Cli`)** and no other compiler. A guard that
drives a binary lacking `WiseOwl.Cobol.Compiler`, the Roslyn code generator that IS the product, is structurally blind to
every codegen defect and reports a true statement about the wrong thing. There is ONE guard and ONE runner of NIST programs:
a serial twin that ran every program in one shared directory let a program meet the files of those before
it, and was retired.
- `scripts/guard-compiler.sh` — ⭐ the ONE place that answers "which compiler is this guard measuring?". `guard_assert_compiler_identity`
  reads the resolved CLI's own `.deps.json` and REFUSES to run when the closure lacks `WiseOwl.Cobol.Compiler`, so a path typo,
  a stale bin directory or a project rename never silently points the guard at another binary.
- `scripts/guard-compile.sh` — the compile invocation, written once (`cobol` takes the test name as `--nist NAME`; its parser
  binds the next token, so `--nist prog.cob` would consume the SOURCE).
- `scripts/guard-fast.sh` — THE NIST guard: builds the CLI under test, compiles the population (and, under a `GUARD_TESTS`
  subset, the subset's declared predecessors), runs EVERY PROGRAM AS ITS OWN JOB across the cores and diffs against
  `tests/nist/valid/` (the `divergent` goldens included, since those are exactly what the compiler must reproduce; a
  `TERMINATES` row must instead end on its declared condition), then audits every verdict ABSOLUTELY against the manifest
  (`guard-nist-audit.sh`) and runs the golden-cleanliness sweep. Every summary line names the compiler: `=== NIST (cobol): … ===`.
- `scripts/guard-run-group.sh` — the one runner: each named program in its own clean scratch directory after exactly its
  declared predecessors (NistRunner's rule); runs the per-test EVIDENCE RULES that `guard-verdict.sh` holds (§3.10).
- `scripts/guard-nist-audit.sh` — the population, manifest and expectation audit; `scripts/guard-population.sh` — the ONE
  shell reader of the manifest (the population, the chain predecessors and the `TERMINATES` rows).
- `scripts/guard-verify.sh --self-test` — the guard's instrument self-test, run by `guard-fast.sh` before it measures
  (§3.10).
- `scripts/version-continuity-sweep.sh` — INV-1: one warm `cobol check-batch` over ~350 programs × 4 editions (no Roslyn),
  fails on any `BREAKS`.

**NIST is measured twice, by two paths, and they are ONE POPULATION.** `NistDifferentialTests` (6 partitions) drives
`CompilerDriver` IN-PROCESS over the 364 green and divergent rows on both OSes; `guard-fast.sh` drives the `cobol` CLI as a
separate process over the whole 376-program in-scope corpus from bash on Linux. Neither subsumes the other (one covers the
library API and Windows, the other the shipped exe, the CCVS chain-isolation model and the compile+run health of the
golden-less programs), and both derive their population AND expected verdict from `tests/nist/corpus.tsv`;
`guard-nist-audit.sh` checks it per program on every guard run.

### 1.4 CI (`.github/workflows/build-and-test.yml`) — the build and the test populations, behind ONE required check

Triggers: `pull_request` and `merge_group` into main, `push` to main, and `workflow_dispatch`. A pull request's run is
cancelled when its head moves; a push run never is. Main's ruleset requires a pull request, the merge queue and the
`ci-gate` check on the merge group (DESIGN-landing-pipeline.md).

- **`changes`** decides whether the matrix runs, by three rules: never on a pull request (the merge group tests it on top
  of main); always in a merge group or a dispatch; on a push to main only when no green non-PR run of this workflow
  already tested that commit (the merge queue advances main to the commit its group tested, so the matrix is not paid for
  twice; a pull request's own `ci-gate` is attached to its head commit and is never read as a verdict on the matrix).
  When the matrix runs it plans each leg with `scripts/ci_plan.py plan` (§3.14.14): the leg's configuration, its test
  assemblies and the generated targets they need.
- **`linux-generate` / `windows-generate`** make the plan's generated targets (the conformance suite's manifests) once,
  for every shard of the leg.
- **`linux-shard` (16) and `windows-shard` (8)** each build the solution (TreatWarningsAsErrors) and run every test
  assembly of the plan with `WISEOWL_COBOL_SHARD=k/N`; the test framework (tests/_shared/Gate/GateShard.cs) deals each
  shard the classes `tests/_shared/test-weights.json` assigns it. Linux also re-runs the NIST goldens byte-exact at
  `--std 2023 --permissive` (INV-1-strong, VERSION_TEST_MATRIX_DESIGN §8). Every `dotnet test` step writes a TRX, and the
  job uploads it with the harness log through `./.github/actions/upload-results` (retried; an upload never decides a
  verdict).
- **`ci-gate`** is the check main's ruleset requires. It reports on every run (`if: always()`), passes only when every
  job it needs is `success` or `skipped`, and checks that the shards together ran the discovered population exactly
  once per OS and assembly (`scripts/test_population.py check`, INV-1-strong's cases included).
- **`supersede`** cancels the merge-group runs the queue replaced (continue-on-error: it never decides a verdict). It
  runs on `merge_group` only and is the one job granted `actions: write`.
- **`toolchain-cache` / `package-cache`** save the toolchain, NuGet packages and the GnuCOBOL testsuite tarball under
  main on a push; every other job only restores them.

Every job states `timeout-minutes` and begins with a checkout retried once.

### 1.4a The nightly (`.github/workflows/nightly.yml`) — the compiler tests too slow for every merge

A scheduled run of main (09:17 UTC) that blocks nothing; each job is independent. `guard`: the NIST corpus through the
`cobol` CLI (`scripts/guard-fast.sh`). `suite-85`: WiseOwl's 1985-suite results against their per-test record
(`conformance-suite/harness/measurements.py verify`), both OSes. `differential`: the GnuCOBOL differential, every
accept/reject verdict compared per case with the committed baseline (Windows).

### 1.5 Discovery
`conformance-suite/harness/generate.py --check` refuses every on-disk file no test declares (it replaced the corpus's
`Manifest_CoversEveryProgram_NoOverlap`), so no case goes silently undiscovered.

---

## 3. The mechanisms

### 3.0 Guiding principle: three neutrality nets, ranked
A change to the compiler is behavior-neutral iff, in order of authority:
1. **Output goldens** (primary, spec-anchored): NIST `valid/*.txt`, the conformance suite's `.out` files and the negative
   `.err` expectations. They are the ISO-conforming expected results and stay byte-identical across a refactor.
2. **Diagnostic goldens** (primary): every emitted diagnostic (code, message, location) for a fixed corpus of positive and
   negative programs is snapshotted; a refactor does not change the diagnostic surface.
3. **Emitted-C# snapshots** (secondary, reviewed): the generated `.g.cs` for a representative program set is snapshotted. A
   pure reorganization leaves it byte-identical; a deliberate change of emission form RE-BASELINES it with explicit review,
   and net (1) proves the re-baseline preserves behavior. The runtime version a module records (`CobolRepository`,
   `EnsureRegistered`) is the package version, which every runtime major bump raises (DESIGN-external-repository.md §15.4):
   the snapshot holds it as `{RUNTIME-VERSION}`, substituted only where it is the runtime's own version, so a bump
   re-baselines nothing and an emitter stamping any other version still diffs.

Nets (1) and (2) fail their tests on any difference. Net (3) fails its test on any difference too, and its snapshots
are rewritten only by the switch of §3.3.

### 3.1 Test project taxonomy
The projects of section 1.1 live under one namespace root `WiseOwl.Cobol.Tests.*`. `ConformanceSuiteTests` is the one
suite runner (it replaced `CorpusRunnerTests`), and no test compares against a live second compiler.

### 3.2 The green-corpus single source of truth: `tests/nist/corpus.tsv`
ONE declarative manifest, consumed everywhere.

```
# tests/nist/corpus.tsv — the ONE list of NIST programs and their status.
# name  suite  status         chain-preds(space-joined, '-' if none)   golden(valid|none)   note
NC101A  NC     green          -                                        valid                first NC program
ST103A  ST     green          ST101A ST102A                            valid                SORT USING/GIVING chain
IX999Z  IX     pending        -                                        none                 not yet compiling
```

- `status ∈ {green, pending, divergent}`. `green` ⇒ a `[Theory]` row asserting golden match. `divergent` ⇒ also
  asserted, but the golden departs from the output first recorded for it (an ISO re-baseline, a CCVS defect or a
  declared termination) and the note carries the ISO citation. `pending` ⇒ catalogued, not asserted (the mass-red
  guard).
- `chain-preds` is the chain table `NistDifferentialTests` and the guard's program runner read: a program runs in its
  own clean directory after exactly its declared predecessors, so no order carries a chain. The runner
  runs those predecessors ungraded and, like `NistRunner` (`[chain p] …`), never grades a consumer over a predecessor
  that did not run to a normal end or has no compiled program: the consumer's verdict is that failure, named, under
  the §3.10 evidence rules (`guard_predecessor_verdict` / `guard_predecessor_compile_verdict` in
  `scripts/guard-verdict.sh`).
- `NistDifferentialTests` reads `corpus.tsv` via `[MemberData]`, NOT a hand-maintained `[InlineData]` list.
- The bash guard reads the same file for its population (the asserted rows plus their declared predecessors) and its EXPECTED verdicts: a plain
  `divergent` row expects `MATCH` (the golden IS the ISO-conforming output WiseOwl COBOL must reproduce).
  ⛔ **A fact about the rows is DERIVED, through one reader** — `scripts/guard-population.sh`, sourced by
  `guard-fast.sh`, `guard-run-group.sh` and the audit. A hand-written list of the divergent names in the guard, beside the manifest, would be three writings with no comparison and would drift; the one-reader rule holds.
- ⛔ **A `divergent` row whose note begins `TERMINATES EC-<NAME>` is the other kind**: its golden
  records a run that continued past a fatal I-O status nothing covers, and WiseOwl COBOL's ISO §2023:9.1.13.1 choice
  (Annex A.1 item 103) ends the run unit there. The run must exit non-zero on that condition (`TERMINATES <EC>`, scored
  by `guard-verdict.sh#guard_termination_verdict`, called by both runners). From COBOL-2002 on the report names the whole
  exception-name. COBOL-85 has no exception conditions, so its report names the I-O status and file alone, and the run is identified by the condition's COBOL-85 status class: the first status digit
  §2023:9.1.13.1 corresponds to it, among 1985's critical classes 3, 4 and 9 (§1985:VII.1.3.5 p3), so
  EC-I-O-PERMANENT-ERROR is a 3x and EC-I-O-LOGIC-ERROR a 4x, and the report names no `EC-`. The rule is
  `CorpusManifest.Cobol85StatusClass`, read by `CorpusManifest.AssertAbnormalEndNames` (the one C# reading of the
  report); the guard, which always compiles at the NIST edition (85), reads its tabulation `GUARD_TERMINATES_CLASS_85`
  in `guard-population.sh`. The shell reader of the marker is `guard-population.sh` (`GUARD_TERMINATES_MARKER`,
  `guard_terminating`), which the audit also asks; the C# reader is `CorpusRow.ExpectedTermination` (used by
  `NistDifferentialTests`).
- `CorpusManifestTests` checks the manifest against the disk: every `tests/nist/programs/*.cob` is listed; every `green`
  row has a `valid/<name>.txt`; every `divergent` row has a non-empty note containing a `§` citation.

Adding a green program is a one-line manifest edit.

#### 3.2.1 The written-file goldens: the net grades EVERYTHING a CCVS program writes
`tests/nist/valid/<TEST>.txt` is the program's REPORT: its print file (`<test>.txt` in the run directory), or its
stdout when it has none — the whole discovery rule, with no "first `*.txt`" or `print-file.txt` guess. The report is
one file of the run, and the differential reads every file of the run: RW104A's report-writer output (`xxxxx049.txt`) lost a
field's COLUMN under `--permissive` while `rw104a.txt` stayed byte-identical, and a differential that read only the report would be green over it.

So **every file the program WROTE** — created or modified since just before it ran, which excludes the compiler's
artefacts and a chain predecessor's files — plus its console output beside a print file or after an abnormal end (`(stdout)`) is
compared with `tests/nist/valid-files/<TEST>/<file>`, and the two sets must be EQUAL: a file written with no golden,
a golden not written and one different byte are each red. 150 programs write one or more: the sequential,
relative and indexed files of the SQ/RL/IX/ST/SM/IC families, the OBSQ chain, the RW report files. The next
program that writes a second file is graded with no change anywhere.
- **Two arms, one rule.** `NistRunner`/`NistOutputs` (`tests/WiseOwl.Cobol.Tests.Conformance/NistRunner.cs`, graded by
  `NistDifferentialTests`) and `guard-verdict.sh#guard_files_apply` (called by `guard-run-group.sh`, so the nightly
  `guard` job grades the same files).
- **Bytes, not text.** The files are compared byte-for-byte (`-text` in `.gitattributes`): a sequential or relative
  file has no line terminator, an indexed store is binary. They hold WiseOwl COBOL's own file format (the standard
  leaves the storage layout to the implementor, ISO §2023:13.18.43.4 GR2); the standard-defined content is what the CCVS
  program reads back and reports in its print file. Two exceptions, each because the HOST decides the bytes: a TEXT
  file (only tab, line feed, form feed, carriage return and printable ASCII) is compared with each CR LF taken as LF,
  because a line sequential file ends its records with the host's newline (DOC-A.1-114; ISO §2023:12.4.5.10.3 GR2, "an
  implementor-defined line delimiter") — RW101A to RW104A's report files are CR LF on Windows and LF on Linux, and the
  goldens hold LF — while a lone CR is record data and still counts, and a BINARY file is never normalized, so a
  newline translation in a record file is a difference. And `(stdout)` is compared on the acceptance basis (the
  console's line ends are the host's too: carriage returns dropped, per-line trailing spaces stripped, trailing
  newlines ignored, and a console of only blanks printed nothing and is no written file). `NistOutputs.Canonical`,
  `NistOutputs.StdoutBasis` and `guard-verdict.sh#guard_canonical_into` are the one rule in its two arms.
  `guard_files_apply` has its own failure modes, each a `FILES NO-VERDICT` and never a pass or a difference: a missing
  run directory or marker, a `find` that fails, a canonicalization that fails.
- **The population includes the 15 guard-asserted `pending` rows.** `OBSQ1A` and `SQ106A` … `SQ227A` have a golden and
  were run by the guard only; the differential now runs them as green rows (they match on both hosts).
- **Re-capture** after a deliberate format change: `WISEOWL_COBOL_UPDATE_NIST_FILES=1 dotnet test … --filter
  NistDifferentialTests` rewrites `tests/nist/valid-files` (§3.3's table).
- **A `TERMINATES` row is graded for files too** (the owner's requirement that the abnormal paths are covered as fully as the success paths). Its run ends abnormally by declaration, and what it had written by then — the closed data files, the print file, the console output — is graded with the same rule: a run that exits non-zero has NO report to separate out, so `NistRunner` returns every file it wrote (print file included) and its console output whenever it printed anything (`NistRunResult.Written`), and `guard_files_apply` is called with an empty report name on the termination arm. ST146A is the witness: `xxxxx014.txt` (SQ-FS1, closed before the end), `xxxxx015.txt` and its partial `st146a.txt` have goldens. `NC401M` terminates before it writes any file, so it has no directory.

### 3.3 The characterization harness (`WiseOwl.Cobol.Tests.Characterization`)
The behavior-neutrality proof for refactors. `CharacterizationCorpus.cs` discovers `tests/characterization/**/*.cob` (with a
per-file `.std` directive); `positive/*.cob` compile clean and have their emitted C# snapshotted, `negative/*.cob` must
diagnose and have their diagnostic list snapshotted. The snapshots are the committed `Snapshots/*.diag.txt` and
`Snapshots/*.g.cs.txt`.

- `DiagnosticSnapshotTests` compiles each program, formats its diagnostics deterministically
  (`{code}\t{severity}\t{line}:{col}\t{message}`) and asserts equality with `Snapshots/<name>.diag.txt`.
- `EmittedCSharpSnapshotTests` emits the C# for each positive program and asserts equality with `Snapshots/<name>.g.cs.txt`
  (line endings normalized). Roslyn is NOT invoked: it snapshots the emitter's output string, which is cheap and
  deterministic.
- **Re-baselining.** Each switch below, set to `1`, makes its class rewrite its recorded file from the current
  compiler instead of comparing; CI never sets one, so CI always compares. A switch is meant for a filtered
  `dotnet test` of its one class:

  | Switch (`=1`) | Class | Recorded file |
  |---|---|---|
  | `WISEOWL_COBOL_UPDATE_SNAPSHOTS` | `EmittedCSharpSnapshotTests` | `Characterization/Snapshots/*.g.cs.txt` |
  | `WISEOWL_COBOL_UPDATE_SNAPSHOTS` | `DiagnosticSnapshotTests` | `Characterization/Snapshots/*.diag.txt` |
  | `WISEOWL_COBOL_UPDATE_LISTING_SCHEMA` | `ListingJsonSchemaDriftTests` | `src/WiseOwl.Cobol.Listing/Json/listing-v1.schema.json` (also decide the schema version, DESIGN-listing.md 7.3) |
  | `WISEOWL_COBOL_UPDATE_NIST_FILES` | `NistDifferentialTests` | `tests/nist/valid-files` |

### 3.5 Diagnostic-code registry
The compiler's diagnostics are a first-class catalogue, `DiagnosticCatalog` (`src/WiseOwl.Cobol.Editions/Diagnostics/`): each
rule has a `DiagnosticDescriptor` (`Code`, a stable `Id`, `Severity`, `Title`, `IsoSection`, `SuppressKey`), so the version matrix, `--suppress` and per-rule tests key on an address instead of a literal.
`DiagnosticCatalog.All` reflects the public descriptor fields, so a new descriptor needs no hand-kept list.
- Every descriptor has a unique `Id`, and codes are unique outside the declared split families.
- `docs/DIAGNOSTICS.md` is a RENDERED view (`pwsh scripts/gen-diagnostics-doc.ps1`, §3.17.4), never committed.
- The diagnostic goldens of net (2) key on these stable codes.

**The wire encoding of a diagnostic is part of the diagnostic**. A message carries its ISO citation, so it
carries non-ASCII (`(ISO §2023:11.10.3 SR5–6)` holds U+00A7 and U+2013). `WiseOwl.Cobol.Runtime.IO.StandardStreams.EnsureUtf8()` is
the ONE place that rule is written, and BOTH process entries call it: `Program.Main` in the CLI before it parses an argument,
and `ProgramTable.RunModule` for a compiled program's `Main` (never a host entry such as `RunMain`, whose host owns its
console). No golden can see a violation: the corpus runner matches `.err` files on a pure-ASCII code
substring and the harness decodes every capture as UTF-8. The witness is therefore a BYTE assertion through a redirected
stream, `CliDiagnosticEncodingTests`, which drives the CLI from a console forced to cp437 on Windows and FAILS if that code
page was not actually in force (a child with no console inherits .NET's UTF-8 default and would pass on a broken build).

### 3.10 THE VERDICT-EVIDENCE INVARIANT

> **A missing observation is not a negative observation.** Every harness in this repo produces verdicts about
> the compiler. Each of them had the same defect, and each of them had it silently: an outcome the harness
> *failed to observe* was folded into a bucket that means *the compiler did something wrong*. This section is
> the design rule that closes the class, and every harness below implements it.

**The rule.** A verdict about the compiler is produced ONLY from an observation the harness actually made.

| verdict | the evidence it requires | with nothing else |
|---|---|---|
| ACCEPT / compiled | the process exited 0 **and** the artifact it claims to have produced exists | NO-VERDICT |
| REJECT / compile failed | the process exited non-zero **and** emitted at least one diagnostic line | NO-VERDICT |
| RUN, for MATCH / DIFF | the program **ran to completion** — not killed, not timed out, not failed to launch — and a non-zero exit carries a **diagnostic**, exactly as a rejection must | NO-VERDICT |
| COMPARE, for MATCH / DIFF | output that **exists and has bytes**, and a comparison that **completed**: the normalization ran to the end and `diff` reported *same* or *different*, never *could not tell* | NO-VERDICT |
| *(no line at all)* | — | ⛔ NO-VERDICT, and LOUD: a missing verdict is a failure, never a subtraction |

⚠ **All THREE arms, not two.** The compile, run and COMPARE arms each read a non-zero exit by its evidence: a non-zero `diff` exit does not mean "not this file", and a report **byte-identical to its golden** is never scored `DIFF — REGRESSION!`. Two arms hardened and one left is this repository's most reproducible defect
shape; when a rule has arms, count them.

A NO-VERDICT is never MATCH and never REGRESSION. It is an explicit statement that the run learned nothing,
and it fails the run as UNRESOLVED so it gets read rather than absorbed.

**Five corollaries, each earned by a defect.**

1. **Assert the POPULATION, not just the failure count.** A verdict computed from the results that *arrived*
   cannot see a program that produced none — losing one lowers MATCH and still passes. `guard-fast.sh` printed
   `=== ALL GREEN ===` at 352 MATCH against a 353 baseline exactly this way. Every iterating harness asserts
   that its results are a **partition of its declared population**: one verdict per member, no strays.
2. **Compare against a COMMITTED MANIFEST, never a remembered number.** "353 MATCH" was a fact in a document.
   The expected verdict of every NIST program is *derivable* — `tests/nist/corpus.tsv` status/golden columns
   crossed with the population — so `scripts/guard-nist-audit.sh` compares per-program and self-updates the
   moment a golden lands. It also cross-checks the manifest against what is on disk, so a golden that vanishes
   cannot quietly turn its program into an expected `NO BASELINE`.
3. **Prove the instrument can fail, and prove it fails for the right reason.** `--self-test` on the audit runs
   eleven synthetic runs each built to break exactly one check, and asserts each produces *its own named
   finding* — the first draft had two cases "passing" because an unrelated bug had already reddened the
   control. `gnucobol_differential.py` runs an **evidence control** at startup (one program that must be
   accepted, one that must be rejected *with a reason*) and refuses to score anything if this build cannot be
   told apart, because `has_evidence` would otherwise reclassify every genuine rejection as a lost result.
4. **⛔ THE POPULATION A CLAIM IS ABOUT MUST BE THE POPULATION THE INSTRUMENT OPENED — and two instruments
   answering about "the corpus" must not each define it**. Corollary 1 makes a harness assert
   its OWN declared population; it says nothing about whether that declaration matches the corpus the claim is
   written about. The differential defined its 1,323 cases inline in a `ProcessPoolExecutor` worker, so every
   reachability sweep had to re-invent the same noun and re-invented it as `find … -name '*.cob'` — which
   returns **two files** over a tree whose programs are `AT_DATA` heredocs inside `.at` wrappers. Two sweeps
   therefore proved a shape absent from a corpus a later run then found it in, twice. The rule: **one executable
   definition of a population, called by every reader**, a per-population count PRINTED on every run so a
   contribution of two files cannot be reported as a corpus.
   And a population that cannot be measured is not a population of zero — `corpus_sweep.py` REFUSES to report
   hit counts when its population check fails, because the clean zero from a reader that opened nothing is
   indistinguishable from evidence of absence.
5. **⛔ THE COMPARISON IS AN OBSERVATION TOO — and the plumbing that carries it must not be able to lose data
   silently**. Corollaries 1–4 are about the SUBJECT (did the program run, was the population
   whole). This one is about the INSTRUMENT'S OWN WIRING. The NIST guards compared with
   `diff <(normalize golden) <(normalize actual)`, so both sides arrived over a `/dev/fd/N` process
   substitution. A short delivery there is **indistinguishable from a difference**: `diff` prints nothing on
   stderr and reports *different* over input that is identical. Measured: the compare alone, hammered 3000×
   at `-P32` with nothing else running, never failed; the same loop under the battery's concurrent `dotnet`
   load failed **1 in 640**, and battery #43 lost that coin flip at 1 in 376. The rule: **a verdict-bearing
   comparison reads REAL FILES whose writes have completed**, checks the normalization's own exit status, and
   distinguishes the comparator's *"different"* (exit 1) from its *"could not tell"* (anything else). Detecting
   the loss is not enough — remove the mechanism that can lose it
   (`guard-verify.sh` fails on any `diff <(…)` / `comm … <(…)` in a verdict path). The same reasoning retired
   the last one in `guard-fast.sh`'s lost-result computation, where a short read would have shrunk the set of
   programs to re-observe.

**Where it is implemented.**

| site | what it does now |
|---|---|
| `tests/_shared/ProcessObserver.cs` | **THE one child-process observer.** It replaced seven copies of "start `dotnet`, wait N s, return whatever came back". A run that does not complete raises `HarnessNonObservationException` and never returns partial output for a caller to compare. It retries **once, serialized**, first: that re-attempts a measurement that did not complete, not a failed assertion. A process a test holds open (`tests/_shared/LiveProcess.cs`, a file-lock holder) is started by the same rule: `LiveProcess.StartExpecting` takes its first stdout line, printed before the test sent it anything, and a first line that does not come within the unit kills it and starts it once more under the observer's retry gate; a second miss is the non-observation, and every live non-observation names its tree's processor time and live processes and the host's load (a holder that answers in under half a second alone was silent for the whole unit under three concurrent test hosts). A tree killed at its budget has not necessarily ended: the wait after the kill is read, a process of the tree still alive makes the attempt `ProcessOutcome.SurvivedKill` (every survivor named in the detail and carried held, a handle or an id with its start time, never a bare id), and the retry waits for them on that hold (`SurvivorWaitMs`) before it restores the run directory, or raises the non-observation naming them. A tree that ended with its output still open `DrainWaitMs` (5 s) later, a process outside it holding a pipe, is `ProcessOutcome.OutputHeld`, a non-observation naming the pipe's holders. A caller that runs a PROGRAM in a directory names it (`runDirectory:`), and the retry starts from the state that directory had before the first attempt (`RunDirectoryState`; a larger file the killed attempt changed makes the retry a non-observation, never a measurement over another input). **The budget is a rule over the WORK, never one fixed number** (`tests/_shared/ObservationBudget.cs`): one harness unit (120 s, `WISEOWL_COBOL_RUN_TIMEOUT_MS`) for the observed process plus one per serial round of the child processes it runs, `1 + ceil(children / parallel)` units. A program that waits on its own clock by design states the wait, which is ADDED to the units and never multiplied (`ObservationBudget.OneProcessWaiting`): CCVS CM102M's three 30-second ACCEPT FROM TIME delays (90 s) are now part of its budget, which is a budget that says what the program does, not an explanation of why it was killed at 120 s on GitHub's Windows runners: that stall (31 s of CPU, then off the processor on an idle host) is UNEXPLAINED and open. A timeout reports the budget, the work it covered, the tree's processor time and live processes, the host's load across the attempt and the durable-flush time of its run volume (`HostLoad.Describe`, `HostLoad.DurableFlushLine`: CM102M makes 544 durable device flushes, so a slow volume stalls it off the processor), so load is told from a hang and a hang from a slow disk (a hypothesis for CM102M, not yet read off a runner). What a killed process had written by then goes to the observation log as one `KILLED-TAIL` record, the last 40 non-blank lines of each stream, a line over 400 characters cut to its END, with each stream's character and line counts (`ProcessObserver.KilledTail`; both streams are drained into buffers the timeout reads while the child still runs, each on a thread of its own (`tests/_shared/StreamPump.cs`, THE way the harness reads a child's stream; `LiveProcess` and every test that starts a process use it, never a thread-pool read, which a test host's blocked pool can stall until the child hangs in a full pipe)), never to the caller: a hung build's tail names the target it stood in. BEFORE the kill, the timeout arm also captures WHERE the child waits (`tests/_shared/HungChildStacks.cs`): every managed thread's stack of every process of the child's tree (the tree's members, `ChildTree.Live`, so a grandchild whose parent has exited is read with the root; on Linux, Yama's ptrace scope 1 lets the host read only its own descendants, and an orphan the kernel has given to another parent is named with the reason it was not read), read through ClrMD (`Microsoft.Diagnostics.Runtime`, the one package the linked `_shared` sources add) into a `hung-stacks-<pid>-<tick>.txt` (the first member's id) beside the observation log, bounded in time (`CaptureBudgetMs`), frames and file size, named with its top frames in a `KILLED-STACKS` record and in the observation's detail; a capture that fails says so in that line and never hides the timeout. Every retry and non-observation is appended to `WISEOWL_COBOL_HARNESS_LOG`, which the local test runs, every CI test step (`scripts/test_linux_gate.py`) and the Linux reproduction tool point into their results directory; CI uploads it with the TRX, so the rate is measurable and a CI non-observation is readable afterwards. **Every child is the root of a tree of its own** (`tests/_shared/ChildTree.cs`, the one launcher this observer and `LiveProcess` start through, which also adopts the Windows pseudoconsole's child `WindowsPseudoConsole` starts suspended; `DESIGN-landing-pipeline.md` §3.3): on Windows a kill-on-close job of its own that the child enters before its first instruction (started suspended, assigned, resumed) and whose one handle is the host's, so a child that makes a job of its own is still in it and the host's death, however it comes, kills the tree; on Linux what `/proc` reads: the group the child leads, every process whose environment carries the tree's mark (`JobMark`, the scripts' process job's `WISEOWL_PROCESS_JOBS`) and every descendant of a member, so a member in a session of its own is still in it. The observer measures, kills and waits for the tree, and a file read after it (`tests/_shared/HeldFile.cs`) that another process still holds is a non-observation naming the holder. A dead host takes no tree with it on Linux, by decision. |
| `scripts/guard-nist-audit.sh` | The population + manifest + expectation audit, consumed by the guard so the rule is written once. A plain `divergent` row expects `MATCH` and a `TERMINATES` row expects `TERMINATES <EC>`, the second set asked of `guard-population.sh`; a verdict word it does not know (the retired `LEGACY DIVERGENT` included) is an UNRECOGNIZED finding. `--self-test` proves all sixteen checks can fail, including the two `divergent` arms and the five TERMINATES arms. `guard-fast.sh` runs it, with `guard-population.sh --self-test` and `guard-verify.sh --self-test`, before every guard run. |
| `scripts/guard-compiler.sh` | ⭐ **THE one answer to "which compiler is this guard measuring?"**: `cobol`. `guard_assert_compiler_identity` reads the resolved CLI's own `.deps.json` and REFUSES to run when the closure does not contain `WiseOwl.Cobol.Compiler`. Earned by the guards hard-coding the legacy CLI, so `guard NIST: 353 MATCH` measured the ORACLE for the whole rearchitecture and battery #58's NC215A wrong answer was invisible to it. `guard-verify.sh`'s self-test proves the refusal fires on synthetic manifests. |
| `scripts/guard-compile.sh` | The compile invocation for one NIST program, written once (`cobol` needs `--nist NAME` because its parser binds the next token). Called by the guard's parallel compile and its serial re-observation retry, two call sites that would otherwise each have had to be kept in step by hand. |
| `scripts/guard-verdict.sh` | ⭐ **THE evidence rules for the NIST guard, written ONCE and sourced by its one program runner** (`feedback_one_rule_one_place`). `guard_compile_verdict` (compile arm), `guard_output_verdict` (run + compare arms: normalization, candidate resolution, the FAIL*/footer rules, the verdict), `guard_preserve` (keep a non-MATCH's evidence). It reports through `GUARD_VERDICT` / `GUARD_CLASS` (`match` · `regression` · `no-verdict`) so each caller keeps its own recording and counting, and every function is option-local (`local -`) and returns 0: a scoring routine that can abort a `set -e` caller is not a scoring routine. **The comparison materializes both normalized sides into real files** — corollary 5 — and reads `diff`'s exit status explicitly. |
| `scripts/guard-baselines.sh` | ⭐ **THE baseline-cleanliness audit, written ONCE and called by the guard** (`feedback_one_rule_one_place`). Empty / `FAIL*` / non-zero-footer baselines are refused, unless the program is declared `CCVS-DEFECT` in `tests/nist/corpus.tsv`. The complement is audited here too (a declaration with nothing to describe is a defect). Exits with the FAILURE COUNT, so each caller keeps its own aggregation. |
| `scripts/guard-run-group.sh` | ⭐ **The ONE runner of NIST programs**: each named program in its own clean `mktemp` directory after exactly its declared predecessors. A serial twin, `scripts/guard.sh`, carried a COPY of the rules "kept character-for-character in step" by prose — which had already drifted (one `normalize()` had a `[ -f ]` guard, the other did not) and kept both copies of the compare-arm hole — and ran every program in ONE shared directory, so IX115A graded over the `tf024.txt` IX114A fenced; it is retired, and `guard-verify.sh` fails on any other guard script that runs a NIST program. Compile diagnostics are captured (`<TEST>.compile.log` + `.compile.rc`) instead of `/dev/null`; the run is bounded by `timeout` and its exit status kept instead of `\|\| true`; **any non-MATCH's report, streams and both normalized sides are copied into a run-scoped forensic directory** before the program's dir dies with it (attributing battery #43 cost hours because that directory was already gone). |
| `scripts/guard-fast.sh` | THE NIST guard. Runner stderr captured instead of discarded (a runner could die and take its verdicts with it in silence); the audit decides `ALL GREEN`. ⛔ **FULL FAN-OUT IS KEPT AND THE LOST OBSERVATIONS ARE RE-TAKEN INSTEAD** — capping `-P` would pay for the damage on every run to protect against something the evidence rules now DETECT. Contention cannot corrupt a verdict, only lose one, so step 3b re-runs serially just the lost programs and the members that declare one of them as a predecessor. See this table's isolation row below. |
| `scripts/guard-fast.sh` isolation | ⭐ **Every program is its own job**: its runner gives it a clean directory and runs its DECLARED predecessors (`corpus.tsv` `chain-preds`) there first, so no grouping and no order carries a chain, and a non-predecessor cannot touch a consumer's file at all. It replaced the chain graph's connected components (332 groups over 376 programs, each serial in one directory), which had replaced a hand-written "these six suites run serially" list. Justified by evidence, not guessed: `NistDifferentialTests` runs every asserted program in a per-program directory with only its declared predecessors and is green. A missing predecessor edge shows as a consumer DIFF, never a false green. The leg is throughput-bound on `dotnet` cold-start, not tail-bound; the isolation is kept for correctness and to retire a hand-maintained list, not for speed. |
| `scripts/guard-verify.sh` | `--self-test`, run by `guard-fast.sh` before it measures. **The evidence-rule witnesses** — synthetic runs through the REAL `guard-run-group.sh` over a fake repo root with `dotnet`/`diff` shims on `PATH` and a fake `corpus.tsv`, one rule per case, no corpus and no compiler: absent report → NO-VERDICT, 0-byte report → NO-VERDICT, `diff` forced to exit 2 → NO-VERDICT, `rc≠0` with empty stderr → NO-VERDICT, **a genuinely wrong report → REGRESSION** and `rc≠0` *with* a reason → REGRESSION (the discriminators, without which the fix could turn every regression into a NO-VERDICT and look green), plus the compile arm, the FAIL*/footer rules, the written-files and termination arms, the forensics, **the run directory** (a consumer is not corrupted by a non-predecessor that wrote its file, and gets its declared predecessor's file when run alone — both red against a shared-directory runner — with a discriminator proving the consumer needs the file) and the structural checks (no process substitution in a verdict path; one copy of the rules; one runner of NIST programs). Re-run them against an old runner with `GUARD_GROUP_RUNNER=<old copy>`. |
| `scripts/gnucobol_differential.py` | A rejection needs a non-zero exit **and** a diagnostic; an acceptance needs the artifact. Evidence-free compiles are retried once and then bucketed `NO_COMPILER_EVIDENCE`, which counts as a harness failure and is **named for re-run**, never folded into a divergence bucket. Its population is not its own: it filters with `gnucobol_extract.differential_cases()` before dispatch, so `len(payload)` IS `cases run` and the corpus has one definition. |
| `scripts/gnucobol_extract.py` | **THE external-corpus population, as an API** — `primary_source` (the one "is this a case" predicate, returning the `(member, compile-check)` pair the caller actually needs so nothing re-derives half of it), `differential_cases` (the 1,323), `iter_programs` (the 1,611 COBOL members, what a sweep must read). Both readers call it; there is no second place to define the corpus. |
| `scripts/corpus_sweep.py` | The reachability instrument. The sweep prints a per-population count on EVERY run and refuses to report hit counts when its population check fails, because a clean zero from a reader that opened nothing is no evidence of absence. An absent corpus is a LOUD failure, never a skip. |
| `scripts/fetch-gnucobol-tests.ps1` | **THE fetch the external corpus depends on**. Extraction lands in a STAGING directory and is swapped in only after tar succeeded **and** the payload was verified (nothing is deleted before its replacement exists); the archive is named RELATIVE to its own directory, which neither GNU tar nor bsdtar misreads (⛔ `--force-local` is the wrong repair: bsdtar rejects it); and the tar is chosen by ATTEMPTING the work down an ordered candidate list rather than by trusting `Get-Command` (Git-for-Windows' GNU tar cannot read a `.tar.xz`). Every failure prints one `FETCH FAILED: <cause>` line and exits non-zero, and its callers surface it as `EXTERNAL CORPUS FETCH FAILED, POPULATION UNMEASURED`. |
| `scripts/external_corpus.py` | **THE one rule for obtaining the corpus in a tree**: present when `tests/external/gnucobol/tests/testsuite.src` exists, otherwise the fetch script runs there, and a fetch that exits non-zero, exits 0 with no corpus or cannot start is ONE named red, `EXTERNAL CORPUS FETCH FAILED, POPULATION UNMEASURED`. Every caller that runs the external corpus (`battery.sh`, `linux-gate.sh`, the cloud session hook among them) applies it. |

**What this does not claim.** The invariant makes a false GREEN and a false RED *visible*; it does not by itself
prove the battery is deterministic.

### 3.11 TEST-COLLECTION PARALLELISM — the partitioned-theory mechanism

> **A test CLASS is a scheduling unit, not just a namespace.** xUnit 2.9.2 parallelizes at TEST-COLLECTION granularity and
> by default **each test class is one collection**, so every test in a class, every row of a `[Theory]` included, runs
> SERIALLY ON ONE THREAD. A fat class caps an assembly's whole wall clock, and nothing in the normal output says so.

**The instrument.** `scripts/profile-test-parallelism.py <run.trx>` reads a trx and prints, per class, `tests / sum(s) /
span(s)` plus the assembly's average concurrency. Read the two time columns together: `sum ≈ span` means the class ran
serially and is a splitting candidate; `span << sum` means it was already spread across threads.

**The mechanism** — `tests/_shared/TestPartitioning.cs`, linked into every project under `tests/`. xUnit v2 offers two levers
and only one can split: `[Collection]` MERGES classes, so it never divides one. The naive class split duplicates the test
bodies, which is how a split rots, so the tests live ONCE in an abstract generic base and each partition is one line:

```csharp
public abstract class FamilyTestsBase<TSlot> where TSlot : ITestPartitionSlot
{
    public const int Partitions = 12;

    [PartitionedRowSource(nameof(Rows))]                  // the UNPARTITIONED set
    public static IEnumerable<object[]> AllRows() => …;

    public static IEnumerable<object[]> Rows() => TestPartitioning.SliceRows<TSlot>(AllRows(), Partitions);

    [Theory][MemberData(nameof(Rows))] public void TheTest(…) { … }   // written once
}

public sealed class FamilyTests_P0 : FamilyTestsBase<Slot0>;          // one line per collection
```

Row `i` belongs to slot `i % Partitions` — a STRIDE, not a contiguous block, because theory rows are ordered by construct or
program name and adjacent rows have correlated cost. ⭐ **Why it works:** static members of a CLOSED generic type are
per-type-argument, and xUnit resolves `[MemberData]` against `testMethod.DeclaringType`, which for a method inherited from
`FamilyTestsBase<Slot3>` is the *closed* type (proved with a standalone probe on xunit 2.9.2 / runner 2.8.2: 3 partitions
over 9 rows gave 9 tests; open-type resolution would have given 27 tests and 18 failures).

**⛔ The invariant.** A partitioned family FAILS OPEN: delete one partition class and the rows it owned are
never run, with no error and a smaller, plausible test count. So a family holds, as a multiset, exactly its row source:
the slot indices are {0 … `Partitions`−1} with no gap or repeat, no partition is empty over a non-empty source, each
partition holds its even SHARE (⌊rows/P⌋ or ⌈rows/P⌉, so no partition grows into the family's pole), and the union of the
partitions equals the source, each row once.

**⭐ How many partitions: the host's parallelism, never the row total.** A partition's time is its family's
time over `Partitions` (P), and the leg's ideal wall is the leg's time over the host's T workers, so a partition stays under
that wall while **P ≥ T × (the family's share of the leg's work)**. Neither side moves when a family grows with the leg. A
family's `Partitions` is therefore chosen from the test host's parallelism and the family's share, at or above its measured
floor (24 for the conformance suite, 8 for the optional-word sweep), and re-measured when the host or the shares change, never raised because rows were added.
**The CI shard is a host too**: a merge-group shard runs a 1/N deal of the population on a runner of T
processors, so its ideal wall is the population's time over N × T, and a partition stays under it while **P ≥ N × T × (the
family's share of the population)**; the floor is the larger of the two hosts'. The runner-drift comparison at 8 partitions
broke this (a third of the work, 8 shards of 4 processors: floor 11), and each partition was its shard's Conformance wall. No test bounds
the rows a partition holds: an absolute bound guarded nothing the floor and the share check do not, and it turned every
golden-adding change red once the suite crossed it.
- **A row is the smallest unit of work the theory can judge alone.** The share check balances rows, so it balances time only
  when rows cost about the same: the optional-word sweep's row is one SPELLING, not a whole format (a format of seven
  optional words is 128 compiles, 41–59 s).
- **The partition classes are written, not generated.** The count changes only with the host, and the suite's rows exist
  only at test time (`SuiteManifest` runs `generate.py` in the test process), while xUnit v2 makes a collection of a
  compile-time class.

#### 3.11.1 What is partitioned
| family | `Partitions` | notes |
|---|---|---|
| `VersionMatrixTests_P0 … _P11` | 12 | the continuity cells, once the lexer lock was removed (§3.14.5) |
| `NistDifferentialTests_P0 … _P5` | 6 | the 364 asserted programs |
| `ConformanceSuiteTests_P0 … _P31` | 32 | one partition per processor of the 32-way host, held above its floor of 24 |
| `OptionalWordSubsetDriftTests_P0 … _P7` | 8 | each an eighth of the SPELLINGS |
| `StorageFormNistEquivalenceTests_P0 … _P15` | 16 | slice-`[Fact]`s of the corpus |
| `RunUnitFileLockPairDriftTests_P0 … _P7` | 8 | 768 (sharing × open mode) pairs, 96 each |

Four serial classes have no row set to slice (their cases are different programs), so they are split into classes along the
cases themselves over one abstract harness holding the helpers: the keyed-store witnesses, 
`CommitRollbackRuntimeHarness`, `SequentialCommitControlHarness` and the `UsageInheritance` equivalence. The cut is made by
cost; a case added to a class grows that class alone, and a class that outgrows its share is split again at a test boundary.
Whole-corpus assertions stay OFF the partitioned base and run ONCE (`VersionMatrixTests`' catalogue facts, the
alternative-sign-convention test): an inherited `[Fact]` would run N times. A sliced
sweep keeps a POPULATION assertion per partition (its proportional share rounded UP), so a partition that silently stopped
binding goes RED instead of green-and-empty (§3.10 corollary 1).

**Per-row parallelism was measured against the partitions and not adopted**. On the
shared host the arm that collapsed the suite into one class under `Meziantou.Xunit.ParallelTestFramework` led by about 12 %
(p = 0.07); on a host reserved overnight, six alternated rounds measured 133.2 s (partitions, sd 5.8)
against 129.7 s (per-row, sd 4.0), 2.6 % and inside the noise: the shared host's lead was contention. Its four costs, each
witnessed, are what any future proposal must answer: (1) under xunit 2.9.2's default algorithm it is unbounded (1,720
threads in the first run; it needs `parallelAlgorithm: aggressive` to keep the cap); (2) it names its own
`[assembly: Xunit.TestFramework]`, and an assembly names exactly one (`GateTestFramework`, §3.14.3); (3) it schedules the long
pole last (the runner-drift comparison queued behind thousands of rows); (4) it removes the bound on a heavy family (three
NIST rows of one partition ran together at 52–56 s each against 12–24 s). The remaining levers reduce the WORK (§3.12).

#### 3.11.2 ⛔ Filters must key on the METHOD, never on `Class.Method`
A partition class is `VersionMatrixTests_P0`, so `FullyQualifiedName~VersionMatrixTests` still selects it, but
`~VersionMatrixTests.Cobol85Program_…` can never match `VersionMatrixTests_P0.Cobol85Program_…`, and **vstest answers a filter
that matches nothing with a SILENT GREEN**. A filter that must survive a re-partition keys on the method name alone, which is
unique in the tree (INV-1-strong's `~NistProgram_MatchesGolden` is one); the population check (§3.14.4) catches this class of
error for every whole-assembly run.

### 3.11.3 THE HOST-WIDE CHILD BUDGET — one semaphore over every child process

**The defect it closes.** The partitions of §3.11 run side by side, and the runner-drift comparison's 32 partitions each started
`conformance-suite/harness/run.py` with `--jobs min(ProcessorCount/2, 8)`. Measured: ONE Conformance test host ran 31
run.py processes, 203 `cobol.exe` on 32 processors, at 100% CPU, and a second test run on the host doubled it. Past the processor count
more processes add JIT, context switches and memory pressure, not throughput, and the load turned unrelated cases into
non-observations. A parallelism sized per partition or per test host is a multiplication nobody states.

**The mechanism: one counting semaphore per machine, sized to the processors.** `ChildSlots` (`scripts/gate_slot.py`) and its C#
twin `ChildSlotPool` (`tests/_shared/ChildSlotPool.cs`) share one lock-file protocol:
slot `k` is `<git common dir>/cobol-gate-slots/child-slots/<k>.lock`, held by an exclusive OS lock on the one byte at offset 2^30
(`LockFile` on Windows; `fcntl` `F_SETLK` on Linux, the primitive both .NET's `FileStream.Lock` and Python's `fcntl.lockf` are), the
holder's label at the start of the file. The OS drops a lock when its holder dies, so a crashed holder frees its slot and no pid is
guessed at. The cap is the directory's `cap` file when it holds a positive integer (a malformed one is an error), else the
processors (`WISEOWL_COBOL_CHILD_SLOT_DIR` names a throwaway directory for a test). It counts processes and has no queue (a waiter
polls in index order with jitter), no admission and no job binding. `python scripts/gate_slot.py status` lists the
held child slots; `gate_slot.py child-run -- <command>` holds one around a command.

**Who holds a slot.** Only a LEAF, for its life: run.py's `execute` (one per compiler or program process) and the C#
`ProcessObserver.Observe` of every budget but a supervisor's. A SUPERVISOR holds none (`ObservationBudget.ForSlotHolders`: run.py
under `PythonInstrument`), or 32 supervisors would hold all 32 slots and starve their own children; because no holder ever waits
for a slot while holding one, the pool cannot deadlock. A process with children of its own that do not draw slots (a build's nodes,
`ObservationBudget.ForChildren`) is one leaf and holds one slot. `Environment.ProcessorCount` therefore sizes the pool once, here.
`--jobs` is a ceiling on one run.py's THREADS and sizes nothing else: 32 partitions of eight threads start at most
the processor count of processes.

**The clock starts when the child holds its slot.** `acquire` returns before the process and its timeout start, so a wait is never
charged to a leaf: one program's hang costs another program nothing, and run.py's per-process hang guard (`HANG_GUARD`) runs from
`Popen`. A SUPERVISOR's budget is credited instead: its observer gives it a ledger file (`WISEOWL_COBOL_CHILD_WAIT_LEDGER`), every
wait of its children for a slot appends its milliseconds, and when the budget runs out the observer adds the ledger's sum over the
supervisor's parallelism (the waits of that many concurrent children overlap) and waits on while the allowance grows past the time
spent (`ProcessObserver.WaitForExitWithCredit`, a stepped clock in its test). The budget rule of §3.10 is unchanged: one unit for the
process and one per serial round of its children; the credit is the time spent not working.

**Measured (one Conformance project run: `dotnet test --no-build`, 30,235 tests, Debug, cold compile cache, the 32-processor
host at 100% CPU with other test runs and agents running, so the wall times carry that noise; the peak is the count of `cobol.exe`
descendants of the test host, sampled every 300 ms).** Before (`aa2026f619`): peak **244** concurrent `cobol.exe`, wall **1,261 s**, above
32 in 107 of 376 samples. After: peak **32**, wall **1,020 s**, above 32 in 0 of 492 samples; the same 30,235 tests passed.

### 3.12 THE COMPILED-PROGRAM CACHE — reducing the WORK of a re-run

The largest repeated work in a test run is recompiling programs when only a test changed (a probe template, a stale test-ref, a
recorded expectation): thousands of cases recompiled although no compiler or runtime bit changed.
`tests/WiseOwl.Cobol.Tests.Conformance/CompiledProgramCache.cs` makes a re-run reuse every compiled program. **A hit still
RUNS the program** — runtime behaviour is what a case checks; only the compile is skipped.

**Where a case's time goes (measured first; Debug build, serial, a loaded host).** A sampled
corpus case: front end + bind ≈ 60 ms, emit + Roslyn + packaging ≈ 40 ms, the program RUN (a `dotnet` child
process) ≈ 176 ms. A sampled NIST case: front end + bind ≈ 634 ms, emit + Roslyn ≈ 98 ms, run ≈ 203 ms. So
**Roslyn emit is NOT the dominant cost — the COBOL front end is**, and the cache is sized to skip the WHOLE compile
(front end, bind, emit), not only the backend. The run is irreducible; it bounds what a cache can recover.

**The key is complete, by construction and by test.** A cache that omits one compiler input returns a stale
program — a green verdict about code that does not exist — so the key is everything the output depends on:

| axis | how it is keyed | what follows |
|---|---|---|
| the compiler's own bits | SHA-256 of every non-framework assembly in `WiseOwl.Cobol.Compiler`'s reference closure (compiler, front end, editions, runtime, Roslyn, ANTLR) and of the runtime every program is compiled against and deployed with (`AssemblyPackager.RuntimePath`, the ReadyToRun image of §3.16, which is not the assembly loaded in-process) + the exact shared-framework build + culture + working directory (`CompiledProgramCache.ToolFiles`) | a byte flipped in one closure assembly, and in the deployed runtime, changes the fingerprint; every loaded `WiseOwl.Cobol.*` product assembly is in the closure |
| every compile option | **reflection** over `CompilerDriver.Options`, rendered per TYPE; an unknown type THROWS | every property is flipped by type-derived value and must change the key — an option added tomorrow is covered with no edit |
| the source | its full path and its content hash | an edit misses; the same text at another path misses |
| copybooks, probes, environment | the compiler's OWN record, `CompilerDriver.Result.Inputs` (below), re-verified on every lookup | an edited copybook misses; a copybook that newly SHADOWS the one found misses; a `>>DEFINE … PARAMETER` variable set/changed misses |
| the clock | never keyed — a compilation that read it (WHEN-COMPILED) is **never stored** | the WHEN-COMPILED program misses every time; a program without it never reads the clock |
| the output DIRECTORY | deliberately NOT keyed (only the output file name) | the same programs compiled cold into two directories agree byte-for-byte in every output file, diagnostic and warning |

**`CompilationInputs` — the compiler states its own inputs.** The one structural change to the product: every
AMBIENT read a compilation makes — the source and copybook reads, every copybook-search probe (including the ones
that found nothing — an absent answer is an input), the NIST default-library probe, a directive's environment
variable, the WHEN-COMPILED clock — goes through `src/WiseOwl.Cobol.Frontend/Common/CompilationInputs.cs`, which
performs the read AND records it; `CompilerDriver.Result.Inputs` carries the record and `Result.OutputFiles` every
file the compile wrote (the backend and the packager report their own writes). That is the dependency list any
incremental build needs (the `gcc -MD` shape), not a test-only affordance; the cache re-derives nothing. The
WHEN-COMPILED stamp is captured LAZILY (still once per compilation), so only a compilation that renders it depends on
the clock. The one direct `CompilerDriver.Compile` in the Conformance assembly is `CompiledProgramCache.CompileCold`.

**What is not keyed, and why that is safe.** Roslyn compiles a program against the host's trusted-platform set,
which in a test host includes the TEST assemblies — deliberately unkeyed, or a test-only fix could never hit. The
only way one could shape the output is by the program BINDING to it, which would appear as an assembly reference;
the cache reads the produced assembly's reference table and refuses to store a program that references anything
outside the keyed closure or the framework. A backend failure is never stored. Runtime-library code the compiler
calls at compile time is covered by the closure hash (its bits) — its own ambient reads are run-time behaviour by
construction and are not scanned; a compile-time call into one would be a defect the ambient scan does not see.

**Stable source paths.** A harness that wrote its program into a fresh random directory had a different
`SourcePath` — a different key — every run. `CompiledProgramCache.StageSource(plannedPath, text)` places the text
at a CONTENT-addressed path (`<store>/src/<hash>/<name>`), alone in its directory, so the same text compiles to the
same key every run; the run directory stays per-case. With the cache OFF it writes to `plannedPath` exactly as
before, so a cold run keeps the historical layout.

**Store, concurrency, eviction.** Default store `.cache/compiled-programs/` under the worktree root (git-ignored):
parallel worktrees never share one, and a removed worktree takes its store with it (`WISEOWL_COBOL_COMPILE_CACHE_DIR`
relocates it). Entries (`entries/<key>.json`) name content-addressed, Brotli-compressed blobs (`blobs/<sha>`). The
1.8 MB runtime every program deploys is not stored at all: an entry names it with no blob, and a hit deploys it beside the
program by the compiler's own rule (`AssemblyPackager.DeployRuntime`: left alone when the file there already is this
runtime, else a copy renamed over it; never a hard link), which the key covers because it hashes the runtime's bytes
(`RuntimePath` is one of the tool files, cache format 7). Every write is temp-file-then-rename, so parallel test
collections and parallel test hosts only ever see whole files, and every READ of a placed file shares write and delete (`CompilationInputs.ReadShared`, the ONE such read: the compiler's, and the store's key, verify and store reads call it): a rename's handle still holds the file with delete access for a moment after its name is visible, and a read sharing read alone was refused then (1,498 of 3,000 reads right after a move); a torn or evicted entry is a MISS, never an error —
correctness never depends on the cache. Once per test process, under an exclusive lock file, a store over its cap
(`WISEOWL_COBOL_COMPILE_CACHE_MAX_MB`, default 4096) drops its least-recently-used half and every blob no survivor
names (blobs younger than ten minutes are spared for a concurrent writer), and staged sources untouched for a week
go. Each process appends its hit/miss tally to `stats.log`.

**The switch.** `WISEOWL_COBOL_COMPILE_CACHE=off` disables it, `=on` forces it. Unset, it is ON for local runs
and OFF under CI (`CI` set — GitHub Actions always sets it); `scripts/battery.sh`
exports `off`, so **the battery and CI run COLD** (the owner may decide otherwise).

**Measured** — the whole Conformance assembly, 7,951 cases, three back-to-back runs on one unchanged
tree at `BelowNormal` on the shared 32-core host: **cold, cache off: 22 m 53 s**; **first run, cache on and empty: 21 m 31 s**
(the store's overhead is inside the noise); **re-run, warm, no product change: 1 m 27 s** (13,133 hits, 27 misses: the 6
WHEN-COMPILED programs and the few harnesses whose sources live in a per-case random directory). The compile, not the run, was
the wall-clock pole under full parallel load. The whole store was 49 MB.

**⛔ A Debug build must not depend on the commit it was built at.** The SDK stamps the commit into every assembly
(`AssemblyInformationalVersion` "1.0.0+&lt;sha&gt;", and the Source Link map whose PDB checksum the assembly embeds), so a
test-only COMMIT would change every compiler bit, miss every case and recompile every project. `Directory.Build.props` therefore
sets `EnableSourceControlManagerQueries=false` (and drops the revision suffix) for **Debug only**; Release, the shipped build,
keeps its stamp. Re-measured on the real flow (populate at one
commit, a TEST-ONLY commit, rebuild, whole assembly): build 5 s + 1 m 18 s, 13,133 hits / 27 misses, 7,952 green.

### 3.14 THE TEST HOSTS, THE POPULATION CHECK AND WHOLE-SUITE SPEED

#### 3.14.3 How the hosts run on this runner (xunit 2.9.2 · xunit.runner.visualstudio 2.8.2 · Test.Sdk 17.11.1)

- **One framework in every test assembly.** `GateTestFramework` (tests/_shared/Gate/) is each assembly's
  `[assembly: Xunit.TestFramework]`. Its runner deals a CI shard its classes (`GateShard`, by `WISEOWL_COBOL_SHARD` and
  the committed weights file) and orders the collections (`GateOrderer`): the collections holding a class named in
  `WISEOWL_COBOL_GATE_FIRST` first, then every collection longest first by `tests/_shared/test-weights.json` (each
  class's median merge-group seconds, written by `scripts/shard_weights.py generate`; a collection weighs its classes'
  sum, a class the file does not name its default), ties in xunit's order. Longest first keeps a long collection from
  starting last and running alone at the end. ⛔ The orderer's output is checked to be a permutation of its input
  (`GateOrder.Permutation`): a dropped or repeated collection throws, and xunit then keeps its own complete order. Ordering
  changes WHEN a test runs, never WHETHER.
- **The threads**: xunit's default `maxParallelThreads`, the processor count (32 on the shared host, 4 on a GitHub runner),
  measured best: 16 threads equals it alone and costs 75 % with three whole runs on the box, since Conformance's cases wait
  on child processes and fewer threads overlap fewer waits. No `xunit.runner.json` caps it (a checked-in one would also
  bind CI's runners). The test hosts run Server GC with no background collection (§3.14.5).
- **The dominant fixed cost** of a whole run is xunit discovery of the Conformance suite (about 55-65 s per start).
- **A test that starts a build** (`dotnet build|publish|pack|msbuild` with a target) runs with `NuGetAudit=false` in its
  environment (`StagedRepository`): the tree's own restore audits the tree's packages, and with the audit off a staged
  restore whose packages the global packages folder holds asks the network nothing. An MSBuild evaluation
  (`-getProperty:`/`-getItem:` and no target) is no build.
- **A test host's environment is scrubbed** (`test_population.scrubbed_env`: no `WISEOWL_COBOL_GATE_*`,
  `WISEOWL_COBOL_SHARD`, `VSTest*` or `RunSettingsFilePath`) wherever a whole population is listed or run, so nothing
  narrows a host but the shard variable CI sets on purpose.
- **THE HOST RUNNING OUT IS NOT A TEST RED.** `scripts/host_resources.py` `SIGNATURES` is the ONE table of
  host-resource signatures: PRIMARY rows are the host's own errors as a .NET process or the dotnet host prints them
  (`Insufficient quota to complete the requested service`, ERROR_PAGEFILE_QUOTA 1454 / ERROR_WORKING_SET_QUOTA 1453;
  `0x800705AF` or `The paging file is too small…`, ERROR_COMMITMENT_LIMIT 1455; `0x8007000E`, E_OUTOFMEMORY), each naming
  its resource (`commit`, `memory`), and one row the harness prints: a HARNESS NON-OBSERVATION (the child never finished,
  so nothing was learned) whose BOTH attempts ran on a host at least 90 % busy names `cpu`. SECONDARY rows are what a test
  sees after one (an empty output, `exit non-zero:` with nothing said, `Decoder ran into invalid data`) and count ONLY in a
  run that also shows a primary signature of the same KIND (`RESOURCE_KIND`). A red whose every case is the host running
  out is unjudged, never a test red, and the merge-group classifier reads the same table.
- **A non-observation is UNOBSERVED.** A failed case whose text carries `HarnessNonObservationException` and that no
  host-resource signature took learned nothing about the tree; it is reported apart from the test reds.

#### 3.14.4 Soundness: the population check — ONE tool for every whole-assembly run

`scripts/test_population.py` (a module and a CLI) answers one question for any run: did the union of its trx files
execute exactly the discovered population? Its callers are the local test runs (per assembly: the module's
`list_population` and `check`), the battery (`battery.sh` PHASE 1, every test assembly — `check --project … --trx …`) and
CI's `ci-gate` job (`check --assembly A --leg OS --listing … --trx …` per OS and test assembly, the one-leg families of the other leg expected to have run nowhere (§1.4), over the weighted shards' trx files, and `--method
NistProgram_MatchesGolden` over INV-1-strong's; a bare count cannot see a dropped test offset by one that
ran twice). Shard 1 of each OS lists its build's population (`test_population.py list`, 2 s) and uploads it beside its trx as
`test-results-<OS>-conformance-<shard>`, so the checking job needs no .NET and no build of its own, and the listings
of one platform must be identical — the shards ran one build — or the check is an error. It also owns the ONE parser
of a `--list-tests` output (`parse_listing`); `filter_population.py` imports it.
- **The population** is `dotnet test --list-tests` — vstest discovery, which never calls the executor and so cannot see
  the leg filter — listed by the tool itself in a SCRUBBED environment (§3.14.3), because the VSTest environment
  channel narrows discovery exactly as it narrows the run.
- **The executed set** is the multiset union of the trx files' TEST DEFINITIONS (`<UnitTest name>`, one per
  discovered case that executed). Not the RESULT names: xunit lists a theory whose data it cannot serialize as ONE
  case and then reports one result per row, so Unit's results carry 33 names `--list-tests` never printed and miss 2
  it did, while its 29,703 definitions equal the listing exactly (`b8`).
- **One spelling**: the two sides are compared in the trx logger's spelling (`trx_spelling`), which is
  what the logger did to the listed name, so a case always meets itself. The rewrite cannot be inverted (the logger escapes no backslash), so two LISTED names it spells alike are an error naming both,
  never one merged count.
- a name short → `NEVER RAN` (red, each named) — unless the run was stopped early, when the
  remainder is reported as NOT RUN and the verdict is already RED;
- a name over → `RAN TWICE` (red, named), whether or not the run stopped early;
- a definition the listing never printed → `NOT IN THE POPULATION` (red, named: a trx of another build or assembly),
  whether or not the run stopped early;
- a definition with no Passed or Failed result → counted as SKIPPED on the verdict line, never as ran;
- an input it cannot read (a missing or non-trx file, a listing without vstest's marker, an EMPTY population, listings that
  disagree) → exit 2, an error, never a finding. Each run prints one line,
  `=== POPULATION <label>: EXACT — 9,317/9,317 cases ran (skipped 0) across 1 trx ===` or `RED — …` followed by the named
  cases.

#### 3.14.5 Whole-suite speed: what was measured, and what it fixed

A whole-Conformance run is bound by what its threads wait on and by the lock-free-ness of the compiler's hot path, so each
speed lever below was found by measuring a run first (`scripts/profile-test-parallelism.py`, stack samples, an in-process
scaling probe), never by assuming.

- **M6 — after warm-up, lexing performs NO ATN simulation.** The twelve continuity partitions were the
  critical path, 4.5 s a row in one process against 0.97 s alone, with the test host using ~3.8 of 24 cores: 28 of 30
  single-thread stack samples sat in ANTLR's `LexerATNSimulator.ComputeStartState` / `AddDFAState`, half blocked in
  `Monitor.Enter`. ANTLR 4.13.2 caches a mode's start state only when its closure carries no semantic context, and never
  stores a DFA edge whose target configuration set passed through a predicate (`AddDFAEdge` returns early when
  `q.hasSemanticContext`), so every token that REACHED a predicate recomputed under `lock (dfa.states)`. That is a PRODUCT
  defect (the `cobol` CLI paid it serially, any parallel host paid the lock), fixed in `CobolLexer.g4` by removing the
  predicates from the lexer's hot paths rather than by sharding processes (which would route around the defect):
  `FNARG_SEPARATOR` and `DEFINED` match the same text as their fallback, so an ACTION picks the outcome (`DEFINED` is a
  virtual token that `IDENTIFIER`'s action retypes when the directive expression is primed; DESIGN-frontend-grammar.md
  §3.3e); the four `FN_SIGNED_*` rules stay unconditional default-mode rules whose action (`OnSignedLiteral`) keeps the
  signed literal where `SignedLiteralCanStart()` holds, and otherwise cuts the token back to its sign and re-seeks. Actions
  do not suppress DFA edges: after one warm-up pass, no ASCII character of a re-lex leaves the cached DFA, and `s0` is
  non-null for every mode, so a predicate on a common prefix of the lexer's hot paths is a defect wherever in the rule it
  sits. The one-thread wall of the scaling probe fell from 110.1 s to 3.4 s, with ZERO contended `Monitor` acquisitions.
  Sharing one front end across editions was REJECTED as unsound (edition state is cached in the front end).
- **Server GC with a bounded heap count.** Once the lexer lock was gone, 69 % of a 32-thread compile
  probe's wall was workstation-GC pause; `tests/Directory.Build.props` sets `ServerGarbageCollection` for every test host
  and `System.GC.HeapCount` to 8. Server GC's default is one heap per logical processor, and on the 32-processor host the
  GC threads of 32 heaps spin between collections when the processors are contended. Alone on a quiet box the heap count
  changes nothing (the Unit leg, 46,193 cases, identical pass sets: 1,477 to 1,667 CPU seconds by default, 1,488 to 1,697
  with 8 heaps; 4 and 16 heaps the same; a workstation GC 1,915 CPU seconds in 559 s); with legs run at once on the same box
  it does: two Unit legs 1,816 and 1,840 CPU seconds in 233 s by default, 1,457 and 1,471 in 207 s with 8 heaps; four legs
  1,931 mean in 360 s against 1,353 in 312 s. Test hosts usually share the box, and CPU is what concurrent runs and agents
  share, so it is the measure. An explicit heap count also turns off DATAS (the runtime's dynamic adaptation of the heap
  count and memory to the application's size): the host keeps its fixed 8 heaps.
- **No background collection in a test host.** The zero-allocation witnesses read
  `GC.GetAllocatedBytesForCurrentThread`, and under a background (concurrent) GC that counter is not an allocation count:
  a background gen2 collection that completes inside the window retires the measured thread's allocation context and the
  counter adds its unused remainder, with no object allocated (dotnet/runtime#134724). `tests/Directory.Build.props`
  sets `ConcurrentGarbageCollection` false for every test host but the benchmark host, so each collection is a blocking
  one, for which the counter is exact. `AllocationCounterHostTests` replays the condition (a non-blocking gen2 collection
  completing while the locale key order's comparisons of cached keys are measured) and asserts the host's latency mode is
  `Batch`.
- **M7 — the long poles.** `pb505-table-value-dynamic-span-levels` (266 s; 29.6 s alone through the CLI for a 26-line
  program) and `DynamicWithoutTo_HigherSubscriptsShallBeEqual_1946` (116 s) were one product defect: `TableValueOdometer.Resolve`
  filled up to 64,000,000 elements before reaching the SR23 violation that `COBOL1946` reports (ISO §2023:13.18.63.3 SR23). The
  fix computes the phrase's element count as the mixed-radix distance from subscript-1 to
  subscript-2 BEFORE anything is read, returns none for a phrase SR20/SR21/SR23 reject, and keeps the PHRASES instead of an
  element map; the SR23 shape lives once in `TableValueOdometer.UnboundedBelow`. The pb505 program now rejects in 0.49 s. The
  battery summary prints the five slowest tests (a REPORT, never a wall-clock assertion), so the next pole is seen when it
  appears.

#### 3.14.11 The one Python interpreter the test scripts run

**The rule.** A name on PATH is not an interpreter: on the Windows dev box `python3` is the Microsoft Store alias,
which runs, prints "Python was not found" and exits non-zero; a stock Ubuntu host has no `python`; and in the cloud
image an older `python3` can stay first on PATH. So every script that runs Python resolves ONE interpreter by PROBING each
candidate, in order an explicit `$PYTHON`, then `python3`, then `python`, by running it: a candidate passes only when it
is exactly `toolchain.env`'s `PYTHON_VERSION`, the interpreter CI runs (§1.4); nothing runnable is a
loud refusal, never a skipped check.

**Where it lives.** The probe has to run before any Python can, so it is written once per shell:
`scripts/python-resolve.sh`, sourced by every bash script that runs Python (`build-local.sh`, `linux-gate.sh`,
`battery.sh`, `measure-battery-determinism.sh`, and CI's conformance-shard population steps),
and its PowerShell twin `scripts/python-resolve.ps1`. Each sets `PY`; the script then
runs `"$PY"` (bash) or `& $PY` (PowerShell). Only a provisioner
that installs the interpreter itself (`scripts/cloud/setup-env.sh`, `scripts/wsl/setup-wsl.sh`: `uv python install`)
names one directly. The rule covers the scripts; CI's other workflow steps name the runner image's interpreter
(`python3` on ubuntu, `python` on windows).

#### 3.14.14 The merge group's plan and its generated targets (kb/Work PB5235, PB5231)

**The plan: the `changes` job's step** (`scripts/ci_plan.py plan`). For each leg of `CI_LEGS` it computes every target's
key at the merged tree with `buildgraph.keys`, in the graph's topological order. Its outputs are, per leg, the
configuration, the JSON list of assemblies to run, and `<leg>_generate`: the generated targets those assemblies depend on.
Its log and the job's summary name, per leg and target, the key and either `RUN` or the record accepted. A crash fails
`changes`, so `ci-gate` is red.

**The Windows skip** (kept by kb/Work PB7234 because it pays). Only in a merge group does the plan read the build store's
ref, `refs/cobol-build-store/passes` (`buildgraph.STORE_REF`: one parentless commit whose tree is `<target>/<key>.json`,
outside `refs/heads/` and `refs/tags/`), fetched with `--no-filter` because the checkout is a `blob:none` partial clone. A
record is accepted only when it sits at the key CI computed itself at the merged tree, names that target and key with
`result: pass`, carries the leg's facets (platform, configuration, and the toolchain as `toolchain.summary` states it for
`toolchain.env` at the merged tree), and the leg accepts records. A dispatch run or a push reads none and runs everything;
a ref that cannot be read is a warning, and every target runs.

| leg | configuration | accepts a record | what it proves that no record can |
|---|---|---|---|
| `linux` (`linux-shard`, 16 shards) | Release | no | Linux; Release; INV-1-strong; the merged tree on GitHub's runners |
| `windows` (`windows-shard`, 8 shards) | Debug | yes | each target with no pass at the merged tree's key: whatever a merge of main changed in that target's inputs |

So every test target runs on Linux in Release in every merge group, and INV-1-strong is always a step of the Linux
Conformance run. Every configuration builds with `TreatWarningsAsErrors` (`Directory.Build.props`). A shard job runs only
when the plan gives its leg a target; each test step runs only when its assembly is in that set, and `ci-gate` checks, per
OS, the population of exactly the assemblies the plan ran.

**Generated targets: made once per leg, handed to every shard.** A leg whose running targets depend on a generated target
makes it ONCE, in its `<leg>-generate` job (`ci_plan.py generate`, through `buildgraph.bring_up_to_date`), and uploads
`TestResults/generated/` as `generated-<leg>`. Every shard of the leg downloads it BY NAME into
`TestResults/handed/generated-<leg>/` (`ci_plan.Leg.handed_dir`): download-artifact extracts a named artifact directly into
its path, while a pattern that matches one artifact extracts it flat and one that matches several nests each under its
name (`.github/actions/download-results` states the layout). The shard's listing is handed it (`ci_plan.py list`), and so
is each host of a dependent target: its step sets the generated target's variable (`WISEOWL_COBOL_GATE_SUITE` for
`conformance-suite`) to that directory. Without the hand-off each host would generate its own suite (`SuiteManifest`), a
run no key names. After the hosts, each shard runs `ci_plan.py handed`: the output still has the digest the generation
wrote, and no dependent host's own harness log (`<results directory>/<assembly>.observations.log`,
`buildgraph.observation_log`) records generating its own. A shard job needs its leg's generate job and runs under
`!cancelled() && !failure()`, so a generate job the plan skipped does not skip the shards, and one that failed does.

### 3.15 THE LINUX TOOL — CI's Linux legs under WSL, run by hand

CI runs most of its test jobs on `ubuntu-26.04` (pinned); the development host is Windows. **`scripts/linux-gate.sh`**
(`bash scripts/linux-gate.sh [--legs unit,characterization,conformance,guard] [--nice] [--ready]` at a tree's root; on a
host that is not Linux it runs itself under WSL through `wsl.exe -d Ubuntu --cd <tree> --exec bash -lc …`) runs the test
projects CI's Linux jobs run and the nightly guard; it is the tool that reproduces a Linux CI red on this box.

**How: a Linux clone of the commit, never the Windows tree.** The tree's COMMITTED HEAD is cloned `--shared` (it borrows the
Windows repository's object store read-only) into `~/linux-gate/<tree>.<pid>/<tree>` on the Linux filesystem, the solution is
built there ONCE with the Linux SDK, and every leg runs in PARALLEL against that build, each to its own log. The
git-ignored GnuCOBOL corpus is copied in or fetched as CI fetches it. Uncommitted changes are counted, reported and not
tested. Two earlier designs failed, each measured: (1) Windows-built binaries run `--no-build` bake `[CallerFilePath]`
goldens in as `E:\…` paths, which are relative on Linux (363 false reds); (2) the Windows tree with
`GIT_DIR`/`GIT_WORK_TREE` exported let those variables reach every test process, and a self-test wrote `core.worktree` into
the REAL repository's shared `.git/config`. So the script exports nothing; its only git calls on the tree are READS, all
through one function, `wgit`, and it is RED (`repository-written`) when the real repository's `HEAD` or `core.worktree`
changed during the run. Each run works in its own directory and removes it on every exit path (one built run is about
1 GB and 80,000 inodes); a run killed outright is reaped by the next.

**Line endings.** Every tracked text file is LF on every checkout (`.gitattributes` `* text=auto eol=lf`, kb/Work PB3029,
§3.17.4); a CRLF script dies at its first line under bash.

**Limits.** The local WSL distro is the same Ubuntu release as the pinned runner but runs Microsoft's WSL kernel, and the
tool runs Debug where CI also runs Release: it catches platform assumptions, and CI's merge-group run remains the proof.

### 3.16 THE READYTORUN RUNTIME — the tests and the package run the same precompiled runtime (kb/Work PB2528)

**Owner decision:** "Build the COBOL runtime ReadyToRun for both the gates and the shipped WiseOwl.COBOL
package (rebuilt automatically whenever runtime code changes)?" — "Yes, gates and package". Every Conformance case
runs its compiled program as a child process, `dotnet <prog>.dll`, with `WiseOwl.Cobol.Runtime.dll` beside it, so the
JIT compiling the runtime's methods was paid at every program start; a test-speed diagnosis put the child at
60–75 % of a case's single-thread cost.

**The mechanism (one producer, one selector, one guard):**
- **Producer: `src/WiseOwl.Cobol.Runtime/WiseOwl.Cobol.Runtime.csproj`.** After its own compile, target
  `CobolRuntimeReadyToRunImages` runs the SDK's ReadyToRun publish of the same project once per platform in
  `CobolRuntimeReadyToRunIdentifiers` (the root `Directory.Build.props`: `win-x64;linux-x64`, the operating systems
  CI runs on), in Release whatever the outer configuration, framework-dependent, into `bin/ReadyToRun/<rid>/`, the
  platforms in parallel. Crossgen2 compiles each platform's image from any host (a Windows build produces the
  Linux image too). The images carry no source-control stamp, as Debug assemblies do not (§3.12): an image is a
  function of its sources, so a commit that does not touch the runtime leaves it byte-identical. Incremental through
  the SDK's own Inputs/Outputs, held to the completion records below: the compile and crossgen rerun exactly when the
  runtime's sources or build files change, or when an output is not one its step finished, with no manual step.
  `RuntimeIdentifiers` and `PublishReadyToRun` are static properties so that restore
  fetches the crossgen2 pack and each platform's runtime pack (`DisableTransitiveFrameworkReferenceDownloads` keeps
  it to `Microsoft.NETCore.App`).
- **Flow.** Target `_CobolReadyToRunContent` adds each image as a content item linked at
  `ReadyToRun/<rid>/WiseOwl.Cobol.Runtime.dll`, so it reaches the output of every referencing project (the compiler,
  the CLI, the test hosts) and the CLI's publish output, which is what the `WiseOwl.COBOL` tool package of
  DESIGN-USER-DOCUMENTATION §6 packs (`PackAsTool` publishes, then packs). The CLI project sets no `PackAsTool`
  (publishing the tool is the owner's decision), so a `dotnet pack` of it makes the library package `cobol`: its
  assembly, with the projects it references as package dependencies, and no image.
- **⛔ An output is trusted only when the step that wrote it finished (the repository's `Directory.Build.targets`).** An
  incremental step trusts an output newer than its inputs, and a build stopped while a step writes (a kill, a cancelled
  run, a restart of the host; none runs a cleanup) leaves that output torn, empty or cut short or whole in length with
  bytes never written, and newer than every input. A build that trusts such an image copies it on, and the compiler
  references it: every program fails to compile with an error on every runtime name. A torn compile output fails every
  compile that reads it until the project's `obj/` is emptied, and a generated attribute file stopped at 0 bytes (what a
  stop between the file's creation and its one write leaves) compiles, without a word, into an assembly with no version.
  The test of an output is never its length. Every project imports the file (`src/Directory.Build.targets` imports it
  for the src tree; the test projects and `tools/` find it themselves), and it holds two rules:
  - *A completion record* for every step whose writer the build does not own, the SDK's. A step's record,
    `<step>.completion` beside its intermediate output, holds one line per output, its full path and its write time in
    UTC ticks, written only after the step succeeded (no hook runs after a failed target). Before the step reads its
    Inputs and Outputs, every output present that no line matches is deleted, so the SDK finds it missing and that step,
    and only it, writes it again. Each step has a target that names its outputs and two hooks, `DiscardUnfinished…`
    before it and `Record…` after it. The recorded steps, each the SDK's target, and their outputs:
    - `CoreCompile`: the assembly, its symbols, its reference assembly (`refint/`) and its documentation, in `obj/`.
    - `CopyFilesToOutputDirectory`, for its `CopyRefAssembly`: the copy of the reference assembly that referencing
      projects compile against (`obj/<configuration>/<tfm>/ref/`). It is the one copy of a build that is not by
      equality: it keeps its destination when the two MVIDs are equal, and a reference assembly carries its MVID in its
      first section, so a copy stopped anywhere after that section would be kept.
    - `CoreGenerateAssemblyInfo`: the project's generated attributes (`<project>.AssemblyInfo.cs`).
    - `GenerateTargetFrameworkMonikerAttribute`: the target framework's attribute file, whose one input is the SDK's
      `Microsoft.Common.targets`, so a torn one would be kept until the SDK changed.
    - `_CreateAppHost`: an executable's application host (`obj/<configuration>/<tfm>/apphost`, with the platform's
      extension).
    - `GenerateBuildDependencyFile` and `GenerateBuildRuntimeConfigurationFiles`: `<assembly>.deps.json` and
      `<assembly>.runtimeconfig.json` (with its development file where one is written), in the output directory.
    - `GeneratePublishDependencyFile`: the `deps.json` a publish writes for itself when it does not take the build's
      (the runtime's per-platform publishes), in `obj/` until the publish copies it.
    - `_CreateR2RImages` and `_CreateR2RSymbols`, recorded after `CreateReadyToRunImages` (which fails the build when
      any image fails): crossgen's images and native symbols, in every ReadyToRun publish, the runtime's per-platform
      images and the CLI's precompiled assemblies (§3.19) alike.

    The images' publish has a record of its own: `RecordRuntimeReadyToRunImages` writes
    `bin/ReadyToRun/CobolRuntimeReadyToRunImages.completion` after `CobolRuntimeReadyToRunImages` finished, and where
    the images are handed to a copy (`GetCopyToOutputDirectoryItems`, `GetCopyToPublishDirectoryItems`, which every
    referencing project calls, one with `BuildProjectReferences=false` among them), `RefuseUnfinishedRuntimeImages` is
    an `<Error>` that names an image no line matches. Both run only when an image present is newer than the record, or
    the record is missing.

    **The shape: one target, called, behind MSBuild's own comparison.** MSBuild runs a target once in a project
    instance, and one instance runs several recorded steps (every project compiles, generates and copies; every
    ReadyToRun publish also runs crossgen), so the records' one reader and one writer is a target every hook calls
    through the MSBuild task: `CompletionRecord`, with the repository's `Directory.Build.targets` as the project, so
    each call is an instance of its own, named by its global properties (the mode, the record, the step's outputs).
    `Discard` deletes each output present that no line matches and names it in the log; `Read` returns those, for the
    images' `<Error>`; `Write` writes the record from the outputs present. A call costs about what a small project's
    build does, so a hook calls only when it must: its Inputs are its step's outputs that exist (`->Exists()`: one never
    written has nothing to delete or record, and the SDK runs a step whose output is missing) and its Output is the
    record, and MSBuild skips it unless one of them is newer than the record or the record is missing. A record is
    written after every output it holds, so in a build that changes nothing every hook is skipped and no record is read
    or written, and a torn output, written after its
    record, is always seen. A project with no record yet runs each recorded step once. A design-time build (an editor's)
    reads and writes no record. An inline task (`RoslynCodeTaskFactory`) would serve as the reader and writer too, but
    it compiles once in every MSBuild process that runs a hook, about 0.7 s and 2 s of CPU in each, on the path of an
    incremental build; a call takes milliseconds. The SDK's other incremental steps run in neither configuration's build
    of the solution (a publish's own host, a single-file bundle, satellite assemblies, a COM host): a step a build comes
    to run goes under a record with its outputs target and its two hooks. A detailed log of a
    second build lists every step that found its outputs up to date ("Skipping target … because all output files are
    up-to-date"), so a step not yet under a record shows there by name.
  - *A copy by equality.* A copy that replaces its destination only when the source is newer (`PreserveNewest`) keeps a
    torn destination, which a copy stopped part way leaves with a write time of its own, newer than the source.
    `CopyOutputFilesByEquality` and `CopyPublishFilesByEquality` make every copy into an output or a publish directory
    replace its destination when the two differ in size or write time (`IfDifferent`), the copies the SDK adds itself
    included (an application host, a referenced application's `runtimeconfig.json` and `deps.json`, a publish's
    assemblies and images); the runtime's image items and the compiler's reference-assembly items say `IfDifferent`
    themselves. The CLI's copy of its images back beside `cobol.exe` is the same comparison (`SkipUnchangedFiles`).

  A writer the build owns writes whole files instead: the ANTLR generator
  (`src/WiseOwl.Cobol.Frontend/Invoke-Antlr4CSharp.ps1`) generates into `obj/antlr-out/`, which each run empties first,
  and renames each file into `Generated/` only after both generations succeeded, so a file there is whole or absent and
  an absent one regenerates (DESIGN-frontend-grammar §3.5). A file the build rewrites whenever its text differs from
  what it should hold heals itself: a torn stamp or cache (`WriteOnlyWhenDifferent`: the ANTLR generation stamp, the
  SDK's compile-inputs cache, generated global usings and editor configuration) is rewritten by the next build. A torn
  completion record is one stopped after its step finished, so the outputs it names are whole; once one of them is
  newer, its lines match none and its step runs again.
- **Selector: `src/WiseOwl.Cobol.Compiler/Backend/AssemblyPackager.cs#RuntimePath`.** This platform's image
  (`ReadyToRunPlatform`: the operating-system family and processor architecture, which is what decides whether an
  image's native code is usable, not `RuntimeInformation.RuntimeIdentifier`, which a distribution-built .NET reports as
  e.g. `ubuntu.26.04-x64`); on a platform with no image, the portable assembly beside the compiler, the same source
  compiled by the JIT. `RoslynBackend` binds every program against that one file (the host's own copy of the runtime
  is dropped from the reference set) and `Package` deploys it, so a program runs with the file it was compiled
  against. The compiled-program cache keys on it (`CompiledProgramCache.ToolFiles`, §3.12), because it is not the
  assembly loaded into the test host.
- **⛔ The compiler reads its deployment only when it is whole (`AssemblyPackager.WholeAssembly`).** The runtime it
  selects and each framework reference assembly (`ReferenceAssemblyPaths`) is checked once per process, at its first
  read: the file exists, is not empty, its PE headers read, every section's raw data lies within the file, and its
  metadata reads as an assembly's. A file that fails is a `CompilerDeploymentException` whose message names the file,
  what is wrong with it, how a file comes to be so and what replaces it; the torn image found is never passed over for
  the portable assembly, which would hide it. `RoslynBackend` adds the runtime to every compile's references with no
  existence test, so a missing or torn runtime is that one diagnostic, never an error per runtime name, and `cobol`
  prints the message alone with exit status 72 (EX_OSFILE), never as an internal compiler error. The check reads headers
  and metadata, never whole files: 177 files take about 12 ms (27 ms on a first, cold pass), once per process. A copy
  stopped part way can leave the whole length with bytes never written; when its headers and metadata survived the
  check passes it, and the next build replaces it, since every build copy is by equality.
- **Guard: `CobolAssertReadyToRunRuntimePublished`** in `src/WiseOwl.Cobol.Cli/WiseOwl.Cobol.Cli.csproj` fails a CLI publish
  that would ship without any declared platform's image. `CompilerDeploymentTests` (Unit) refuses each torn shape at
  the compiler.
- **Off switch: `CobolRuntimeReadyToRun=false`.** It is the condition of the CLI's publish guard;
  nothing in the tree sets it now.

**What the tests run.** The programs the tests compile load the Release ReadyToRun runtime, not the Debug build of it: the same image
the package ships. `src/WiseOwl.Cobol.Runtime` has no `Debug.Assert`, and CI's Linux Conformance shards run Release (§3.14.14),
so no check is lost; the Debug portable assembly is still what the test hosts load in-process.

**Measured** (shared host; 24 stride-sampled `tests/conformance/2023` programs, 21 runs each, the two runtimes
interleaved): a program start's median fell from 104.7 ms (Debug portable runtime) to 74.5 ms (ReadyToRun), −29 %. A change to a
runtime source costs about **+4 s** of build (two Release compiles and two crossgens, in parallel), and a clean restore
downloads the crossgen2 pack and the two runtime packs once. A no-op `dotnet build WiseOwl.Cobol.sln` (Debug, three runs each,
back to back on the shared host) takes a median of 5.38 s with every step under a record, against 6.21 s with crossgen's
alone: no hook calls in it.

#### 3.17.4 Sources in the tree, views rendered (kb/Work PB3025, PB3026, PB3029)

A change adds or edits files that are ITS OWN; anything derived is rendered on demand and not committed, so two changes
collide only where they edit the same source.

- **Line endings (kb/Work PB3029; owner decision: "standardize on a single line-ending format"): LF everywhere.** `.gitattributes`
  opens with `* text=auto eol=lf`, and a file that must keep its bytes is declared `-text` there with its reason.
  `scripts/line_endings.py --check`, run by hand, refuses a CR in a tracked text file's blob or checkout, a Python
  text-mode write that does not state `newline=`, and any file whose attributes, as `git check-attr text eol` resolves
  them, are neither `-text` nor text (`auto` or set) with `eol=lf` (a narrower rule such as `*.cob -eol`); `--fix`
  rewrites a checkout made before the rule and re-states the index entry of each file whose cleaned content IS the staged
  blob (a plain `git update-index`: `--refresh` trusts the stale recorded size and answers "needs update" for exactly these
  files), `--fix-writers` adds `newline="\n"` to a new writer, and the PowerShell generators of tracked files write through
  `scripts/LfText.psm1` (`Set-LfContent`). `merge.renormalize` is the documented per-clone setting (CONTRIBUTING.md).
- **Generated indexes leave the tree (kb/Work PB3026):** a derived index is a RENDERED VIEW: gitignored, rendered on demand by its
  generator, never committed. `scripts/rendered_views.py` holds the ONE registry (`VIEWS`): `docs/DRIFT_RULES.md`
  (`drift_rules.py --out`), the conformance statement `docs/CONFORMANCE.md` (`conformance_doc.py --out`, from
  `docs/conformance/`), the `kb/Conformance` burn-down (`gen_conformance_notes.py --out`), `docs/DIAGNOSTICS.md`
  (`gen-diagnostics-doc.ps1`), the `kb/Reference` and `kb/Grammar` vault views, and the ledger page. A new generated index is
  one row there plus a `.gitignore` entry. `rendered_views.py --check`, run by hand, checks per view: not tracked
  (`git ls-files` ∩ outputs = ∅), gitignored when inside the tree, its generator's own `--check` renders it in memory, plus
  a sweep that no tracked `docs/` or `kb/` markdown declares itself generated without a row. Every in-tree FILE view
  carries a stamp as its first line (`stamp_line`: the generator, its sources, the body's sha256 and the remedy), and a
  render refuses to overwrite a file at a view's path with no stamp or an edited body, so a hand edit to a gitignored view
  is never lost silently. The stamp has ONE writer, `write_view`: a generator's `--out` reaches it through
  `write_rendered` (stamped at a view's path, the body alone anywhere else, such as the package's copy under `obj/`), and
  `gen-diagnostics-doc.ps1`, whose render a C# test makes, hands its raw file to `rendered_views.py diagnostics --write`; so
  a generator run directly stamps its view exactly as `rendered_views.py` does, and `render_all` fails a generator that
  exits 0 without leaving a stamped view. A view that is only STALE (sources changed, body untouched) is replaced by the
  next render, and "absent" is never stale; a reader that needs a view refuses with the render command when it is absent,
  never reads an empty one as "no diagnostics". NOT views, and tracked on purpose: generated SOURCE the build compiles
  (`*.g.cs`, `*.Table.cs`: a clone must build with no pre-step), DATA extracted from the licensed standard, and the gating
  status block embedded in `VERSION_CHANGE_REFERENCE.md`.
- **The conformance statement** is one source file per entry under `docs/conformance/`, read by one module
  (`conformance_source.py`) and rendered whole as the view above, which the NuGet packages carry (a pack-time target in
  `Directory.Build.props`); a determination is a new file of its section, never an edit of the view
  (DESIGN-orchestrator-loop.md §16.8, kb/Work PB3726).

### 3.19 THE COMPILER PROCESS IS PRECOMPILED — every `cobol` start runs ReadyToRun assemblies, dynamic PGO off (owner decision)

**Measured (`conformance-suite/cases/A.2.10@1985-COS-FUNCTION/g85_f34_03.cob`, 40 lines, Debug `cobol.exe`, `--std 85 --listing off`, median of 5):**
a cold compile cost **4.1 s CPU** (4.2 s wall quiet); the same program compiled a second time in the same process cost 0.45 s, so
~3.7 s was a per-process cost. Process start (`cobol --version`) is 0.09 s. Sampling the cold process (dotnet-trace, thread-time): the
main thread spent ~2.2 s in Roslyn (JIT of `Microsoft.CodeAnalysis*`, which ship as IL), ~0.8 s in the ANTLR parse (JIT of the
generated parser and the ATN simulator's first-time DFA construction), ~0.9 s binding and validation, with a worker thread's nullable
flow analysis in parallel.

| change (cumulative) | CPU, median of 5 |
|---|---|
| baseline: IL assemblies, Debug | 4.1-4.3 s |
| Release IL (no ReadyToRun) | 4.7 s (no gain: Debug versus Release is not the cost) |
| Roslyn, ANTLR and System.CommandLine ReadyToRun only | 2.8 s |
| the WiseOwl assemblies ReadyToRun as well | 2.2 s |
| `TieredPGO` off | 1.8 s |
| nullable flow analysis off (`#nullable enable annotations`) | 1.8-2.0 s (inside the noise of a loaded host: the pass ran on a worker thread; it is removed, not measured apart) |

- **Mechanism.** `WiseOwl.Cobol.Cli.csproj` target `CobolCliReadyToRunImages` (after Build) runs the SDK's ReadyToRun publish of the
  CLI itself for the host's portable platform (`NETCoreSdkPortableRuntimeIdentifier`; a host outside `RuntimeIdentifiers`, which
  restore fetched, keeps the IL and the build says so) as a nested build (`BuildProjectReferences=false`, as the runtime's images
  are, §3.16) into `obj/r2r/<configuration>/` (one per configuration: each publish copies its own images into it, so a shared one would be rewritten by every build of the other), then copies those assemblies over the IL beside `cobol.exe` in the project's output, by equality (`SkipUnchangedFiles`); crossgen's outputs are under the completion record of §3.16. That directory is the compiler every
  harness (`run.py`, the NIST runner, `TestRepo.CobolCommand`), `run_probe.py` and `dotnet build` users start, at any configuration;
  Debug and Release both. The crossgen step is incremental per assembly, so Roslyn and ANTLR are compiled once per checkout and the
  WiseOwl assemblies when they change. `CobolCliReadyToRun=false` leaves the IL. In-process users (the test hosts) load their own IL
  copies and are unchanged.
- **The references stay portable.** The publish builds no references, so it compiles against the portable assemblies the outer
  build made. A library that names `RuntimeIdentifiers` (the runtime, for its own per-platform publish) is RID-specific to the SDK
  unless it sets `IsRidAgnostic`, and would be handed the publish's RuntimeIdentifier and looked for at
  `obj/<configuration>/<tfm>/<rid>/ref/`, which no build makes (CS0006 on a clean checkout: merge group 47590423133). So the
  runtime sets `IsRidAgnostic=true`: MSBuild's evaluation of every src library says `IsRidAgnostic` true.
- **`TieredPGO` is off** in the command's runtime configuration: a process that lives two seconds pays for the instrumentation and
  never reaches the tier that profits from it.
- **Generated code keeps `T?` annotations but no nullable warning context** (`#nullable enable annotations`): `RoslynBackend` sets
  `NullableContextOptions.Disable` because the driver discards the generated code's warnings, but a bare `#nullable enable` overrode
  it and ran Roslyn's nullable flow pass over every program. The emitted assemblies are byte-identical (compared on three programs).
- **Not done here:** optimizing the Debug src build,
  the remaining ~1.8 s (ANTLR first-time prediction ~0.6 s, Roslyn ~0.8 s), reference-assembly set and runtime copy per compile.

### 3.20 THE WARM COMPILE WORKER — a harness that compiles many programs sends them to one warm process (`cobol serve`; owner decision)

**Why.** A cold `cobol.exe` compile of a 40-line program costs 1.8 s of CPU after ReadyToRun (the cold-start half) and a second compile in the same
process 0.45 s: the cost is the process (JIT of Roslyn, ANTLR and the compiler), not the program. The runner-drift family
(`BothRunnersVerdictDriftTests_P0 … _P31`, since deleted) started one cold process per compile and was 59 % of the measured test time
(`tests/_shared/test-weights.json`: 10,494 s of 17,906 s). The in-process runners (`ConformanceSuiteRunner.Judge`, `NistRunner`) already
compile in a warm host, so `run.py`, which must run any compiler through its adapter, was the cold caller that mattered.

**The worker.** `cobol serve` (`src/WiseOwl.Cobol.Cli/CompileWorker.cs`) reads one JSON request per line on standard input and writes one
answer per line on standard output, in lockstep: request `{"args": [...], "cwd": "...", "env": {...}}`, answer `{"exit": N, "stdout":
"<base64>", "stderr": "<base64>"}`. `args` is what a cold `cobol` would be given after its program name and goes through `Program.Parse`, the
one route of every verb, so the exit status and both streams are the cold command's. Nothing else is shared between requests:

- **The working directory and the environment are the only process-global inputs of a compile**, and the compiler reads them through
  `CompilationInputs` alone (`GetWorkingDirectory`, `GetEnvironmentVariable`). `CompileWorker.Isolation` sets the request's directory and
  EXACTLY its environment before the request and restores the worker's own after it, and requests run one at a time, so no request sees
  another's. Parallelism is more workers, never more threads in one: a compile is CPU-bound, so a thread would only share a core.
  What a request cannot change: the .NET runtime reads some variables once, at process start, and caches them (`TZ` for
  `TimeZoneInfo.Local` on Linux, `LANG` and the other locale variables for the initial culture, the `DOTNET_*` settings such as
  `DOTNET_SYSTEM_GLOBALIZATION_INVARIANT`). A request whose values of these differ from the worker's start environment is not the cold
  command's; run.py starts its workers in, and sends every request, one base environment (its own plus the adapter's `WISEOWL_COBOL_*` and
  per-file names), so the two agree.
- **Output is captured per request**, through `Console.SetOut` and `SetError` to byte buffers in the encoding `StandardStreams.EnsureUtf8`
  gives a redirected process (UTF-8 without a byte-order mark), and travels as bytes.
- **Not served:** `--run` in any spelling the parser reads (the compiled program would inherit the protocol's pipes; a program runs as its own process,
  always), a nested `serve`, a line that is no request, a directory that cannot be entered. Each is answered with status 64 AND a `refused` field, and
  run.py reads the field, never the status: a refusal is NO VERDICT, never a compile's exit.
- **Output is capped per request** at the `limit` the request names (run.py sends its `OUTPUT_LIMIT`, 64 MiB): a compile that prints without end is
  ended by the capture's refusal of the write and answered `overflowed`, as run.py ends a cold process there.

**The harness.** The adapter's optional `compile-server` (`config.CompileServer`) names the worker's command and the operations it serves
(WiseOwl: `{cobol} serve`, `compile` and `flag`, never `run`). `run.py` holds `--compile-workers` of them (default a quarter of `--jobs`, at
least one; 0 is the cold path. A warm worker holds 177 MB after its first compile and 235 MB after 60, so the 32 partitions' two each are about 15 GB,
against the 203 cold `cobol.exe` of 170 MB the family held at once before) and sends each served operation
to an idle worker (`WorkerPool`, `Run.operation`). THE CRASH AND HANG RULE: a worker that ends before it answers (`Step.died`), or does
not answer within the hang guard (`Step.timed_out`), ends THAT request only: the compile is NO VERDICT as a cold crash or hang is, the worker is
killed and reaped, and the next request starts a fresh one. A flagged test's control compile is made once per (edition, control) per run
(`Run.control_compile`); only whether it translated is read of it.

**Proof that no verdict changed.** A differential over every compile the suites make, once as a cold process and once through a worker, in the same working
directory, comparing the exit status, both streams and the SHA-256 of every file written (the listing's compilation instant masked):
15,280 compiles (the 1,981 tests of the four suites, compile and flag operations; the 5,614 refused programs of the wiseowl diagnostics population at each edition they are refused at; the 459 NIST programs through `--nist NAME`), 2,435 emitting an assembly and 12,845 refused with 65: **15,273 identical** and 7 differing, all seven sources that read WHEN-COMPILED, whose generated C# and assembly hold the compilation instant, so two COLD compiles of them differ too (checked); the listing's heading instant is masked. A second pass of 240 compiles on the final binary: 0 differing.

**Measured (Debug, a host loaded by the differential and other agents' test runs; CPU, summed over the process tree through a Job
object, is the solid figure).** Two of the family's 32 shares, 62 tests each, `--jobs 8` as `RunPyHarness` runs them, the same `cobol.exe`:

| run.py | share 0 wall / CPU | share 1 wall / CPU |
|---|---|---|
| before: `origin/main`'s harness, a cold compile per program | 59.5 s / 239 s | 40.9 s / 256 s |
| this harness, `--compile-workers 0` (the cold path, with the control memo) | 38.8 s / 244 s | 40.9 s / 253 s |
| this harness, warm workers | 19.8 s / 45.5 s | 22.1 s / 49.4 s |

CPU falls to a fifth (3.9 s to 0.75 s per test; what remains is each program's run, `dotnet prog.dll`, and the workers' own cold start). The
complete test, `BothRunnersVerdictDriftTests_P0` and `_P1` (run.py through workers, then the in-process judge of the same tests), ran 65 s each
on the same loaded host.

**The child budget.** A worker is a LEAF child that lives for the run, and holding a slot for its life would pin a slot
while the worker idles through its test's program run, so the slot is held PER REQUEST: `WorkerPool.request` is the one place a worker is given
work, as `execute` is the one place a program or cold compiler is started, and each wraps its child in one `child_slots().acquire(...)`
whose wait is never charged to the request's hang guard (the guard starts when the slot is held: `WorkerPool.request` calls `worker.request`,
whose answer wait is the guard, inside the slot). An idle worker holds no slot.

**Guards.** `CompileWorkerTests` (Unit): a request is answered as a cold process answers it (exit, streams, assembly bytes), sees its own directory and
environment and no other's, and what the worker cannot serve is refused. `run.py --self-test`: the same verdicts through workers as through cold processes, a control compiled once, a worker that dies or hangs ends
one request, and a request holds a child slot for its length and frees it after.

**Not done here.** `scripts/guard-compile.sh`, the CLI guard's per-program `dotnet "$CLI" --nist` loop, still starts a cold process per program.

---

## 4. Standing risks
1. **Snapshot brittleness.** Emitted-C# snapshots (net 3) diff on almost every emitter refactor, which is why the
   characterization corpus is small and representative.
2. **A Linux-only compiler red is found in the merge group**, since no local run tests Linux per change; §3.15's tool
   reproduces it on the development host.
3. **CI time grows with the suite.** The weighted shards (§1.4) and the partitions (§3.11) are re-measured when the
   population or the hosts change.

