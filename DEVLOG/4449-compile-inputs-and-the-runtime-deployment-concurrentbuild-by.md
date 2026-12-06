## Entry 4449 — 2026-12-06 03:30 PST — Compile inputs and the runtime deployment: concurrentBuild by size, a runtime left alone when current, one control compile per run (PB6823, PB6825); PB6829: run.py judges the in-process runner's recorded observations, so the runner-drift family stops compiling and running every suite test twice

### Compile inputs and the runtime deployment: concurrentBuild by size, a runtime left alone when current, one control compile per run (PB6823, PB6825)

Owner direction 2026-12-05: compiler performance first. Two notes of the PB6808 cluster, the parts PB6808's pull request (#2456: ReadyToRun, TieredPGO off, `#nullable enable annotations`) leaves.

**PB6823.** F3 (the nullable flow pass) is #2456's and is untouched. F4, the 178 framework references: measured, not changed. A cold Release host compiling the emitted C# of the 40-line program against the 3 assemblies every emitted program references (System.Runtime, System.Console, System.Collections) and against all 178 differed by nothing outside the noise (medians 1.9 s and 2.0 s of process CPU over 12 runs each; reference creation 130 ms either way), and a closed set would refuse a user's `--reference` assembly that needs another framework assembly. The set was already built once per process, which is the warm-worker reuse the note asked for. F5, `concurrentBuild`: now on only for generated source over 512 KiB (`RoslynBackend.ConcurrentBuildSourceLength`). The same host measured threads at 0.1 s more CPU on a 9 KB program, 0.5 s on 107 KB, 1.2 s on 264 KB and 1.1 s on 904 KB (IX113A), with wall time doubling only for the last; a batch of compiles is CPU-bound, a person waiting on one very large compile keeps the threads. The doc comment that described the reference set sat on the `ImportedTypeCollisions` field; it is back on the field it describes.

