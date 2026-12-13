## The gate's verdict and the test harness: build-starting tests run alone (PB7075)

**PB7075: build-starting tests are a keyed target of their own, run alone.** `AnalyzerBuildsOnceDriftTests` ran two nested
Release builds of the runtime inside the RepoDrift host in every gate, while three other hosts ran the population on every
processor; the measurement (kb/Work PB7073) counted 14 gates and 14.0 gate-hours lost to it. The property it proves (the
analyzer compiles once in a Release build and not at all in a second) can change only when a build file or the analyzer
changes.

- The test moved to a new assembly, `tests/WiseOwl.Cobol.Tests.BuildGraph/`, the `build-graph` target of
  `scripts/build_targets.json`. Its key is the build files (`**/*.csproj`, `**/*.props`, `**/*.targets`, `global.json`,
  `nuget.config`, `nuget-feed/`), the analyzer, its own sources and the linked harness. The runtime sources it stages are
  judged reads with their reason. A change to `src/` leaves the key, so most gates find the target up to date.
- The target is declared `"stage": "exclusive"` (`buildgraph.TestTarget.stage`, `Graph.exclusive`; an exclusive target
  may not declare a preflight). When its key moves, the gate runs it after the build and before the preflight
  (`Legs.exclusive`). The gate first gives its slot back and queues for the whole pool (`GateSlots.widen`), which is
  served when no slot is held. Two widening gates therefore never deadlock. The gate then lists and runs the target alone
  and narrows back to one slot (`Slot.narrow`) whatever the host did. A hang there ends the gate HUNG.
- `NoBuildInThePopulationDriftTests` (RepoDrift) fails on any other test project that starts `dotnet build`, `publish`,
  `pack`, or `msbuild` with a target, or MSBuild itself. It reads a launch's first argument through the reader the tool-mark
  check already used (`ProcessObservationDriftTests.FirstArgument`, extracted). An MSBuild evaluation (`-getProperty:`
  with no target) is no build.
- The new assembly is added to the solution, the gate's solution filter, the weights file (the class's 64.4 s moved from
  RepoDrift), both CI shard jobs, and a `build-graph` leg of `scripts/linux-gate.sh` (among its default legs, as CI's Linux
  job runs it). The leg list in MANDATORY-PRACTICES I8 names it too.
- What the self-review found and fixed:
  - With the target nearly always up to date, `_record_growth` would never sample a gate again, because any up-to-date
    target disqualified the sample. An exclusive target no longer counts.
  - `PassCarry.rederive` refused a stopped run because the up-to-date target had no host. A target up to date at the
    run's start is no longer re-derived.
  - A self-test parsed the reused run's name from the last `(run ` of the line, which an up-to-date target's words
    now follow. It reads the `nothing ran (run …)` form instead.
- Tests:
  - `gate_slot.py --self-test` has a new arm: the widening holder gives its slot back while it waits, takes both slots
    once the other holder leaves, and narrows back to one.
  - Gate self-test `case_09` (test_preflight.py) checks three cases: up to date, no widen; the stage runs alone between
    widen and narrow, before the preflight; a hang ends the gate HUNG in the stage.
  - The buildgraph real-targets arm checks that the key ignores a runtime source and covers a project file. The real-keys
    arm checks that `src/` leaves the build-graph key and the toolchain moves it.
  - The fake host plants the target up to date unless an arm plants `build-graph`.

**PB7076 (part): the gate hands every host one tracked-file list.** Each test host ran its own `git ls-files -z` in the
gate's loaded minutes, and one hang of it failed every test that reads the tree (3 gates, 2.2 h).

- The gate now lists the tree once, in its own process before any host starts (`Host.tracked_files`, from `Gate._tested`
  through `Legs.list_tracked`). It writes `<run>/tracked-files.z` and names the file in `WISEOWL_COBOL_TRACKED_FILES`
  for every host it starts (`host_env`). A gate that cannot list its tree ends NOT RUN.
- `TrackedTree.List` reads the handed file when the variable is set and lists the tree itself otherwise.
- The read is judged in `scripts/build_targets.json`: the file is in the run directory, outside every target's inputs.
- Tests:
  - Gate self-test `case_10` (test_preflight.py) checks that one file reaches the exclusive stage's, the preflight's and
    the population's hosts.
  - `TrackedTreeHandedListDriftTests` checks that the list a host reads equals the tree's listing. It passed both handed
    and unhanded (14/14 each, with TrackedTreeScope and NulByte).
- The observer's process tree (job at the child's birth, the holder of a held file named) stays open. The addendum
  `kb/Work/PB7076/2026-12-12-tracked-list-landed-tree-open.md` records the shape it needs.

**PB7074 (part): a non-observation is UNOBSERVED, and RED only the second time.** The gate read a harness
non-observation at 52 to 64 % busy as a test red, because only the `starved-child` row (both attempts 90 % busy or more)
took one. The train lane then bisected it and split a member: 31 RED gates, 26.7 h.

- `Gate._unobserved` handles a failed case whose text carries `HarnessNonObservationException` when no host-resource
  signature took it. A host whose every failed case is one, with a trx that explains its red, is no test red.
- Alone, such cases end the gate `NOT RUN [unobserved]`, a new ENVIRONMENT cause. Beside a test red the gate is RED
  and the record keeps them apart.
- The train lane's `no_verdict` gates the same tree again, and the pass carry runs only those cases. It also hands the
  first run's map forward (`Carry.unobserved`).
- A case unobserved in both runs, on a host with no resource signature, is `RED — UNJUDGED TWICE`.
- A GREEN that observed such a case records it in `observed_again`. `train_lane.gate_outcome` then holds the release
  until an open defect names the case in `flaky_cases` (`work.open_flaky_cases`, shape-checked by `work.py check`).
- Tests:
  - Gate self-test `case_12` covers five arms: alone, mixed, twice, observed again, and a host-exhausted second run.
  - Train lane `case_106` and work `case_26` cover the release rule and the field.
- Still open, in the addendum `kb/Work/PB7074/2026-12-12-unobserved-built-hung-twice-open.md`: hung-again and
  died-again as UNJUDGED TWICE, a hold-and-regate on a host-exhausted second run (group A's state machine), the
  `lane_health` notice, and the journal check.
