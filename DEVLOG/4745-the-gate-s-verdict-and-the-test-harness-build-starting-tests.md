## Entry 4745 — 2026-12-13 01:58 PST — The gate's verdict and the test harness: build-starting tests run alone (PB7075); A red train is located by probes against a control at its base; MAIN RED stops the line

### The gate's verdict and the test harness: build-starting tests run alone (PB7075)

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

### A red train is located by probes against a control at its base; MAIN RED stops the line

kb/Work PB7077, built from docs/rearchitecture/DESIGN-landing-pipeline.md section 4 on the train journal of PB7066.

**The mechanism replaced.** The old lane bisected a red train by gating halves through the whole population. It counted
any red subset as a reproduction and never looked at the base. Over the measured two weeks this cost 65 subset gates and
25.4 gate-hours. It also named 64 members with no control at the base, and the same main red was blamed on members of 5
unrelated trains.

**The search.** `train.locate` is pure, and the lane runs what it asks:
1. Probe the red gate's failed checks at the base. A check that fails there is MAIN RED.
2. Probe the rest with each member alone, a train of one included.
3. Probe prefixes of the merge by halves, and name the last member of the shortest failing prefix, "beside" the members
   before it.
4. Only when no probe reproduces the red does the base get a whole-population gate (`<id>-c`, cached per base). RED there
   is MAIN RED, recorded with only the probe-spelled checks that gate failed, never its reasons. HUNG there is a
   sample: the control is gated again (UNJUDGED) and never cached. A MAIN RED record with no check clears when main
   moves, since nothing can probe it. GREEN there names the member of a train of one, or sends a longer train to halves. A half that is red only
   on other checks is not a reproduction (PB6643, closed).
5. Halves that all pass are a flake. A later train that fails only flaked checks is not searched until an open kb/Work
   defect names them.

A HUNG gate starts at step 4, since a hang is a sample.

**The probe.** `scripts/probe.py` checks out the base in a reused per-account worktree and merges the tips. It builds with
the gate's build and runs exactly the named checks through the gate's host and retry channel, in a `landing` slot. It
answers PASS, FAIL, UNOBSERVED or NOT RUN for each check. The lane starts it detached and reads its answer file.
`train_lane.gate_checks` now writes the red gate's checks: each failed case in the run's trx files and each red audit.

**The lane.** The lane gains:
- the PROBING phase;
- the `probe-launched`, `probe`, `control` and `flake` events;
- `main-red.json`, which plans no train until a probe at a newer `origin/main` passes. `lane_health` prints it as ⛔;
- the remainder train, which the parent's `finished` names and `ensure_remainder` plans at once, or after a crash;
- a named member that is no longer READY is not marked;
- train ids that never reuse a journal.

`lane_measure` counts the attribution gates (`-b` and `-c`), the probes, and the members named with no control.

**Replay.** Three new incidents come from recorded trains:
- 20261129T031339Z. A main pin red was blamed on a member. It is now MAIN RED in one probe.
- 20261212T074209Z. A census pin was red on main. It is now MAIN RED in one probe, with no subset gate.
- 20261129T044350Z. A member was found by three subset gates. Nine probes now name it, and its seven peers ride the
  remainder.

The sweep covers every new phase and effect: 1326 runs, 0 failures.

**Acceptance.** Before: `lane_measure.py --account mythos --until 20261212T190413Z` printed 65 subset gates, 25.4 h, and
64 named with no control. After: `lane_replay.py recorded` over the 73 measured red trains printed 44 attribution gates,
42.8 h, 178 probes, 0 named with no control, and 20 MAIN RED. By mechanism:
- main reds (C): 21 gates before, 0 after;
- members' own reds (A): 26 before, 0 after;
- non-observations (D): 18 before, 44 after. Each pays the base control until PB7074 makes them UNJUDGED. PB6773 stays
  open on that root.

**Self-review.** One mechanism finds the red: `train.locate`. `bisect_next` is now only step 4's halves. Each step calls
exactly its row of PHASE_EFFECTS, which the drift case holds. No effect is called on a hot path. One fact had two
writers: the train id, which two plans in one second could reuse. `new_train_id` fixes it.

**Tests.** The self-tests for train_lane, lane_replay, lane_measure and lane_health are GREEN.

**Finish (wave 20262486 B).** The branch was dropped from a train for a merge conflict with main. Merging `origin/main`
(stream A, PB7066 and its review fixes) conflicted in `lane_health.py` (the docstring and `WAITS`: both sides kept,
PROBING beside the planner's `LANE_FAULTS`), `lane_replay.py` (the World's docstring, its `_select`, which now honours
main's `waits` at `self.head()`, and `world()`'s arguments) and `train_lane.py` (the plan row's effects: main's
`carried` beside `main_head`, `probe`, `probe_answer`; both `new_train_id` and main's `still_waiting` kept). The replay
of the 73 recorded red trains reads the merged journal as before: `65 (25.4 h) before, 44 (42.8 h) after; 178 probes;
0 named with no control probe; 20 MAIN RED`.

Then step 0 of the search (kb/Work PB7077 addendum `2026-12-12-step0-paths.md`): two generator refusals on 12-13 cost 5
bisection gates although the first train's gate itemized both paths. The gate read journals the verdict's itemized
lines as `findings`, and `train.locate` names each member a finding names a changed path of, with no probe and no gate.
`train.path_offenders` now matches a CI log's absolute spelling and a tool's spelling relative to the path's top-level
directory. Two incidents replay tonight's trains: 0 probes, 0 attribution gates, both members marked; with step 0
disabled the first takes 5 probes.

