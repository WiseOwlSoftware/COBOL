## PB6829: run.py judges the in-process runner's recorded observations, so the runner-drift family stops compiling and running every suite test twice

**Why.** `BothRunnersVerdictDriftTests` (32 partitions) was 44 to 59 % of every gate's test time and held all 32 Conformance
threads for 18 of a host's 29 minutes, and was red in none of 23 test-red gates (D2-proportional-gate.md, D2-refutation.md C1). Run
alone on this host (Debug, 32 processors, warm compile cache) the 32 partitions took 330 s wall and 3,131 CPU seconds. It
guards three things: run.py's Python verdict logic against the C# logic, that the adapter's command compiles and runs a test as the
in-process runner does (options, environment, input), and normalisation (a separate test, unchanged).

**What changed.**
- The in-process runner records what it observes (`SuiteObservation`: each compile as the adapter's `compile`/`flag` operation, the run's
  standard output and declared output file). A compile is rendered by the command's own code, `Program.Report`, which `RunCompile`
  now calls; the CLI's one mapping from its options to the driver's is `Program.ToDriverOptions`.
- The replay (`RunnerReplay`, `Replay/replay_hook.py`): the real WiseOwl adapter with `compile-server` dropped and a `hook` added (run.py's
  new `--adapters DIR` reads the adapter and hook from the test's scratch). The hook answers compile, flag and run from the recording,
  so run.py's whole verdict logic runs over the in-process observations and starts no process but itself.
- The structural check (`RunnerReplay.InputDifferences`): the hook logs the argv, `WISEOWL_COBOL_*` environment, stdin hash and staged files
  run.py built for every operation; the test parses each argv with the command's own parser and compares every public property of
  `CompilerDriver.Options` with what the in-process compile used (paths held to the same source, assembly and copy library), checks the
  run environment pins and message-control directory against `CutRunner`, the stdin against the declared input, and the staged files
  byte for byte.
- `BothRunnersRealCommandDriftTests`: the real two-process path (real `cobol`, real program runs) on 2 tests per edition and kind
  (flagged, accepted with inputs, accepted), chosen by the hash of `git rev-parse HEAD^{tree}`: the same tree checks the same tests,
  another tree others. Its picker is tested as a function of the seed.
- `JudgedSuite`: the in-process judgement of a manifest test is made once per host and shared by `ConformanceSuiteTests` and the drift
  partitions, so a host that runs both judges each test once.

**What the structural check found.** The in-process compile at `--std 85` asked for no source listing, where the command writes one by default
there (§1985:IV.7.1), and passed no `ReferencePaths` where the command passes an empty list. The verdicts agreed, so the old comparison never
saw either. The empty and absent reference lists are the same list (`CompilerDriver` reads `ReferencePaths ?? []`). The listing stays a stated,
narrow difference: giving the in-process compile the default listing made `CompiledProgramCacheDriftTests.TheOutputDirectory_DoesNotReachTheOutput`
red (the listing's bytes carry the output directory, which the compiled-program cache keeps out of a compile's output), and no verdict reads it, so the
comparison accepts exactly "the command's default listing, where the edition requires one" against none, and requires the command to resolve that
default and no other. A fault in listing generation at 85 is then seen only by the rotating real-command sample and the listing's own tests.

**Planted faults** (each built, the BothRunners family run, then reverted; `git status` clean after): (1) run.py never feeds a test's declared
stdin: 2 partitions red; (2) the in-process runner does not normalise the expected output: 33 red; (3) the adapter's compile command drops
`--source-format`: 11 red (options); (4) the command writes the assembly to a path other than `-o`, in `RunCompile` only: the rotating
real-command test red, the replay green (the case the sample exists for); (5) the adapter pins another user locale: 33 red; (6) run.py does not
normalise program output: the rotating real-command test red, 1 test. Two plants the old test could not have caught either (a flagged test
passing on a diagnostic at any line; a requires-based NOT APPLICABLE) stayed green: no in-suite test exercises them.

**Cost** (Debug, this host with other work running, `ProcessJob.cpu_seconds` over the whole `dotnet test` tree, warm compile cache): old
family alone 330 s wall, 3,131 CPU s; new family alone 81 to 135 s wall (host load), 445 to 547 CPU s (the in-process judgement the family now
pays alone is most of it); `ConformanceSuiteTests` alone 200 s, 1,502 CPU s; the suite with the new family 1,503 CPU s (303 s wall on a busy
host, 142 s on a quieter run): with the suite in the host, the family adds nothing measurable, where the old family's cost was additive (it judged
and ran every test itself, so about 1,502 + 3,131 CPU s, inferred, not measured).

Targeted tests (all green): the BothRunners family 36, ConformanceSuiteTests partitions with it 20,578, ConformancePartitioning/TestPartitionAudit/ArchOracle/CompiledProgramCache/ConformanceSuiteRunnerDrift 60, RepoDrift 297 (it found, and this change fixed, the run.py observation budget and the CompileWorkerDriftTests reader list for the new files), Unit Cli 396; `scripts/gate.py --audits-only` GREEN after the `build_targets.json` judgement of the git read. run.py `--self-test` ALL GREEN (a new arm for `--adapters`).