**PB6825.** `AssemblyPackager.DeployRuntime` no longer copies 5.8 MB per compile into a directory that already holds the runtime: a deployed file with the compiler's runtime's length and module version id (read from the two files' metadata, no hash) is left alone; any other is replaced by a copy through the section 7.5 temporary-and-rename protocol. The first version of this change deployed by hard link; review R1-2 found that a link shares its bytes with the compiler's own image, so any writer that opens the deployed file in place rewrites the compiler's runtime: the Conformance cache's hit path did, with `File.Create`, and a build tool copying over the output would too, and a write torn by a crash or a kill left every later compile deploying a corrupt runtime. No writer outside the compiler can be made safe, so the link is gone and the deployed runtime is always a file of its own (`HardLink` and `AllowUnsafeBlocks` removed). The cache's hit path now deploys the runtime through `DeployRuntime` instead of writing its stored copy in place, so a hit into a directory holding the runtime writes nothing, and the store keeps no blob of the runtime (entry format 7: the runtime is recorded with no blob). Keeping one was dead weight no hit read, and it turned `ABlobThatDoesNotDecode_Misses_AndCompilesForReal` red in train perf4: the test tears the first blob the directory lists, and that build's runtime hash sorted first, so the torn blob was never read and the second compile hit. The test now also asserts the store holds no runtime blob. What this gives up: a compile into a NEW directory (each `run.py` test has its own) still copies the runtime. `run.py`'s flag test compiled its control for every flag test naming it; this branch memoized it, and main's PB6808 (#2460) landed the same memo as `Run.control_compile`, which also routes the compile through the warm worker, so the merge kept that one mechanism and moved this branch's self-test arms (one compile for forty flag tests on eight threads, one per distinct edition and control, one refusal for every test) onto it. Not done: a check-only flag compile skipping the backend needs a decision note that the backend never reports a flagged diagnostic; the Defender exclusion is the owner's machine.

**Measured** (cold `cobol.exe` process CPU, this loaded host, median): the 40-line program 4.38 s before, 4.33 s after; IX113A 13.1 s before, 11.9 s after (still concurrent at 904 KB, so noise); both dominated by Roslyn's JIT, which #2456 addresses. Bytes written per compile of the small program into a directory that already holds the runtime: 5.8 MB before, none after; into a new directory, 5.8 MB either way.

**Differential** against origin/main's build (same runtime image in both): 57 programs (52 conformance cases, 12 of them at `--std 85` to draw diagnostics, and NC211A, IX113A, SG106A, IC215A, ST106A; 9 refused). Emitted C#, assembly, PDB, runtimeconfig, compiler output, exit status and the run's output are identical; only the listing's timestamp differs.

**Differential** after the review fix (copy, no link), the same 57 programs against the same origin/main outputs: identical, the deployed runtime included.

**Tests.** `RuntimeDeploymentTests` (5, the deployment cases and a write in place through the deployed file leaving the compiler's image unchanged), `CompiledProgramCacheDriftTests.AHitIntoADirectoryHoldingTheRuntime_LeavesTheCompilersRuntimeImageUnchanged`, `run.py --self-test` (3 new arms), the `CompiledProgramCacheDriftTests` ambient-read audit (the new reads carry their reasons), ServerActivationTests, EmittedGlobalNameDriftTests, RepositoryIndexTests and `ReadyToRunRuntimeDriftTests` green.

### PB6829: run.py judges the in-process runner's recorded observations, so the runner-drift family stops compiling and running every suite test twice

**Why.** `BothRunnersVerdictDriftTests` (32 partitions) was 44 to 59 % of every gate's test time and held all 32 Conformance
threads for 18 of a host's 29 minutes, and was red in none of 23 test-red gates (D2-proportional-gate.md, D2-refutation.md C1). Run
alone on this host (Debug, 32 processors, warm compile cache) the 32 partitions took 330 s wall and 3,131 CPU seconds. It
guards three things: run.py's Python verdict logic against the C# logic, that the adapter's command compiles and runs a test as the
in-process runner does (options, environment, input), and normalisation (a separate test, unchanged).

**What changed.**
- The in-process runner records what it observes (`SuiteObservation`: each compile as the adapter's `compile`/`flag` operation, the run's
  standard output and declared output file). A compile is rendered by the command's own code, `Program.Report`, which `RunCompile`
  now calls; the CLI's one mapping from its options to the driver's is `Program.ToDriverOptions`.
- The replay (`RunnerReplay`, `Replay/replay_hook.py`): the real WiseOwl adapter with a `hook` added (run.py's new `--adapters DIR` reads
  the adapter and hook from the test's scratch). The hook answers compile, flag and run from the recording, so run.py's whole verdict logic
  runs over the in-process observations. A hook operation may now return None to DECLINE (run.py: the adapter's own command performs it;
  self-test arms for both outcomes): the hook declines every compile the in-process runner did not make as the command does
  (`RunnerReplay.CommandCompiles`: an 85 compile without the command's default listing), which the real command makes through ONE warm
  compile worker per replay, so the command's listing path is compiled and judged for every 85 test. A compile the in-process compiler
  threw on is recorded as the command reports one (`Program.RunGuarded`: exit 70 and its text), so the replay reads it as run.py reads the
  real command's (FAIL), where it used to answer an unhandled-exception crash code (NO VERDICT) the command no longer exits with.
- The structural check (`RunnerReplay.InputDifferences`): the hook logs the argv, the environment, the stdin hash and the staged files
  run.py built for every operation; the test parses each argv with the command's own parser and compares every public property of
  `CompilerDriver.Options` with what the in-process compile used (paths held to the same source, assembly and copy library), the stdin
  against the declared input, and the staged files byte for byte. The environment is compared WHOLE and both ways, with no list of
  variables: every variable run.py sets, changes or removes of the environment it inherited (the hook logs those changes, and the inherited
  environment once) must be exactly what the in-process runner changes of its own (`CutRunner.ProgramPins`, which `RunExit` now applies);
  the one stated exception is a compile, which run.py gives the adapter's one environment, pins included, and the in-process compile, inside
  the test host, cannot carry and does not read. The inherited environments themselves differ only by how the test starts run.py.
- `BothRunnersRealCommandDriftTests`: the real two-process path (real `cobol`, real program runs) on a sample that walks every stratum
  (edition by kind: flagged, accepted with inputs, accepted): each stratum, sorted by id, is cut into at most 64 windows sized by the
  stratum, and the commit's first-parent count (`git rev-list --count --first-parent HEAD`) picks the window, so the same commit checks the
  same tests and every in-suite test runs both real processes within 64 consecutive commits; the picker is tested for that bound.
- `JudgedSuite`: the in-process judgement of a manifest test is made once per host and shared by `ConformanceSuiteTests` and the drift
  partitions, so a host that runs both judges each test once.

**What the structural check found.** The in-process compile at `--std 85` asked for no source listing, where the command writes one by default
there (§1985:IV.7.1), and passed no `ReferencePaths` where the command passes an empty list. The verdicts agreed, so the old comparison never
saw either. The empty and absent reference lists are the same list (`CompilerDriver` reads `ReferencePaths ?? []`). The in-process compile keeps
omitting the listing: a listing's heading reads the compile clock, a compilation that reads the clock is never cached, so the default listing would
make every 85 compile of every gate cold. Instead the replay has the real command make each such compile (above), and the comparison accepts the
missing listing for exactly those compiles, requiring the command to resolve that default and no other.

**Planted faults** (each built, the BothRunners family run, then reverted; `git status` clean after): (1) run.py never feeds a test's declared
stdin: 2 partitions red; (2) the in-process runner does not normalise the expected output: 33 red; (3) the adapter's compile command drops
`--source-format`: 11 red (options); (4) the command writes the assembly to a path other than `-o`, in `RunCompile` only: the rotating
real-command test red, the replay green (the case the sample exists for); (5) the adapter pins another user locale: 33 red; (6) run.py does not
normalise program output: the rotating real-command test red, 1 test. Two plants the old test could not have caught either (a flagged test
passing on a diagnostic at any line; a requires-based NOT APPLICABLE) stayed green: no in-suite test exercises them. After the branch review
(round 1): (7) the adapter gains `WISEOWL_COBOL_DEBUG=OFF`, which a user's run.py turns into 5 red DEBUGGING MODE tests: 32 of 32 partitions red
(every operation names the variable), where the `WISEOWL_COBOL_*`-pins check was green; (8) the compiler throws in its listing branch on a source
holding USE FOR DEBUGGING: 31 partitions red, each 85 debugging test named "in-process PASS; run.py FAIL (exit 70)", where the family was green;
(9) the compiler throws on one test at every edition: run.py reads FAIL (exit 70) at all four, as the real command gives, naming the
in-process NO VERDICT beside it.

**Cost** (Debug, this host with other work running, `ProcessJob.cpu_seconds` over the whole `dotnet test` tree, warm compile cache): old
family alone 330 s wall, 3,131 CPU s; new family alone 81 to 135 s wall (host load), 445 to 547 CPU s (the in-process judgement the family now
pays alone is most of it); `ConformanceSuiteTests` alone 200 s, 1,502 CPU s; the suite with the new family 1,503 CPU s (303 s wall on a busy
host, 142 s on a quieter run): with the suite in the host, the family adds nothing measurable, where the old family's cost was additive (it judged
and ran every test itself, so about 1,502 + 3,131 CPU s, inferred, not measured). After the review fixes, which compile every 85 test through the
real command again: the family alone 66 s wall, 822 CPU s, a quarter of the old family's 3,131.

Targeted tests (all green): the BothRunners family 36, ConformanceSuiteTests partitions with it 20,578, ConformancePartitioning/TestPartitionAudit/ArchOracle/CompiledProgramCache/ConformanceSuiteRunnerDrift 60, RepoDrift 297 (it found, and this change fixed, the run.py observation budget and the CompileWorkerDriftTests reader list for the new files), Unit Cli 396; `scripts/gate.py --audits-only` GREEN after the `build_targets.json` judgement of the git read. run.py `--self-test` ALL GREEN (a new arm for `--adapters`).

