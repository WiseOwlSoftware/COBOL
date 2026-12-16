# DESIGN — Test, Build & CI Architecture

Status: AS BUILT. Section 0 is the pipeline as it is; the `gate` skill states its rule (THE RULE, owner decision).
Every later section describes the mechanism it names as it is now; how it got here lives in `DEVLOG/` and in git.
Scope: the harness, build and CI machinery that keeps the battery green: the test projects, the NIST and
characterization nets, the verdict-evidence rules every harness obeys, the gate and its slot cap, the compiled-program
cache, the merge queue and CI, and the local gate's lanes.

Section numbers are anchors. Code, workflows and tests cite them (`DESIGN-test-build-ci.md §3.14.6`), so nothing
renumbers: a section that was retired leaves its number unused.

---

## 0. THE PIPELINE AS IT IS

The goal is the compiler (CLAUDE.md): the gate and CI exist to build it and run the tests that prove its behavior, and
nothing else runs in them. This section is the design in the order a change meets it; later sections describe single
mechanisms in detail.

1. **The one gate, at the branch's head** (`pwsh scripts/build-local.ps1 -Priority BelowNormal`, `scripts/gate.py`;
   §3.13, §3.14). The gate decides a lane from the diff's paths (`scripts/lane_classification.py`, §3.18): a change no
   compiler test or build reads runs the tree audits alone, no slot and no build. Any other change builds the solution
   once and runs the WHOLE population of every test target (`scripts/build_targets.json`) not up to date at its key, one
   host each at once under a gate slot (cap 2), the classes red last time first and then longest first by
   `tests/_shared/test-weights.json`, each population checked by name against its listing (`scripts/test_population.py
   check`). The tree audits (`scripts/gate_audits.py` `AUDITS`) run beside the build and the hosts, and are only the
   checks that guard what the compiler emits or what its tests read: BUILD TARGETS, CONFORMANCE SUITE, EDITION GATES and
   RULE CHAINS. The gate runs no script self-test. A gate runs detached, records its head, its measured tree and its
   base, and a re-gate of an unchanged tree answers `REUSED` from its GREEN record (§3.14.12).
2. **The landing reads that record and gates nothing** (`python scripts/orchestrator/enqueue.py land <branch>`, §3.17.2).
   It refuses a tip no GREEN record covers, merges `origin/main` in with plain git (`git_merge.py`) and queues one pull
   request, titled by the branch's newest commit, in GitHub's merge queue. No DEVLOG entry is written, stamped or
   required.
3. **The pull request's own run is `changes` and `ci-gate` only**; the merge group runs the matrix.
4. **The merge group is the whole-population net and the ONLY run of the merged tree, of Linux and of Release**
   (`.github/workflows/build-and-test.yml`, §1.4): sixteen Linux and eight Windows weighted shards build the solution and
   run Unit, RepoDrift, BuildGraph, Characterization and Conformance, Linux re-running the NIST goldens at
   `--std 2023 --permissive`; `ci-gate` checks their union against one listing per OS and assembly. Linux runs every
   target in Release. Windows runs Debug, and runs a target only when the store ref holds no pass for it at the merged
   tree's key: the local gate's pass stands for it there (§3.14.14).
5. **A merge-queue red is classified before anyone is blamed** (`scripts/orchestrator/land_lane.py`): the failed run's
   red cases are compared with the branch's GREEN record; a red that is infrastructure or a runner difference is
   re-queued once, any other is a bounce for a finisher. No flake is retried inside a run: a flake is a kb/Work defect
   fixed at its root.
6. **The nightly runs the compiler tests too slow for every landing** (`.github/workflows/nightly.yml`, §1.4a): the CLI
   NIST guard, the 1985 suite against its record, the GnuCOBOL differential, the runner-drift family on Windows and the
   two oracle censuses. It blocks nothing.
7. **Per accumulated batch**, before a release: the comprehensive battery (`scripts/battery.sh`) in its own worktree.

---

## 1. Current state

### 1.1 Test projects
| Project | Role |
|---|---|
| `tests/WiseOwl.Cobol.Tests.Conformance` | End-to-end program behavior against COMMITTED goldens only: the differential feature tests (`*DifferentialTests.cs`), `NistDifferentialTests` (the corpus goldens, `[MemberData]` over `corpus.tsv`, §3.2), `VersionMatrixTests`, `ConformanceSuiteTests` (the one runner of `conformance-suite/cases`), `EditionHarness`, `CompilerUnderTest`/`CutRunner`. The theory-heavy families are PARTITIONED across xUnit collections (§3.11). |
| `tests/WiseOwl.Cobol.Tests.Unit` | Runtime kernels, `CheckOnlyCompileTests`, the CLI parser, `EditionContextTests`, the construct and reserved-word registries. |
| `tests/WiseOwl.Cobol.Tests.Characterization` | The behavior-neutrality harness (§3.3): diagnostic and emitted-C# snapshots over `tests/characterization/`. |
| `tests/WiseOwl.Cobol.Tests.RepoDrift` | The tests that hold the repository's data files and records to the compiler. |
| `tests/WiseOwl.Cobol.Tests.BuildGraph` | The tests that start a build of their own (§3.14.3, the exclusive stage). |

Every one is gated whole (§3.13) and runs under `GateTestFramework` (§3.14.3).

### 1.2 The differential oracle
`CompilerUnderTest.cs` defines `WiseOwlCobolCompiler` (drives `CompilerDriver`) and `CutRunner`. The `*DifferentialTests.cs`
compile each source and compare its normalized stdout (`CutRunner.Normalize`: the host's newline, CR LF or LF, as LF,
per-line trailing-trim, trailing line ends dropped; a lone CR, a form feed, NEL, LS and PS are output and stay; the conformance suite's `run.py` `normalize()` is the same rule, both held to
`conformance-suite/harness/normalization-fixture.json`) with a committed golden under `tests/differential/`
(`DifferentialGolden.Assert`). There is no
second compiler to compare against, so a new golden is spec-derived and never baked from another engine.

`NistDifferentialTests` compares output to the committed goldens `tests/nist/valid/*.txt`. Its program set and every
chain's predecessors come from `tests/nist/corpus.tsv` through `CorpusManifest`; the guard derives its population from the
same file (`scripts/guard-population.sh#guard_nist_population`: the asserted rows plus their declared chain predecessors),
so the two NIST legs run one population by construction.

Both legs compare a report on ONE acceptance basis, written in two languages by nature: `NistRunner.Normalize` (C#) and
`scripts/guard-verdict.sh#guard_normalize_into` (shell). Lines end at LF; every CR goes with the spaces before it (a CR
LF golden, and the overprint `marker   \rtext` of a WRITE … ADVANCING 0); the spaces before a form feed go and the form
feed stays, because a page eject is not a line advance; each line loses its trailing spaces; the COMPUTED= operand is
masked; trailing empty lines and the final line end go. NEL, LS, PS and a vertical tab are characters. Both arms are
graded on the cases of `tests/nist/normalization-cases.json` (`NistWrittenFilesTests` for the C# arm).

Both legs run a program in ONE environment, written once as data: `tests/nist/run-environment.tsv` (`NAME<TAB>VALUE`
lines, `{run-directory}` the program's own run directory), read by `NistRunEnvironment` (C#) and by
`scripts/guard-run-group.sh#guard_run_environment` (shell), each refusing a malformed line or a repeated name, loudly.
It declares external SWITCH-1 ON, the default locales pinned to `INVARIANT` and the MCS directory, the same variables
`CutRunner.RunExit` sets for a program, so the CLI leg, which has only the file, gives its programs the environment the
C# leg's get. And both read the exit status BEFORE the report: a run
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
- `scripts/guard-compiler.sh` — ⭐ the ONE place that answers "which compiler is this gate measuring?". `guard_assert_compiler_identity`
  reads the resolved CLI's own `.deps.json` and REFUSES to run when the closure lacks `WiseOwl.Cobol.Compiler`, so a path typo,
  a stale bin directory or a project rename never silently points the gate at another binary.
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

### 1.4 CI (`.github/workflows/build-and-test.yml`) — build and the test populations, behind ONE required check

Triggers: `pull_request` and `merge_group` into main, `push` to main, and `workflow_dispatch`. A pull request's run is
cancelled when its head moves; a push run never is.

- **`changes`** decides whether the matrix runs: never on a pull request (the merge group tests it on top of main);
  always in a merge group or a dispatch; on a push to main only when no green non-PR run of this workflow already tested
  that commit (the merge queue advances main to the commit its group tested, so the matrix is not paid for twice). When
  the matrix runs it plans each leg with `scripts/ci_plan.py plan` (§3.14.14): the leg's configuration, its test
  assemblies and the generated targets they need. Only a merge group reads the build store's ref, and a Windows target
  whose local-gate pass is recorded at the merged tree's key is not run again there; Linux runs every target.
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
- **`supersede`** cancels the merge-group runs the queue replaced (continue-on-error: it never decides a verdict).
- **`toolchain-cache` / `package-cache`** save the toolchain, NuGet packages and the GnuCOBOL testsuite tarball under
  main on a push; every other job only restores them.

Every job states `timeout-minutes` and begins with a checkout retried once.

### 1.4a The nightly (`.github/workflows/nightly.yml`) — the compiler tests too slow for every landing

A scheduled run of main (09:17 UTC) that blocks nothing; each job is independent. `guard`: the NIST corpus through the
`cobol` CLI (`scripts/guard-fast.sh`). `suite-85`: WiseOwl's 1985-suite results against their per-test record
(`conformance-suite/harness/measurements.py verify`), both OSes. `differential`: the GnuCOBOL differential, every
accept/reject verdict compared per case with the committed baseline (Windows). `runner-drift-windows`: the runner-drift
family the merge group runs on Linux only. `member-census` and `cil-census`: the whole oracle population's member
references and its CIL writers.

### 1.5 Discovery
`conformance-suite/harness/generate.py --check` (the gate's CONFORMANCE SUITE audit) refuses every on-disk file no test
declares (it replaced the corpus's `Manifest_CoversEveryProgram_NoOverlap`), so no case goes silently undiscovered.

### 1.7 The shared command-line parser of the hooks (`scripts/hooks/shell_location.py`)
The ONE parser of both shells' command lines and location changes (`cd`, `pushd`/`popd`, a subshell, `bash -c`;
`Set-Location`/`sl`/`chdir`/`Push-Location`, `pwsh -WorkingDirectory`, `Start-Process -WorkingDirectory`, cmd.exe's
`cd /d`), read by `forbidden_commands.py` (every rule) and
`worktree_rm_allow.py`. It is the ONE model of a command line those rules read: heredoc bodies cut out
at their own delimiter lines, and every place a shell takes a command line from walked as one (`$( … )`, backquote and
PowerShell expressions and script blocks; `bash -c`, `pwsh -Command` / `-EncodedCommand`, `cmd /c`, `eval`,
`Invoke-Expression`, also behind `timeout`/`env`/`xargs`/`wsl -e`), each step carrying its nesting depth (one level per enclosing
substitution, group or payload), the directory it runs in, and a walk carrying what its own stdin holds.

---

## 3. The mechanisms

### 3.0 Guiding principle: three neutrality gates, ranked
A change to the compiler is behavior-neutral iff, in order of authority:
1. **Output goldens** (primary, spec-anchored): NIST `valid/*.txt`, the conformance suite's `.out` files and the negative
   `.err` expectations. They are the ISO-conforming oracle and stay byte-identical across a refactor.
2. **Diagnostic goldens** (primary): every emitted diagnostic (code, message, location) for a fixed corpus of positive and
   negative programs is snapshotted; a refactor does not change the diagnostic surface.
3. **Emitted-C# snapshots** (secondary, reviewed): the generated `.g.cs` for a representative program set is snapshotted. A
   pure reorganization leaves it byte-identical; a deliberate change of emission form RE-BASELINES it with explicit review,
   and gate (1) proves the re-baseline preserves behavior. The runtime version a module records (`CobolRepository`,
   `EnsureRegistered`) is the package version, which every runtime major bump raises (DESIGN-external-repository.md §15.4):
   the snapshot holds it as `{RUNTIME-VERSION}`, substituted only where it is the runtime's own version, so a bump
   re-baselines nothing and an emitter stamping any other version still diffs.

Gates (1) and (2) are hard (red = stop). Gate (3) is a reviewed diff, never auto-accepted, never silently drifting.

### 3.1 Test project taxonomy
The three projects of section 1.1 live under one namespace root `WiseOwl.Cobol.Tests.*`. `ConformanceSuiteTests` is the one
suite runner (it replaced `CorpusRunnerTests`), and no test compares against a live second compiler.

### 3.2 The green-corpus single source of truth: `tests/nist/corpus.tsv`
Replace the three copies with ONE declarative manifest, consumed everywhere.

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
  exception-name. COBOL-85 has no exception conditions, so its report names the I-O status and file alone, and the run is pinned by the condition's COBOL-85 status class: the first status digit
  §2023:9.1.13.1 corresponds to it, among 1985's critical classes 3, 4 and 9 (§1985:VII.1.3.5 p3), so
  EC-I-O-PERMANENT-ERROR is a 3x and EC-I-O-LOGIC-ERROR a 4x, and the report names no `EC-`. The rule is
  `CorpusManifest.Cobol85StatusClass`, read by `CorpusManifest.AssertAbnormalEndNames` (the one C# reading of the
  report); the guard, which always compiles at the NIST edition (85), reads its tabulation `GUARD_TERMINATES_CLASS_85`
  in `guard-population.sh`. The shell reader of the marker is `guard-population.sh` (`GUARD_TERMINATES_MARKER`,
  `guard_terminating`), which the audit also asks; the C# reader is `CorpusRow.ExpectedTermination` (used by
  `NistDifferentialTests`).
- `CorpusManifestTests` checks the manifest against the disk: every `tests/nist/programs/*.cob` is listed; every `green`
  row has a `valid/<name>.txt`; every `divergent` row has a non-empty note containing a `§` citation.

This kills smell #3 and makes "add a green program" a one-line manifest edit.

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
  file has no line terminator, an indexed store is binary. They pin WiseOwl COBOL's own file format (the standard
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
  were run by the guard only; the first Linux run of the written-files arm failed on them for having no golden to
  grade against, and the differential now runs them as green rows (they match on both hosts).
- **Re-capture** after a deliberate format change: `WISEOWL_COBOL_UPDATE_NIST_FILES=1 dotnet test … --filter
  NistDifferentialTests`, then review `git diff tests/nist/valid-files` — the same discipline as
  `WISEOWL_COBOL_UPDATE_SNAPSHOTS`.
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
- **Re-baselining** is a deliberate, reviewed action, never run in CI (CI always compares), and THE ONE RULE for every
  re-recordable pinned file. A re-record is legitimate when the change INTENDS the output change (a codegen or diagnostic
  fix, a new construct, a model property): the report says so and the diff shows in the pull request. A behaviour-neutral
  change (a conversion, a refactor) re-records nothing; gate (1) proves a re-baseline preserves behavior. Run the switch
  on a filtered `dotnet test` of the one class, never on the whole run:

  | Switch (`=1`) | Class | Pinned file | Preflight class |
  |---|---|---|---|
  | `WISEOWL_COBOL_UPDATE_SNAPSHOTS` | `EmittedCSharpSnapshotTests` | `Characterization/Snapshots/*.g.cs.txt` | yes |
  | `WISEOWL_COBOL_UPDATE_SNAPSHOTS` | `DiagnosticSnapshotTests` | `Characterization/Snapshots/*.diag.txt` | yes |
  | `WISEOWL_COBOL_UPDATE_LISTING_SCHEMA` | `ListingJsonSchemaDriftTests` | `src/WiseOwl.Cobol.Listing/Json/listing-v1.schema.json` (also decide the schema version, DESIGN-listing.md 7.3) | yes |
  | `WISEOWL_COBOL_UPDATE_NIST_FILES` | `NistDifferentialTests` | `tests/nist/valid-files` | no |

  `scripts/gate_host.host_env` clears every `WISEOWL_COBOL_*` variable from a gate host, and `scripts/preflight.py` uses it, so
  a switch left in a shell never turns a comparison into a re-record that passes.

### 3.5 Diagnostic-code registry
The compiler's diagnostics are a first-class catalogue, `DiagnosticCatalog` (`src/WiseOwl.Cobol.Editions/Diagnostics/`): each
rule has a `DiagnosticDescriptor` (`Code`, a stable `Id`, `Severity`, `Title`, `IsoSection`, `SuppressKey`), so the version matrix, `--suppress` and per-rule tests key on an address instead of a literal.
`DiagnosticCatalog.All` reflects the public descriptor fields, so a new descriptor needs no hand-kept list.
- Every descriptor has a unique `Id`, and codes are unique outside the declared split families.
- `docs/DIAGNOSTICS.md` is a RENDERED view (`pwsh scripts/gen-diagnostics-doc.ps1`, §3.17.4), never committed.
- The diagnostic goldens of gate (2) key on these stable codes.

**The wire encoding of a diagnostic is part of the diagnostic**. A message carries its ISO citation, so it
carries non-ASCII (`(ISO §2023:11.10.3 SR5–6)` holds U+00A7 and U+2013). `WiseOwl.Cobol.Runtime.IO.StandardStreams.EnsureUtf8()` is
the ONE place that rule is written, and BOTH process entries call it: `Program.Main` in the CLI before it parses an argument,
and `ProgramTable.RunModule` for a compiled program's `Main` (never a host entry such as `RunMain`, whose host owns its
console). No golden can see a violation: the corpus runner matches `.err` files on a pure-ASCII code
substring and the harness decodes every capture as UTF-8. The witness is therefore a BYTE assertion through a redirected
stream, `CliDiagnosticEncodingTests`, which drives the CLI from a console forced to cp437 on Windows and FAILS if that code
page was not actually in force (a child with no console inherits .NET's UTF-8 default and would pass on a broken build).

### 3.9 DEVLOG
The live state is `docs/REARCHITECTURE_PLAN.md` section 0. `DEVLOG/` is history, one file per entry; no gate,
landing or CI job writes, stamps or checks an entry. `docs/DOC_INDEX.md` names the one canonical doc per subsystem.

### 3.10 THE VERDICT-EVIDENCE INVARIANT (the instrument gate — plan §11 A12/A12b/A12c/A12d/A12e)

> **A missing observation is not a negative observation.** Every harness in this repo produces verdicts about
> the compiler. Each of them had the same defect, and each of them had it silently: an outcome the harness
> *failed to observe* was folded into a bucket that means *the compiler did something wrong*. This section is
> the design rule that closes the class, and every gate below implements it.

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
and it fails the gate as UNRESOLVED so it gets read rather than absorbed.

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
   returns **two files** over a tree whose programs are `AT_DATA` heredocs inside `.at` wrappers. Two waves
   therefore proved a shape absent from a corpus the gate then found it in, twice. The rule: **one executable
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
| `tests/_shared/ProcessObserver.cs` | **THE one child-process observer.** It replaced seven copies of "start `dotnet`, wait N s, return whatever came back". A run that does not complete raises `HarnessNonObservationException` and never returns partial output for a caller to compare. It retries **once, serialized**, first: that re-attempts a measurement that did not complete, not a failed assertion. A process a test holds open (`tests/_shared/LiveProcess.cs`, a file-lock holder) is started by the same rule: `LiveProcess.StartExpecting` takes its first stdout line, printed before the test sent it anything, and a first line that does not come within the unit kills it and starts it once more under the observer's retry gate; a second miss is the non-observation, and every live non-observation names its tree's processor time and live processes and the host's load (a holder that answers in under half a second alone was silent for the whole unit under three gate hosts). A tree killed at its budget has not necessarily ended: the wait after the kill is read, a process of the tree still alive makes the attempt `ProcessOutcome.SurvivedKill` (every survivor named in the detail and carried held, a handle or an id with its start time, never a bare id), and the retry waits for them on that hold (`SurvivorWaitMs`) before it restores the run directory, or raises the non-observation naming them. A tree that ended with its output still open `DrainWaitMs` (5 s) later, a process outside it holding a pipe, is `ProcessOutcome.OutputHeld`, a non-observation naming the pipe's holders. A caller that runs a PROGRAM in a directory names it (`runDirectory:`), and the retry starts from the state that directory had before the first attempt (`RunDirectoryState`; a larger file the killed attempt changed makes the retry a non-observation, never a measurement over another input). **The budget is a rule over the WORK, never one fixed number** (`tests/_shared/ObservationBudget.cs`): one harness unit (120 s, `WISEOWL_COBOL_RUN_TIMEOUT_MS`) for the observed process plus one per serial round of the child processes it runs, `1 + ceil(children / parallel)` units. A program that waits on its own clock by design states the wait, which is ADDED to the units and never multiplied (`ObservationBudget.OneProcessWaiting`): CCVS CM102M's three 30-second ACCEPT FROM TIME delays (90 s) are now part of its budget, which is a budget that says what the program does, not an explanation of why it was killed at 120 s on GitHub's Windows runners: that stall (31 s of CPU, then off the processor on an idle host) is UNEXPLAINED and open. A timeout reports the budget, the work it covered, the tree's processor time and live processes, the host's load across the attempt and the durable-flush time of its run volume (`HostLoad.Describe`, `HostLoad.DurableFlushLine`: CM102M makes 544 durable device flushes, so a slow volume stalls it off the processor), so load is told from a hang and a hang from a slow disk (a hypothesis for CM102M, not yet read off a runner). What a killed process had written by then goes to the observation log as one `KILLED-TAIL` record, the last 40 non-blank lines of each stream, a line over 400 characters cut to its END, with each stream's character and line counts (`ProcessObserver.KilledTail`; both streams are drained into buffers the timeout reads while the child still runs, each on a thread of its own (`tests/_shared/StreamPump.cs`, THE way the harness reads a child's stream; `LiveProcess` and every test that starts a process use it, never a thread-pool read, which a test host's blocked pool can stall until the child hangs in a full pipe)), never to the caller: a hung build's tail names the target it stood in. BEFORE the kill, the timeout arm also captures WHERE the child waits (`tests/_shared/HungChildStacks.cs`): every managed thread's stack of every process of the child's tree (the tree's members, `ChildTree.Live`, so a grandchild whose parent has exited is read with the root; on Linux, Yama's ptrace scope 1 lets the host read only its own descendants, and an orphan the kernel has given to another parent is named with the reason it was not read), read through ClrMD (`Microsoft.Diagnostics.Runtime`, the one package the linked `_shared` sources add) into a `hung-stacks-<pid>-<tick>.txt` (the first member's id) beside the observation log, bounded in time (`CaptureBudgetMs`), frames and file size, named with its top frames in a `KILLED-STACKS` record and in the observation's detail; a capture that fails says so in that line and never hides the timeout. Every retry and non-observation is appended to `WISEOWL_COBOL_HARNESS_LOG`, which the gate (`gate.py`'s `leg_env`), every CI test step (`scripts/test_linux_gate.py`) and the Linux reproduction tool point into their results directory; CI uploads it with the TRX, so the rate is measurable and a CI non-observation is readable afterwards. **Every child is the root of a tree of its own** (`tests/_shared/ChildTree.cs`, the one launcher this observer and `LiveProcess` start through, which also adopts the Windows pseudoconsole's child `WindowsPseudoConsole` starts suspended; `DESIGN-landing-pipeline.md` §3.3): on Windows a kill-on-close job of its own that the child enters before its first instruction (started suspended, assigned, resumed) and whose one handle is the host's, so a child that makes a job of its own is still in it and the host's death, however it comes, kills the tree; on Linux what `/proc` reads: the group the child leads, every process whose environment carries the tree's mark (`JobMark`, the scripts' process job's `WISEOWL_PROCESS_JOBS`) and every descendant of a member, so a member in a session of its own is still in it. The observer measures, kills and waits for the tree, and a file read after it (`tests/_shared/HeldFile.cs`) that another process still holds is a non-observation naming the holder. A dead host takes no tree with it on Linux, by decision. |
| `ProcessObservationDriftTests` | Five behavioural facts about the observer, including "a process that never finishes RAISES instead of returning empty output" and "`Observe` reports a timeout with an **empty** stdout" — if that ever returns content, the defect is back. |
| `scripts/guard-nist-audit.sh` | The population + manifest + expectation audit, consumed by the guard so the rule is written once. A plain `divergent` row expects `MATCH` and a `TERMINATES` row expects `TERMINATES <EC>`, the second set asked of `guard-population.sh`; a verdict word it does not know (the retired `LEGACY DIVERGENT` included) is an UNRECOGNIZED finding. `--self-test` proves all sixteen checks can fail, including the two `divergent` arms and the five TERMINATES arms. `guard-fast.sh` runs it, with `guard-population.sh --self-test` and `guard-verify.sh --self-test`, before every guard run. |
| `scripts/guard-compiler.sh` | ⭐ **THE one answer to "which compiler is this gate measuring?"**: `cobol`. `guard_assert_compiler_identity` reads the resolved CLI's own `.deps.json` and REFUSES to run when the closure does not contain `WiseOwl.Cobol.Compiler`. Earned by the guards hard-coding the legacy CLI, so `guard NIST: 353 MATCH` measured the ORACLE for the whole rearchitecture and battery #58's NC215A wrong answer was invisible to it. `guard-verify.sh`'s self-test proves the refusal fires on synthetic manifests. |
| `scripts/guard-compile.sh` | The compile invocation for one NIST program, written once (`cobol` needs `--nist NAME` because its parser binds the next token). Called by the guard's parallel compile and its serial re-observation retry, two call sites that would otherwise each have had to be kept in step by hand. |
| `scripts/guard-verdict.sh` | ⭐ **THE evidence rules for the NIST guard, written ONCE and sourced by its one program runner** (`feedback_one_rule_one_place`). `guard_compile_verdict` (compile arm), `guard_output_verdict` (run + compare arms: normalization, candidate resolution, the FAIL*/footer rules, the verdict), `guard_preserve` (keep a non-MATCH's evidence). It reports through `GUARD_VERDICT` / `GUARD_CLASS` (`match` · `regression` · `no-verdict`) so each caller keeps its own recording and counting, and every function is option-local (`local -`) and returns 0: a scoring routine that can abort a `set -e` caller is not a scoring routine. **The comparison materializes both normalized sides into real files** — corollary 5 — and reads `diff`'s exit status explicitly. |
| `scripts/guard-baselines.sh` | ⭐ **THE baseline-cleanliness audit, written ONCE and called by the guard** (`feedback_one_rule_one_place`). Empty / `FAIL*` / non-zero-footer baselines are refused, unless the program is declared `CCVS-DEFECT` in `tests/nist/corpus.tsv`. The complement is audited here too (a declaration with nothing to describe is a defect). Exits with the FAILURE COUNT, so each caller keeps its own aggregation. |
| `scripts/guard-run-group.sh` | ⭐ **The ONE runner of NIST programs**: each named program in its own clean `mktemp` directory after exactly its declared predecessors. A serial twin, `scripts/guard.sh`, carried a COPY of the rules "kept character-for-character in step" by prose — which had already drifted (one `normalize()` had a `[ -f ]` guard, the other did not) and kept both copies of the compare-arm hole — and ran every program in ONE shared directory, so IX115A graded over the `tf024.txt` IX114A fenced; it is retired, and `guard-verify.sh` fails on any other guard script that runs a NIST program. Compile diagnostics are captured (`<TEST>.compile.log` + `.compile.rc`) instead of `/dev/null`; the run is bounded by `timeout` and its exit status kept instead of `\|\| true`; **any non-MATCH's report, streams and both normalized sides are copied into a run-scoped forensic directory** before the program's dir dies with it (attributing battery #43 cost hours because that directory was already gone). |
| `scripts/guard-fast.sh` | THE NIST guard. Runner stderr captured instead of discarded (a runner could die and take its verdicts with it in silence); the audit gates `ALL GREEN`. ⛔ **FULL FAN-OUT IS KEPT AND THE LOST OBSERVATIONS ARE RE-TAKEN INSTEAD** — capping `-P` would pay for the damage on every run to protect against something the evidence rules now DETECT. Contention cannot corrupt a verdict, only lose one, so step 3b re-runs serially just the lost programs and the members that declare one of them as a predecessor. See this table's isolation row below. |
| `scripts/guard-fast.sh` isolation | ⭐ **Every program is its own job**: its runner gives it a clean directory and runs its DECLARED predecessors (`corpus.tsv` `chain-preds`) there first, so no grouping and no order carries a chain, and a non-predecessor cannot touch a consumer's file at all. It replaced the chain graph's connected components (332 groups over 376 programs, each serial in one directory), which had replaced a hand-written "these six suites run serially" list. Justified by evidence, not guessed: `NistDifferentialTests` runs every asserted program in a per-program directory with only its declared predecessors and is green. A missing predecessor edge shows as a consumer DIFF, never a false green. The leg is throughput-bound on `dotnet` cold-start, not tail-bound; the isolation is kept for correctness and to retire a hand-maintained list, not for speed. |
| `scripts/guard-verify.sh` | `--self-test`, run by `guard-fast.sh` before it measures. **The evidence-rule witnesses** — synthetic runs through the REAL `guard-run-group.sh` over a fake repo root with `dotnet`/`diff` shims on `PATH` and a fake `corpus.tsv`, one rule per case, no corpus and no compiler: absent report → NO-VERDICT, 0-byte report → NO-VERDICT, `diff` forced to exit 2 → NO-VERDICT, `rc≠0` with empty stderr → NO-VERDICT, **a genuinely wrong report → REGRESSION** and `rc≠0` *with* a reason → REGRESSION (the discriminators, without which the fix could turn every regression into a NO-VERDICT and look green), plus the compile arm, the FAIL*/footer rules, the written-files and termination arms, the forensics, **the run directory** (a consumer is not corrupted by a non-predecessor that wrote its file, and gets its declared predecessor's file when run alone — both red against a shared-directory runner — with a discriminator proving the consumer needs the file) and the structural checks (no process substitution in a verdict path; one copy of the rules; one runner of NIST programs). Re-run them against an old runner with `GUARD_GROUP_RUNNER=<old copy>`. |
| `scripts/gnucobol_differential.py` | A rejection needs a non-zero exit **and** a diagnostic; an acceptance needs the artifact. Evidence-free compiles are retried once and then bucketed `NO_COMPILER_EVIDENCE`, which counts as a harness failure and is **named for re-run**, never folded into a divergence bucket. Its population is not its own: it filters with `gnucobol_extract.differential_cases()` before dispatch, so `len(payload)` IS `cases run` and the corpus has one definition. |
| `scripts/gnucobol_extract.py` | **THE external-corpus population, as an API** — `primary_source` (the one "is this a case" predicate, returning the `(member, compile-check)` pair the caller actually needs so nothing re-derives half of it), `differential_cases` (the 1,323), `iter_programs` (the 1,611 COBOL members, what a sweep must read). Both readers call it; there is no second place to define the corpus. |
| `scripts/corpus_sweep.py` | The reachability instrument. The sweep prints a per-population census on EVERY run and refuses to report hit counts when its population check fails, because a clean zero from a reader that opened nothing is no evidence of absence. An absent corpus is a LOUD failure, never a skip. |
| `scripts/fetch-gnucobol-tests.ps1` | **THE fetch the population gate depends on, and a gate in its own right**. Extraction lands in a STAGING directory and is swapped in only after tar succeeded **and** the payload was verified (nothing is deleted before its replacement exists); the archive is named RELATIVE to its own directory, which neither GNU tar nor bsdtar misreads (⛔ `--force-local` is the wrong repair: bsdtar rejects it); and the tar is chosen by ATTEMPTING the work down an ordered candidate list rather than by trusting `Get-Command` (Git-for-Windows' GNU tar cannot read a `.tar.xz`). Every failure prints one `FETCH FAILED: <cause>` line and exits non-zero, and `build-local.{ps1,sh}` both surface it: the gate goes RED with `EXTERNAL CORPUS FETCH FAILED, POPULATION UNMEASURED`. |
| `scripts/external_corpus.py` | **THE one rule for obtaining the corpus in a tree**: present when `tests/external/gnucobol/tests/testsuite.src` exists, otherwise the fetch script runs there, and a fetch that exits non-zero, exits 0 with no corpus or cannot start is ONE named red, `EXTERNAL CORPUS FETCH FAILED, POPULATION UNMEASURED`. The gate driver (`Host.fetch_corpus`), `battery.sh` (phase −½, before the Unit leg and the differential), `record_impact_map.py`, `linux-gate.sh` and the cloud session hook all apply it; battery #89 read NOT GREEN at a green tree because `battery.sh` alone had no fetch. |

**What this does not claim.** The invariant makes a false GREEN and a false RED *visible*; it does not by itself
prove the battery is deterministic. That is the measurement A12/A12d asks for, and it is recorded in plan §11
beside the row, not here.

### 3.11 TEST-COLLECTION PARALLELISM — the partitioned-theory mechanism (plan §11 A13)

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
    public const int Partitions = 12;                     // read by the drift audit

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

**⛔ The invariant, and its gate.** A partitioned family FAILS OPEN: delete one partition class and the rows it owned are
never run, with no error and a smaller, plausible test count. `TestPartitionAudit`, run per assembly by
`TestPartitionCoverageDriftTests`, closes that. It is SHAPE-DRIVEN, not registered: it finds every family by structure (a
top-level, author-written, abstract generic base with one type parameter constrained to `ITestPartitionSlot`), so a NEW
family is covered the moment it is written. Five checks, one per way a family loses rows silently or rebuilds the serial
pole it exists to remove:

| check | what it catches |
|---|---|
| the row source yields NOTHING | every check below would compare an empty union against an empty source and report green |
| slot indices ≠ {0 … `Partitions`−1} | a deleted, duplicated or mis-slotted partition class |
| an EMPTY partition over a non-empty source | more partitions declared than the source can fill, which the union check cannot see |
| a partition outside its even SHARE (⌊rows/P⌋ or ⌈rows/P⌉) | a sliced member that filters by something other than the stride, so one partition grows into the family's pole while the union still covers every row once |
| union of the partitions ≠ the source as a MULTISET | rows dropped or double-run, each named in the failure |

Plus a ladder check, once and centrally: `Slot9.Index => 8` would put two classes in one partition and corrupt EVERY family.
Roslyn emits a nested `<>O` delegate-cache class inside any generic type that caches a lambda, and a nested type inherits its
enclosing type's generic parameter with its constraints, so the audit skips compiler-generated nested types.

**⭐ How many partitions: the host's parallelism, never the row total.** A partition's time is its family's
time over `Partitions` (P), and the leg's ideal wall is the leg's time over the host's T workers, so a partition stays under
that wall while **P ≥ T × (the family's share of the leg's work)**. Neither side moves when a family grows with the leg. A
family's `Partitions` is therefore chosen from the gate host's parallelism and the family's share, at or above its measured
floor (24 for the conformance suite, 16 for the runner-drift comparison, 8 for the optional-word sweep), and re-measured when the host or the shares change, never raised because rows were added.
**The CI shard is a host too**: a merge-group shard runs a 1/N deal of the population on a runner of T
processors, so its ideal wall is the population's time over N × T, and a partition stays under it while **P ≥ N × T × (the
family's share of the population)**; the floor is the larger of the two hosts'. The runner-drift comparison at 8 partitions
broke this (a third of the work, 8 shards of 4 processors: floor 11), and each partition was its shard's Conformance wall. No test bounds
the rows a partition holds: an absolute bound guarded nothing the floor and the share check do not, and it turned every
golden-adding branch red once the suite crossed it.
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
| `ConformanceSuiteTests_P0 … _P31` | 32 | one partition per processor of the 32-way gate host, held above its floor of 24 |
| `OptionalWordSubsetDriftTests_P0 … _P7` | 8 | each an eighth of the SPELLINGS |
| `StorageFormNistEquivalenceTests_P0 … _P15` | 16 | slice-`[Fact]`s of the corpus |
| `BothRunnersVerdictDriftTests_P0 … _P31` | 32 | Linux leg only in the merge group (§1.4, kb/Work PB6591); a REPLAY: `run.py` once per edition its share names, judging the in-process runner's recorded observations through a hook of the WiseOwl adapter, so it starts no program and no `cobol` but one warm compile worker for the 85 compiles the real command makes with its default listing (the in-process judgement of a test is made once per host and shared with `ConformanceSuiteTests`, `JudgedSuite`); the real two-process path runs on a sample that walks every stratum within 64 first-parent commits (`BothRunnersRealCommandDriftTests`, every leg); suites generated once per test host (`SuiteManifest.Generated`); 32 since the suite reached 1,696 in-suite tests, when an eighth was 405-759 s and each was its CI shard's Conformance wall, the merge group's critical path; held above its floor of 16; a share's wall follows how many shares its shard runs at once, so the Linux leg's 16 shards hold two each; every process its run.py starts holds a slot of the host-wide child budget (§3.11.3) |
| `RunUnitFileLockPairDriftTests_P0 … _P7` | 8 | 768 (sharing × open mode) pairs, 96 each |

Four serial classes have no row set to slice (their cases are different programs), so they are split into classes along the
cases themselves over one abstract harness holding the helpers: the keyed-store witnesses, 
`CommitRollbackRuntimeHarness`, `SequentialCommitControlHarness` and the `UsageInheritance` equivalence. The cut is made by
cost; a case added to a class grows that class alone, and a class that outgrows its share is split again at a test boundary.
Whole-corpus assertions stay OFF the partitioned base and run ONCE (`VersionMatrixTests`' catalogue facts, the
alternative-sign-convention test, `BothRunners_RunExactlyTheSameTests`): an inherited `[Fact]` would run N times. A sliced
sweep keeps a POPULATION assertion per partition (its proportional share rounded UP), so a partition that silently stopped
binding goes RED instead of green-and-empty (§3.10 corollary 1).

**Per-row parallelism was measured against the partitions and not adopted**. On the
shared host the arm that collapsed the suite into one class under `Meziantou.Xunit.ParallelTestFramework` led by about 12 %
(p = 0.07); on a host reserved overnight, with the gate cap at 1, six alternated rounds measured 133.2 s (partitions, sd 5.8)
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
run.py processes, 203 `cobol.exe` on 32 processors, at 100% CPU, and a second gate on the host doubled it. Past the processor count
more processes add JIT, context switches and memory pressure, not throughput, and the load turned unrelated cases into
non-observations. A parallelism sized per partition, per test host or per gate is a multiplication nobody states.

**The mechanism: one counting semaphore per machine, sized to the processors.** `ChildSlots` (`scripts/gate_slot.py`) and its C#
twin `ChildSlotPool` (`tests/_shared/ChildSlotPool.cs`) share one lock-file protocol, extending the gate cap's primitives (§3.14.6):
slot `k` is `<git common dir>/cobol-gate-slots/child-slots/<k>.lock`, held by an exclusive OS lock on the one byte at offset 2^30
(`LockFile` on Windows; `fcntl` `F_SETLK` on Linux, the primitive both .NET's `FileStream.Lock` and Python's `fcntl.lockf` are), the
holder's label at the start of the file. The OS drops a lock when its holder dies, so a crashed holder frees its slot and no pid is
guessed at. The cap is the directory's `cap` file when it holds a positive integer (a malformed one is an error), else the
processors (`WISEOWL_COBOL_CHILD_SLOT_DIR` names a throwaway directory for a test). It is NOT the gate pool: that pool counts whole
gates (3), orders them by ticket and class and admits them by commit; this one counts processes, has no queue (a waiter polls in
index order with jitter), no admission and no job binding, so the gate pool's machinery is reused where it is the same job (the lock
primitives, the slot directory, the status listing) and left out where it is not. `python scripts/gate_slot.py status` lists the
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

**Measured (one gate's Conformance project: `dotnet test --no-build`, 30,235 tests, Debug, cold compile cache, the 32-processor
host at 100% CPU with other gates and agents running, so the wall times carry that noise; the peak is the count of `cobol.exe`
descendants of the test host, sampled every 300 ms).** Before (`aa2026f619`): peak **244** concurrent `cobol.exe`, wall **1,261 s**, above
32 in 107 of 376 samples. After: peak **32**, wall **1,020 s**, above 32 in 0 of 492 samples; the same 30,235 tests passed.

### 3.12 THE COMPILED-PROGRAM CACHE — reducing the WORK of a re-gate

The largest repeated work in a gate is recompiling programs when only a test changed (a probe template, a stale test-ref, a
pinned expectation): thousands of cases recompiled although no compiler or runtime bit changed.
`tests/WiseOwl.Cobol.Tests.Conformance/CompiledProgramCache.cs` makes a re-gate reuse every compiled program. **A hit still
RUNS the program** — runtime behaviour is what a case checks; only the compile is skipped.

**Where a case's time goes (measured first; Debug build, serial, a loaded host).** A sampled
corpus case: front end + bind ≈ 60 ms, emit + Roslyn + packaging ≈ 40 ms, the program RUN (a `dotnet` child
process) ≈ 176 ms. A sampled NIST case: front end + bind ≈ 634 ms, emit + Roslyn ≈ 98 ms, run ≈ 203 ms. So
**Roslyn emit is NOT the dominant cost — the COBOL front end is**, and the cache is sized to skip the WHOLE compile
(front end, bind, emit), not only the backend. The run is irreducible; it bounds what a cache can recover.

**The key is complete, by construction and by test.** A cache that omits one compiler input returns a stale
program — a green verdict about code that does not exist — so the key is everything the output depends on:

| axis | how it is keyed | proof (`CompiledProgramCacheDriftTests`) |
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

**The switch.** `WISEOWL_COBOL_COMPILE_CACHE=off` disables it, `=on` forces it. Unset, it is ON for local gates
(`build-local`) and OFF under CI (`CI` set — GitHub Actions always sets it); `scripts/battery.sh`
exports `off`, so **the battery and CI run COLD** (the owner may decide otherwise).

**Measured** — the whole Conformance assembly, 7,951 cases, three back-to-back runs on one unchanged
tree at `BelowNormal` on the shared 32-core host: **cold, cache off: 22 m 53 s**; **first run, cache on and empty: 21 m 31 s**
(the store's overhead is inside the noise); **re-gate, warm, no product change: 1 m 27 s** (13,133 hits, 27 misses: the 6
WHEN-COMPILED programs and the few harnesses whose sources live in a per-case random directory). The compile, not the run, was
the wall-clock pole under full parallel load. The whole store was 49 MB.

**⛔ A Debug build must not depend on the commit it was built at.** The SDK stamps the commit into every assembly
(`AssemblyInformationalVersion` "1.0.0+&lt;sha&gt;", and the Source Link map whose PDB checksum the assembly embeds), so a
test-only COMMIT would change every compiler bit, miss every case and recompile every project. `Directory.Build.props` therefore
sets `EnableSourceControlManagerQueries=false` (and drops the revision suffix) for **Debug only**; Release, the shipped build,
keeps its stamp. Re-measured on the real flow (populate at one
commit, a TEST-ONLY commit, rebuild, whole assembly): build 5 s + 1 m 18 s, 13,133 hits / 27 misses, 7,952 green.

### 3.13 THE POPULATION IS THE SELECTION — the gate runs every case

**The decision.** Owner decision 1: the local gate runs the WHOLE Windows
population for a change a test can read, not its own tests and not a plan's leg 1. The arithmetic behind it
(PIPELINE-REVIEW.md §3.3): A 48-verdict sample had 12 changes in 48 red outside their own tests,
and the impact map that aimed leg 1 missed five reds the population would have run (I14, I17, I25, I29, I31
of the review's incident survey). The selection machinery is gone: the order plan (`gate_plan.py`, its tiers, budgets,
collection cap and whole-tier switch), the impact map (`impacted_tests.py`, `impact_store.py`, `record_impact_map.py`,
`impact_lane.py`, `tools/impact/`, `cs_members.py`, `adopt_main.py`'s feed), the shared timings store
(`.git/cobol-gate-timings/`), the leg handshake and identity records (`GateHandshake`, `GatePlan`, `GateIdentityRecord`,
`GateNameKey`), the implementer scope `leg1|whole` and the light slot pool of `gate_slot.py`.

**The acceptance measurement** (one worktree's build, the
compile cache OFF so every run is cold as after a compiler change, BelowNormal, the box otherwise idle: gate slots 0
held at every start and end; evidence `E:\COBOL-coord\scratch\w-p5\w20261805a\m\*\result.json`). Every run was GREEN:
Conformance 20,468, Unit 39,237, Characterization 37 cases.

| run | xunit threads per assembly | Conformance s | Unit s | Characterization s | wall s |
|---|---|---|---|---|---|
| one gate's populations (three) | 32 (the default) | 246.1 | 138.1 | 4.0 | **247.1** |
| one gate's populations (three) | 16 | 243.2 | 139.1 | 4.0 | 244.2 |
| one gate's populations (three) | 8 | 279.1 | 147.1 | 4.0 | 280.1 |
| three whole gates started together | 32 (the default) | 501.2–502.2 | 277.1–277.2 | 5.0 | **503.2** |
| three whole gates started together | 16 | 871.4–879.3 | 247.1–275.1 | 5.0 | 880.5 |

**The settings fixed on them.** `maxParallelThreads` stays xunit's default, the processor count (32 here, 4 on a GitHub
runner): 16 threads equals it alone and costs 75 % under three gates (Conformance's cases wait on child processes, so
fewer threads overlap fewer waits), and a checked-in `xunit.runner.json` would also bind CI's runners. The gate cap stays
3 (§3.14.6): three gates together take 503 s each, 2.04 times one gate alone, so they finish 741 − 503 = 238 s sooner
than three run one after another. The review's bound for three overlapped gates was 14.6 min; the measured is 8.4.

**What the gate runs now** (`scripts/gate.py`; §3.14.1–3.14.3): the inert lane runs the audits alone (§3.18); every other
change builds once and runs every target's population whole, one host each at once, the audits beside them, the population
checked by name (§3.14.4). Ordering is the one lever left (§3.14.2): the classes red at the previous run first, then
longest first by the committed weights file. The growth trigger reads the
`timings.tests_s` of every GREEN code-lane gate, kept beyond its worktree (§3.14.13).

### 3.14 THE WHOLE-POPULATION GATE, WHOLE-SUITE SPEED AND THE GATE CAP (kb/Work PB1708)

#### 3.14.1 The contract

- **Every gate of a change a test can read runs the WHOLE discovered population** of Conformance, Unit and
  Characterization, every time (§3.13; owner decision 1). Ordering changes WHEN a test runs, never WHETHER,
  with one exception: a red PREFLIGHT (the declared classes whose red means a derived or pinned file is stale, run after
  the build and before the population) ends the gate before the population starts (owner decision;
  §3.14.15). A green preflight's cases are part of the population, run once.
- ⛔ **Sound by construction: every discovered test case runs exactly once.** One host per assembly runs all of it; the
  gate CHECKS it on every run by name (§3.14.4).
- ⛔ **Nothing narrows a gate's host.** The one variable a test host's framework reads from the gate,
  `WISEOWL_COBOL_GATE_FIRST`, only ORDERS (§3.14.2); the other, `WISEOWL_COBOL_GATE_ONLY`, names the cases a RE-GATE of
  a target's key an earlier run measured still has to run, and the population check composes the passes that run carried
  (§3.14.12 item 5); CI's shard variable `WISEOWL_COBOL_SHARD` divides a merge-group run
  whose union `ci-gate` checks (§1.4); every other caller scrubs all three and the MSBuild VSTest channels, and every
  whole-assembly run — the battery and CI as well as the gate — asserts its population with one tool (§3.14.4).
- **GREEN only when every host is green and every population is exact.** A gate is done only on `GREEN`.
- **The verdict line counts the whole population, by discovered case:** `=== BUILD-LOCAL GATE: GREEN — Conformance
  20,468/20,468 · Unit 39,237/39,237 · Characterization 37/37 cases ran (skipped 0) · slot 1 of 3 (…) · toolchain …
  (no class first; run <run-id>-…) ===`. A case "ran" when it has a Passed or Failed result; a case whose only result is
  NotExecuted (a `[Fact(Skip)]`) is counted SEPARATELY as skipped, never as ran (`b3`).
- **The gate has ONE shape** (owner decision; §3.17.3): `build-local.ps1` takes no mode
  and no scope (`-Priority` only sets the process priority) — the audits, a gate slot (§3.14.6), the worktree's gate
  lock, the populations and their check, for an implementer's commit and a re-gate after a fix alike. The battery and CI
  do not use the driver.
- **A gate outlives its caller, and a measured tree is gated once** (§3.14.12): it runs DETACHED in its
  run directory and its verdict file is the one thing any reader waits on, and a re-gate of an unchanged tree answers
  from the recorded GREEN, saying `REUSED` (never from a record of schema below 5, which may be a `LEG 1 ONLY` one); a target the one store shows up to date at its key starts no host, and at a target's
  key a re-gate runs only what an earlier run did not pass (kb/Work PB5099, PB5218; section 3.14.12 item 5).

#### 3.14.2 The order: the classes red last time first, then longest first

- **The first classes** (`scripts/gate_legs.py` `Legs.first`): every test class with a red case in the worktree's previous
  gate run (`TestResults/build-local/`, the newest earlier run with a verdict and a trx), its newest hand-run Linux gate
  (`TestResults/linux-gate/`) or the failed merge-group run that bounced its pull request (fetched into
  `TestResults/ci-bounce/` by `queue_facts.fetch_bounce_results`), read by `test_population.red_classes`
  (the class of each trx definition with a Failed result, through the one trx reader). They are written
  one per line to `<run>/first-classes.txt`, whose path every host gets as `WISEOWL_COBOL_GATE_FIRST`.
  `test_population.TRX_WRITERS` names every live tool that writes a trx file and what the gate takes from it. A trx the gate cannot read
  is named on the console and KEPT in the run directory as `unreadable-<its directory>-<its name>.bad` (never `.trx`:
  later readers glob a run's trx files), and the gate goes on without it: this orders the run, it never selects it.
- **The orderer** (tests/_shared/Gate/GateOrderer.cs `GateOrderer`, installed by `GateAssemblyRunner` in every run): the test
  collections holding a first class go first, then every collection longest first by the committed weights file
  (`tests/_shared/test-weights.json`, each class's median merge-group seconds, written by `scripts/shard_weights.py
  generate`; a collection weighs its classes' sum, a class the file does not name its default), ties in
  xunit's order. Longest first keeps a long collection from starting last and running alone at the end. ⛔ Its output is
  checked to be a permutation of its input (`GateOrder.Permutation`): a dropped or repeated collection throws, and xunit
  then keeps its own complete order. A first-classes file that cannot be read keeps xunit's order too, with a diagnostic
  message; neither can cost a case.

#### 3.14.3 How the hosts run on this runner (xunit 2.9.2 · xunit.runner.visualstudio 2.8.2 · Test.Sdk 17.11.1)

- **One host per assembly, three at once**: `dotnet test <built dll> --results-directory <run> --logger
  trx;LogFileName=<assembly>.trx` (on the BUILT assembly, `Host.test_dll`, so no MSBuild evaluation of the project runs at any of an assembly's up to three starts: listing, preflight, population; `HOST_STARTS_PER_ASSEMBLY`), its whole output to `<run>/<assembly>.log`, inside the gate slot (`Slot.spawn_kwargs`)
  at the gate's priority, each host the root of a ProcessJob (`scripts/process_job.py`) so a RED audit stops its
  whole tree (`Host.stop_hosts`). Each host's report is printed through `scripts/test_leg_report.py` (a green host
  its verdict line, a red one its complete output), in a fixed order.
- **The exclusive stage** (DESIGN-landing-pipeline.md section 3.2): a test that starts a build (`dotnet
  build|publish|pack|msbuild` with a target) lives in `tests/WiseOwl.Cobol.Tests.BuildGraph/`, the `build-graph` target of
  `scripts/build_targets.json`, declared `"stage": "exclusive"` and keyed to the build files (`**/*.csproj`, `**/*.props`,
  `**/*.targets`, `global.json`, `nuget.config`, the analyzer) and its own harness, never the product's sources, so a change that
  touches none of them finds it up to date. When its key moved, the gate runs it after the solution build and before the
  preflight (`Legs.exclusive`): it gives its slot back and queues for the whole gate pool (`GateSlots.widen`: a ticket in
  service order, served when no slot is held, so two widening gates never each hold one slot and wait for the other's), lists
  and runs the target alone, and narrows back to one slot (`Slot.narrow`) whatever the host did; a hang there ends the gate
  HUNG with the population not run. The audits go on beside it (they are no test host).
  An MSBuild evaluation (`-getProperty:`/`-getItem:` and no target) is no build. A staged build audits no package
  (`StagedRepository` runs every build with `NuGetAudit=false` in its environment): the tree's own restore audits the
  tree's packages, and with the audit off a staged restore whose packages the global packages folder holds, as it does
  after any build of the solution, asks the network nothing (NuGet logs no request, not even a cache read, where the
  same restore with the audit on reads the vulnerability data of nuget.org). `RestoreAuditDriftTests` turns the audit on
  for the one case that tests it.
- **The gate's build** is `dotnet build WiseOwl.Cobol.Gate.slnf`: the solution less the Benchmarks project, which
  no gated target reads (about 10 s). **The compiler server stays off** (`BUILD_SERVERS_OFF`), a measured choice: a per-gate
  private server (`UseSharedCompilation=true`, `SharedCompilationId` per run) took a cold solution build from 121-131 s to 115 s
  (about 8 %), and leaves a VBCSCompiler of about 1 GB behind the build for the slot's job to kill; the saving does not pay for a
  server whose lifetime a Linux gate does not bound. **What remains the dominant fixed cost** is xunit discovery of the
  Conformance suite (about 55-65 s per start, three starts a gate: listing, preflight, population).
- ⛔ **THE ONLY PLACE A TEST HOST'S ENVIRONMENT IS MADE** (`gate_host.host_env`): the scrubbed environment
  (`test_population.scrubbed_env`: no `WISEOWL_COBOL_GATE_*`, `WISEOWL_COBOL_SHARD`, `VSTest*` or `RunSettingsFilePath`),
  in English, with the gate's own `WISEOWL_COBOL_GATE_FIRST` when it has first classes and the harness observation log
  in the run directory, one per host.
- **The listings** (`dotnet test --list-tests`, scrubbed, one per assembly, kept as `<run>/listing-<assembly>.txt`) run
  BESIDE the hosts and are joined after them.
- **The built settlers** (`Gate._settle`, DESIGN-landing-pipeline.md section 5.3) run after the build and before any test
  host when the gate tests a target whose build a settler reads (the edges ratchet over the RepoDrift build), from
  `product_clear_env` with the settler's own variable. What one lowered is committed as the one `settle:` commit once the
  audits begun at the first head are GREEN, and the gate measures that commit: its head, trees, keys and audits are fixed
  again there.
- **The threads**: xunit's default `maxParallelThreads`, the processor count, measured best (§3.13); no
  `xunit.runner.json` caps it. The test hosts run Server GC with no background collection.
- **The record** (`verdict.json`, schema 5): the verdict, its line and exit code, the measured head and trees, the head
  a settle commit was made over (`settled_from`), the base,
  the toolchain, the slot, the lane, whether tooling was touched, the first classes, each host's exit, wall and finish,
  the timings (`slot_wait_s`, `slot_taken_s` (seconds from the gate's start to its slot, so the run directory's UTC stamp
  plus it is WHEN the slot was taken), `build_s`, `settle_s`, `tests_s`, `first_red_s`, `wall_s`, the waits beside),
  `assembly_wall_s`,
  `effective_concurrency` and each population's counts.
- **A gate that measured nothing ends `NOT RUN [<cause>]`**, never GREEN and never RED. `gate_verdict.NOT_RUN_CAUSES` is the ONE table
  of causes, each with a class: ENVIRONMENT (the host, not the tree: `settings`, `interpreter`, `toolchain`,
  `toolchain-unread`, `disk`, `tree`,
  `launch`, `run`, `merge-blocked`, `host`, `sdk`, `host-exhausted`, `unobserved`, `host-died`) or BRANCH (the tree's own scripts or merged tree: `driver`,
  `merge-failed`, `population`, `arguments`, `verdict`, `unclassified`). The landing judges a NOT RUN by its class (§3.17.2
  step 3), and a NOT RUN verdict naming no known cause is `unclassified`.
- **THE HOST RUNNING OUT IS NOT A TEST RED.** `scripts/host_resources.py` `SIGNATURES` is the ONE table of
  host-resource signatures: PRIMARY rows are the host's own errors as a .NET process or the dotnet host prints them
  (`Insufficient quota to complete the requested service`, ERROR_PAGEFILE_QUOTA 1454 / ERROR_WORKING_SET_QUOTA 1453;
  `0x800705AF` or `The paging file is too small…`, ERROR_COMMITMENT_LIMIT 1455; `0x8007000E`, E_OUTOFMEMORY), each naming
  its resource (`commit`, `memory`), and one row the harness prints: a HARNESS NON-OBSERVATION (the child never finished,
  so nothing was learned) whose BOTH attempts ran on a host at least 90 % busy names `cpu` (on such a
  host a Release build got 8-10 s of processor time in 360 s; a non-observation on a host with processors to spare is
  UNOBSERVED, below; that row matches text two C# files write, tests/_shared/ProcessObserver.cs and HostLoad.cs). SECONDARY rows are what a test sees after one (an empty output, `exit non-zero:` with nothing said,
  `Decoder ran into invalid data`) and count ONLY in a run that also shows a primary signature of the same KIND
  (`RESOURCE_KIND`: the commit limit and memory are one kind; saturated processors kill no process before it writes).
  `host_resources.judge` reads each red host's failed cases' texts (`test_population.failed_texts`: message, stack trace,
  output), whether its trx explains its red (`PassCarry.red_explained`) and its log. When every red is the host's the
  verdict is `NOT RUN [host-exhausted]` (exit 2, ENVIRONMENT) with `HOST EXHAUSTED (<resource> exhausted): N case(s)
  UNJUDGED (…; every one in <run>/unjudged.txt)` and what to do: wait for the host (`host_resources.wait_hint`: its free
  commit, or the gates and fleets beside it to finish) and gate again, which runs only what the
  gate did not pass (§3.14.12 item 5: the carry is verdict-blind). A test red beside them keeps the gate RED for that red
  and names the unjudged cases apart. A host that could not start (no trx, a primary signature in its log) is unjudged
  whole. Nothing is retried inside the gate. The record keeps `exhausted`, `unjudged` and `peak_commit_bytes`. The landing
  refuses such a record as it refuses any tip no GREEN record covers (exit 14), and the merge-group classifier reads the
  same table (§3.17.2: a red whose every case is the runner's host running out is INFRA).
- **A non-observation is UNOBSERVED** (DESIGN-landing-pipeline.md section 3.1). A failed case whose text
  carries `HarnessNonObservationException` (`gate_verdict.UNOBSERVED_MARK`) and that no host-resource signature took learned
  nothing about the tree (`Gate._unobserved`). A host whose every failed case is one, with a trx that explains its red, is
  no test red. When nothing else is red the verdict is `NOT RUN [unobserved]` (exit 2, ENVIRONMENT); beside a test red the
  gate is RED and the record keeps the cases apart (`unobserved`). The next gate of the same tree runs only those cases
  (the pass carry). The carry hands the earlier run's `unobserved` map to the next gate
  (`Carry.unobserved`, the record's `unobserved_before`). A case unobserved in both runs, on a host with no resource
  signature, is `RED — UNJUDGED TWICE`. A run whose host shows a signature is host-exhausted and counts for nothing.
- **A host that died is UNJUDGED; a host lost twice is RED** (DESIGN-landing-pipeline.md section 3.1). A red host the
  watchdog did not kill whose log carries vstest's `The active test run was aborted` (`gate_legs.HOST_DIED`, read once per
  host by `Legs.run_hosts` into the record's `died`, by file stem) DIED: the cases the listing holds that its trx does not
  report were never judged. When its failed cases are none or all UNOBSERVED and nothing else is red the verdict is `NOT
  RUN [host-died]` (exit 2, ENVIRONMENT), naming the log's line and the listed cases that never ran; its unmeasured
  population is no reason of its own. Beside a test red the gate is RED and names the death apart; in a host-exhausted run
  the death is named in the `NOT RUN [host-exhausted]` line. A preflight host that dies ends the gate at the preflight, as
  a hung one does (`Gate._lost`). The carry hands forward, for every assembly whose key a run of the worktree shares,
  whether or not that run passed anything there (a hung host writes no trx), the names its hangs named
  (`gate_reuse.hang_names`: the tests the stacks name, or `<assembly> host hung` when they name none; the record's
  `hung_before`) and the runs whose host of it died (`died_before`). The next gate runs that assembly whole (its red no
  case explains) and nothing it already passed; a host HUNG again in a name the first hang named, or dead again, on a host
  with no resource signature in that run, is `RED — UNJUDGED TWICE` (`Gate._twice`, at all three places a gate can end
  for a lost host: the exclusive stage, the preflight and the verdict). A GREEN writes each case and host its carried runs
  could not judge to `observed_again` (a host by `gate_verdict.host_case`: `<assembly> host died`, `<assembly> host
  hung`); what the loop does with such a case is DESIGN-landing-pipeline.md section 3.1.

#### 3.14.4 Soundness: the population check — ONE tool for every whole-assembly run

`scripts/test_population.py` (a module and a CLI) answers one question for any run: did the union of its trx files
execute exactly the discovered population? Its callers are the gate driver (per assembly: the module's
`list_population` and `check`), the battery (`battery.sh` PHASE 1, every gated assembly — `check --project … --trx …`) and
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
- a name short → `NEVER RAN` (red, each named) — unless the run was stopped early (a red audit stops the hosts), when the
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
  do not suppress DFA edges. `LexerDfaCacheDriftTests` checks the lexer: after one warm-up pass over the suite's sources,
  no ASCII character of a re-lex leaves the cached DFA, and `s0` is non-null for every mode. Its instrument is a probe on
  the INPUT side (`Lexer.NextToken` and `LexerATNSimulator.Match` each `Mark()` the `ICharStream`, which then walks the
  cached DFA over the coming characters exactly as `ExecATN` will), because in ANTLR 4.13.2 `MatchATN`, `ComputeTargetState`
  and `ExecATN` are not virtual and no subclass can count them. The next predicate on a common prefix is red wherever in the
  rule it sits. DFA edges cover characters 0–127 only and the EOF transition is never cached, so those are REPORTED, never
  asserted. The one-thread wall of the scaling probe fell from 110.1 s to 3.4 s, with ZERO contended `Monitor` acquisitions.
  Sharing one front end across editions was REJECTED as unsound (edition state is cached in the front end).
- **Server GC with a bounded heap count.** Once the lexer lock was gone, 69 % of a 32-thread compile
  probe's wall was workstation-GC pause; `tests/Directory.Build.props` sets `ServerGarbageCollection` for every test host
  and `System.GC.HeapCount` to 8. Server GC's default is one heap per logical processor, and on the 32-processor host the
  GC threads of 32 heaps spin between collections when the processors are contended. Alone on a quiet box the heap count
  changes nothing (the Unit leg, 46,193 cases, identical pass sets: 1,477 to 1,667 CPU seconds by default, 1,488 to 1,697
  with 8 heaps; 4 and 16 heaps the same; a workstation GC 1,915 CPU seconds in 559 s); with legs run at once on the same box
  it does: two Unit legs 1,816 and 1,840 CPU seconds in 233 s by default, 1,457 and 1,471 in 207 s with 8 heaps; four legs
  1,931 mean in 360 s against 1,353 in 312 s. A gate's legs always share the box, and CPU is what concurrent gates and agents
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
- **The gate-cost levers.** The audits run beside the slot wait, not inside the slot hold (about 230 s of every slot
  hold became 0), and the compiled-program cache (§3.12) and the ReadyToRun runtime (§3.16) cut the rest.
- **The compiled-program cache (§3.12)** already stores check-only results, so a TEST-ONLY re-gate hits every continuity
  cell; a gate after a product change misses by design.

#### 3.14.6 The gate cap (M2)

> The gate cap counts WHOLE GATES. The processes inside them (the compiler and the programs a test starts) draw from a second, finer
> pool in the same directory, one slot per processor, held across gates and test hosts: §3.11.3.

`scripts/gate_slot.py` is ONE counting semaphore for the whole repository, served FIFO. It rations builds and test legs, so
the cap bounds the concurrent solution builds as well as the test legs (an inert-lane gate runs neither and takes no slot).
- **Slots.** N lock files `<git common dir>/cobol-gate-slots/<k>.lock`, each held by an exclusive OS file lock (`LockFile` on
  Windows, `flock` on Linux), so a crashed holder releases its slot when it dies and no stale-pid cleanup exists. The holder
  writes its label (who, pid, since when) at the start of the file; on Windows the lock covers one byte far past the end of
  the file, so the label stays readable. The label is informational: a slot is free exactly when its lock can be taken.
- **Tickets.** A waiter first takes a TICKET: under an exclusive lock on `tickets.lock` it increments the monotonic counter in
  `tickets.seq` (rewritten atomically; a counter that is not a number is an error, never a silent reset, since a reset could
  hand a new waiter a number below a live one), creates `ticket-<seq>.lock` and holds it for as long as it waits. A ticket is
  LIVE while its file is locked, so a waiter that dies drops out of the queue by itself. A waiter may take a free slot only
  when no live ticket is served before it, and it drops its ticket only AFTER it holds the slot; a gate that finishes and
  re-gates at once therefore queues BEHIND everyone already waiting. `gate-slot: waiting, k ahead (ticket t, cap N, …)` is
  printed each time `k` changes, `gate-slot: took slot k of N (ticket t, waited s)` on acquisition, and a waiting gate says
  WHY it waits (a count that rises while it waits is a ticket of an earlier class numbered after its own and served first; the gate next
  in line says it waits for the first released slot). A queue whose place does not move, and a gate in its test phase, are never silent either: each writes a
  heartbeat line (`gate-slot: still waiting, …`; `build-local: tests running, n of m test host(s) finished, …`) at least every
  `gate_slot.HEARTBEAT_S` (120 s, `Heartbeat`, an injected clock), because the loop's progress report reads the log the gate
  is redirected into as the group's act (26.7 minutes of silence in the queue, 20 and more in the test phase).
- **Three classes, served in `GATE_CLASSES` order.** A ticket is `landing`
  (`ticket-<seq>-landing.lock`, `COBOL_GATE_CLASS=landing`), `fix` (`ticket-<seq>-fix.lock`, `COBOL_GATE_CLASS=fix`: the
  re-gate of a branch already through a review round, which a review or gate finisher sets, owner decision) or
  `implementer`; every live ticket of an earlier class is served before every ticket of a later one, FIFO within a class,
  with the same cap, so a branch one fix away from CLEAN stops queueing behind a new group's first gate. The order is the tuple's, so a class added to
  it is served at its place. ⚠ Since the landing stopped gating, nothing sets `landing`.
- **What holds it.** A Python caller uses `GateSlots.for_repo().acquire(label)` (released by its `with` block or the holder's
  death); a shell caller wraps a command with `gate_slot.py run [--label TEXT] -- <command>`. `gate.py` takes the slot after
  the worktree's gate lock and BEFORE the build, and holds it through the population check. The audits run BESIDE the
  slot wait, not ahead of it, and a RED audit decides the verdict: `acquire(..., abandon=)` polls the gate's "an audit is
  RED" predicate on every poll, and when it turns true the ticket is withdrawn (the dead waiter's way out), `QueueAbandoned`
  is raised, the slot is never taken, and the gate writes verdict.json and its log and exits non-zero at once. The slot is held
  by the gate's whole PROCESS TREE. On Windows, acquisition puts the holder ITSELF into a Job object with
  `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE` (`process_job.bind_current`, the one copy of the Job-object code) before it
  spawns anything, so no grandchild can escape and a dead driver takes every
  `dotnet` process with it. On Linux the slot's descriptor is inherited by the children (every spawn passes
  `**slot.spawn_kwargs()`), and an `flock` lives until the last descriptor closes, so an ORPHANED Linux tree keeps its slot
  until it exits. ⛔ `spawn_kwargs` also turns PERSISTENT BUILD SERVERS off in every child (`MSBUILDDISABLENODEREUSE=1`,
  `UseSharedCompilation=false`): a reused MSBuild node or VBCSCompiler started inside the slot is a descendant of the holder
  that OTHER worktrees' builds connect to, so the job would kill it in the middle of another gate's build. Acquisition is
  nested in one fixed order (worktree lock, ticket, slot), so no two gates can wait on each other in a cycle.
- **The commit admission.** The cap counts gates; it cannot see what the host can hold. Three whole-population gates beside two probe fleets can run this host out of COMMIT (false reds). So a waiter at the head of the queue that finds a slot free takes it only when
  `host_resources.admit` lets it: the host's free commit (the commit limit, RAM plus the paging files, less the commit
  charge, from GetPerformanceInfo: never free RAM) less each holder's remaining reservation (one gate's peak less what its
  process tree has committed now, read from the holder's pid in its label; a holder it cannot read is reserved a whole peak)
  must be at least `host_resources.GATE_NEED_BYTES`, the measured peak `GATE_PEAK_COMMIT_BYTES` plus the margin
  `ADMISSION_MARGIN_BYTES`, stated there and nowhere else. Otherwise it gives the slot back at once and WAITS first in line,
  saying `gate-slot: waiting for COMMIT … (reading)` and at every heartbeat; `gate_slot.py status` prints `commit admission
  OPEN|WAITS — <reading>`. It is not a second cap: with room it never waits. It is right whatever the paging-file size (the
  owner's machine setting, which sets the limit) and whatever else has committed, because it reads both live. Off Windows
  there is no reading and it is open by that policy (Linux does not refuse a commit by default). ⚠ What a gate adds to the
  host's charge is more than its process tree: the kernel's pools grow with every file it touches (on this host about 8 KB
  of paged and nonpaged pool per cached file on the ReFS Dev Drive, 4.5 million files, about 44 GB of pool, trimmed only under physical pressure), so the tree-based reservation under-counts what a holder has already
  committed and errs toward waiting. Every gate records its slot-held tree's peak (`peak_commit_bytes`: the job's
  `PeakJobMemoryUsed`, `process_job.bound_peak_bytes`), so the threshold is re-measured from records. THE MEASUREMENT:
 two whole-population gates sampled every 2 s from slot to GREEN verdict peaked at 7.5 and
  8.6 GiB of tree commit (12.1 GiB together), and a whole-population gate with the script self-tests beside its test hosts
  at 12.1 GiB (its slot-held job 7.6 GiB), so `GATE_PEAK_COMMIT_BYTES` is 13 GiB and the need 21 GiB. The host's commit
  limit is 137.7 GiB (127.7 GB of RAM and a 10.25 GB paging file, which grows to about 147.9 GiB on demand); with no gate
  running 81 GiB was already committed, 26.5 GiB of it by every process together and the rest by the kernel's pools. Three
  gates (39 GiB) fit on that with nothing else running, so a cap of 3 is safe on commit alone and the cap of 2 more so; what ran the host out was
  three gates beside two probe fleets, and an interactive program of 30 GiB later showed the same pressure, which the
  admission now waits out.
- **Long holds are flagged, never killed.** Every released hold records its duration per kind in
  `holds.json` (the last 50 per kind); `gate_slot.py status` marks a held slot older than 5 times the median of its kind
  (at least 5 recorded) `LONG HOLD`, and the session probe prints it. The flag is advice; the operator verifies the holder's
  pid before stopping anything.
- **The cap is ONE shared setting**: `cobol-gate-slots/settings.json`, written only by `gate_slot.py set-cap N
  [--until ISO] [--why TEXT]` (under `settings.lock`, replaced atomically) and re-read by every waiter on every poll, so a raise
  reaches the queue at once (while each gate read N from its own environment, a cap-1 gate at the head waited for slot 1
  while slot 3 stood free, blocking every cap-3 gate behind it). An expiry (an ISO time with its UTC offset) returns the
  CODED DEFAULT with no one acting; `clear [cap]` removes the setting (the one repair of a malformed file); malformed settings
  stop the gate with the reason. ⛔ THE CODED DEFAULT IS A RECORDED DECISION (kb/Work PB7002), in `gate_slot.py`
  and nowhere else: `DEFAULT_SLOTS = 2`. A setting lives in the slot directory's OWN file, never as a new key of another
  tool's settings (every worktree reads it with its own copy of `gate_slot.py` and refuses an unknown key).
- **Why 2.** The bound is the growth trigger's test-phase limit of 360 s (§3.14.13, `gate_growth.py`): a gate's test legs cost
  about 5,000 CPU seconds (Conformance host about 2,500 to 2,700, Unit 1,450 to 1,800, RepoDrift about 400, the capture about
  350; `process_job` accounting), so N gates testing at once on the 32 processors take at least N × 156 s: 312 s at 2, inside
  the limit, and 470 s at 3, past it whatever else the host runs. A lower cap costs throughput: three whole gates started
  together take 503 s each, 2.04 times one gate alone (247 s), and finish 238 s sooner than three run one after another; at
  cap 1 implementer gates waited 62 % of their wall time (the w1033 survey), and a whole-Conformance leg stayed within 1.25×
  of its quiet time only with no other gate beside it (1.24× and 1.30× with one other gate, 1.58× with two, 1.56× with three:
  evidence `m13`). The trade is measured by `flow_numbers.py` (landings per day, gate minutes per landed note); kb/Work PB7002
  names the reading that raises the cap (`gate_slot.py set-cap 3`). **The host's
  throughput at N concurrent legs (the reserved host):** N copies of the Conformance assembly
  started together inside one slot, runs per hour = N × 3600 / the batch's wall:

  | N | 1 | 2 | 3 | 4 | 6 | 8 |
  |---|---|---|---|---|---|---|
  | batch wall, rep 1 / rep 2 (s) | 125 / 123 | 213 / 217 | 308 / 298 | 421 / 389 | 618 / 594 | 841 / 824 |
  | runs per hour (mean) | 29.0 | 33.5 | 35.7 | 35.6 | 35.7 | 34.6 |

  Throughput rises 23 % from one leg to three and not at all beyond (one quiet leg already keeps most of the 32 processors
  busy, counting the compiled programs it runs as children). At N = 8 ten runs ended RED on a HARNESS NON-OBSERVATION (a
  compiled program not finished in two 120 s attempts at 77–87 % host load), never on a value.
- **Who takes one.** Every gate (one shape, kb/Work PB3022). The BATTERY never takes a slot and never waits.
  `gate_slot.py status` prints the cap with who set it, EVERY held slot (one taken under an earlier, higher cap included) and
  the live tickets in queue order. ⛔ The cap does not span operating systems: a Windows lock and a WSL lock on a drvfs mount
  do not see each other. So the Linux tool (§3.15) takes its slot on the host it is started on: on the Windows host, around its
  hand-off to WSL (`gate_slot.py run`, a hold of the kind `linux-gate.sh`), where it is counted against the cap like a gate.
- **THE CHECK POOL: the standalone checks run BelowNormal and bounded, by construction.** The gate's checks also run
  OUTSIDE any gate: `gate.py --audits-only` and `preflight.py` (an implementer's own proof before it reports, the probe's
  controls). A preflight builds the solution and starts a test host per target, so N of them at once are N fan-outs, and
  one started at Normal outruns a `BelowNormal` gate beside it. So the WORK guards itself, not its callers: each ENTRY of
  whole-population work calls its guard first in `main`, whoever starts it.
  `process_job.below_normal` lowers the process to `BelowNormal` (Windows: the priority class a child inherits; POSIX:
  niceness 10), never raising one already lower; `gate.py` (every form that runs work) and `probe.py` call it.
  `gate_slot.hold_check` calls it and then holds a slot of the CHECK POOL (`CHECK_POOL`, its own slots, tickets,
  hold history and settings under `cobol-gate-slots/check-slots/`) for the life of the process: `gate.py --audits-only` and
  `preflight.py` call it. The class is the environment's (`COBOL_GATE_CLASS`), and a check started inside a holder's tree
  (`WISEOWL_CHECK_SLOT`, which no product scrub drops) takes none, so a nested check never waits on its own holder. The
  pool has no commit admission (`Pool.commit_admission`): its threshold is a whole gate's peak. Order: a gate-slot holder
  may wait for a check slot; a check-slot holder never waits for a gate slot, so the two pools cannot wait on each other.
  The gate's own audit phase stays outside the check pool (it is bounded by the gates themselves and runs beside the slot
  wait).
  ⛔ **THE DECISION: a pool of its own, `DEFAULT_CHECK_SLOTS = 2`, never a gate slot.** A gate slot would put every check
  behind the gates it is meant to spare (a slot is held 5 to 15 minutes) and would count a check as a whole gate's build
  and hosts. The cap is 2 because the pool holds the preflight, a solution build and a test host per target, the shape the
  gate cap of 2 was measured for above. `gate_slot.py set-check-cap 3` raises it when checks regularly wait above a minute
  while the host has idle cores.

**Retirement is measured** (owner decision): the cap goes when a whole cold Conformance gate at `BelowNormal` costs under
6 minutes on the shared host, which M6 and M7 are what can meet.

#### 3.14.11 The one Python interpreter the gate scripts run

**The rule.** A name on PATH is not an interpreter: on the Windows dev box `python3` is the Microsoft Store alias,
which runs, prints "Python was not found" and exits non-zero; a stock Ubuntu host has no `python`; and in the cloud
image an older `python3` can stay first on PATH. So every gate script runs ONE interpreter, resolved by PROBING each
candidate, in order an explicit `$PYTHON`, then `python3`, then `python`, by running it: a candidate passes only when it
is exactly `toolchain.env`'s `PYTHON_VERSION`, the interpreter CI runs (§1.4); nothing runnable is a
loud refusal, never a skipped check.

**Where it lives.** The probe has to run before any Python can, so it is written once per shell that starts a gate:
`scripts/python-resolve.sh`, sourced by every bash script that runs Python (`build-local.sh`, `linux-gate.sh`,
`battery.sh`, `measure-battery-determinism.sh`, and CI's conformance-shard population steps),
and its PowerShell twin `scripts/python-resolve.ps1`, dot-sourced by `build-local.ps1`. Each sets `PY`; the script then
runs `"$PY"` (bash) or `& $PY` (PowerShell). A script with a verdict line of its own keeps it: `build-local.sh` and
`linux-gate.sh` source the resolver in a subshell and `build-local.ps1` catches the twin's terminating error, so a host
with no runnable Python ends `=== BUILD-LOCAL GATE: NOT RUN [interpreter] — … ===` or `=== LINUX GATE: NOT RUN
[interpreter] (…) ===`, exit 2, as
every other NOT RUN does. Only a provisioner
that installs the interpreter itself (`scripts/cloud/setup-env.sh`, `scripts/wsl/setup-wsl.sh`: `uv python install`)
names one directly. The rule covers the scripts; CI's other workflow steps name the runner image's interpreter
(`python3` on ubuntu, `python` on windows).

#### 3.14.12 A gate outlives its caller, and a measured tree is gated once

A workflow agent's return kills the process TREE of every background command it started (the harness walks the tree; the
agent's shell is in no job object). A gate whose caller returned mid-audit therefore had no verdict and cost a finisher whose
only job was to re-run the same gate at the same head (wave 1150). The bar: the gate's result is PERSISTED and
AWAITED by the orchestrator, never left to an agent's turn budget.

**1. Detached, and followed.** `gate.py` (what `build-local.ps1` and `.sh` run) makes the run directory and starts the gate
itself (`--run <run>`) through `scripts/detached.py`, THE one launch that outlives its caller: a launcher that starts the
target and exits at once (Windows: its own process group and a console with no window, out of the caller's job where the job
allows it; POSIX: its own session, still in any process job the caller is in). The run directory holds `gate.log`,
`gate.pid` and, at the end, `verdict.json`. The caller FOLLOWS it: it echoes the log
as it grows and exits with the gate's own exit code once the verdict file is written, so every caller that blocks on the
`=== BUILD-LOCAL GATE: ` line (agents, `enqueue.py`, a person) sees the same thing; a caller that is killed leaves the gate
running to its verdict. The gate writes `gate.pid` itself, UNDER its worktree's gate lock, so a pid file proves the gate took
the lock. ⛔ **The window before the lock.** The run directory exists and its child is alive for the moment
of interpreter start before the child takes the lock; neither fact says a gate is coming. The launcher therefore records the
child it spawned in `gate.spawn`, and the child's first act under the lock replaces it with `gate.pid`. `gate_runs.gate_phase`
reads a run by THREE facts, never a pid alone (Windows reuses pids): the gate lock is held by a gate writing this run
(RUNNING); else the run has no `gate.pid`, is younger than `START_WINDOW_S` (60 s, read from the stamp in its name) and its
spawn record names a live process (STARTING); else the gate DIED. `enqueue.gate_busy` reads RUNNING and STARTING as a verdict
still owed (exit 12, never exit 14), and `--await` reports STARTING PENDING. To stop a gate, end the process `gate.pid` names.

**2. One way to wait: the verdict file.** `gate_runs.watch` (the CLI `gate.py --await <run> [--worktree W] [--wait-s N]`) reads the
run directory, never a log's tail: the record's line and exit code once `verdict.json` is there; `NOT RUN [verdict]` (exit 2,
BRANCH) when the gate DIED without one; PENDING (exit 4; exit 3 is BUSY) when the wait passes first; `NOT RUN
[run]` (exit 2, ENVIRONMENT) when there is no such directory. A relative `<run>` (`TestResults/build-local/<run>`) names a run
of the worktree that gated it, never of the reader's checkout: `gate_runs.resolve_run` is the one resolution, and every
reader of a run reads through `watch`.

**3. The handoff.** An agent that must return while its gate still runs on its committed head reports the run
(`GATE-PENDING`, with `gate_run` and `head`), and its caller awaits that run's verdict file (DESIGN-orchestrator-loop.md
§4.9).

**4. Reuse: a measured tree is gated once.** Every verdict record (schema 5, `gate_runs.RECORD_SCHEMA`) carries the HEAD, the TREE
the gate measured at its start and again at its end (`Host.measured_tree`: the git tree id of the working tree, tracked files
as on disk and untracked files git does not ignore, written through a private copy of the index that keeps the index file's
own mtime, git's racy-git reference; a path `coord.NEVER_WORK` names measures at HEAD's content, so the harness's edit of the
tracked `.claude/settings.local.json` is no difference and a GREEN at a clean commit measures as that commit's own tree), the
base it planned against and its exit code. A gate whose tree and base equal those of an earlier GREEN run in this worktree
whose tree did not change while it ran, written by a gate that ran the whole population (schema 5 on), takes
the worktree's gate lock, answers from that record WITHOUT running an audit, a slot, a build or a host, and says so: `===
BUILD-LOCAL GATE: GREEN — REUSED: tree … at head … was gated in run <the measuring run> and has not changed
since, so nothing ran (run <this run>); that gate: … ===`. It is keyed on what was measured rather than on a branch or a
head; a RED is never reused. A reused record carries its own seconds
(`timings.wall_s`), so `landing_measure.py` counts what each gate cost.

**5. Targets: each test assembly is a target keyed by its declared inputs and the outputs of the generated targets it
depends on, its passes in one store every worktree shares, and a re-gate runs only what has not passed at a target's key
(owner: "If only one test failed, any retry should test only that one case"; owner decision: "This is precisely what
the Unix make and Windows MSBuild utilities are for. They rerun only what is required due to changes.").** THE RULE
(THE RULE, `gate` skill) asks that every case the merge group runs on Windows already ran green AT THE PUSHED HEAD on
this host under the same `toolchain.env`, never that it ran green in ONE run or in one worktree. A gate of tree
fc15c9ace5 went RED on one harness non-observation among 63,000 cases and the re-gate of the same tree spent 58 more minutes
running the 63,000 again; records-85's gate of tree 241f5fbb05 passed all 64,465 cases and was RED only because the
orchestrate self-tests hung, and its re-gate after a merge of main that brought only `kb/`, `DEVLOG/` and three tooling-lane
scripts ran the 64,465 again.

*The targets* (`scripts/buildgraph.py`, declared in `scripts/build_targets.json`, loaded as one checked `Graph`). A target
has a KIND. A `test` target is one gated assembly: `conformance`, `unit`, `repo-drift`, `characterization`. A `generated` target is a
Python command that writes declared OUTPUTS into `<worktree>/TestResults/generated/<target>/`: `conformance-suite`, the
conformance suite's manifests (`conformance-suite/harness/generate.py --out`, the one reader of the test headers). Each
target declares its INPUTS as path patterns, each naming its reader, its exclusions, the FACETS its key covers and the targets
it DEPENDS on. `@build` (what building a test assembly reads: `src/`, the root and test-tree props, `tests/_shared/`, the
package sources and feed, the CLI's Exec scripts) is every test target's. `conformance-suite` declares `conformance-suite/`,
`tests/version-matrix/` (the traceability inventory of both editions, the schema, the construct catalogue, the reserved
words, Annex A.2 and the conformance register), both rule catalogs, the ISO text, `scripts/spec/` and the modules the
generator imports, found by reading it and by a traced run (kb/Work PB5218); its only facet is the toolchain.
`conformance` DEPENDS on `conformance-suite` and declares its own project, the suite (its tests, expected outputs, adapters,
profiles, `harness/run.py` and `config.py`), `tests/nist`, `tests/differential`, the construct catalogue
(`tests/version-matrix/constructs/`, which its tests read directly), `tests/doc-facts`, the modules `run.py` imports and
`scripts/guard*.sh`, and EXCLUDES the generator's own sources (`harness/generate.py`, `cobol_source.py`, `cobol_text.py`): the inventory, the
rule catalogs, the ISO text and `scripts/spec/` are not its inputs, because none of its sources reads them. `characterization`
declares its corpus and its snapshots. `unit` (the compiler's unit tests) DEPENDS on `conformance-suite` as `conformance`
does (SuiteManifest's readers read the generated suite) and declares, besides `@build` and its project, exactly the files its
sources read: the ISO text, the Unicode data, the rule catalog, the word lists, the construct catalogue and the conformance
register under `tests/version-matrix/`, `tests/nist/`, `conformance-suite/` (less `harness/`, the generator's, reached only
through the dependency) and `tests/doc-facts/`; the inventory is not its input. `repo-drift` (the repository's drift tests,
which bind the documents' data files, the records, the scripts a test runs, the CI files, every test source and the names of
every tracked file to each other and to the compiler, and read the inventory themselves) declares every population input
(`lane_classification.Classification.is_population_input`) and depends on nothing. The split between the two is the BUILD TARGETS
audit's, never a list (kb/Work PB5230; below). Every target excludes `@inert` and `@tooling-lane`, the classes the lane classification
(section 3.18) says no compiler test reads. The graph is refused when it is malformed (`Graph.of`): a dependency on an undeclared
target or on a test target (which makes no output), a cycle (named: `a -> b -> a`), a generated program that is not among its
own inputs or is not Python, a hand-off variable a test host's scrub would not remove. `Graph.order` is a topological order.

A target's KEY (`buildgraph.key`, `buildgraph.keys`, `Host.target_keys`) is the sha256 of its name, its FACETS (of the
platform, the configuration the gate builds, `GATE_CONFIGURATION`, and the toolchain), the OUTPUT DIGEST of each target it
depends on (never that target's inputs), and every `git ls-tree -r` entry of the measured tree whose path its inputs match:
object ids, no file read, about 0.7 s for 35,000 paths. A target with no dependency and every facet hashes exactly as in stage
1, so `KEY_VERSION` is unchanged and stage 1's passes of `unit` and `characterization` stand. So a change to the inventory
alone changes `repo-drift`'s key and `conformance-suite`'s, and `unit`'s and `conformance`'s only when the regenerated suite
differs (Bazel's cut-off on an unchanged output, kb/Work PB5231, PB5230); a change to `docs/`, `kb/`, `DEVLOG/` or a tooling-lane script changes none. A dependency
whose output digest is not known is `Unresolved`, naming it, never a key without it (owner decision: "If it cannot be
resolved, there is a problem/bug").

*A generated target is brought up to date first* (`buildgraph.generate`, `bring_up_to_date`, `Generations.generate`), in
topological order, before any test target's key. It is UP TO DATE when the store records an output digest at its key AND its
output directory holds exactly that digest (`output_digest`: the sha256 of every file's relative POSIX path and content hash,
in path order; no absolute path, time or platform). Otherwise the directory is removed and the command runs under a Python
audit hook (`TRACER`, `traced_run`), and the generation is REFUSED, naming what stopped it, when it exits non-zero, OPENS a
tracked path its inputs do not match (an input excluded as `@inert` included: then the classification is wrong; the run's
bytecode cache is a fresh empty directory of its own, `sys.pycache_prefix`, so every Python source it executes is opened,
whatever loader runs it, an import or `spec_from_file_location` + `exec_module`, and a warm `__pycache__` in the worktree is
never read), OPENS or LOADS compiled code from inside the worktree (a sourceless .pyc, a
compiled extension, which raises no open event and is found in the module list the tracer writes at its end: code with no
tracked source the key could cover), LISTS a tracked directory no input lies in or under, STARTS a process (whose reads no
hook sees), writes a file its outputs do not
declare or leaves a declared output unwritten, reproduces NOT the digest the store records at that key (`Nondeterministic`:
the outputs are kept to compare), or runs while the working tree changes (`TreeMoved`). Only a first generation at a key is
recorded (its digest, file count, seconds, worktree). A gate whose generated target is refused ends RED before any host: a
dependent run on another suite would be recorded under a key it did not run. The generator's seconds: about 13 s traced.
THE TRACE'S RESIDUE: an existence or stat call (`Path.exists`, `is_file`, `is_dir`, `os.stat`, …) raises no audit event.
The STATIC half of the declaration (`buildgraph.static_check`, part of the BUILD TARGETS audit)
covers it before any run: the program's import closure (`source_reads.import_closure`, every import, a lazy one included)
lies in its inputs, and every existence or stat call in the program and its closure, outside self-test functions, probes a
path under its inputs when `source_reads.static_dir` can decide the path from literals and the module's static names; a call
it cannot decide is a finding until the target's `judged` map states, under `<file>|<function>|<call>`, why the path is an
input, and a judgment that names no call any more is a finding.

*The host runs the suite its key names* (soundness, kb/Work PB5231). The gate hands each dependent's host, and its
`--list-tests`, the output directory of each generated target it depends on, in the target's declared variable
(`WISEOWL_COBOL_GATE_SUITE`; `host_env`, `test_population.list_population(handed=)`), set after the scrub so no stray one
reaches a host. `SuiteManifest` reads that directory when it is handed one and generates its own only when it is not (a hand
run, CI): one generation per gate, and the key a pass is recorded under is the digest of the suite the host ran. After the
hosts, the gate digests each handed directory again (`_check_generated`): a change is a RED reason (`GENERATED OUTPUT
CHANGED`) and the dependent's pass is not recorded. A host that was handed nothing generates its own and records
`GENERATED-OWN  <target>` in its observation log (`SuiteManifest.OwnGenerationMark`); a gate whose dependent host log holds
it is RED (`GENERATED BY THE HOST`) and records no pass, so inside the gate the fallback cannot stand. Only the gate's runs
are keyed: a hand `dotnet test` or a CI run generates its own suite and records no pass in the store. A pass records the
output digests it was keyed on (`depends`). The BUILD TARGETS audit admits a read of the dependency's PROGRAM only at its ONE
hand-off site, the source that names both the variable and the own-generation mark; a second source that runs or reads the
program reads every input of the generator, none in the dependent's key, and is a finding. The verdict line names each generated target (`conformance-suite generated in 13.1 s
(output 1a2b3c4d5e6f, 5 file(s))` or `… up to date …`) and the record keeps `generated`.

*The store* (`buildgraph.Store`) is `<git common dir>/cobol-build-store/<target>/<key>.json`: one small record per target and
key (the counts, the facets, the worktree, run and head that proved it), written whole. A target is UP TO DATE exactly when
the store holds a pass at its key: that is the only rule, so a pass recorded in worktree A is up to date in worktree B at the
same content (a branch re-cut from main, a second worktree). The store holds only what was proven: after its population check,
`PassCarry.record_passes` records each assembly whose host was green (or that needed no host because its carried passes covered
it) and whose population was EXACT, and whose KEY did not move while the gate ran. **A pass is keyed to its target's
declared inputs, never to the whole tree**: the gate computes every key again at the tree it measures after
the hosts (`PassCarry.end_keys`, recorded as `keys_end`; a generated dependency's digest read from the store at its key
there), and a target whose end key equals its start key had no input change while it ran. Before this, `record_passes`
recorded nothing when the tree moved at all, so a plan file committed while a gate ran (golden-2002-8, run
000002-20261116T031738Z: 3,184 s, `recorded: []`) voided three passes whose keys it did not touch, and the next gate re-ran
Conformance, Unit and RepoDrift at the same keys. A target whose end key differs or cannot be resolved records nothing; the
whole-gate REUSE (section 3.14.12) still needs the whole tree unchanged, because it answers for the audits too. A red, a
partial or an unmeasured population records nothing.

*A gate, per target.* After the lane (section 3.18) says full, the gate computes each target's key and asks the store. A
target up to date starts no host and is not listed; its verdict-line entry is `<assembly> up to date (run <run> of
<worktree>, N cases)`, and the record keeps `keys`, `up_to_date` (each target's pass: its worktree, run and evidence
directory) and `recorded` (the passes this gate wrote). When every target is up to date,
nothing is fetched, built or run: the audits run and the line says `GREEN — EVERY TARGET UP TO DATE (kb/Work PB5207,
PB5218): the store holds a pass at each target's key: …; what ran now: the audits, GREEN`. The audits are never carried:
every gate runs them at its own tree. An audit that turns RED after every test host has exited stops no host (`_Live.stopped_any`): the hosts' results are whole, the
populations are checked, each exact green one's pass is recorded, and the verdict is RED for the audit alone.

*At a target's key, a re-gate runs only what has not passed* (`PassCarry.carry`, `Legs.plan`). For each target that is not up to
date, an EARLIER RUN of this worktree counts when it is a full-lane run (schema 5 on) that measured its own tree, is not
itself a REUSED record, and recorded THIS key for that assembly, a key that did not move while it ran (`tree` equals
`tree_end`, or its `keys_end` names the same key; an audit-stopped run has no `tree_end` and counts for
nothing). Its PASSES (`test_population.passed_cases`: a definition with
a Passed result and no Failed one; a failed case, a harness non-observation and a skip are not passes) are carried. The gate
lists that assembly's population first (about 2 s), writes the listed names the carried passes do not cover to
`<run>/only-<assembly>.txt` and hands the path to its host as `WISEOWL_COBOL_GATE_ONLY` (`host_env`, the one place a host's
environment is made); an assembly with nothing left has no host, and one whose host was red for a reason its cases do not
explain (`red_explained`) runs whole. The test framework's `GateOnly` (tests/_shared/Gate/GateOnly.cs, beside `GateShard`) runs
exactly the discovered cases whose display names the file holds, and refuses the run when the file is unreadable or names
none; discovery never sees it, so `--list-tests` is still the whole population. The population check composes the same way:
`test_population.check(..., carried=)` counts a carried pass as ran only when this run did not repeat that name and the
listing printed it, so a case neither carried nor run is still a named NEVER RAN, and the verdict line says `N carried from
run(s) …`. The per-case evidence stays in this worktree's run directories (the store holds whole-target passes only); the
earlier runs' trx stay as long as `KEEP_RUNS` keeps them, and a pruned source costs a larger retry, never a wrong verdict.

*Reading the evidence.* `gate_runs.measuring_runs` is the ONE resolution of the run directories that hold a verdict's evidence: the
run that measured it (or the one a REUSED record names), `composed_from`, and the run of every target the store showed up to
date, in whichever worktree recorded it, while it exists. The landing lane's classification of a merge-queue red reads the
branch's trx through it. A gate that found a target up to date or carried passes writes no growth sample (section 3.14.13).

*The declarations are checked, not trusted.* The BUILD TARGETS audit (`python scripts/buildgraph.py check`, one of the
gate's AUDITS) reads every test source of an assembly and each `tests/_shared` file it uses (by the top-level types it names,
transitively) and finds every repository read it spells: a `TestRepo` helper with its leading literal segments (a collection
expression's elements included), a listing of a helper's directory by a literal pattern, `Path.Combine(TestRepo.Root, "…")`,
a string literal rooted at a top-level tracked directory, the directory a `TestRepo.Within("dir/", path)` declares (a
computed path held to that directory at run time, which throws otherwise), the two trees `TestRepo.SuiteCase` lists, the
literal head of an interpolated path (`$"tests/d/{name}"` reads `tests/d/`), and every `Under` prefix of every declared
`TreeScope` (a prefix ending in `/` is that directory, any other the directory holding it, a top-level one the whole tree).
A member that IS the root (`static string HostRoot => TestRepo.Root;`) is followed: each use of it is judged as a use of the
root. A use of the root is TEXT, no read, exactly when it lies in a comment or a literal's text, is made relative
(`Path.GetRelativePath(TestRepo.Root, …)`) or named (`cref`, `nameof`), or is an interpolated hole neither neighbour of which
is a path separator or the string's own quote (`$"… '{TestRepo.Root}' …"`); a hole followed by a separator reads the
literal path after it; any other use is a bare root (a form the audit cannot classify is a read,
never text). A read outside the target's inputs is RED, naming file and line, until it is declared with its reader. A read
of the PROGRAM of a target it depends on at that target's one hand-off site (`SuiteManifest`'s `generate.py`, the run a host
makes only when no gate handed it the suite) is reached through that dependency and belongs to it, counted in the verdict
line; the same read anywhere else, a read of an excluded path, or of the dependency's INPUTS (the inventory), is a finding. A
dependent assembly whose sources do not name its dependency's hand-off variable is a finding. A generated target's declared
inputs are proved at every run of it by its trace. In a
target declared NARROWLY (without `@population-inputs`), a bare root is RED too, naming file and line (owner decision: "If
it cannot be resolved, there is a problem/bug"): resolve it to a literal or a `Within`, or judge THAT
STATEMENT by hand with a true reason, `<file>|<the statement's line, trimmed>`, so a new root in the same file is never
covered by an old judgment. The shared files' judgments sit once under `build.judged` for every target that uses the file
(TrackedTree's `git ls-files`, PythonInstrument's working directory, GateLegAudit's root as text); a judgment nothing matches
is a stale finding. Only `repo-drift`, which declares every population input, counts its bare roots in the verdict line.

A read is judged at its RESOLVED path, its `.` and `..` segments resolved (`TestRepo.Src("..", "tests", …)` reads `tests/`);
one that climbs out of the repository is a finding by name in any target. A read that names no tracked path
is dropped only when it is provably no input: a build output (a `bin` or `obj` segment) or a path git ignores (`git
check-ignore --no-index`, a cache, a scratch or a generated location); anything else in a narrow target is a finding, a typo,
a stale path or a file not yet made, until it is corrected or judged (`<file>|<read>`) with its reason: Conformance's
CompiledProgramCacheDriftTests names its own scratch directory's `src/prog.cob`.

*The one-home rule, extended*. A test source reaches the repository only through `TestRepo` (the one locator)
and scratch space only through `ScratchDirectory`.
In a narrow target the audit refuses every statement that reaches the file system another way: a base-directory anchor of
the one-home rule (read from the targets file's `root_anchors` by `buildgraph.root_anchors`, so the rule keeps one list),
`Environment.CurrentDirectory`, an assembly's location, an environment variable read on a line that forms a path, a string
literal handed to a System.IO call as its path, or a rooted literal handed to `Path.Combine`/`Join`; unless that statement
carries a hand judgment with its reason. It refused Unit 21 statements (15 its own, 6 shared), Conformance 8
(2 and 6) and Characterization 6 (the shared six: TestRepo's three, HostLoad's three); each is judged: the locator, a Roslyn
compilation reference to a loaded assembly, a `/proc` counter of the host, the working directory as expected TEXT, a build
output beside the host. ⛔ This audit is static: it cannot see a path computed in a child process (a script or a compiled
program a test runs), in native code, through reflection, or formed at run time (read from a file, built in a loop, passed
through a helper the audit does not follow), nor what `repo-drift`'s bare roots read.

*Re-derived evidence* (`gate.py --rederive <run> [--dry-run]`, `PassCarry.rederive`). A run whose gate predates this (or that an
audit stopped) may hold complete green results under a record that says `populations: {}` and `tree_end: null` and recorded
nothing in the store. The re-derivation proves, or refuses naming what is missing, that its record is a full-lane one; its
recorded toolchain is this host's; every gated assembly's host exited 0, its log ends in the host's own `Passed!  - Failed: 0,
Passed: P, Skipped: S, Total: T` line and its trx is COMPLETE against that line (`gate_verdict.result_outcomes`: T results, P Passed,
S NotExecuted; results, not definitions, because theory rows that share a display name are one definition); every reason is
an audit's; and its tree stood while it ran, which no file of the run records, so the evidence is the worktree's: the run
measured HEAD's own tree (`tree` equals `head_tree`) and HEAD's reflog puts HEAD at the recorded head at the run's start (its
`gate.pid`'s time, written before the tree was measured; the filesystem's clock, the hosts' and the reflog's, never the
driver's) with no move until the hosts' last write. Its residue, written into the record: an
uncommitted edit made while the run ran and undone at ANY time before the re-derivation is in no reflog, where the live gate,
which measures `tree_end` after its hosts, would have refused it. Each target's key is computed from the RECORDED tree, and a
dependent target's from the generated output the RUN recorded it was handed (`PassCarry._rederived_keys`: a run whose recorded digest the store now contradicts is refused naming both, and a run from before the hand-off has
its Conformance REFUSED (never stored or carried; its host generated its own suite). A proved
record keeps its verdict, line and exit code (RED), gains `tree_end`, `keys`, `audit_reds` and `rederived` (when, the
evidence, the residue, per assembly "stored" or "passes"), and the original stays beside it as `verdict.original.json`. An
assembly for which a run at the same key kept the listing (`listing-<asm>.txt`) is checked EXACT against it by the live check
and its pass is RECORDED in the store; one with no listing is left to the next gate, which builds, lists, runs only the cases
the carried passes do not cover, checks the population EXACT and records the pass then. Neither can turn a partial run into a
pass.

#### 3.14.13 The growth trigger, and the program differential it built 

The whole-population gate grows with the suite (Conformance: 10,503 cases, then 20,406), the owner's
"drift back to more delay" built in. PIPELINE-REVIEW.md §3.4 answers with a TRIGGER, and nothing is built until it fires:
**the weekly median of the code lane's test phase (`timings.tests_s`) exceeds 6 minutes, or Conformance exceeds 1.5 times
its 20,406 cases (30,609).**

**The mechanism** (`scripts/gate_growth.py`). A gate's `verdict.json` goes with its worktree when the branch lands, so a
week of them is never on disk at once. `Gate._record_growth` therefore writes one small file per GREEN code-lane gate that
ran its hosts (a RED, a REUSED or COMPOSED verdict and the inert lane are no sample) under `<git common dir>/cobol-gate-growth/`: the
run's UTC start, `tests_s` and the Conformance cases discovered. `gate_growth.py status` reads the trailing 7 days and
prints one line, which `session_probe.py` shows every session: **WITHIN**; **FIRED** (the population arm needs no window;
the time arm needs a complete one); **PARTIAL** (the samples span under 7 days or number under 10: the median is shown, never
judged, because one afternoon of a dozen concurrent gates is not a week: the first reading was a 7.7-minute
median over 16 gates in a single day, the box's three-gate steady state of §3.14.5); or **NOT MEASURED**. FIRED exits 1 and
names the next step.

**The differential: built, when the trigger fired** (`GATE GROWTH: FIRED (time) -- test phase median 653 s
over 304 gates (limit 360 s); Conformance 27004 cases`; owner: "Fix"). It was to be built only if the median fraction of
changed programs over the newest 20 non-runtime landings is under 10 % (`python scripts/arch/emit_fraction.py`, through the
architecture oracle, `scripts/arch/capture_oracle.py`: one capture mechanism), measured below at 0.00 %.

*The rule* (`scripts/gate_differential.py`). A local code-lane gate in which Conformance is not up to date at its key does
not run a Conformance case that is BYTE-IDENTICAL IN EVERY INPUT to a case that already passed on this host. Two digests
decide it, each of inputs only:
- the **harness key**: every input of the Conformance target whose class is `everything`, the target's facets (platform,
  configuration, toolchain), the generated suite manifest's content that is no case's entry, and the differential's own
  inputs (the capture's host `tests/WiseOwl.Cobol.ArchOracle/`, `scripts/gate_differential.py`, `scripts/buildgraph.py`
  and the classification itself);
- the **case digest** of each listed case of a carried family: its theory and row (edition, id), its suite-manifest entry
  as the generator wrote it, the blob of every file that entry names (source, data, expected output) and the oracle's three
  digests of the compile its theory performs: the emitted C#, the diagnostic stream and the PROGRAM BYTES (the assembly and
  its runtime configuration; `ArchOracle.Observation.Program`).

A case is carried when the store of passed cases holds its digest at this gate's harness key; every other case runs. So a
case runs when its program or diagnostics changed, when its entry or a file it names changed, when it is new, when no pass
stands at the harness key (any change of an `everything` input), and whenever the digest cannot stand for it exactly: a case
of no carried family (every hand-written theory, NIST, the version matrix, the optional-word sweep, the runner-drift
comparison: about 10,000 of 26,587), a truncated or twice-listed display name, a multi-unit, server or
flagged test (its other compiles are not the oracle's), a compile that threw in the capture, and a program that reads the
compile clock (WHEN-COMPILED: its bytes differ every compile; 7 of 21,574 compiles). The carried families are the suite's
two theories, `SuiteTest_IsNoWorseThanItsVerdictAllows` (an accept test) and `WiseOwlRefusal_RefusesTheSourceWithItsDiagnostic`
(a refusal): 16,544 of 26,587 listed cases have a digest.

*The classification* (`differential` of the `conformance` target in `scripts/build_targets.json`, read by
`buildgraph.Differential`). Every input the target declares is classed by its own pattern; a narrower pattern classes a part
of one, and the longest pattern a path lies under wins:
- `program`: `src/`, the compiler. A carried case is compiled in process, so the compiler reaches it only through what it
  emits and what it reports, both in the case digest. Program BYTES, not C#: a change to the C# to assembly step (Roslyn's
  options, the reference set, the packager) changes them, and Roslyn's deterministic emit puts no output path in them (probed:
  one program compiled in two directories is byte-identical; two captures of the whole population differ only in the 7
  clock readers). Nor do they depend on the CHECKOUT's path: a program's PDB records the MVID of each
  assembly it is compiled against, and the PDB's hash is folded into the program's deterministic MVID, so a runtime whose
  own bits named its checkout (the PDB path in its debug directory, the document paths in its PDB) made every program differ
  per worktree, and a pass recorded in one worktree carried none of the suite's accept tests in another. `Directory.Build.props`
  maps the checkout's root to `/_/` (`PathMap`) for every build. The cost, taken on purpose: a stack trace and an IDE's navigation show `/_/src/...` in every configuration, since a
  map in some configurations only would give those builds per-worktree bits again; a test that opens a recorded path maps it
  back through `TypeReferenceWalk.SourceOf`, the one place (`TypeReferenceWalk` reads a PDB document's first comment through it).
- `case`: `conformance-suite/cases/`, `conformance-suite/wiseowl/cases/`, `wiseowl/diagnostics/`, `wiseowl/options/`. A
  file there reaches a case as a file its entry names (staged byte for byte by `ConformanceSuiteRunner.Stage`, so in its
  digest), as library text its compile reads (so in its program digest), or through the generator into its entry.
- `uncarried`: no carried case reads it. The two carried theories judge in process
  (`ConformanceSuiteRunner.JudgeObserved` through `JudgedSuite`) and read only the generated manifest, the files an entry
  names, the adapter and the profile (`ConformanceSuite.LoadCompiler`); a file only the generator reads reaches them through
  the manifest, which the harness key and the case digests already name. So the class is in neither key, and the tests of no
  carried family that do read it always run. It holds the compiler-neutral runner and its modules (`conformance-suite/harness/`,
  run by `ConformanceSuiteRunnerDriftTests` and the runner-drift comparison), the suite's baselines, measurements, points and
  status-read records, `measured-scope.json` and `implementor-defined.json` (generator inputs), the NIST corpus, the
  differential goldens, the construct catalogue, the doc facts, the guard scripts and the Python modules `run.py` imports.
  `buildgraph._differential` refuses it for code compiled into the test host or a build input (the target's project, a C#
  source, any `@build` input): every class of the host runs in the one process the carried theories run in, so such a file
  reaches them through that process (its environment, working directory, static caches) and stays `everything`.
- `everything`: the runtime (`src/WiseOwl.Cobol.Runtime/`, which the program digest leaves out: the runtime copy beside a
  program is its build output), the harness (`tests/WiseOwl.Cobol.Tests.Conformance/`, `tests/_shared/`), the rest of
  `conformance-suite/` (the adapters and profiles a carried theory reads, and any path not classed narrower), every build
  input, and every other declared input. In doubt, `everything`; a path leaves it only on a measured cost and a stated
  reader.

*Why `uncarried` was added (measured).* The differential carried 0 cases in 29 of the 35 gates
on this host's worktrees that ran it: every carry needs a pass recorded at the same harness key, and the key moved with
most landings. Over the 50 landings to `0e2a861d0c`, 22 moved it; re-classing the paths above leaves 15 (the runtime 11,
the Conformance project 4, `tests/_shared/` 4, `Directory.Build.props` 2, the differential's own inputs 1, some landings
several). The project and `tests/_shared/` were left `everything` for the reason the refusal states; together they cost 3
of the 50 landings.

`buildgraph.load_targets` refuses a declared input with no class and a class under no declared input, so the BUILD TARGETS
audit (`buildgraph.py check`) fails every gate whose target declares an input left unclassified. This
is the failure class that ended the impact map (a hand list of "what a change can reach" that a new
read escaped). Here the list is the target's own declared inputs, whose completeness the BUILD TARGETS audit already holds,
and a path is classed by structure; the one class that rests on what reads a path, `uncarried`, names that reader in its
reason and is refused for anything compiled into the host or building it.

*The capture* (`WiseOwl.Cobol.ArchOracle digests [--only IDS]`, through `Host.oracle_digests`): the oracle's compiles
(`ArchOracle.Population`, the suites' own option builders) in the test host's scrubbed environment, from the test host's working
directory, handed the suite the Conformance host is handed. THE CAPTURE AND THE HOST COMPILE EACH PROGRAM ONCE:
the capture's compile goes through the compiled-program store the host compiles through (`ArchOracle.OracleCase.Digest`, not
`Observe`, which compiles for real and also hashes the emit tree and the IL), so a program either one compiled is a hit for the
other, and the digests of a hit are those of the compile it replays: a hit hands back the inputs the first compile recorded
(`CompilationInputs.Replayed`, the files it read, the probes it made and the variables it consulted, verified by the lookup), and
its restored C#, assembly and runtime configuration are the bytes the first compile wrote, so a case's digest is the same
whether its program was compiled or restored. A
capture with the store off would compile the carried families twice on every gate, once for the digests and once in the host:
about 20,000 compiles twice. A program the store may not hold (it read the compile
clock, or the repository) is compiled by whoever asks. The whole population is 21,574 compiles: 76 to 86 s on the 32-core
box beside other gates, 180 to 210 s beside this gate's own hosts. Two rules make it pay:
- *The capture store* (`CaptureStore`, `<store>/conformance-captures/<compiler key>.tsv`). The COMPILER KEY is the harness key
  and every `program`-class entry. A compile reads only the compiler, the harness and the case's own inputs (its source and
  declared files are staged into a scratch directory that is its copy library), so a row stored at this compiler key for a
  case with the same own inputs is the compile this tree would make, and it is reused. Only the rest are compiled
  (`--only`): a landing that changes no compiler source compiles only its new and changed cases; one that changes the
  compiler compiles every case once, and its pass stores them for the next gate at that compiler.
- *A deferred plan* (`Legs.run_hosts`), in every gate. Unit, RepoDrift and Characterization start at once, and the
  Conformance host's plan is a callable its own thread runs: the capture, the selection, and the ONLY file of the cases left
  (the retry channel of kb/Work PB5099: one `Carry`, one plan, one population check; `NO_HOST` when every case is carried).
  When no pass set stands at the harness key the selection carries nothing, the whole population runs on the store the
  capture filled, and the pass the gate records writes the set and the capture. The capture runs ahead of the Conformance
  host, never beside it: beside it, the two would compete for the cores while the host compiled the same programs again.
- *The gate measures its own CPU*: the verdict's `runs` carry each host's `cpu_s`, the CPU seconds of its whole process tree
  (the job's accounting), and `differential.capture_cpu_s` the capture's, because wall time on a box three gates share says
  nothing of what a change costs.

*Measured* (CPU seconds of the process trees from the job's accounting, the carried families alone, the 20,789 cases of the
two theories, on a quiet box). The capture with the store off 361 s and the host over an empty store 1,423 s, 1,784
together; the capture over an empty store 472 s (it writes the entries: 19,814 of them) and the host after it 1,067 s
(20,361 of its compiles are hits), 1,539 together: 245 s less CPU, and the wall of the two legs 229 s (82 + 147) against the
host's 325 s alone with the capture beside it. The 1,067 s the host still spends is not compiling: each accepted program is
run as a process of its own (`dotnet <dll>`, 85 ms of CPU for a suite program, measured over 40 runs, unchanged by
`DOTNET_gcConcurrent=0` and `DOTNET_TieredPGO=0`), 7,886 of them, about 670 s: the cost a CARRIED case saves, which the
capture store and the pass set do not touch. A whole gate (nothing carried, the store holding the accept programs of an
earlier capture): Conformance 2,929 s of CPU, Unit 2,109 s, RepoDrift 426 s, the capture 130 s.

*Measured* (the 32-core box with other fleets' gates beside every run, so a figure is a reading, not a bench):
the whole population had a test phase of 575 s, Conformance 574.5 s and Unit 288.1 s; a
compiler change (a seed altering one program) 314.6 s, its capture of 17,043 compiles 90.4 s, then 9,923
Conformance cases in 220.4 s, RED on exactly the altered case; a change to one case's source 292 s, its capture
reusing 17,042 compiles and making 1 in 6.5 s. The floor is the rest of Conformance: its 9,853 cases of no carried family (the hand-written theories, NIST, the version
matrix, the optional-word sweep) took 387.7 s of the 9,923 the seeded gate ran. Carrying them needs their own digest rule
(their compiles are the oracle's too: NIST, the matrix and the sweep are enrolled; the hand-written theories compile inline
source), which is the next lever after Unit.

*Measured* (the verdicts of 52 gates on this host's worktrees). The test phase is Conformance's
wall time (median 1,028 s; Unit 538 s and RepoDrift 198 s run beside it), and in an uncarried gate the suite's accept theory
holds 64 % of Conformance's test-seconds (6,029 of 9,364 s), NIST 10 %, the refusal theory 2 %. Of the gates in which a pass
stood at their harness key, every one in another worktree than the pass's carried the refusals alone (12,095 of 19,450
carriable): 7,342 accept programs had a new program digest although 4 of their C# texts had changed, because the runtime's
MVID named its checkout. With the checkout's path mapped, a program is one byte string in every worktree (probed: the
runtime and three suite programs built and compiled in two directories are byte-identical).

*The store of passed cases* is the pass store's own directory: `<git common dir>/cobol-build-store/conformance-cases/<harness
key>.txt`, one case digest per line. A gate whose Conformance pass it records (EXACT, green, at a key that did not move)
adds the digest of every listed case (`CaseStore.record`, written whole; two writers at once can lose an addition, never add
a digest no pass made); a set not written for 21 days is pruned. It never travels: CI selects nothing (below).

*What the verdict says.* The Conformance entry counts the cases it ran out of the listing, and the line adds `Conformance N
carried as byte-identical to passed cases at harness key <12> (program differential)`; the record keeps
`differential` (the harness key, whether a set stood, how many carried, how many ran by which rule, how many recorded). A
carried selection hides no red: a case that runs and fails is RED, and the population check is the one of kb/Work PB5099.
A differential gate writes no growth sample (it is not a whole-population measurement). Every gate whose differential
made a selection, of any verdict, writes a DIFFERENTIAL sample instead (`Host.record_differential`,
`gate_growth.record_differential`, `<git common dir>/cobol-gate-growth/differential/`): its harness key, whether a pass set
stood there, the cases carried and the carriable ones (the carried families' cases with a digest). `gate_growth.py status`
prints their window as a second line, `=== PROGRAM DIFFERENTIAL: carried C of D carriable cases (P %) over N gates; K
carried none (J with no pass at their harness key, over H distinct keys) ===`, a reading never judged, so a key that stops
recurring is seen in every session's probe instead of in a hand count of gate logs.

*What a case's compile and run read beyond its digest* (the independent review's F1 to F3):
- *The compile's ambient inputs.* Their one record is the compiler's own, `Frontend.CompilationInputs` (the record the
  compiled-program cache keys and replays on). A compile that read the environment (a `>>DEFINE … AS PARAMETER`,
  §2023:7.3.11.4 GR4: `g2df04_parameter_environment`, `pb1367_define_general_format_alternatives`), the external
  repository, or the content of any file outside its own scratch directory, or that found anything a probe asked there, is
  `ambient` (`ArchOracle.Ambient`): its program has no digest, and it is never carried. An observation always compiles for real (`CompiledProgramCache.Cold`), and the store's staging directory, named by its content, is the compile's own place, so the classification never depends on whether the store was warm. The capture runs with the store off.
- *What a compile did NOT find.* The default library searches the working directory first, so the capture compiles in the
  directory VSTest starts the Conformance test host in (its assembly's output directory), and each compile's absent probes
  outside its scratch directory are part of its row: a case one of whose absent probes now exists is not carried, as the
  cache's replay refuses it.
- *What the run reads.* Every test host and the capture start from ONE environment, `gate_host.product_clear_env`: the
  scrubbed environment less every product variable (`COBOL*`, `WISEOWL_COBOL_*`: the sort budget, the fixed clock, key
  checks, collation and CLDR directories, the cache switch). That closes the hole for the whole-target store too: a shell
  variable cannot make a pass stand for a run its key does not name. The installed .NET runtimes (a compiled
  program's runtimeconfig rolls forward to the newest 11.0 patch) and the process's locale are in the harness key
  (`Host.run_facts`); the whole-target key does not yet name the runtime, a residue registered with the landing. The
  calendar is in no key, for a carried case as for an up-to-date target: a verdict that depends on the day a case runs is
  that test's defect, and it reddens a whole run as well.

*On Windows a carried case runs NOWHERE at the landed tree.* The merge group's Linux leg runs every Conformance case in
Release, but its Windows leg accepts the pass the landing published at the Conformance key and runs nothing of it. So for
Windows behaviour the carry rule is the only thing standing between a wrong key and main: a key that leaves out an input
is a Windows-only false green that only a later full run would expose. That is why every input a carried case reads is
either in a digest or makes the case uncarriable, and why "in doubt, `everything`".

*The landing and the merge group.* `enqueue.py land` reads a GREEN record at the tip, and a differential GREEN is one. The
pass it records stands at the Conformance key, so the merge group's Windows leg accepts it like any other: THE RULE (the
`gate` skill) becomes "every case the merge group runs on Windows already ran green at the pushed head on this host, OR is
byte-identical in every input to a case that ran green on this host". The merge group itself selects nothing: its Linux leg
runs every Conformance case in Release, and its Windows leg runs every case of each target with no pass at the merged tree's
key.

*Why not a manifest the merge group writes* (the design before it was built). The merge group's token reads the repository
and never writes it (`permissions: contents: read`; section 3.14.14: "The ref adds no new writer"), and a manifest of main's
programs would still need a pass of each case at the same harness to carry it. The store already holds such passes, keyed
by inputs: the passes of every gate on this host, main's tree among them whenever a landing's branch was gated there. One
mechanism, no second store, no CI write.

**What was measured** (the oracle's capture of each of the 20 newest non-runtime landings of one commit,
and of its first parent: a population of about 15,700 cases of which about 4,700 emit a
program): the
median fraction of changed programs is 0.00 % (0.03 % counting the programs a landing adds, which have no entry in main's
manifest); the largest is 0.08 % (0.34 %); 2 of the 20 landings changed the emitted C# of any program (1 and 4 programs).
The review's three landings (0.0, 0.4, 0.9 %) were measured the same way. So the 10 % criterion is met by two orders of
magnitude. What the criterion did NOT measure is the other half of soundness: of the 54 code-lane landings, 28 (52 %) leave the runtime AND the Conformance harness alone (`tests/_shared`, the Conformance assembly's
code, `conformance-suite/harness`, the build properties); the other 26 change an input the differential must treat as
"run everything" unless a finer rule is proved. A builder starts there: the selection is only as sound as the
classification of a harness change, which is the failure class that ended the impact map.

#### 3.14.14 The store's transport, and the merge group's plan (kb/Work PB5235, stage 6 of PB5207)

The owner decision: CI may accept a test pass recorded on his machine. A target is up to date exactly when the store
holds a pass at its key (§3.14.12 item 5; `scripts/buildgraph.py`). This section is how a pass reaches CI and what CI does
with it.

**The ref.** `refs/cobol-build-store/passes` (`buildgraph.STORE_REF`), a ref of the repository outside `refs/heads/` and
`refs/tags/`, so no branch rule, ruleset or checkout touches it. It names ONE commit with no parent, whose tree is the
store's own layout, `<target>/<key>.json`. A record is found there by its key and by nothing else.

**What a record carries** (`PUBLISHED_FIELDS`): `target`, `key`, `result`, `assembly`, `facets` (platform, configuration,
toolchain), `counts` (discovered, ran, skipped, carried), a generated target's `outputs` (its output digest) and `files`,
and where it came from: `head`, `tree`, `run`, `when`. The host's
record also names its worktree and its run directory. Those stay on the host, with the evidence they point at.

**Who writes it: the landing, when it pushes the branch.** `enqueue.py`'s `queue` step 4 calls `buildgraph.publish`
(`enqueue.publish_passes`; by hand, `python scripts/buildgraph.py publish`) right after
`git push --force origin <sha>:refs/heads/<branch>` and before it lists, opens or queues the pull request. The merge
group's plan reads the ref only after the pull request is queued, so the record is always there in time. A publish that
fails stops the landing with exit 16, STORE NOT PUBLISHED, naming its cause, with the branch pushed and no pull request
opened (the landing lane retries it once, as it does exit 9): a merge group that found no record would run every target,
and a landing that silently skipped its publish would make that the rule. `publish`:
1. reads the remote ref (`git ls-remote`, then a fetch);
2. takes the union of its records and this host's store (every worktree's passes, projected);
3. drops each record whose `when` is older than `PRUNE_DAYS` (21);
4. writes the result as a new parentless commit through a private index, and pushes it with
   `--force-with-lease=<ref>:<the commit it read>`.

A publisher that loses the lease re-reads and re-sends, so two landings never drop each other's records, and the ref's
history stays one commit deep. Pruning is a by-product of publishing: every record pruned leaves an empty tree.

**How CI reads it: the `changes` job's plan step** (`scripts/ci_plan.py plan`). Only in a merge group does it read the ref
(`--remote origin`). It fetches it with `--no-filter`, because the job's checkout is a `blob:none` partial clone that would
otherwise fetch each record on demand. A dispatch run or an unverified push to main reads none (`--no-records`) and runs
everything. For each leg of `CI_LEGS` it computes every target's key at the merged tree with `buildgraph.keys`, the
function the local gate uses, in the graph's topological order. A dependent's key takes its generated dependency's OUTPUT
digest (§3.14.12 item 5, kb/Work PB5231): a leg that accepts records takes the digest the ref records at the generator's
key, which is the digest the local gate keyed its own pass on. A key that cannot be resolved (the Linux leg, which accepts
no record; a generator with no record at its key, because a merge changed one of its inputs) leaves its target to run. Its
log names, per leg and target, the key and either `RUN` or the record accepted (run, head, tree, time, counts), and for a
generated target the digest its dependents were keyed on. The job's summary carries the same table. Its outputs are, per
leg, the configuration, the JSON list of assemblies to run, and `<leg>_generate`: the generated targets those assemblies
depend on, each with the digest the plan keyed them on ("" when none). A ref that cannot be read is a warning, and every
target runs. A crash fails `changes`, so `ci-gate` is red.

**Generated targets in CI: made once per leg, handed to every shard** (kb/Work PB5231). A leg whose running
targets depend on a generated target makes it ONCE, in its `<leg>-generate` job (`ci_plan.py generate`), with the gate's own
traced `buildgraph.bring_up_to_date`, and uploads `TestResults/generated/` as `generated-<leg>`. Every shard of the leg
downloads it BY NAME into `TestResults/handed/generated-<leg>/` (`ci_plan.Leg.handed_dir`): download-artifact
extracts a named artifact directly into its path, while a pattern that matches ONE artifact extracts it flat and one
that matches several nests each under its name, so a pattern download of the one artifact put the suite at
`TestResults/handed/conformance-suite/` and every shard's Conformance host found no manifest (merge group 43116013863;
`.github/actions/download-results` states the layout). The shard's listing is handed it (`ci_plan.py list`, through
`buildgraph.Graph.handed`), and so is each host of a dependent target: its step sets the generated
target's variable (`WISEOWL_COBOL_GATE_SUITE` for `conformance-suite`) to that directory. Without the hand-off each host
would generate its own suite (`SuiteManifest`), a run no key names. Two checks hold it:
- A digest the plan took from the ref is recorded at its key in the job's private store before the generation runs, so a
  generation that does not reproduce it is `Nondeterministic`: the merge group then proves the local host's suite is the
  one its key names.
- After the hosts, each shard runs `ci_plan.py handed`, gate.py's `_check_generated` in CI: the output still has the
  digest the generation wrote, and no dependent host's OWN harness log records generating its own
  (`GeneratedTarget.recorded_own`, the one test of the mark, which the gate uses too). Each host writes its own log,
  `<results directory>/<assembly>.observations.log` (`buildgraph.observation_log`, the one name, the gate's run directory
  and CI's results directory alike), and
  `handed --results` reads only the dependent's. One log per shard made the Unit host's own generation (it reads the
  suite's manifest and depends on no generated target, its key covering the suite's inputs) a Conformance red, and
  bounced #1530 twice.

A shard job needs its leg's generate job, and runs under `!cancelled() && !failure()`, so a generate job that the plan
skipped does not skip the shards, and one that failed does.

**The trust model.** A record is accepted only when all four hold:
- it sits at `<target>/<key>.json` for the key CI computed itself at the merged tree;
- its body names that target and that key, with `result: pass` (`buildgraph.is_pass`, the one rule the host store also
  applies);
- its facets equal the leg's;
- the leg accepts records.

A generated target's record carries no facets field: its key covers its own facets (the toolchain), so a record at the
key CI computed is at the leg's. Its digest decides only a dependent's key; that dependent's pass must still meet all four.

The leg's toolchain facet is `toolchain.summary(<toolchain.env at the merged tree>, "gate", <the leg's OS>)`. That is the
string the gate on that OS records, and the gate refuses to run under any other tools (NOT RUN [toolchain]). So a pass
measured under tools other than toolchain.env's never matches. Whoever can push the ref can write a record, and that is
exactly the set of people who can push a branch. The ref adds no new writer. A forged record can make CI skip a target on
the Windows leg only, never on Linux, never in Release, and never at a key the merged tree does not have.

**The legs** (`ci_plan.CI_LEGS`, the one statement):

| leg | configuration | accepts a record | what it proves that no record can |
|---|---|---|---|
| `linux` (`linux-shard`, 16 shards) | Release | no | Linux; Release; INV-1-strong; the merged tree on GitHub's runners |
| `windows` (`windows-shard`, 8 shards) | Debug, the local gate's configuration | yes | each target with no pass at the merged tree's key: whatever a merge of main changed in that target's inputs |

Before this change, Linux ran Debug and Windows ran Release. That pairing could never match a pass, because the local gate
runs Windows Debug. Swapping the configurations keeps both configurations in the merge group, with Release on Linux, and lets
the owner's pass stand for Windows Debug. Every configuration builds with `TreatWarningsAsErrors` (`Directory.Build.props`),
so the analyzer net is unchanged. A shard job runs only when the plan gives its leg a target (`<leg>_targets != '[]'`). Each
test step is gated on its assembly being in that set. `ci-gate` checks, per OS, the population of exactly the assemblies
the plan ran. A target the plan accepted a pass for is not checked again: its record says its population was EXACT, and the
local gate records only an EXACT one (§3.14.12 item 5).

**What the merge group still proves alone, per target.** This is never assumed:
- Every test target on Linux in Release: always (the Linux leg accepts no record).
- The same targets on Windows in Debug: when no pass sits at the merged tree's key. After a clean merge of a branch that
  passed locally, that happens only when the merge changed one of the target's inputs.
- INV-1-strong: always, a step of the Linux Conformance run.

**Measured.** In the 17 green merge groups that ran the matrix before this change, the mean was 13.0 minutes
of wall time and 114.2 job-minutes. Of those, 55.3 (48%) were the Windows shards re-running a population the local Windows
gate had already passed. Replayed against the host store over main's merges #1482 to #1492 (the first merges whose gates
recorded passes), the plan covers 15 of the 33 Windows target runs and the whole Windows leg of one merge (#1489).

**Not yet** (kb/Work PB5235 addendum, "remaining"):
- The nightly as graph targets, with a red shown first by the session probe.
- CI recording its own passes on the ref, so the Linux leg too would skip a target already passed at its key.

#### 3.14.15 The preflight: the cheap reds first, and the population only after them

**The decision.** The owner decision, asked whether a gate should refuse to start a whole-population run until the
cheap checks that predict a red have passed: "yes I WANT IT", after "why ... are we waiting for a known red to appear,
then handle the error?". That day five of six fix branches of one lane needed a second or third gate, and four of those
reds were visible in seconds: an emitted-C# snapshot the Characterization host finished 22.1 s after it started, in a
run whose test phase then took 981.6 s after 601.7 s in the slot queue; the runtime ABI pin; the public-API baselines
(already an audit, so already fail-fast). The decision changes the owner's earlier rule ("order, don't skip")
for this one case: on a preflight red the rest is not run. On a green preflight nothing is skipped.

**The order of a code-lane gate**, the gate's one order (`scripts/gate.py`, §3.17.3): the lock and the run directory; the
toolchain; the lane; the audits, started BESIDE everything after them; the generated targets and the keys; the corpus
fetch; the slot; the build; **the preflight**; the population; the population check; the verdict. The preflight
needs the build (its cases are compiled tests), and the build is what the slot rations, so it runs INSIDE the slot after
the build, not before the slot wait: the note's first shape (before the slot) would have built outside the cap. What it
saves is the population's test phase, never the slot wait.

**What it runs.** Each test target of `scripts/build_targets.json` may declare `preflight`, its test classes, fully
qualified, each with why its red means a DERIVED OR PINNED FILE IS STALE (a snapshot, a pin, a measured file the code must
equal). For each target the gate runs (not up to date at its key), one host per declaring assembly, all at once
(`gate_legs.Legs.preflight`, through the hosts' one runner `Legs.run_hosts`), each handed a retry file
(`<run>/preflight-<assembly>.txt`, `WISEOWL_COBOL_GATE_ONLY`) whose every line is a declared class followed by `.` and
the listing's truncation mark: the retry hook's own rule for a listed name cut short (`GateOnly.CasesOf`, every case
whose display name it begins) selects exactly that class's cases.
**The drift stage joins it** (DESIGN-landing-pipeline.md §5.1): the gate first joins the listings it
started after the build (about 2 s each), and each assembly's preflight host also runs every class of its listing that
`buildgraph.Graph.drift_stage` takes by rule (a name ending `DriftTests` or `RatchetTests`, and the classes
`preflight.drift_stage` adds), so an assembly with no declared class gets a preflight host when it holds a drift class.
The population then runs less those classes too, and the population check reads both trx files as before. A listing that
fails is `NOT RUN [population]`, as it is later. Its trx and log are `preflight-<assembly>.trx` and `.log`; the assembly's observation log
is shared with its population host (the two run one after the other), so the hand-off check after the hosts reads both.

**A red preflight** (a FAILED case, a host red that no case accounts for, or a declared class that ran no case: a stale
declaration fails loudly) ends the gate at once: `=== BUILD-LOCAL GATE: RED — PREFLIGHT RED: Characterization
<case> — fail-fast: <what it observed>; the whole population did NOT run (preflight 14.9 s) · slot … ===`. ⛔ What it
observed is never a guess at the cause (`gate_legs.observed`, the one rule, which `scripts/preflight.py`'s RED line
shares): the first FAILED case whose own error message names a cause carries it, `<case>: <that cause>`
(`test_population.failure_cause`: the message's first line, past an exception that only carries another; for an
assertion's own header, `Assert.X() Failure: <in what way>`, that header and the lines directly under it that say what it
compared (`Expected:` and `Actual:`, `Collection:` and `Not found:`; for an `Assert.All`, which lists each item that
failed, the first item alone: its `[1]: Item:`, its `Error:` and the lines of the assertion that failed on it), in one
line joined with ` | `, the position marks (`↓ (pos 0)`) left out and a run of spaces outside a quoted string collapsed,
cut at `CAUSE_CHARS` characters so that the start of every part survives (xunit cuts a long value to the neighbourhood of
its first difference itself, so the start of each value holds it). An assertion that gives no way it failed
(`Assert.True() Failure`, whose two lines restate its header), or has no such line under its header, names no cause);
else, when every FAILED case is of a class the targets file declares, what such a red means, said as the declaration's
meaning (`a derived or pinned file is stale, what a red of a class scripts/build_targets.json declares means; no failed
case's message names its cause`); else `no failed case's message names its cause`; and nothing when no case FAILED,
whose reds already say what was seen. A torn runtime, which makes
every compile of a declared class fail, is named so by the compiler's own refusal (§3.16), never as a stale pin. The
record's `preflight` holds the classes, the cases per assembly, each host's seconds, each
host's run (`runs`: its exit code, red, seconds and file stem `preflight-<assembly>`), the verdict, the red cases, the
reasons and, for a red one, `observed`, the words its line carries; `timings` hold `preflight_s` and `first_red_s`, so a later measurement can count what the stage saved, and,
when the drift stage ran, `drift_stage_s`, its wall time (the finish of the last of its hosts), whose median
`lane_health` prints (DESIGN-landing-pipeline.md section 5.1). The
record also measures its tree and keys at the end, so a re-gate at unchanged keys carries the preflight's passes
(`PassCarry.carry` reads `preflight-<assembly>.trx` beside the population's trx) and, for an assembly with carried
passes, runs no preflight host: its red case runs in the retry (kb/Work PB5099). ⛔ A preflight host red with no red
case to explain it (a fixture's cleanup that throws, a crash after the last result) is one of the carry's RED HOSTS
exactly as a population host is (`carry` reads `preflight.runs`, and `red_explained` reads a host by its own stem): a
re-gate at the same keys runs that assembly whole again, its preflight first, and never carries its passes around the
host's red.

**A preflight that could not judge is no verdict** (DESIGN-landing-pipeline.md section 3.1). Its failed cases are
classed by the population's table (`gate_legs.read_preflight` through `gate_verdict.classed`, over the run's one
judgement of its red hosts, `gate_legs.host_judgement`): a case a host-resource signature explains is UNJUDGED (host),
one whose text carries the harness's non-observation mark is UNOBSERVED, and only the rest are FAILED. A preflight whose
failed cases are all unjudged ends the gate at the preflight (`Gate._lost`) as `NOT RUN [host-exhausted]` or
`NOT RUN [unobserved]` (exit 2), naming the cases, the stage and that the whole population did not run; the record
keeps them (`unjudged` by host file stem, `unobserved` by assembly, `preflight.verdict`) with its tree and keys at the
end, so the next gate of the tree runs only what this one did not pass, and is `RED — UNJUDGED TWICE` when a case is
unobserved again. Beside a FAILED case the gate is `PREFLIGHT RED` naming only the FAILED cases, the unjudged ones
apart; beside any other red (an exclusive stage's, a case lost twice, an audit's) it is RED with the loss named apart.

**One line rule for the retry file.** The population's retry file (`only-<assembly>.txt`) is written on every code gate
whose preflight ran, one listed name a line, and the host selects by exact display name (`GateOnly`, reading the file
with .NET's `File.ReadAllLines`, which breaks a line at `\n`, `\r` and `\r\n` only). So `test_population.parse_listing`
breaks a listing at those alone, never `str.splitlines` (which also breaks at U+0085, U+2028, U+2029, `\v`, `\f` and
U+001C-U+001E and would split one display name into two that never run), and refuses a name holding a carriage return of
its own, which no line can carry. Every other transformation between a display name and its listed form is the
listing's truncation mark, which `GateOnly` reads as a stem. Measured on the first gate run with the stage
(000002-20261116T191610Z): 68,819 names were written to retry files (Conformance 27,634, Unit 41,030, RepoDrift 155),
among them 8 cut short with the mark, 380 holding non-ASCII text, 31,476 holding quotes and 2,224 holding backslashes;
every population was EXACT.

**A green preflight changes nothing else, and no case runs twice.** The population's plan (`Legs.plan`) leaves out every
listed case of a class the preflight ran (an assembly the preflight ran whole, Characterization, starts no population
host), and the population check (`Legs.check_populations`) reads the preflight's trx beside the host's: a case in both is
RAN TWICE, a declared case in neither NEVER RAN. The preflight's cases are counted as RAN, never as carried. The verdict
line adds `PREFLIGHT GREEN: n case(s) of k class(es) in s s, before the population`. The growth sample's test phase is
the preflight's seconds plus the population's. `_verdict` also reads the record's reasons, so no path past an unreturned
preflight red could count a failed case green.

**What is declared, and why** (the targets file's `preflight.measurement`): chosen from this host's 166 gate
records (53 full-lane RED, 26 with a test red), ranked by how often a class was a run's ONLY red class and by its own
seconds there. Admitted: Characterization whole (EmittedCSharpSnapshotTests, the only red of 2 runs, 6.6 s; its other
four classes 3.7 s, so the 37-case target starts no population host); Unit RuntimeAbiPinDriftTests (1 of 2),
Architecture.BinderMemberReadersDriftTests (2 of 5), DocumentedFactsDriftTests (0 of 5); RepoDrift
ArchitectureEdgesDriftTests (1 of 3) and Architecture.BackendContractDriftTests (1 of 1); Conformance ArchOracleDriftTests
(2 of 3, found 463 s and 659 s into the test phase). Left out: SpecTraceabilityInventoryDriftTests (36.2 s, weight 16.9),
behaviour reds (19 to 570 s) and source-shape drift tests whose red names no stale file.

**Bounded, in cases and weights, never on a clock.** The targets file's `preflight.budget` names the committed weights file
(each class's median merge-group seconds) and two limits, `class_weight_s` 10 and `total_weight_s` 16 (the twelve
declared classes weigh 15.7 in the committed weights, regenerated beside the one-leg change; the limit was 15 over 14.5). The BUILD TARGETS audit (`buildgraph.py check`, `preflight_findings`, in every gate) refuses a declared class no C# source of its project declares, one the weights file does not measure, one
over the class limit and a set over the total; reading the graph refuses a preflight with no budget, a class outside its
project's namespace and a class with no reason. **Measured on this host by hand** (the four declaring
assemblies' preflight hosts at once, after a fresh Debug build): 56.9 s the first time after the build (Conformance 56.9,
Unit 54.0, Characterization 14.7, RepoDrift 9.0: the first load of freshly built assemblies, which the population's
hosts would otherwise pay) and 14.9 s warm (Conformance 14.9, Unit 12.6, Characterization 11.0, RepoDrift 7.8). The first
gate to run it records its own `preflight_s`.

**A local stage.** CI's merge group has no preflight: it runs every target (§3.14.14), Linux in Release and Windows in
Debug where no pass stands; the preflight is part of the local gate's one order only, with no flag, mode or switch.

**`preflight.py`: the preflight by hand.** Four of six branches once reported READY and
their gates ended `PREFLIGHT RED` in seconds (a new architecture edge twice, an emitted-C# snapshot not re-recorded twice), each
costing a whole gate run and a fix round. `python scripts/preflight.py` runs the declared classes the way the gate does: it
BUILDS first (`Host.build`), so the verdict is of the tree as it stands; it starts each declaring assembly's host with
`Host.run_host` on the gate's retry file and `host_env`; and it reads the trx through `gate_legs.read_preflight`, the one copy of
the RED rules the gate also uses (a FAILED case by the gate's table over the run's one judgement of its red hosts, a host red
that no case accounts for, an unreadable trx, a declared class that ran no case). It prints one
`=== PREFLIGHT: GREEN|RED|NOT RUN ... ===` line naming each red class, a red one after a line per FAILED case,
`preflight: red case <assembly>::<case>` (`preflight.RED_CASE`, the probe's spelling of a check), and a line per red no
case accounts for, `preflight: red, no case: <reason>` (`preflight.RED_CASELESS`); a run whose failed cases are all unjudged prints the
gate's `NOT RUN [host-exhausted]` or `NOT RUN [unobserved]` and its words (`gate_verdict.unjudged_named`,
`unobserved_named`), exit 2: no verdict, run it again; an empty declaration is exit 2. It is a
targeted-test helper, not a gate mode: it records nothing and carries nothing into a gate (§3.17.3: the gate has one
shape). An implementer runs it on the committed head before it reports.

**It also runs the drift stage** (DESIGN-landing-pipeline.md §5.1). The stage is a RULE over the built listings, never a
query and never a measurement: after the build,
`preflight.py` lists every test target's built assembly (`Host.listing`, the gate's own, so a class the branch adds is in
it) and `buildgraph.Graph.drift_stage` takes every class whose name, less a partition suffix `_P<n>`, ends `DriftTests` or
`RatchetTests`, plus the classes `build_targets.json` adds under `preflight.drift_stage` (each with why). An unmeasured class runs like any other. Only
`buildgraph.DRIFT_STAGE_EXCLUDED` is left to the population, by name with why: the build-spawning class and
BothRunnersVerdictDriftTests, the suite's in-process judgement, a behaviour class that pins no file and was 952 s of the
first measured stage's Conformance host. It reads the COMMITTED head only. A listing that
fails is RED, never a smaller stage. It prints the stage's class count per assembly and the classes left, and one verdict
line over every set.

**On a change the Conformance target reads, it also runs the compile-through classes.** Many Conformance classes compile a
program held in their own source: ExternalRepositoryResolutionTests, the NIST differential, the version matrix, the
differential classes. PB6912 step 4b reported READY on its targeted tests and the preflight, and its first whole gate was RED on
REPO-11: a whole re-gate, a slot wait and a review round. So when the committed diff holds a path the Conformance
target reads that its program differential does not class `case` (`reaching_paths`: build_targets.json's `differential`,
never a hand list; the compiler, the runtime its programs run on, the harness and the build all trigger, because the
oracle's digests leave the runtime out), `preflight.py` lists the built Conformance assembly after the build (`Host.listing`, the gate's
own, so a class the branch adds is in it) and runs every listed class (`compile_through`) except two kinds:
- the suite's partition classes, whose every case is one of the two theories the program differential carries
  (`gate_differential.CARRIED_THEORY`, the one statement of them);
- `SUITE_JUDGEMENT`, BothRunnersVerdictDriftTests: it judges every suite test in process (`JudgedSuite`) to compare
  run.py's replay with it.

The oracle's digests cover both kinds. A class holding a carried theory's case and another case is an error naming it: the
retry selects whole classes, and the other case must not be skipped silently. A failed listing is RED. The step's classes are
handed to the Conformance preflight host with the declared ones, and each host's wall time is printed.
**Measured on this 32-processor host** (the whole preflight at PB6912 step 4b's head 28d0c7f29f and at its fix
ba1c96b731, each against its pre-landing base 0e2a861d0c, after an incremental build):
- First shape, the suite judgement included, under full load (the self-tests beside it read the host 100 % busy): 377
  classes, the Conformance host 729 s. BothRunnersVerdictDriftTests was 8,208 of the 21,102 s of class time, and its
  partitions were the run's longest cases. That is over the note's 8-minute line, so the suite judgement left the run.
- The shape above, on a lighter host (58 % busy just after): 345 classes, listed in 27 to 38 s. At 28d0c7f29f the
  Conformance host took 149 s and the run was RED on `AnEntryNamingAClassNoEntryPublishes_IsRepo11` alone (3 min 27 s
  whole). At ba1c96b731 it took 226 s and the run was GREEN (4 min 19 s whole).

The note's other narrowing, by each class's declared inputs, has no source to read: build_targets.json declares inputs per
target, not per class.

#### 3.14.16 The hang watchdog: a host that stops making progress is HUNG, named and killed

**Why.** A gate printed `tests running, 2 of 3 test host(s) finished` for 110 minutes while its Unit host sat at
0 CPU, blocked in one test. `Host.run_host` waited on each host with no bound, so the gate held its slot, and the
train lane's one-train cycle held every landing, until an operator killed the host; that kill read RED, and the bisection marked the
train's one member SPLIT for a failure its diff could not reach.

**The rule (scripts/gate_watchdog.py; `Host.watched`).** Every test host, the preflight's and the population's, is waited on by the
watchdog. Its WINDOW is `HANG_FACTOR` (4) times the heaviest class of its assembly in the committed weights file
(tests/_shared/test-weights.json, each class's merge-group median): no case can legitimately wait longer than its whole class takes,
so the window bounds every legitimate idle stretch with a margin for the gate's load, and it grows with the suite; it is never a fixed
wall-clock limit. The host is HUNG when, over the window, its whole tree's CPU (`process_job.ProcessJob.cpu_seconds`: the Windows
job's accounting, every member's and every exited member's) rose by at most `IDLE_CPU_FRACTION` (0.1 %) of one core and none of its
progress files (its log, its trx and its observation log) changed. A host starved by load still runs and is above that floor; a
host blocked in a wait is not (measured: a .NET process blocked in `WaitOne` used 0.0 s of CPU in 20 s). A tree whose CPU
cannot be read is never judged, and that is said; an assembly the weights do not measure has no window, and its host is said
unwatched.

**What a hang does.** The host samples the tree's managed stacks (`dotnet-stack report -p <pid>` for each member, how a hang was
found) into `<run>/<host>.hang-stacks.txt`, names the TEST (the outermost test-assembly frame of each thread, less the shared gate
framework; an async test's state machine read as its method) and the CODE (every repository assembly on those threads, and the
directories they are built from, `paths`), records it in the record's `hung`, and kills the tree. The other hosts run to their end
and are measured. The verdict is `HUNG` (`gate_verdict.HUNG`, exit 1) when every other red is the hung host's own (its kill, its
unmeasured population); a test red beside it makes the gate RED, naming the hang too. A preflight host that hangs ends the gate HUNG
at the preflight, as a preflight red ends it RED. HUNG is no GREEN, so nothing lands on it, and no RED: a hang may be in code the
change never touched, so the next gate of the same worktree runs the hung assembly whole and nothing else; the host HUNG
again in a test the first hang named is `RED — UNJUDGED TWICE`, a red located like any other. `hung[].paths` names the code
on the hung threads; it is evidence, never a clearance.

#### 3.14.17 The printer lanes: each printer runs when its own code changes (kb/Work PB6855; PB6838 plan r2 F6)

**Why.** The compiler lowers a program once, to the emit tree, and prints it twice: by C# (Roslyn) and by IL (Cecil or SRM),
`auto` choosing per program (DESIGN-backend-abstraction.md, DESIGN-emit-tree.md). A fix in a converted family is made in the
lowering, so both printers get it; a one-sided fix can only be a printer fix, and the population the gate's hosts run under
`auto` exercises only the printer `auto` chose for each program. So a change to a printer's own code runs that printer over
every program it may take.

**The rule (scripts/printer_lanes.py; `Host.printer_lanes`; `printer_lanes` of scripts/build_targets.json, the one
declaration).** A code-lane gate lists the change against its base and triggers each lane one of whose path prefixes a changed
path lies under (a change that cannot be listed triggers every lane):

| Lane | Triggered by | Runs | Selects |
|---|---|---|---|
| `cecil` | `src/WiseOwl.Cobol.Backend.Cil*` (the CIL lowering, both writers), or a change of the families at or above `Converted` | explicit `cecil` | the programs `Admission.Decide` admits under the explicit policy (every node's family `Converted` or above) |
| `csharp` | `src/WiseOwl.Cobol.Backend.CSharp/`, or a change of the families at or above `Lowered` | explicit `csharp` | the programs `auto` prints by IL (every family `Lowered`), the only ones the hosts do not already print by C# |
| `auto` | `src/WiseOwl.Cobol.Lowering/` | `auto` | the population: the gate's own hosts (`CompiledProgramCache.DefaultBackend`) |

A program is admitted only when every node of its tree is of a family at or above the policy's floor, so while no family is at
a lane's floor the lane selects ZERO programs, a static fact of `EmitFamilies.All`. The gate reads the statuses from
`tests/doc-facts/compiler-facts.json` (`emitFamilyStatuses`, written by DocumentedFactsDriftTests) and says what each triggered lane selected, on its console and at the end of every code-lane verdict
line: `… · printer lanes: cecil lane: 0 admitted under cecil (no family is converted; 3 changed path(s)) ===`, or `printer
lanes: none (…)`. The record keeps the fragment (`printer_lanes`).

**What is not built, and how it fails loudly (kb/Work PB6855's decision).** The per-program run of an `admitted` lane (lower each
program of the population, decide its admission, print the admitted ones under the lane's printer, run them against their
expected output) needs the IL printer over the emit tree, which PB6838 P3 builds: until then an explicit `cecil` or `srm` lowers
from the bound tree and never consults `Admission`. So once a family reaches a lane's floor the static zero does not hold, and a
gate whose change triggers that lane ends `RED — PRINTER LANE RED — <lane> … is not built: it is PB6838 P3's … — no test host
ran` before the slot. A status flip changes only Lowering and the facts, so an `admitted` lane is triggered by its printer's paths
AND by a change of the families at or above its floor: the gate reads `emitFamilyStatuses` at the change's base (`git show`; a
base whose facts predate the fact has every family Unconverted, and facts git cannot read trigger every admitted lane) against
the measured tree's. So the change that converts the first family meets the lane on its own gate
and builds the run there; a later, unrelated printer change never inherits the red. A demotion below a floor triggers the lane
too, which then selects 0 again. A malformed declaration, a facts file with no statuses, or a lane prefix that names nothing in the
tree (a renamed project would silence its lane) is RED the same way.

### 3.15 THE LINUX TOOL — CI's Linux legs under WSL, run by hand and before a script change lands

> ⛔ **No per-change gate runs anything on Linux** (owner decision: PIPELINE-REVIEW.md section 7). The local gate once
> ran a LINUX HALF OF THE TARGETED LEG in a WSL clone; it re-ran the leg Windows had just run, cost 167 s a gate serially
> and was red once in 78 records (a population-check false red), and no compiler test was red on Linux alone in October's
> 31 incidents. CI's merge group runs the whole Linux population. `linux-gate.sh` keeps its whole-leg form as the tool
> that reproduces a Linux CI red on this box (`reference wsl_linux_repro`). A change that touches a script also lands
> only with a GREEN run of the tool at its head (kb/Work PB7154; "The landing's Linux evidence", below).
> **Accepted risk:** a Linux-only compiler red is found in the queue at the cost of one group, expected 0 to 1 a month;
> if two months show more than 2 a month, the response is a nightly whole-population WSL run on main, never a per-change
> Linux half.

CI runs most of its test jobs on `ubuntu-26.04` (pinned), and every local gate runs on the Windows host. **`scripts/linux-gate.sh`**
(`bash scripts/linux-gate.sh [--legs unit,characterization,conformance,guard] [--nice] [--ready]` at a tree's root; on a host
that is not Linux it runs itself under WSL through `wsl.exe -d Ubuntu --cd <tree> --exec bash -lc …`) runs the test
projects CI's Linux jobs run, the nightly guard and the script self-tests: leg `guard` runs `bash scripts/guard-fast.sh` with a `TMPDIR` private to
the clone, leg `selftests` runs `scripts/self_tests.py` in the clone, and `selftests-built` runs `self_tests.py --built` against the audit clone's own build of the whole solution when
`--legs` asks for unit or conformance, the two assemblies it reads (NOT RUN, said in its line, when `--legs` asks for
neither, as the landing's `--legs repo-drift` run does). The audit clone is built only when `--legs` asks for a leg that
reads that build, the guard, unit or conformance (`audit_built_legs`), so the landing's run builds the solution once, in
the test legs' clone.

**How: a Linux clone of the commit, never the Windows tree.** The tree's COMMITTED HEAD is cloned `--shared` (it borrows the
Windows repository's object store read-only) into `~/linux-gate/<tree>.<pid>/<tree>` on the Linux filesystem, the solution is
built there ONCE with the Linux SDK, and every leg runs in PARALLEL against that build, each to its own log (234 s against
351 s serially). The git-ignored GnuCOBOL corpus is copied in or fetched as CI fetches it. Commit before running:
uncommitted changes are counted, reported and not tested. Two earlier designs failed, each measured: (1) Windows-built
binaries run `--no-build` bake `[CallerFilePath]` goldens in as `E:\…` paths, which are relative on Linux (363 false reds);
(2) the Windows tree with `GIT_DIR`/`GIT_WORK_TREE` exported let those variables reach every test process, and
`gate_slot.py`'s self-test wrote `core.worktree` into the REAL repository's shared `.git/config`. So the script
exports nothing; its only git calls on the tree are READS (HEAD, the git directory, the count of uncommitted changes, the
tripwire below), all through one function, `wgit`, the TREE'S OWN git without optional locks (a Windows-drive tree is read by
`git.exe` through WSL interop: Linux git re-hashed ~16,000 tracked files across 9P for one `status`, 34 s). The script
snapshots the real repository's `HEAD` and `core.worktree` before the legs and is RED (`repository-written`) when either
changed.

**The gate leaves nothing behind on the Linux filesystem.** One built gate is about 1 GB and 80,000 inodes;
345 leftover clones once filled the disk and every Linux gate on the host ended NOT RUN until someone deleted clones by hand.
Now: each gate works in its own `~/linux-gate/<tree>.<pid>/` (the clone, the guard leg's `guard-tmp` beside it, and an `owner`
file naming the gate's process by pid and start time, so a reused pid is never mistaken for it); it removes that directory on
every exit path (the EXIT trap after its verdict, and `on_signal` for HUP, INT and TERM, which first ends the legs' process
trees read from `/proc`; the one build runs in the background because bash defers a trap until a foreground command returns);
a gate killed outright is REAPED by the next gate (an owner that does not run, or no owner file and this tree's or older than
3 hours); and it refuses, `=== LINUX GATE: NOT RUN [disk] (…) ===`, below 1,000,000 free inodes or 20 GB free (`disk` is an
ENVIRONMENT cause in `gate_verdict.NOT_RUN_CAUSES`).

**Line endings.** Every tracked text file is LF on every checkout (`.gitattributes` `* text=auto eol=lf`, kb/Work PB3029,
§3.17.4); a CRLF script dies at its first line under bash.

**Verdict.** One `=== LINUX GATE: GREEN|RED|NOT RUN [<cause>] ===` line naming the HEAD it tested; NOT RUN is never green and
its cause's class is `gate_verdict.NOT_RUN_CAUSES`' (§3.14.3). All four legs run by default, about 3–4 minutes for the three test
assemblies and about 6 with the guard leg (unit 137 s, characterization 10 s, conformance 127 s, guard 81 s).
**The question, `--ready`.** Would a run start now? The tool makes the refusals a run makes before it tests anything, in
the run's own flow, never a second list of them: its arguments (read first, on the host they were given on, so a bad one
is refused before a hand-off or a slot), a host with no WSL, the interpreter, the SDK, the tree, the toolchain (and a
toolchain it could not read), the disk, and another run of the tree. `start_gate` is that flow for a run and for the
question alike; it ends at `begin_gate`, where the question stops between the BUSY check and the registration of a gate.
Its answer is `=== LINUX GATE: READY (HEAD …, legs …: …) ===` and exit 0, or the NOT RUN or BUSY line and exit code the
run would have ended on. It takes no gate slot (the Windows host hands it to WSL with none), clones nothing and leaves
`TestResults/linux-gate` as it was; like a run, it removes what ended gates left before it measures the disk. One real
`bash scripts/linux-gate.sh --legs repo-drift --ready` on the Windows host, through WSL, answered READY in 8.6 s. A READY
line is no verdict of a run: `linux_gate_record.verdict_of` reads none in it. One answer predicts nothing of the run:
`NOT RUN [arguments]`, since the question's own argument, `--ready`, is the one the run is not given
(`linux_gate_record.no_prediction`).
**The record.** A run that tested a head, GREEN or RED, writes `TestResults/linux-gate/record.json` before its verdict line
(`end_gate`; `scripts/linux_gate_record.py` is the record's one writer and reader): the head the run cloned, the verdict line,
each leg's status (the `<leg>.status` file the leg wrote) and when the run ended. The results directory holds only the newest
run, so the record is the newest run's. A run that stops before its legs (NOT RUN, BUSY) tested nothing and writes none. A
GREEN run whose record cannot be written ends RED naming `record`: the record is what a later reader has of the run.
`python scripts/linux_gate_record.py show` prints it.

**The slot.** A run makes two clones, builds one or both, and runs its legs on every core, so it holds ONE gate slot (§3.14.6) from before its
clone to its verdict and never runs beside more gates than the cap allows. Started on the Windows host, the form every
session uses, it takes the slot around its hand-off to WSL (`run_on_linux`: `gate_slot.py run -- wsl.exe …`, and the run it
starts is told `--slot-held`). Started on a Linux host it runs itself again inside a slot of that host's pool (`hold_slot`).
A pool is a host's own: a run started inside WSL on a tree of a Windows drive cannot take the Windows pool's slot, so it
holds none and says so. The question (`--ready`) builds nothing and holds no slot.

**The landing's Linux evidence.** A branch whose change against its merge base with `origin/main` touches a path under
`scripts/` lands only when its worktree's record is proof (`enqueue.linux_tested`): the run read GREEN, each leg of
`linux_gate_record.REQUIRED` is GREEN, and the run's head covers the tip by the gate record's own coverage rule. Anything
else is exit 14, `UNTESTED ON LINUX`, before anything is merged. A change that touches no script owes no run. The landing
starts no run itself; the landing lane makes it first (`land_lane.linux_first`, DESIGN-orchestrator-loop.md §4.9), and a
landing by hand runs the command by hand, after its Windows gate.

**Limits.** The local WSL distro is the same Ubuntu release as the pinned runner but runs Microsoft's WSL kernel, and the tool
runs Debug where CI also runs Release: it catches platform assumptions, and CI's merge-group run remains the proof. A run
has no time bound of its own: a WSL that hangs holds its gate slot until its process is ended, and `gate_slot.py status`
marks the slot `LONG HOLD`.

### 3.16 THE READYTORUN RUNTIME — the gates and the package run the same precompiled runtime (kb/Work PB2528)

**Owner decision:** "Build the COBOL runtime ReadyToRun for both the gates and the shipped WiseOwl.COBOL
package (rebuilt automatically whenever runtime code changes)?" — "Yes, gates and package". Every Conformance case
runs its compiled program as a child process, `dotnet <prog>.dll`, with `WiseOwl.Cobol.Runtime.dll` beside it, so the
JIT compiling the runtime's methods was paid at every program start; the w1033 gate-speed diagnosis put the child at
60–75 % of a case's single-thread cost.

**The mechanism (one producer, one selector, two guards):**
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
  gate, a restart of the host; none runs a cleanup) leaves that output torn, empty or cut short or whole in length with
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
    or written (Guard 3 counts the calls of a second build, which must be none), and a torn output, written after its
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
- **Guard 1: `CobolAssertReadyToRunRuntimePublished`** in `src/WiseOwl.Cobol.Cli/WiseOwl.Cobol.Cli.csproj` fails a CLI publish
  that would ship without any declared platform's image.
- **Guard 2: `ReadyToRunRuntimeDriftTests`** (RepoDrift) reads the PE headers rather than the build's naming: the runtime
  the compiler deploys is this platform's ReadyToRun image (managed native header present, machine field equal to
  the architecture combined with the operating-system code of the .NET runtime's `pedecoder.h`) with no source stamp;
  and every declared platform's image is in the test host and in the CLI output, byte-identical.
- **Guard 3: `InterruptedBuildDriftTests`** (BuildGraph, the gate's exclusive stage) replays a stopped build. It builds
  the runtime and a minimal executable (the probe: the runtime is a library, with no application host and no runtime
  configuration) in a staged copy of the tree and requires a second build of the unchanged tree to run no compile and no
  crossgen, write no output again, rewrite no record and call `CompletionRecord` not once. Then it tears each output in
  turn as a stopped writer leaves it, with a write time newer than every input: crossgen's image at 0 bytes, the
  publish's copy cut short and the output's copy whole in length with its second half never written, and the publish's
  own `deps.json` cut short; the probe's assembly, symbols, reference assembly and that assembly's copy, its two
  generated attribute files, its application host and its `deps.json` and `runtimeconfig.json`, each cut short, at 0
  bytes or half never written. It builds again and requires every output and every copy to be the finished file; and a
  torn publish copy handed to a copy with no publish before it (`-t:GetCopyToOutputDirectoryItems`) is an error that
  names it. It finds each output by the SDK's own layout, never a name it assumes (the host's extension is the one the
  build gave it), so it runs unchanged on every platform. `CompilerDeploymentTests` (Unit) refuses each torn shape at
  the compiler.
- **Off switch: `CobolRuntimeReadyToRun=false`.** It is the condition of the CLI's publish guard (Guard 1);
  nothing in the tree sets it now (the impact recorder that did was deleted with the impact map).

**What the gate certifies.** The gate's programs load the Release ReadyToRun runtime, not the Debug build of it: the same image
the package ships. `src/WiseOwl.Cobol.Runtime` has no `Debug.Assert`, and CI's Linux Conformance shards run Release (§3.14.14),
so no check is lost; the Debug portable assembly is still what the test hosts load in-process.

**Measured** (shared host; 24 stride-sampled `tests/conformance/2023` programs, 21 runs each, the two runtimes
interleaved): a program start's median fell from 104.7 ms (Debug portable runtime) to 74.5 ms (ReadyToRun), −29 %. A change to a
runtime source costs about **+4 s** of build (two Release compiles and two crossgens, in parallel), and a clean restore
downloads the crossgen2 pack and the two runtime packs once. A no-op `dotnet build WiseOwl.Cobol.sln` (Debug, three runs each,
back to back on the shared host) takes a median of 5.38 s with every step under a record, against 6.21 s with crossgen's
alone: no hook calls in it.

### 3.17 THE LANDING PIPELINE — one whole-population gate at the head, the merge group as the first run of the merged tree, one pull request per branch through GitHub's merge queue (owner decisions)

#### 3.17.1 The decisions this section stands on

Measured (frozen: the pipeline measurement under `evidence/fleet-optimization/`): of 567 lander
minutes, 233 (41 %) were local whole-population gate runs (7–13 min on a quiet host, 25–53 min under load, 8 of 15 RED, mostly
from fixed time limits under load) and 94 (16.5 %) were a direct-push landing script holding a lease while CI ran the same
population a third time. The owner decision:

- "We are free to completely rearchitect the build pipeline as needed to be maximally productive and minimally costly."
- The principle: "We need local testing to confirm the targeted changes are correct. The CI / CD should primarily ensure no
  regression on the remaining codebase. Another consideration, local runs are free." (The repository is PUBLIC, so
  GitHub-hosted standard runners are free for it.)
- Landing goes through a **GitHub merge queue** on `main`; the DEVLOG becomes **one file per entry**, rendered as a view;
  **one pull request per finished branch**, and the train and the lander role retire.

The operator's constraint: `E:` is ReFS and CI's Windows runner is NTFS; they delete differently (a race
reproduced here in 20 of 7,200 probes and may not on NTFS), so the Windows file-system race witnesses run in the local gate and the local-versus-CI survey lists the filesystem.

**Narrowed (the redesign from measurement; §0).** The local run is not a targeted leg: the
owner's decision 1 made the population the selection, the Linux half left the per-change gate, and the landing gates
nothing; the CI invariant is THE RULE of the `gate` skill ("This does weaken the CI must pass if local passes rule. I'm
okay with that"). The merge queue, one pull request per branch and the one-file-per-entry DEVLOG stand.

#### 3.17.2 The contract — what every change goes through, in order

1. **Implement**: an implementer in its worktree; its gate is the one whole-population gate (§0 item 1), at the branch's
   head.
2. **Review on the branch**: a read-only reviewer reads the branch before it lands. The review lane, its findings file and
   the review stamp the landing reads are the loop's (DESIGN-orchestrator-loop.md §4.9).
3. **Enqueue** (`scripts/orchestrator/enqueue.py land <branch>`, a script, started by the loop's landing lane,
   DESIGN-orchestrator-loop.md §4.9). It **reads the record of the branch's own local gate and gates nothing** (owner
   decision, kb/Work PB3612: "Developers merge separate branches into a continually moving main all the time without
   problems … Why don't we do that?"). A branch is gated locally ONCE, at its head: `enqueue.tested_locally` reads the
   worktree's newest `TestResults/build-local/*/verdict.json` runs and refuses a tip no run covers (exit 14, UNTESTED,
   before anything is merged). A run covers the tip when it read GREEN with exit 0, measured the COMMITTED head's own tree
   (`tree` equals `head_tree`), and its head IS the tip or every later commit is main's, a clean merge of main or
   register-only. A change that touches a script also owes the Linux run's record (§3.15). Before it reads a record, and
   before every later write of the worktree, it asks the gate lock (`enqueue.gate_busy`): exit 12, never a red, while a
   gate of the worktree runs or is starting.
   Then it **merges `origin/main` into the branch with plain git** (`scripts/git_merge.py`; owner decision kb/Work PB5110:
   "No custom merge drivers are required"), never a rebase. GitHub's merge queue runs plain git, so every shared registry is
   one file per ENTRY and two landings that each add an entry add two files: the construct catalogue
   (`tests/version-matrix/constructs/<id>.json`, `scripts/spec/construct_store.py`), the traceability inventory
   (`inventory_store.py`), WiseOwl's refusals and compile options, and a work note's addenda
   (`kb/Work/<id>/<yyyy-mm-dd>-<slug>.md`, read by `work.py` as part of the note). The runtime ABI pin and the public-API
   baselines change only with the compiler surface; a conflict in them is resolved by regenerating (`abi_pin.py bump`,
   `repin` or `settle`). A conflict in prose is a decision about what the text now says. What is left in conflict is real:
   exit 4, the merge is aborted, and a finisher resolves it with `git merge origin/main`. `git_merge.merge` answers `clean`,
   `conflicts` or `incomplete`, and the cause of an incomplete one is read from the `merge-*` rows of
   `gate_verdict.NOT_RUN_CAUSES`: `merge-blocked` (ENVIRONMENT) is exit 2, `merge-failed` (BRANCH) exit 5. A gate NOT RUN
   is judged by its cause's class the same way. A branch whose tip is already inside origin/main ends exit 0 NOTHING TO
   LAND. The landing numbers no DEVLOG entry (kb/Work PB7234). The landing's last line, `=== ENQUEUE: <OUTCOME>
   (<branch>) ===`, has ONE home, `scripts/verdict_line.py`.
   Then the branch is pushed, this host's passes are published to origin's `refs/cobol-build-store/passes`
   (`buildgraph.publish`, §3.14.14; a failure is exit 16, STORE NOT PUBLISHED, and nothing is opened), and `gh pr create`
   and `gh pr merge --auto` put the pull request in the queue. No lease, no local whole population, no waiting for CI. Main
   moving again while the pull request is queued costs no re-gate: the merge group integrates the branch on the current
   main and runs the whole population. `--fix-first "<cause>"` lands a root fix main is waiting on at the FRONT of the
   queue (kb/Work PB5483).
4. **The merge queue** (kb/Work PB3024): GitHub builds the merge group (several queued pull requests on top of `main`), the
   workflow runs on the `merge_group` event (the matrix of §1.4), `ci-gate` stays the one required check, and main advances
   in order. A red bounces only the pull request that caused it (GitHub re-tests the rest). The landing lane classifies the
   red before anyone is blamed (§0 item 5; `land_lane.classify_red`, DESIGN-orchestrator-loop.md §4.9): a red that is
   infrastructure or a runner difference is re-queued once per cause, any other goes to a finisher.
   **What the queue stacks (owner decision: "Due to our local testing, we should rarely see failures").** A merge group
   is built ON TOP of every group queued ahead of it, so the tree a group tests is one no branch ever checked. THE RULE for
   every check a landing or a merge group runs: **a check's verdict on a pull request may not depend on what else is
   queued.** A check that holds a branch to a committed record of its own tree fails it, because no such record describes
   the stacked tree; so does one that orders landings by a value fixed before the queue orders them. So no arch-oracle
   baseline is committed, and the DEVLOG is no longer numbered or checked at a landing (kb/Work PB7234).
   `landing_check.py` reads the in-flight branches on purpose, and only locally.
   **Superseded runs are cancelled (owner decision).** When an entry ahead fails or leaves, GitHub rebuilds
   every group behind it with new commits and new runs, and the old runs kept holding runners under the concurrent-job limit.
   A `concurrency` group cannot catch them (each group's ref `gh-readonly-queue/main/pr-<n>-<base sha>` is unique), so every
   merge-group run starts with the `supersede` job (no `needs`): `scripts/orchestrator/cancel_superseded.py` lists the
   unfinished merge-group runs, THEN reads the head commit of every current queue entry (`queue_facts.live_heads`, in that
   order, because a run created after the read would otherwise look superseded), and cancels each run of the queue on main
   whose head commit no entry heads, never its own run and never a live entry's. ⛔ It cancels NOTHING when the queue cannot be
   read whole, reads empty, or does not hold the run's own head commit; each is a warning annotation. Every outcome exits 0 and
   EVERY step is `continue-on-error` (the checkout too): housekeeping never decides a verdict. The job is a `needs` of
   `ci-gate`. ⛔ The job checks out only `scripts/orchestrator` and `scripts/standard_streams.py` (a sparse checkout), so a
   module its scripts import that the list leaves out would make it cancel nothing while the run stays green.
5. **On `main`**: the merged commit is the tested merge-group tree. The `push` run keeps only `changes` + `ci-gate` (the record
   the probe reads) and the cache jobs (`toolchain-cache`, `package-cache`); the matrix runs on `merge_group` and
   `workflow_dispatch`. On `pull_request` only the required check runs (`changes` + `ci-gate`), so twenty pull
   requests do not queue twenty full matrices behind the organization's 60-concurrent-job limit (§3.17.6).

The implementer's whole-population gate stays first for every change (the owner's principle); CI is the regression net and
the only run of the merged tree.

#### 3.17.3 The gate driver's ONE mode (kb/Work PB3022)

- **One shape.** The gate has no mode and no scope: the whole-population gate of §3.13–3.14 inside a gate slot, for an
  implementer's commit and a finisher's re-gate alike (kb/Work PB3022). Its one order in the code lane: the audits beside
  everything, the slot, the build, the PREFLIGHT (§3.14.15), the population, the population check, the verdict.
- **No Linux half.** The Linux half of the targeted leg (kb/Work PB3612) was removed (§3.15): measured against
  78 gate records it cost 167 s a gate, re-ran the leg Windows had just run and was red once, a false red. `LinuxLeg`,
  `Host.runs_linux_leg`/`linux_leg`/`linux_gate_holder`, `plan_leg`, the `linux` field of `verdict.json` and `linux-gate.sh`'s
  `targeted`/`inert` forms are deleted. The risk accepted is §3.15's.
- **Host-only witnesses are named by trait** (kb/Work PB3022): every Unit test class that drives the file-sharing layer's
  host types from concurrent workers carries `[Trait("Host", "ReFS")]`. The whole-population gate runs them all; CI runs
  the same tests on NTFS, where the race may not reproduce.
- **No fixed time limit in any test** (owner rule): regex match timeouts are `RegexOptions.NonBacktracking` (linear, so no
  clock); a generator's stream wait is unbounded. What remains is the ONE harness budget rule (`ObservationBudget`, §3.10),
  a hang guard whose expiry is a named non-observation, never a value.

#### 3.17.4 Conflict-free landing files — the tree holds SOURCES, views are RENDERED (kb/Work PB3025)

Two queued pull requests that both insert at the top of one file collide, and the second is bounced; the queue is only as
parallel as the files are disjoint. The rule: a landing adds or edits files that are ITS OWN; anything derived is rendered on
demand and not committed.

- **DEVLOG (kb/Work PB3025, PB7234).** History only: one file per entry, at most one per landing, optional. An entry
  is written as `DEVLOG/pending-<slug>.md` (first line `## <Title>`); the landing does not number or stamp it and no
  CI job checks it, so an unstamped pending entry on main is harmless. Older entries keep their `DEVLOG/NNNN-<slug>.md`
  names. `python scripts/devlog.py render [--since NNNN] [--out <file>]` prints the descending narrative
  (`DEVLOG/README.md` first, then the entries newest first; `DEVLOG.rendered.md` is gitignored).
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
- **Plan §0 and other shared prose** are edited only by the loop's own `ledger`/§0 refresh pull request, never inside a fix
  pull request; a fix edits its notes, its code, its tests, its goldens and the design doc of its subsystem.
- **The conformance statement** is one source file per entry under `docs/conformance/`, read by one module
  (`conformance_source.py`) and rendered whole as the view above, which the NuGet packages carry (a pack-time target in
  `Directory.Build.props`); a determination is a new file of its section, never an edit of the view
  (DESIGN-orchestrator-loop.md §16.8, kb/Work PB3726).

#### 3.17.5 The loop's units and the fleet (kb/Work PB3023, PB3024, PB3027)

The landing lane (`land_lane.py`), its units, the finisher and the landing measurement (`landing_measure.py`) are the
loop's: DESIGN-orchestrator-loop.md §3, §4.7, §4.9, §9. There is no lander role and no direct-push landing script,
landing lease or `ci/**` branch (kb/Work PB3023, PB3024). While the queue is not ACTIVE, `enqueue.py land` refuses before
it merges anything (exit 8): main takes only queued pull requests (the ruleset binds administrators).

#### 3.17.6 CI and repository settings (kb/Work PB3024)

- `build-and-test.yml`: the `changes` job runs the matrix on `merge_group` and `workflow_dispatch`, only the required check
  (`changes`, `ci-gate`) on `pull_request`, and on `push` to main the already-verified short-circuit (the merge-queue commit
  IS the commit main advances to: each `push` run finds its merge group's green run on the same sha and skips the matrix).
  ⛔ The short-circuit counts only a successful run of the workflow from an event other than `pull_request`: a pull
  request's cheap `ci-gate` is attached to its HEAD commit, so a check-run lookup would read it as a verdict on the matrix.
  `push.branches` is `[ main ]`. `ci-gate`'s `needs:` cover every job; the `supersede` job runs on `merge_group` only and
  is the one job granted `actions: write` (with `contents: read` for its sparse checkout and `pull-requests: read` for the
  queue's entries).
- A **ruleset** on `main` (classic branch protection has no merge queue, and GitHub offers a merge queue only to an
  ORGANIZATION-owned repository, so the repository is `WiseOwlSoftware/COBOL`: owner decision, kb/Work PB3078)
  requires a pull request and the merge queue with merge method **merge commit**: the branch's commits stay ancestors of
  `main`, so the branch lifecycle (`prune_worktrees.py`'s landed test, `carried()`, `git cherry`) keeps working offline and
  `git log --first-parent main` reads one merge commit per landing. GitHub pairs the MERGE_MESSAGE title only with PR_TITLE
  (its three pairs are PR_TITLE+PR_BODY, PR_TITLE+BLANK and MERGE_MESSAGE+PR_TITLE), so the forensic record of a landing is the
  branch's own commits beneath the merge commit and the pull request body; `ruleset.py` refuses any pair outside GitHub's
  three before it calls GitHub. Squash was rejected (a squashed head is never an ancestor of main, so every lifecycle tool
  would key on the merged-PR record instead). Required status check `ci-gate` on the merge group, enforce for administrators
  (the owner's credentials make every push), minimum group size 1, maximum 5, check timeout 60 min.
  `scripts/orchestrator/ruleset-main.json` is the committed ruleset and `ruleset.py check|apply` compares and applies it;
  `enqueue.py queue` refuses (exit 8) before any check, push or pull request unless `ruleset.py check` reports the queue
  ACTIVE, and no other tracked file opens or queues a pull request.
- **The concurrent-job budget and the queue's build width.** The organization is on GitHub Team: standard
  hosted runners run **60 jobs at once**. `max_entries_to_build` stays **5**. A full group is `changes`, `supersede`, the
  two generate jobs, 16 Linux and 8 Windows shards and `ci-gate`; one whose Windows targets are covered by the local
  gate's published passes runs no Windows shard. Measured with the script self-test and audit jobs still in the group
  (kb/Work PB7234 removed them), three groups in flight ran 59 jobs at the busiest moment, so the smaller group fits the
  budget. Narrow the width to 3 only if a measured day shows full groups waiting for runners; `ruleset.py check` binds
  the committed value.
- `guard` (12.8 min) was the long pole of a merge-group run; it runs in the nightly (owner decision) and divided the merge group's tests into weighted shards (§1.4).

### 3.18 THE LOCAL GATE'S LANES — a change no test reads runs the audits and nothing else

**Why.** The owner, on a one-change landing that edited a practices file and two briefs: "Should this require a full CI
run? I would think not." Of 300 landings, 137 changed only paths CI's doc-only regex named, and each
still paid a full local gate. And the regex was not a classification: `docs/` and `kb/Work/` are test INPUTS, so CI skipped the
very tests that read them. CI no longer classifies a change: a merge group runs the matrix for every change (kb/Work
PB7234). The classification decides the LOCAL gate's lane.

**The classification — ONE module, `scripts/lane_classification.py`** (the static reads are `scripts/source_reads.py`, the
watch `scripts/inert_watch.py`, the commands `scripts/inert_lane.py`)**.** A path is INERT when no compiler test and no build
reads it: it lies under an `INERT` entry and under no `READ` entry, and it is not TOOLING; each entry names who reads it (a
READ entry names the tests that read it). A change is in the inert lane when its changed paths (`git diff --name-only
--no-renames`, so a code file renamed into an inert directory shows its old name too) are non-empty and all inert. The INERT
entries are `DEVLOG/`, `kb/` (the knowledge base, THE work register `kb/Work/` among it), `docs/` and **every `*.md`**
(`MARKDOWN_ENTRY`, a pattern over a file name at any depth: a note, a design, a brief, a skill, a README), and the READ
entries under them are the ISO text (`specs/ISO_COBOL_2023.md`) and the data files a compiler test reads under `docs/` (the
rule catalog, the architecture edges, the census records). NOT inert: the `tools/claude-skills` pin, any file under `src/`,
`tests/` or `conformance-suite/` that is not Markdown, and the tooling paths: a script file anywhere, a skill's `SKILL.md`,
an agent definition, a loop unit's or a triage brief, and the `docs/` data with a `TOOLING_READS` entry. Each of those is a
TOOLING-LANE path: no compiler test opens it, so a change to it needs no build.

**No compiler test opens a Markdown file (owner decision: "There is no compelling reason a compiler change
needs to read an markdown note").** Until then `docs/` and the Markdown files were code: some thirty Unit and Conformance
classes read CONFORMANCE.md, VERSION_CHANGE_REFERENCE.md, the user manual, the README and the design docs, so a one-word edit
to a document ran the build and the three whole populations (the test phase's median over 61 gates: 12.7 minutes) to learn
nothing about the compiler. A document cannot change what the compiler does; it can only disagree with a fact it states.
Each reader became one of three things:
- **A check over the Markdown alone** (a README against a register, the VCR against `constructs/` and the ISO text, the user
  manual's frontmatter and links, the boolean-store determination carried word for word in three places):
  `scripts/doc_audits.py --check`, with one module per subject under `scripts/docchecks/`, each check a pure function of
  the text it judges.
- **A check of a document against a fact the COMPILER holds** (the dynamic-length maximum, the implementor-defined
  exception-names, the command line's options and exit statuses, the dialect-behavior registry, the `CobolSort` members, the
  `OperandPositions` rows): `tests/doc-facts/compiler-facts.json`, written from the compiler by the Unit test
  `DocumentedFactsDriftTests` (regenerate with `WISEOWL_COBOL_WRITE_DOC_FACTS=1`); `doc_audits.py` holds the Markdown to
  that FILE.
- **A datum a test needs that a document also states**: an EXTRACT the tests read, so a change to the datum reaches the
  tests and a change to the prose around it does not: the register rows (`tests/version-matrix/conformance-register.json`,
  written by `doc_audits.py --write-register`), the complete programs the manual prints
  (`tests/doc-facts/manual-programs/*.cob`, `--write-manual`), the exit-status examples
  (`tests/doc-facts/manual-exit-examples.json`), the declined exception-name sites (`declined-raise-sites.json`) and the
  untyped activation routes (`untyped-host-routes.json`, one pattern for the test sources and the user documents).

The one Markdown file a test reads is the ISO text itself, the oracle (CLAUDE.md: the spec defines correct behavior): a
READ entry, ~45 Unit and Conformance classes derive their expected tables from it, and a change to it is a spec
reconciliation that runs the whole population. The register's cross-checks against the inventory (every
defective-verdict row claimed by a live note; every landed `kind: defect` note naming the rows it closed, or why none, and
every row so named closed in the inventory) are `scripts/spec/work_inventory.py`, called by `work.py check`, so the register
has ONE reader and no compiler test reads it. No test reads the vault views either (§3.17.4).

**Who calls it.**

| Runner | Inert lane | Full lane |
|---|---|---|
| local gate (`gate.py`, `Host.lane`, over the measured working tree against the base) | the audits, then `… GREEN — INERT LANE: …`, no slot, build or test leg | the ordered gate |
| hand-run Linux tool (`linux-gate.sh`) | classifies nothing: it runs the legs it is asked to | every leg, under the watch |

**The suite lane (kb/Work PB7097, the local gate's alone).** A change that only ADDS conformance cases is a compiler
test, so `classify` calls it the full lane, and the merge group runs every population. The local gate
reads it again (`gate_host.Host.lane`, `lane_classification.suite_lane`): when at least one path is an ADDED file under
`conformance-suite/cases/` and every other path is an added case file, a `.json` or `.md` file under the records the cases
grow (`SUITE_RECORDS`: the baselines, measurements, points, points inputs and status reads, the NIST crosswalk, `kb/Work/`
and `DEVLOG/pending-`), the expected diagnostics of an added case (`conformance-suite/wiseowl/diagnostics/<id>.json`,
its id an added case file's) or inert, it is the SUITE LANE (`lane=suite`). An edited or deleted case, a harness script,
the compiler or any other test is not, and the full lane's reason then names the first path that keeps the change out
(`suite_refusal`). The gate joins the audits, brings the generated suite up to date, and runs every case of each case
folder the change adds a file to (`lane_classification.suite_case_folders`: an added sidecar beside an existing case, an
edition's `.out` or a copybook, changes that case as much as an added `.cob`) the way the merge group runs it: the
Conformance target built, its in-process suite rows of those cases (`ConformanceSuiteTests` over the generator's `wiseowl`
manifest, portable or not, judged with no baseline, so a FAIL is red whatever a baseline says) picked from its listing
(`gate_host.suite_rows`) and run by its own host through the retry channel (`ONLY_CASES`), handed the generated suite
(`Host.suite_cases`). The per-edition manifests `run.py --suites` reads hold only the portable cases, so the lane never
runs through them. It takes no slot and runs no whole population (`gate.py` `_suite`); its record says `lane: suite` and
keeps the rows' trx (`suite-cases.trx`), which the landing lane reads on a bounce (`land_lane.classify_red`: a red among
those rows is GENUINE, any other red RUNNER).

**The tooling lane (PIPELINE-REVIEW §13, owner decision "Build the approved lane").** A change whose every
non-inert path lies in a tooling tree (`TOOLING_UNDER`: `scripts/`, `.github/`, `tools/`, `.claude/`) and under no
`CODE_READS` entry, or is tooling under an INERT entry and under no READ entry, is the TOOLING LANE (`lane=tooling`): the
gate joins the audits and ends, with no corpus fetch, slot, build or test host (`gate.py` `_tooling`), and its record says
`lane: tooling`. `CODE_READS` is the tooling the compiler's build or tests read, each entry naming its readers: the scripts
a csproj `Exec` runs, the generators and extractors whose output a C# test checks (`gen-reserved-words.ps1`,
`gen-constructs.ps1`, `scripts/spec/`, ...), `filter_population.py`, `.gitattributes` and `toolchain.env`; a change to one is
the code lane. A script file outside the tooling trees (`conformance-suite/harness/*.py`, a `.sh` under `tests/`) and a
`TOOLING_READS` entry outside the INERT entries lie in trees the compiler reads, so they are never the tooling lane.
`inert_lane.py check`, run by hand, reads statically what the build or a compiler test reads among the tooling paths
(every csproj `Exec` of a script, every script or directory a compiler test names through `TestRepo.<dir>(...)` with
literal arguments, every pattern a compiler test lists a tooling directory by, and every Python module one of those scripts
imports, transitively) and requires it under a CODE_READS entry: `conformance-suite/harness/run.py` and the spec
extractors import `scripts/standard_streams.py`, so it is code. CI runs the whole population for a tooling-lane change
(it is the regression net).

**The watch.** `inert_lane.py watch` runs a command under an inotify watch (through `ctypes`) of every directory an inert
or tooling-lane tracked file lies in and of every such directory itself, so an OPEN of a watched file or a LISTING of a
watched directory, by the command or by any process it starts, is recorded; the run is RED naming each such path
(`opened: …`), and an overflowed event queue is RED too (it proves nothing). The watched command runs with a fresh
`PYTHONPYCACHEPREFIX`, so a script a test imports is opened as source at least once per run. The hand-run Linux tool runs
one watch over its parallel test legs (its `inert-watch` leg); Windows has no open events, and CI runs no watch. The answer
to a RED watch is a READ entry naming the reader (the path leaves the inert lane), and for a tooling-lane path a CODE_READS
entry naming it.

**What the lane covers.** A notes landing changes `DEVLOG/` and `kb/Work/` (107 of the 137 landings above changed only those),
so it is the inert lane: the audits and nothing else. So is a change to `docs/` or to any Markdown file (a README, a design,
the user manual) that is not a tooling path. An INERT entry is added only with a GREEN Linux watch run:
`bash scripts/linux-gate.sh --nice`, its `inert-watch` leg.

### 3.20 THE WARM COMPILE WORKER — a harness that compiles many programs sends them to one warm process (`cobol serve`; owner decision)

**Why.** A cold `cobol.exe` compile of a 40-line program costs 1.8 s of CPU after ReadyToRun (the cold-start half) and a second compile in the same
process 0.45 s: the cost is the process (JIT of Roslyn, ANTLR and the compiler), not the program. The runner-drift family
(`BothRunnersVerdictDriftTests_P0 … _P31`, §3.11) started one cold process per compile and was 59 % of the measured test time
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

**Measured (Debug, a host loaded by the differential and other agents' gates; CPU, summed over the process tree through a Job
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
1. **Snapshot brittleness.** Emitted-C# snapshots (gate 3) diff on almost every emitter refactor. Gate (3) is reviewed, never
   a hard red on its own while gates (1) and (2) are green, but a gate-(3) diff with NO corresponding source change IS a red
   (unexpected drift). The characterization corpus stays small and representative.
2. **A Linux-only compiler red is found in the queue** (§3.15's accepted risk), classified and re-queued or finished by the
   landing lane (§0 item 5).
3. **A merge-group red is one of five first-run classes, a flake, or infrastructure** (§0 item 5). A flake is a kb/Work defect
   fixed at its root, never retried inside the run.
4. **CI time grows with the suite.** The growth trigger (§3.14.13) fired, and the program differential was built: a local gate carries the Conformance cases byte-identical to a passed case.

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
  runtime sets `IsRidAgnostic=true`, and the guard below requires MSBuild's evaluation of every src library to say `IsRidAgnostic` true.
- **`TieredPGO` is off** in the command's runtime configuration: a process that lives two seconds pays for the instrumentation and
  never reaches the tier that profits from it.
- **Generated code keeps `T?` annotations but no nullable warning context** (`#nullable enable annotations`): `RoslynBackend` sets
  `NullableContextOptions.Disable` because the driver discards the generated code's warnings, but a bare `#nullable enable` overrode
  it and ran Roslyn's nullable flow pass over every program. The emitted assemblies are byte-identical (compared on three programs).
- **Guard: `ReadyToRunCompilerDriftTests`** (RepoDrift) reads the PE headers of every managed assembly beside `cobol.exe` and requires
  zero IL-only ones, requires `System.Runtime.TieredPGO` false in `cobol.runtimeconfig.json`, and requires every src library's evaluated `IsRidAgnostic` true. A count, never a time.
- **Not done here:** a warm compile worker for the harnesses (`cobol serve`), optimizing the Debug src build,
  the remaining ~1.8 s (ANTLR first-time prediction ~0.6 s, Roslyn ~0.8 s), reference-assembly set and runtime copy per compile.
