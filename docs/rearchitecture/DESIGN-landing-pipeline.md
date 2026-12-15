# DESIGN — The landing pipeline: from READY to main

Scope: everything between an implementer's READY report and the merge of its commits to `main`: the gate's verdict, the
train lane, the review and landing lanes, the agents those lanes dispatch, the worktrees they share, and the lines that
tell a session whether the lanes are healthy. The lanes as they run are described in `DESIGN-orchestrator-loop.md`
sections 4.9, 4.9.2 and 17, and the gate in `DESIGN-test-build-ci.md` section 3.14. This document is the design those
sections move to, one workstream at a time: a workstream that lands moves its row of section 0 to BUILT and rewrites the
section of the other document it replaces in the same change. It is its own document because it spans both of those and
neither can own it; the decision and the measurement behind it are kb/Work PB7073, which also names the note of each
workstream (W1 to W11, section 12).

## 0. What is built

| Part | Section | Workstream | State |
|---|---|---|---|
| The lane journal, the lane-health line and the measurement | 10 | W1 | BUILT (`gate-read` checks, `hand.jsonl`, `lane_measure.py`, `lane_health.py`, the probe's `lanes  :`; the flow figures are asked of `flow_numbers.py`; the stamps, the drift stage's wall time and the leases are lines of `lane_health.py`) |
| An unjudged case or host is observed once more; UNJUDGED TWICE is RED; a case seen only the second time waits for its defect | 3.1 | W2 | BUILT (`Gate._verdict` and `Gate._twice`, the carry of `gate_reuse`, the lane's hold `train_lane.regate`, the held release `train_lane.hold_release`, `work.unobserved_since_fix`) |
| Locate by probe only, with a base control; MAIN RED stops the line; a flake is filed; a combination's red splits the train | 4 | W3 | BUILT (`probe.py`, `train.locate`, the re-observation at the train's head `train.HEAD`, `train_lane.file_flake`, `train_lane.split_next`, `main-red.json` and `train_lane.main_red_stands`; MAIN RED starts a finisher job for `main` in a worktree born leased, and its branch rides a train alone: `jobs.main_red`, `review_lane.main_start`, `jobs.main_subjects`, `jobs.main_report`) |
| Build-spawning tests run in their own keyed target, alone | 3.2 | W4 | BUILT |
| The drift stage before the population; READY is a stamp | 5.1, 5.2 | W5 | BUILT (the drift stage runs before the population and ends the gate on a red; `ready.py stamp`, `Report.stamped`, `Report.ready`; the train lane stamps every unstamped READY report: `train_lane.read_stamps`, `ensure_stamps`, `stamp_next`, `stamps_owed`; a red no path of the branch explains is run again, alone, at the branch's merge base and decided there: `ready.decide`, `probe.observe`, the answers kept per base and check) |
| The observer owns the process tree; the gate hands the tracked-file list | 3.3 | W6 | BUILT (the list: `scripts/gate_host.py` `host_env` hands it and `tests/_shared/TrackedTree.cs` reads it; the tree: `tests/_shared/ProcessObserver.cs` owns and ends the whole process tree of what it observes) |
| The train lane's state machine, typed errors and the replay harness | 7, 11 | W7 | BUILT (`train_state.py`, `train_lane.py`, `train.select`, `lane_replay.py`; DESIGN-orchestrator-loop.md 17.6) |
| Settlers after every clean merge; no scalar summary in a pin | 5.3, 5.4 | W8 | BUILT (`settle.py` and its table, run after every clean merge by `train.build` and `enqueue.py land`; `pin_growth.py`; the citation baseline is one file per source and the semgrep baseline a list of identities, each with its settler; the 1985 suite's baseline, measurement, status reads and points are one file per test, and `carry_retired_registers.py` carries a branch that still edits a single file; `RegistryShapeDriftTests`) |
| Jobs: the lane supervises, resumes and closes every agent; the lane writes the report's head | 8 | W9 | BUILT (`jobs.py`: `claim`, `launch`, `run_job`, `recover`, `end_agent`, `close_tip`, `subjects`; the review lane's reviewer and its conflict, refusal, findings and bounce finishers are jobs, `review_lane.tick` and `jobs.start_registered`; an operator's hold stops a job, `jobs.operator_hold`; `landing_states.py`, `reports.write_lane_head`, the tick's step 5, `next_unit.pending_keys`, `prune_worktrees --owner`), less the finisher job for `main` (W3) |
| The worktree lease | 9.1 | W10 | BUILT (`worktree_lease.py`: `take`, `own`, `mint`, `beat`; its takers: `gate.py`, `enqueue.py land`, `probe.py run`, the train lane, the lane's stamp and the job runner, `jobs.launch` and `jobs.run_job`; the dispatch guard `scripts/hooks/dispatch_guard.py`; the commit hooks under `.githooks/`) |
| The driver observes while the loop is stopped; a bounce is journaled | 9.2 | W11 | BUILT (`landing_driver.plan_lane`, `land_lane.py tick --observe`, the train lane's observing tick `train_lane.observe`, `journal_bounces`, `lane_health.open_bounces`, the session-start hook's `ensure`) |
| The lone branch's wait: a lone READY branch waits only while a branch of its account could join its train | 6.1 | | BUILT (`train.possible_partners`, `train.train_due`, the lane's `survey` and `shares` effects) |
| Every state of a branch has an owner step: TURNED BACK, HELD, SHELVED; DECISION is a subject a lane parked | 7.4, 7.5 | | BUILT (`landing_states.STATES`, `landing_states.held`, `jobs.turn_back`, `review_lane.start_turn_back`, `land_lane.step_held`, `train.park_released`, `train.shelved_branches`, `land_lane.close_shelved_trains`) |
| The tick lock's wait, and the hand verbs as its takers | 9.3 | | BUILT (`land_lane.take_tick_lock`; `train_lane.hand_step` takes it and obeys the stops a tick obeys, `land_lane.stop_reason`; `review_lane.py collect` re-reads each hold under the hold's lock) |
| One driver serves every account lane and needs no session | 9.4 | | BUILT (`landing_driver.py`, `install-driver-task.ps1`, `adopt_main.py`); the owner registers the host's task once, by the one command the health line prints |
| The owner's quota grant: a recorded, expiring grant is the one statement of borrowed days | 9.5 | | BUILT (`budget.grant_in_force`, `budget.record_grant`, `landing_driver.py grant`, `plan_lane`'s grant words, `lane_health.lane_grants`) |
| A hand integration carries what its tip contains, in every state, until it lands or is abandoned | 6.2 | | BUILT (`landing_states.INTEGRATION_PREFIX`, `integration`, `integration_carried`; `prune_worktrees.contained`; `train_lane.offered`; `plan_wave.plan_held`) |
| A carried row is its carrier's: no lane step makes a subject of it | 7.4, 8.3 | | BUILT (`landing_states.carried`, the one reader of carriage; `jobs.subjects`, `jobs.real_step`, `review_lane.tick`, `train.possible_partners`; a LANDED row's DONE is closed as landed, `jobs.Subject.landed`) |
| Every file more than one process appends to opens through one opener | 10 | | BUILT (`detached.open_shared_text`, `detached.open_shared_log`; the sweep `test_no_plain_append.py`) |
| A job's record holds its facts; the measurement prints the phases of a job's wall time, and the health line a finisher past its phase | 10.1 | | BUILT (`Job.facts`, `jobs.worktree_acts`, `lane_measure.phases`, `phase_table`, `window_jobs`, `lane_health.finisher_line`) |
| A job the lanes read no more is retired past the measurement's window, with one door back | 8.4 | | BUILT (`jobs.retire_step`, `retirable`, `red_subjects`, `retire`, `revive`, `known`, `load_retired`; `jobs.py list --retired`) |
| A job that waits is told as waiting, with what it waits for | 8.2 | | BUILT (`jobs.narration`, `review_lane.at_work`) |
| A read of a worktree takes no index lock: every git command goes through the one door | 9.6 | | BUILT (`scripts/pipeline/git.py`, DESIGN-pipeline.md 5.7; `test_lock_rule.py`, `test_door.py`; the replay in `prune_worktrees.py --self-test`) |

### 0.1 What is left

Every part of this design is built. What is left is decided from a measurement the lanes now make, in the order of the
hours a branch spends between READY and `main` (decision kb/Work PB7114, which names the measurement), not of
gate-hours: more of that time passes with no lane process running on the branch than with one.

| Item | What it waits for | Where |
|---|---|---|
| The conflict finisher's hour, the largest block of agent time on a landing: its redesign | a window of jobs whose records carry facts, read by phase (`lane_measure.py`, section 10.1); the redesign is decided from those figures, never before them | sections 8 and 10.1 |

## 1. The measured basis

The measurement (kb/Work PB7073; its scripts become `scripts/orchestrator/lane_measure.py`, section 10) read one account's
train lane over two weeks: 205 trains built, 73 finished red; 276 gates, 122 of them not green, 54.6 of 111.6 gate-hours
spent on gates that landed nothing. By mechanism, with the root cause this design assigns and the remedy:

| Mechanism | Cost | Root cause | Remedy | Section |
|---|---|---|---|---|
| D. A test host could not observe a child process, or the host ran out (39 gates, 34.3 h; 31 of them ended RED, 26.7 h) | 63 % of the waste | The gate's verdict asks WHY a case was not observed (a host-resource signature) before it calls the case unjudged; with no signature it calls a missing observation a test red, and the lane then bisects a red no member made | The verdict reads the KIND of evidence: a non-observation is never a red. It is re-observed once, alone; a second one is a red with a named case | 3.1 |
| D1. `AnalyzerBuildsOnceDriftTests` (14 gates, 14.0 h) | | A Release build of the runtime, with its nested publishes, started inside the loaded test phase of every gate, to prove a property only the build files can change | Build-spawning tests are a keyed target of their own that runs alone and only when its inputs changed | 3.2 |
| D2. Child produced no output, file in use, `git ls-files` hang (15 gates, 10.2 h) | | The observer watches and kills one process of a tree; a grandchild holds files and the pipe. One `git ls-files` per test process decides 51 files of tests | The observer owns the tree (a job object); the gate lists the tracked files once and hands the list to every host | 3.3 |
| C. The same pin or census red in unrelated trains (30 gates, 10.4 h) | | Three causes share the symptom: a member changed code without its hand-judged pin (the class was not in the preflight, and READY is a word, not a check); a pin holds a count or a hash that two correct branches merge into a wrong value; `main` itself is red and every train inherits it with no control that says so | The drift layer runs as a stage before the population; READY is a stamp a script writes; derived counts are settled after every clean merge and no pin holds a scalar summary; every red is located against a base control, and MAIN RED stops the line | 4, 5 |
| A. A member red alone (47 gates, 9.7 h; with C, 23 gates and 11.3 h went red on a drift class the preflight did not hold) | | As C's first cause. The 18 fail-fast audit reds stopped when READY and the train's pre-check took the gate's own audit list (none since) | As C; the audits ride the READY stamp | 5 |
| Bisection (65 subset gates, 25.4 h) | | A red was attributed by gating halves of the train through the whole population: 20 to 110 minutes to answer a question about a handful of cases, with no control at the base, so a red of `main` or of the host names a member | Locate by probe: the failing cases alone, on the base first, then on each member | 4 |
| E. The lane itself (0.3 gate-hours; a 9 h 16 min wedge; most hand interventions) | | The lane's state is several files written by separate effects that are not idempotent, the library raises `SystemExit`, and the tick catches `Exception`; agents write facts (a report's head) the lane then depends on, and nothing supervises an agent or a worktree | One journal per subject is the state; every effect is an `ensure`; the lane supervises, resumes and closes its agents and writes the report's head itself; one lease per worktree | 7, 8, 9 |

The tooling review adopted as kb/Work PB6982 read neither the landing, the review nor the enqueue script; they are this
design's scope. Its hold deletions stand (section 7.2 answers them at the train, by the merge itself), and its `decide`
unit loses the choice between two finished branches (section 7.5).

Two questions the measurement answers directly:

- **A member is not gated alone before it joins a train.** After D leaves the reds (it names no member) and the drift
  layer moves to the preflight, the trains that go red on a behavior test are 9 of 205. A whole gate per member would add
  about 60 gate-hours to save the bisection's 25; the probe (section 4) answers the same question in minutes.
- **The train shape stands** (section 6). 132 of 205 trains carried one member, so the lane is bound by waste, not by the
  cap of two gates: the red rate of a train of one, 28 %, is the number to move.

## 2. The rules

1. **A verdict needs an observation.** A case that was not observed (the harness says so, the host died, the case never
   ran) is UNJUDGED: never passed and never red. Nothing asks why before saying so.
2. **The unit of re-observation is the case.** What was not judged is observed again exactly once, by a gate that runs
   only what the last one did not pass. Twice unjudged is a red that names the case or the host. An assertion that
   failed is never observed again to turn it green, and a case judged only the second time holds its train until a
   kb/Work defect names it.
3. **A red names a member only against a control.** The failing cases are run on the train's base first. A case that
   fails there is `main`'s and stops the line; a member is named only when the case passes at the base, or the base
   does not have it, and fails with the member, both observed the same way (a probe against a probe, or a whole gate
   against a whole gate).
4. **The journal is the state.** Each subject (a train, a branch) has one append-only journal with one writer. A state
   is the fold of its journal; no second file is written beside it.
5. **Every effect is an `ensure`.** It reads the world first and does nothing when its result already exists, so it runs
   any number of times. A lane function raises a typed error; `SystemExit` exists only in a command's `main`.
6. **Every state has an owner.** Each non-terminal state names the one lane step that leaves it, the fact that ends it,
   a deadline, and what the lane does when the deadline passes. A state nothing acts on cannot be declared.
7. **The lane writes what the lane reads.** A report's head, its commits since the last head and its gate line are
   derived from git and the gate's record by the lane. An agent writes prose and a result file, never a field a lane
   decides by.
8. **One lease per worktree**, taken by everything that writes there and read by everything that would.
9. **The lanes measure themselves.** Every gate read back, fault, park, stall and hand command is a journal event, and
   the session probe prints them with thresholds.

## 3. The gate: observation and verdict

### 3.1 A non-observation is UNJUDGED (W2)

The harness already draws the line: `ProcessObserver` throws `HarnessNonObservationException` ("NOT a value mismatch and
NOT a compiler verdict") after its own two attempts. The gate reads it as a failed case and asks `host_resources.judge`
whether a host-resource signature explains it; the `starved-child` row answers only when both attempts saw the host 90 %
busy. The measured non-observations at 52 to 64 % busy had no row, so they were test reds, and the lane attributed them.
The question "why was it not observed" has no reliable answer on this host, and the verdict does not need one.

**The rule.** The gate classifies each failed case of a host's trx, and each host, by its evidence (`Gate._verdict`:
`host_resources.judge` reads the signatures, the watchdog names a hang, `gate_legs.host_died` a death). The rows are
asked in order, so a signature takes a case first: a non-observation on a host 90 % busy in both attempts is UNJUDGED
(host), one with the processors to spare UNOBSERVED. One function applies the first two rows and FAILED to a host's
failed cases (`gate_verdict.classed`), over the run's one judgement of its red hosts (`gate_legs.host_judgement`), for
every stage that reads them: the population's verdict (`Gate._unobserved`), the preflight's (`gate_legs.read_preflight`,
in the gate and in `scripts/preflight.py`). No stage has a classifier of its own:

| Evidence | Class | Verdict when it is the only kind |
|---|---|---|
| The error type is `HarnessNonObservationException` | UNOBSERVED | `NOT RUN [unobserved]` |
| A primary host-resource signature (`host_resources.SIGNATURES`), or a secondary one beside it | UNJUDGED (host) | `NOT RUN [host-exhausted]` |
| A case the listing holds that no trx reports, in a host the watchdog killed or that died | UNJUDGED (not run) | `HUNG`, or `NOT RUN [host-died]` |
| Anything else | FAILED | `RED` |

A host DIED when it is red, the watchdog did not kill it, and its log carries vstest's `The active test run was aborted`
(`gate_legs.HOST_DIED`, vstest's words when a test host process crashes, its trx short of the listing); the third
row is its class when its failed cases are none or all UNOBSERVED. A preflight host that hangs or dies ends the gate at
the preflight (`Gate._lost`), as a preflight red ends it RED, and so does a preflight whose failed cases are all
UNJUDGED (host) or UNOBSERVED: `NOT RUN [host-exhausted]` or `NOT RUN [unobserved]` (exit 2), naming the cases, the
stage and that the whole population did not run. Its record holds them as the population's would (`unjudged` by host
file stem, `preflight-<assembly>`; `unobserved` by assembly) with its tree and keys at the end, so the next gate of the
tree carries the preflight's passes and runs the rest: the unjudged cases and the population. `Gate._lost` reads the red
hosts as `Gate._verdict` does (`Gate._judged_reds`), so a red beside the loss (an exclusive stage's test red, a case
lost twice, an audit's or the corpus's reason) ends it RED with the loss named apart. `scripts/preflight.py` prints the
gate's verdict and words (`gate_verdict.unjudged_named`, `unobserved_named`), exit 2: no verdict, run it again. A gate
with one FAILED case is RED and names the unjudged cases and lost hosts apart, as it does for host exhaustion. The
record keeps one map per class: `unobserved` (by assembly, the cases), `unjudged` (the host's, also written to
`<run>/unjudged.txt`), `hung` (the watchdog's records) and `died` (by host file stem, the log's line). Nothing is run
again inside the gate.

**The second observation.** The train lane answers every `NOT RUN [unobserved|host-exhausted|host-died]` and `HUNG` the
same way: it gates the same tree again, in the same worktree. What that gate runs is the pass carry's rule
(`gate_reuse.PassCarry.carry`): an assembly whose red its trx explains runs only the cases it did not pass, so
UNOBSERVED cases run without their population; an assembly whose host died or was killed runs whole again, beside
nothing else, because the other assemblies' passes are carried. `gate_reuse` hands the second gate what the first could
not judge at every key both share, whether or not the first passed anything there (a hung host writes no trx, and a
preflight that hung ran no population): `Carry.unobserved`, `Carry.hung` and `Carry.died`, the record's
`unobserved_before`, `hung_before` and `died_before`. After a settle (section 5.3) the loss history is the settle
commit's: the gate reads the three again from the carry at the settle commit's keys (`Gate._losses_carried`), so a
loss counts only at the key it was observed at. The verdict rule gains one arm, **`RED — UNJUDGED TWICE`**
(`Gate._twice`, wherever a gate ends for a lost host: the exclusive stage, the preflight, the verdict): a case UNOBSERVED
in the carried run and UNOBSERVED again; a host HUNG again in a name the first hang named (`gate_reuse.hang_names`: the
tests its stacks name, or the host itself, `<assembly> host hung`, when they name none, as a hang of an awaited test
does); a host that died again. Each counts only in a run whose host shows no resource signature: the run that would
red, so a loss in a host-exhausted run is still handed forward and counts when the next run is clean. That red is a
verdict about the tree (it cannot finish, alone, twice) and is located like any other (section 4): it has no failed
case a probe can ask, so a train of one names its member and a longer train is split, each member landing through its
own validated head; no whole-population gate is spent on it.

**A second run that is itself host-exhausted** counts for nothing. The lane holds the train (`train_lane.regate`: after
GATE_TRIES gates with no verdict, its `held` event, HOLD_MIN) and then gates the same train again in the same worktree;
the train is not shelved or parked and its members are not planned into another train meanwhile, so an exhausted host
costs one hold, never a run of whole gates back to back. A HUNG gate is no verdict either: the lane answers it the same
way, and never attributes a first hang.

**A case observed only the second time holds the release until its defect exists.** A GREEN gate names in its record's
`observed_again` each case and host its carried runs could not judge (a case by its name, a hang by the tests it named,
a host by `gate_verdict.host_case`: `<assembly> host died`, `<assembly> host hung`); a defect names them in `flaky_cases`
the same way. A train whose GREEN is composed from a second observation journals `unobserved` for each such case (the
case, both runs, the members, the host reading: `train_lane.journal_unobserved`, from the gate-reads, each carrying its
run and `host_reading`), and `ensure_released` releases it only when an open kb/Work defect names the case in its
`flaky_cases` frontmatter, in the lane's register or the gated worktree's (`hold_release`, `unfiled_flakes`); until then
the train waits in GREEN (a phase that may wait), `lane_health` prints ⛔ with the case and its evidence
(`train_state.unobserved_line`) while the held notice stands (`train_lane.held_key`), and the account's lane is told
once (one `notified` per held read: the mailbox is sent one notice, not one per tick). One
note per case covers every later train while it is open, and `work.py check` refuses closing it while the journal shows
the case unobserved since its fix landed (`work.unobserved_since_fix`). **The journal of unobserved cases** is the
train journals' `unobserved` events, every account's (`train_state.unobserved_events`); no second file copies them.
**Since its fix landed** is a fact of the tree, never of the clock: an event counts against a closed note when its
train's base carries the commit that closed the note (`work.close_commit`: the newest commit of HEAD's history that
changed the note's `status:` line; the register closes a note in the change that lands its fix, CLAUDE.md rule 8). A
train that carried the fix as a member before it landed is not since, so a flake recurring elsewhere never stops its
own fix; a note reopened and closed again counts only the trains on bases that carry the later close; a close not
committed is carried by no train. The check reads the coordination directory, so it runs for the repository's own
register only, and a clone with no train journals (CI) has nothing to read. It reads the journals through
`train_state`, the format's module, never through lane code: a compiler test imports `work.py`, so what `work.py`
imports is a code read (`scripts/lane_classification.py`); a base this repository does not hold, or
a journal that does not read, is named, never read as clean. The remedy is the note's: reopen it with the evidence.
The flake stays a defect fixed at its root
(CLAUDE.md): what the second observation changes is that an unmeasured case names no member and spends no
attribution, never that it is forgotten. No failed assertion is observed again anywhere.

**What this cannot hide.** A member that makes a child hang, a host hang or a host die fails both observations and is
red, then located. A member that only slows a child passes the second observation; no assertion measured its speed
before either (the suite refuses wall-clock assertions), the train waits for the case's defect, and the journal's
events carry the members, so a case unobserved only in trains that carry one member names it in that defect.

`host_resources.judge` keeps its table: it still names the resource in the verdict and still classes a merge-group red
for the landing lane. Whether a non-observation is a red is not its question.

### 3.2 Build-spawning tests are a target of their own (W4)

`AnalyzerBuildsOnceDriftTests` copies the runtime and analyzer projects to a scratch directory and runs `dotnet build
-c Release` twice there, inside the RepoDrift host, while three other hosts run the population on every processor. Its
build used 10 seconds of processor time in six minutes and outlived its kill: it waits on something this host does under
load, and twelve recorded attempts have not named what. The test is sound in what it asserts and unsound in where it
runs: the property (the analyzer compiles once in a build and not at all in a second) can only change when a project,
props or targets file changes, and the test pays a nested Release build in the most loaded minutes of every gate.

- A new test target `build-graph` in `scripts/build_targets.json` (assembly `WiseOwl.Cobol.Tests.BuildGraph`) holds every
  test that starts a build (`dotnet build|publish|msbuild|pack`). Its `inputs` are the build files (`*.csproj`,
  `*.props`, `*.targets`, `global.json`, the analyzer's sources), so the gate's own rule applies: a target up to date at
  its key does not run. A change that touches no build file never runs it.
- The gate runs the target in an **exclusive stage**: after the solution build and before the preflight, with no other
  host of this gate started and no other gate running. `build_targets.json` declares the stage (`"stage":
  "exclusive"`); `gate_legs` runs exclusive targets one at a time, and for the stage the gate takes every slot of
  `capacity` (`GateSlots.widen`: it gives its own slot back and waits in the FIFO until no slot is held, so two gates that
  both widen never each hold one slot and wait for the other's; then it holds every slot and gives the extras back with
  `Slot.narrow`). The wait is paid only by a change that touches a build file.
- The new assembly is added where every test assembly is named: the solution, `build_targets.json`, the weights file and
  the CI workflow's shards.
- The drift test `NoBuildInThePopulationDriftTests` scans every other test project for a child process whose file name
  or first argument starts a build, and fails on one: the next such test is refused where it is written.
- The wait itself is a defect of its own, still to be named. In the exclusive stage a wait is a clean observation (one process tree,
  section 3.3, and a quiet gate), which is the evidence its twelve addenda lacked.

### 3.3 The observer owns the tree; the tracked-file list is handed down (W6)

A child is rarely one process: `cmd.exe /c probe.cmd` runs `cobol`, a node dry run runs python and git, a build runs its
compilers. An observer that measures, kills and waits for the first process reads the shell's "0.0 s of processor time"
while its child does the work, kills the shell and leaves the child running, hands its caller a `stdout.bin` the `cobol`
grandchild still holds (an `IOException`, a test red), and retries over a directory a killed build's analyzer dll still
holds. The unit of observation is the child's tree.

- **One launcher.** `tests/_shared/ChildTree.cs` starts every child a test runs, through the two instruments
  (`ProcessObserver` for a child that runs to its end, `LiveProcess` for one a test talks to). The one child .NET's start
  cannot give, a Windows pseudoconsole's (`PROC_THREAD_ATTRIBUTE_PSEUDOCONSOLE`), `WindowsPseudoConsole` starts with
  `CreateProcessW`, suspended, and `ChildTree.Adopt` makes it a tree before it runs: put in a job of its own, then
  resumed. Its run returns once the whole tree has ended, so a process its script left running (`start /b`) has finished
  writing before the console-device tests read their capture (through `HeldFile`), and a run out of time reads the
  tree's time, processes and managed stacks, kills it, and raises the non-observation naming them, as the observer does.
  The RepoDrift sweep `ProcessObservationDriftTests.NoTestSource_StartsAChildOutsideTheLauncher` reads every committed
  C# source under `tests/` for a start by the runtime (`Process`'s and `SafeProcessHandle`'s starts, the start-arguments
  types, a `Process` made to be started: `new Process` or `new System.Diagnostics.Process`, or a `StartInfo =` as a
  target-typed `new()` takes it) or by the operating system's own call, called or bound (`CreateProcess*`,
  `posix_spawn`, `fork`, `exec*`), and for `ChildTree.Start` or `ChildTree.Adopt`, and allows each only where it names
  its reason: the launcher; `WindowsPseudoConsole`; the planted program of `HungChildStacksTests`, whose own starts run
  inside its tree; the store's fork churn in `CommitRollbackRuntimeTests`, which must inherit every handle;
  `CompileWorkerDriftTests`, whose cases quote starts as text; and, for a tree, the two instruments, the pseudoconsole
  runner and the launcher's witnesses.
- **Windows: a job of the tree's own, from birth.** The child is started by .NET with
  `ProcessStartInfo.InheritedHandles = []` and `StartSuspended`, assigned to a job made with
  `JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE` and no breakaway, whose one handle is the host's, and then resumed. It runs no
  instruction outside the job, so a child that makes a job of its own at its start (node's libuv) is in the tree with
  everything it starts: its job nests under the tree's, and nothing breaks away past the tree's. A job assigned after the
  child runs loses that race with `ERROR_ACCESS_DENIED` (the five reds of
  `ArchReviewFleetDriftTests.TheWorkflow_DryRunDrivesEveryArm`; 25 refusals in 40 starts with the assignment held back
  up to 100 ms). The host's death closes the job's last handle and the tree dies with it, so every child a test starts
  dies with its host; a process the product itself starts inside a test host (`ServerActivation`'s servers) is its run
  unit's to end, and whatever outlives a host is ended by the gate's own job (`scripts/process_job.py`). A birth that
  fails is undone (`ChildTree.Abandon`, in the order `ChildTree.Undo` keeps apart from any process so that a kill that
  fails can be read): the root is killed, since one the job refused would wait suspended for ever, and
  released, the job is released, and the caller reads the birth's own error; a kill that fails too is recorded in the
  observation log, never raised in its place. .NET's suspended start keeps the root's first thread in its
  `SafeProcessHandle`, resumes it there (`Resume`), and closes it when that handle is released (with the `Process`); the
  pseudoconsole's `CreateProcessW` thread handle is `WindowsPseudoConsole`'s, closed when its run ends.
- **Why .NET's start and not a `CreateProcessW` of the harness's with `PROC_THREAD_ATTRIBUTE_JOB_LIST`** (decision).
  The explicit handle list (`InheritedHandles`: the three standard handles and nothing else) is started under the shared
  side of .NET's process-start lock, and a start that inherits every inheritable handle (`ServerActivation`, run in a test
  host) takes its exclusive side, so no concurrent start inherits the child's pipe ends and no process outside the tree
  holds a pipe the observer reads to its end. A `CreateProcessW` of the harness's runs outside that lock, and the one
  public way into it (`WindowsProcessStartArguments.Start`) hands its arguments as pointers, unsafe code no test project
  builds. Started suspended, assigned, resumed is the same birth in the job, and the shape `scripts/process_job.py` uses.
- **Linux: what `/proc` reads, by the scripts' membership.** `StartDetached` makes the child call `setsid` between its
  fork and its exec, the one way .NET starts a child in a group of its own, so it leads a session and a group, and its
  environment carries the tree's mark (`JobMark`, the variable `WISEOWL_PROCESS_JOBS`): the ids of the jobs the host is
  in, with the tree's own id added, as `scripts/process_job.py`'s process job writes it. A process is a member when it is
  in the child's group while that group stands, or its `/proc/<id>/environ` names one of the tree's jobs (its own, and
  every job a member started: an id, `<pid>.<start>.<n>`, names the process that started the job), or its parent is a
  member. So a member that starts a session of its own (a process job's root, a daemon) stays in the tree at any depth,
  and a process job inside a test's tree and a test's tree inside a process job are each in the other's. The variable
  and the id's format are one contract across the two languages, one function on each side for each part, which
  RepoDrift's `ProcessObservationDriftTests.TheTreesMark_IsTheProcessJobsMark` holds equal. The members are read from
  `/proc/<id>/stat` and `/proc/<id>/environ`; a zombie holds nothing and runs no more. THE RESIDUE, a stated limit: a
  process outside the group whose environment names no job of the tree (replaced at an exec, as `env -i` and `sudo` do,
  or not the host's to read) and whose parent is no member (it exited) is outside the tree. Two consequences, by
  decision. A dead host does not take the tree with it: `PR_SET_PDEATHSIG` fires when the forking thread ends, which
  would kill a healthy child when a pool thread retires, and the Linux runs are CI's merge group and WSL legs, whose
  runner ends every process it started. And a .NET named synchronization object a test shares with its child is named
  `Global\…`, because .NET scopes any other name to the session on Linux (`HungChildStacksTests.LockName`).
- **Measured, killed and waited for whole.** The tree's processor time is the job's accounting (every process that ran
  in it, ended or not) on Windows and the members' `utime + stime + cutime + cstime` on Linux, a zombie's included (a
  member reaped by a process outside the tree takes its time with it). The kill is `TerminateJobObject`, or on Linux a
  freeze and then a kill: every running member is stopped (`SIGSTOP`) and the tree read again until no running member is
  left unstopped, so no child a member starts as the kill runs is lost with its parent, and then each is killed
  (`SIGKILL`). Every Linux signal goes through a pidfd opened before the process is read again (glibc's `pidfd_open` and
  `pidfd_send_signal`: .NET signals a process by its id), so it reaches the process the read found or none, never one
  given its id after the read. The tree has ended when no process of it runs: on Windows the wait holds a `SYNCHRONIZE`
  handle to every process the job lists, opened before a kill, and the tree has ended when the list holds no process it
  has not seen signaled, because Windows drops a process from the list before it closes that process's handles
  (`scripts/process_job.py` measured it, 18 kills of 50); on Linux when a read of `/proc` finds no member running, which
  takes a read at every end, since an empty group says nothing of a member in a session of its own. A group the read
  finds empty (`kill(-group, 0)` answers `ESRCH`), or whose id a process other than the root holds, is never read or
  signaled again, because its id may then lead another process's group.
  A listed process the Windows wait cannot open has ended only when `OpenProcess` answers `ERROR_INVALID_PARAMETER` (no
  process has the id); any other refusal (access denied, a resource the host has run out of) leaves a live process
  unopened, and the wait looks again until its deadline and names it (`ChildTree.OpenRefusalIsAnEnd`). What the Windows
  wait does not see, by decision: a process it never listed, born after its last listing and gone from the list before
  the next (one the kill ends as it is created, a short-lived grandchild that exits while its parent is waited on), can
  still be closing its handles when the wait returns. Only a completion port on the job (`JOB_OBJECT_MSG_NEW_PROCESS`)
  names every process born in it, and its messages are documented as not guaranteed to arrive, so it would not close
  the gap; the measured reds were long-lived holders, each listed and held, and a file such a process still holds makes
  the read after it (`HeldFile`) or the retry's directory reset a non-observation, never a red.
  The observer waits for the root and then for the tree within the budget. A tree
  still alive at the budget is killed and the attempt is `TimedOut`, its detail "its tree had used X s of processor time;
  N live process(es): process <id> (<name>), …" and the line naming the file of the managed stacks of every process of
  the tree, read before the kill (`HungChildStacks.Capture`, handed `ChildTree.Live`): an orphaned grandchild's among
  them, which a walk of parent ids from the root misses. On Linux, Yama's ptrace scope 1 (Ubuntu's default: CI's and
  WSL's) lets the host read only its own descendants, so an orphan the kernel has given to another parent is named in the
  file with the reason it was not read. A process of the tree still alive `KillWaitMs` after the kill makes it
  `SurvivedKill`, which names every survivor and carries it held (`SurvivingTree` of `HeldProcess`: on Windows the handle
  the wait opened before the kill, moved out of the tree's hold; on Linux its id and its start time), so the retry waits
  on what it holds after the tree is released, never on an id another process may have taken, and releases it after.
  The survivors are the processes not seen to end when the wait ran out, each held handle read at that moment, so a
  process that ended while another was waited on is not among them; a listed process the host could not open is named
  as one whose end cannot be seen. The retry's directory reset therefore runs after the tree has ended, with no killed
  process holding a file of it.
- **The output is read to its end, bounded.** Once the tree has ended no process of it can write the child's pipes, so
  their end comes as soon as the pumps run, and the observer reads them `DrainWaitMs` (5 s) more. A process outside the
  tree that still holds one (on Linux THE RESIDUE above: a descendant in a session of its own whose environment has lost
  the tree's mark and whose parent has exited, keeping the stdout it inherited) makes the attempt `OutputHeld`, a
  non-observation whose detail names the processes whose `/proc/<id>/fd` link to the pipe, and its output is not
  returned. `LiveProcess`'s
  kill reads its stderr the same way and raises the same non-observation. Its dispose kills as its kill does and records
  what did not end in the observation log instead of raising it: a dispose runs while the test's own failure may be on
  its way out, and a test disposes its live processes in a loop before its directory. `LiveProcess.WaitForExit` waits
  for the program itself, unbounded by its own design: a message server the program activates outlives it
  (DESIGN-message-control.md 5.4.5), and its kill at the dispose ends the tree.
- **A file read after the child is read after the tree.** `OemConsoleCli.Run` reads its captures through `HeldFile` once
  the observation has returned, and `WindowsConsoleDeviceTests` once the pseudoconsole's tree has ended. A read another
  process refuses then (Windows: a sharing or lock violation; Linux:
  `EWOULDBLOCK` from the advisory lock .NET takes for a `FileShare`) is a `HarnessNonObservationException` that names the
  holders (Windows: the Restart Manager's `RmGetList`; Linux: the processes whose `/proc/<id>/fd` name the file by its
  real path, every symbolic link in it resolved with `realpath`, as the kernel names it), never an `IOException`. A
  process whose descriptors the host may not read (another user's) may hold it too, so the report counts those and names
  the first ten; only a search that read every process and found no holder says the hold had ended.
- **A tree a child leaves running is the child's.** A daemon the child starts and leaves (an MSBuild node kept for reuse,
  a compiler server) keeps the tree alive to the budget, so a test that runs such a tool turns the reuse off, as
  `AnalyzerBuildsOnceDriftTests` does (`-nodeReuse:false`, `UseSharedCompilation=false`).
- **The witnesses** are Unit's `ProcessObservationDriftTests`, each naming the class of section 1's recorded reds it
  stands for and the record it replays: a grandchild that holds a file after its parent exits (file in use); a
  file still held after the tree names its holder; an orphaned grandchild dies with its tree's kill while a kill by parent
  misses it, and a shell whose child burns processor time reads the tree's (child-no-output); a child that makes a job
  of its own at its start is in the tree with what it starts, every thread of it read suspended when it is put in the
  job (`ChildTree.AtBirth`), which a child started running fails whether or not it wins the race (the five
  `ArchReviewFleetDriftTests` reds); a tree released without a kill dies, as with its host; a process in a session of its
  own is listed, keeps the tree's end waiting while it runs and dies with the tree's kill (on Linux by the mark it
  inherited; a tree of the process group alone misses it all three ways). The mechanisms the tree's wait rests on have
  theirs: a held process is seen alive while it runs and ended after the kill; a wait that runs out
  names the processes alive then and not a child that ended before it; only `ERROR_INVALID_PARAMETER` reads as an end; a
  birth that fails kills its root and raises its own error, and its undoing records a kill that fails and releases the
  root and the job; a file held through a linked directory names its holder, and a holders report that could not read
  every process never calls the hold ended; an output a process outside the tree holds is `OutputHeld` naming it, and a
  live process's kill raises while its dispose records and returns (Linux: no other platform lets a descendant leave
  the tree). Beside them, Unit's `HungChildStacksTests` captures an orphaned grandchild's stack with its root's
  (child-no-output), and Conformance's `WindowsPseudoConsoleTests` (Windows: no other platform has
  a pseudoconsole) reads a file that a process its script left running finishes writing after the script has ended (file
  in use).
- `TrackedTree` reads the file `WISEOWL_COBOL_TRACKED_FILES` names when it is set. The gate writes it once per run
  (`git ls-files -z` in the gate's own process, after the settle step of section 5.3, so it lists the head the gate
  measures, and before any host that measures it) and sets the variable in `gate_host.host_env`. Outside a gate the test
  lists the tree itself, as now. One process the 51 files of tests depended on, per host, is gone from the loaded phase.

## 4. Attribution: locate by probe (W3)

Attribution never re-runs the population (DESIGN-pipeline.md 5.2). The question "which member" is about the few cases
the train's gate named, and it has four possible answers: a member, `main`, nobody (a flake), or the combination of the
members. Probes answer each in minutes; the retired bisection gated halves of the train through the whole population
and could tell none of them apart.

**The probe** (`scripts/probe.py`; a targeted helper like `preflight.py`, not a gate shape: it writes no gate record and
nothing carries from it). `probe.run(worktree, base, merge, checks)` checks the base out in a probe worktree
(`.claude/worktrees/lane-probe-<account>`), merges the tips in order and observes exactly the named checks inside a
gate slot of the `landing` class (`probe.observe`, the one observation, which the READY stamp's base control shares:
section 5.2): test cases built by the gate's incremental build and run through the gate's own host and retry file;
the named audits through the tree's own `gate.py --audits-only --audit <NAME> ...` (`gate.named_audits`), each audit
alone, none stopped by another's red; script self-tests by path through the tree's own `self_tests.py --only`. It
answers per check PASS, FAIL, ABSENT (the tree has no such check: its gate names no such audit, which it says in
`gate_audits.ABSENT_AUDIT`'s words; no file stands at the self-test's path, or its runner discovers no self-test there;
the assembly's listing has no case of that test method), UNOBSERVED or NOT RUN (a merge that conflicts, or for a case
a build that fails). One probe worktree per account is reused, so each build is incremental over the last. The lane starts it detached and reads its answer file (`probe.launch`, an ensure on that file, and
`probe.answer`; a probe dead with no answer answers nothing). A check is spelled `<assembly>::<case>` or
`audit::<NAME>`: the train's gate read gives them (`train_lane.gate_checks`: each failed case of the run's trx files, the
preflight's included, and each red audit, at most MAX_CHECKS). The spelling is one function for every reader of a red
(`probe.check_of`): the landing lane names a merge-group run's red checks with it, `selftest::<repository path>` and
`step::<job>: <step>` beside the audits (DESIGN-test-build-ci.md section 3.17.2 step 4). The probe runs no CI step
and no self-test named by its job (`selftest::<job>`, no path): one handed to it is answered UNOBSERVED.

**The search** (`train.locate`, pure; the lane runs its probes). F is the set of failed checks of the train's RED gate
(FAILED cases, UNJUDGED TWICE cases and hosts, red audits no path explained); B the train's base; M its members in merge order.

0. **The red's paths.** The gate read journals the FINDINGS, the lines its verdict itemizes under its first (a
   generator's `REFUSED cases/<dir>/<file>.cob:4: ...`; `train_lane.gate_checks`). Each member one of them names a path
   of, against B (`train.path_offenders`: the path itself, its absolute spelling such as a CI log's
   `/home/runner/work/COBOL/COBOL/.githooks/pre-commit`, or its spelling relative to its top-level directory, as
   generate.py prints a case of `conformance-suite/`), is named at once with that line, with no probe and no gate; the
   members not named ride the remainder.
1. **Control.** Probe B with F. Each check that fails at B is `main`'s: it leaves F and enters the MAIN RED record
   (4.1). A check B does not have (ABSENT: a self-test, a case or an audit a member adds) cannot be `main`'s red: it
   stays in F for the members, as a check that passes at B does. A check PROBE_TRIES probes at B could not observe is
   twice unjudged, a red (rule 2): `main`'s, as a FAIL there is.
2. **Each member alone.** For each member, a train of one included, probe B merged with that member, with the F that is
   left. A member with a FAIL is named: the check passes at the base, or the base does not have it, and fails with the
   member, both observed the same way; the `located` event's `why` says which the base answered ("passes at the base"
   or "is absent at the base"). A member alone that does not have the check (ABSENT) does not fail it.
   When probes named somebody or MAIN RED, a check of F they did not reproduce is not searched further: it is said in
   the `located` event, and the remainder's one gate tests it again.
3. **UNJUDGED, observed once more at the train's head** (the operator's decision, DESIGN-pipeline.md 5.2). When no
   probe reproduces the red (each check of F passed at B or was ABSENT there, and with every member alone passed or was
   ABSENT), the verdict for each such check is UNJUDGED, and it is observed once more: a probe of the train's own built
   head (`train.HEAD`: the tree the gate failed, every member merged; nothing merged by the probe), with F.
4. **A flake.** A check that passes at the head (or is ABSENT there) is a FLAKE: it names nobody. The lane files a
   kb/Work defect for it (`train_lane.file_flake`, never a retry that hides it): one note per check (`flake_note`: kind
   defect, area process/pipeline, the case in `flaky_cases`, an id from `alloc.py`) on the lane's own branch
   `flake-<train>`, made at B in a worktree born leased to the lane, committed and pushed with its DEVLOG entry and a
   READY report the lane stamps and a train carries; the `flake` event names each note (`filed`). The members are not
   marked and ride the next train. A check an open defect already names is not filed again. A later train that fails
   only checks an earlier train journaled `flake` is searched again only while an open kb/Work defect names each
   (`flake_filed`: one in the register, or one the lane filed whose note is not yet on main): otherwise it is located
   as a recurring flake, naming nobody, and the lane files the defect again.
5. **The combination.** A check red again at the head (FAIL, or twice unobserved there) is red neither at B nor with
   any member alone: it belongs to the COMBINATION of the members. The train is split by the fold's rule
   (DESIGN-pipeline.md 5.4, `train_lane.split_next`): nobody is turned back, and each member lands through its own
   validated head, a train of one in turn, planned on the current `origin/main` (`planned` carries `alone` and the
   members still to ride, `split`); a GREEN train of the split hands the rest to the next, and a red one names its own
   member by the same search. A train of one red again at its head is its member's tree red twice against the base's
   pass: its member is named.

A red that names no check (F empty: a host lost twice, a leg, a points record) has nothing a probe can ask: a train of
one names its member, its gate being its member's own validation, and a longer train is split (step 5) with no probe.
No step gates the whole population: `lane_measure` counts the gates a red train's journal launches once its attribution
started, and that count is zero.

PASS, FAIL and ABSENT are a probe's observations (`train.observed`; PASS and ABSENT are `train.NOT_RED`: the check is
not red on that tree). An UNOBSERVED or NOT RUN probe answers nothing and is taken again once; a second one is twice
unjudged (rule 2): at B, MAIN RED; at the head, red again (step 5).
A probe counts as a reproduction only on a check of F: a different red in a probe is journaled (`other`) and decides
nothing here.

**After the search.** Each named member's report turns SPLIT with the probe's evidence (`train.mark_red`). A red member
is marked from the train's own record (its members, the tips it merged, the probe's verdict), not from the landing
survey's reading of the branch at that moment: a mark starts nothing, so a branch the rule of evidence holds (7.5) is
marked as any other, and its finisher job starts when the hold ends (7.4). Two named members are not marked: one that is no
READY branch at the tip the train merged (a newer report covers a new tip, it landed, another train or account holds
it), and one a hand integration carries (6.2), whose mark would turn it back, which no integration carries, and start
the finisher of a branch the integration lands. The members not named are built as the remainder train and gated once
(the parent's `finished` names it, and `ensure_remainder` writes its `planned`, at once or on the planner's next pass
after a crash between the two); that gate is the only whole-population gate a red train adds when a probe reproduces
the red. Expected cost of a red train of n members: its red gate, 1 + n probes of a few minutes (2 + n when the head is
observed again), one remainder gate, against the measured 3.6 gates per partly released train.

### 4.1 MAIN RED stops the line, and the lane's job fixes `main`

A check that fails at the base means every train fails it. The lane writes `<coord>/train-lane/<account>/main-red.json`
(the base, the checks, the red train and its journal, which holds the probes of the base that showed them), plans no
train while it stands but the one that carries its fix (below), tells the account, and `lane_health` prints ⛔. When
`main` moves, the lane probes the record's checks at the new head and keeps each answer in the record (`probes`), read
as the search reads repeated probes (`train.observed`): a check passing there or ABSENT there (the new head does not
have it, its test deleted there) is no red of `main`'s, and one no probe there observed is asked again, PROBE_TRIES
times in all. The record clears when no check of it is red there (the `main-red-cleared` event names each ABSENT one
under `absent`). Once a check fails there, or no check is left to ask, the record moves its base to the new head with
only the checks still `main`'s: each one failing there, and each one no probe there observed, since nothing was learned
of it. A check passing or ABSENT there leaves the record, and the move's `main-red-moved` event names each one that left
with its answer (`left`) and each one kept unobserved (`unobserved`). A record always names checks: only a probe of the
base writes one. A train LOCATED on MAIN RED plans no remainder: its members, unmarked, stay the oldest READY branches, so the
first train planned when the record clears carries them on the new `main` (a remainder built on the red base would only
fail again).

**The finisher job for `main`.** A record with checks a probe can ask is a job's: role `main`, id `main-<base12>`
(`jobs.main_id`), a function of the record's base, so two ticks register one job (`jobs.register` is an ensure on its
id), and so do the two accounts' lanes when each holds a record for one base: the lane that registered it owns it, and
the other account's lane reads it and starts none. Its branch is the lane's own, `fix-main-<base12>`, made from
`origin/main` at the base in the worktree `.claude/worktrees/fix-main-<base12>` by the lanes' one creator of a branch in
a worktree of its own (`train.add_worktree`, which makes a train's), and the job's subject is that branch, so the survey,
the close and a later turn-back read it as any branch's job. Its brief is the lane's own text
(`review_lane.main_prompt`), as a turned-back branch's is: the checks as the probe spells them, and the record's evidence
from the red train's journal (`train_lane.main_red_evidence`: each probe of the base with its answers, its answer file
and its log), followed, once the record has
moved with `main`, by its own probes of its new base. Its task: reproduce each check at the base; fix it at its root,
or revert the landed change that brought it when that is the root; file a kb/Work defect note for it (`alloc.py pb`);
commit, push, and return through `jobs.py finish`. It runs no whole gate (the train of its branch gates it), touches no
other branch and lands nothing. A record that narrows as it moves
leaves a job already started on the wider set as it is: its brief, written once at its start and read again on a
resume (8.2), names the checks at the base its branch was made from, where each one still fails; the record keeps
naming the job, so no second job starts; and the train of its fix carries the narrowed record (`fixes`, below), so
only a check still in it names the fix at once when that train fails it.

**Who has the red** is one rule, `jobs.main_red`, over the record, the job records and the fix's row of the landing
lane's survey, never a second record: the review lane's START, the train lane's planner and its waiting line, and
`lane_health` read it, and the survey reads the job as it reads any (`jobs.holding`: the branch is IN FLIGHT while the
job has it, and until the lane closes its DONE). One red base has one finisher job, whichever account's lane reads
it, from the record's birth until its fix is on main. The red's job is the job the record names (`job`), else the job
of the record's base, else a `main` job that started and has no outcome. The train lane writes `job` when the record
is born, naming the newest job a standing record of any account's lane names while its fix has not gone to main
(`train_lane.fix_on_its_way`, the one rule's reading of each such record, so a fix another account's job closed READY
and its train carries is the red's job in every lane that reads the red, and no second job starts beside it), and
once a job has the red; it keeps `job` when the base moves until the fix has gone to main (`train_lane.fix_landed`:
`origin/main` holds the commit at which the lane closed the newest finisher job of its branch, whichever account's
train carried it). So a fix READY, in a train or in the merge queue when `main` moves is still the one the planner may
plan, and no second job starts beside a live one or beside a fix on its way to main. Its state is its branch's
newest finisher job's, and while the fix's report stands turned back, the turn-back rule's (`jobs.turn_back`, 7.4),
read from the fix's row of the survey (`turned_back`, `report_head`, `turn_backs`): a turn-back whose finisher job the
review lane has yet to start is WAIT, and one the rule parks is PARKED. A survey that is not read, or holds no row of
the fix, leaves the job records alone to answer, and never changes a START. Its steps:

- START: no job has the red: the review lane registers and starts it; a job registered and never started is started
  again.
- THEIRS: another account's job has it: this lane starts none, and the fix rides that account's train; once that fix
  is on `main` and the checks still fail at the new base, the record drops the job there as it drops its own.
- WAIT: the job, or a later finisher job of its branch (a turn-back's, below), has no outcome: alive, or dead and
  resumed (8.2); or a train or its READY stamp (5.2) turned the fix back and the review lane has yet to start its
  finisher job.
- CLOSE: it returned DONE and the lane has not closed it: the jobs step writes its report (8.3).
- RIDES: closed: its branch is READY for its train, or rides it.
- PARKED: it, or a later finisher job of its branch, ended BLOCKED, or PARKED after its resumes, or the turn-back rule
  parked the fix (a turn-back at the head an earlier turn-back's finisher returned DONE at, or the TURN_BACK_MAX-th):
  the red is the account's again, told once (the train lane's notice, `main-red-told` in its lane journal), and the
  waiting line and the health line name the parked job.

The waiting line and the health line name the job, its state and its age against its deadline (`model_rules.json`
`train.main_fix_deadline_min`, the minutes one start may run, which the job record carries). The review lane STARTs it in
its tick from its own account's record (`review_lane.main_start`), first of its candidates (the red holds every train of
the account), and only where its finishers start: in ACT
(an observing tick is the landing tick alone, 9.2, which reads the job back and starts nothing), under no stop, with the
quota line's `go`, and within MAX_AGENTS, which counts it (`jobs.lane_finishers_running`). `review_lane.start_main`
writes the brief beside the job record, makes the fix's worktree born leased to the job (9.1, **A writing job never
starts without its worktree**), or adopts the one that stands, registers the job with the finisher's command and its
deadline, and starts it (`jobs.start_registered`): a start that fails after the registration is the same job's START
at the next tick, never a second job.

**The fix lands while MAIN RED stands, and only it.** The planner plans no train while the record stands except the
train whose only member is the READY branch of the red's job (`train_lane.plan`), once the lane has stamped it as it
stamps any READY report (5.2). It rides alone: no partner is asked and the lone wait does not apply (6.1), since every
other branch would be gated on a base that is red until it lands. Its `planned` event carries the record (`fixes`: the
base, the checks, the job and its branch). Its gate is the proof. A RED gate on the record's own checks is the fix's:
the search names its member at once, with no probe (the checks fail at the base by the record, so a probe there decides
nothing), and the train ends as a red train of one does, its member TURNED BACK under `## Train gate RED`, whose
finisher job (7.4) is the lane's within TURN_BACK_MAX, never a second job beside a live one. A red on other checks is
searched as any red, and a check the search finds failing at the base names the fix too: while the record stands its job
has `main`'s red, so the search writes no second record. When the train lands, `origin/main` moves and the record clears
by its probe; the next plan carries the READY branches that waited. While the fix is being stamped, rides its train, or
has gone to main and the probe at the new head has not answered, the planner plans nothing and its line says which.

## 5. Pins, the preflight and READY

### 5.1 The drift stage: the drift layer runs before the population, by rule (W5)

The gate's preflight (the classes `build_targets.json` declares, run after the build and before the population, RED in
minutes) holds 12 classes. The pins that cost whole gates were not among them: 23 gates, 11.3 h, went red on a drift
class only after the population ran (`CilAdmissionCensusDriftTests`, `RuntimeMemberNamesDriftTests`,
`SpecTraceabilityInventoryDriftTests`, `NameTableOwnershipDriftTests` and others), against 2.4 h for the 24 reds the
preflight caught.

The declared preflight cannot simply grow: its budget is 16 s in all and 10 s a class, and the drift layer is 646
classes weighing 2,786 s by the measured weights (78 of them over 10 s, `NameTableOwnershipDriftTests` at 97 s).

- **The drift stage.** Beside the declared preflight and before the rest of the population, the gate runs the drift
  layer in the same per-assembly preflight hosts (`gate_legs.Legs.preflight`, after joining the listings): every class whose name ends `DriftTests` or `RatchetTests`, in every test target, and the
  classes `build_targets.json` lists under `drift_stage` because they pin a file under another name
  (`RepositoryRoundTripCorpusTests`). The stage's hosts run at once, one per assembly, on every processor, so its wall
  time is minutes (the heaviest class bounds it), with no budget a new class can break: an unmeasured class runs in the
  stage like any other. A red stage ends the gate RED as a preflight red does, naming the case, and the population does
  not run; a stage whose failed cases the table of section 3.1 leaves unjudged ends it there as no verdict,
  `NOT RUN [host-exhausted]` or `NOT RUN [unobserved]`; a green one leaves the population to run less the stage's cases
  (the population check reads both trx files, as it does for the preflight).
- `buildgraph.DRIFT_STAGE_EXCLUDED` leaves two classes to the population, each with why: the build-spawning
  `AnalyzerBuildsOnceDriftTests` (section 3.2) and `BothRunnersVerdictDriftTests`, the suite's in-process judgement,
  which pins no file and weighs 1,107 s of the layer's measured class time.
- An assembly of the exclusive stage (section 3.2) has no preflight host and no drift stage: that stage has already run
  it whole, alone, its drift classes with it, so the gate hands the preflight only the rest of the population.
- The set is computed from the built assemblies' listings by one function (`buildgraph.Graph.drift_stage`); the BUILD
  TARGETS audit holds the `drift_stage` additions to classes that exist.
- **The stage's wall time.** The stage's hosts start together, so its wall time is the finish of the last of them: the
  gate records it in its record's `timings` as `drift_stage_s` (`Legs.preflight`, the one writer), only when the stage
  ran and its hosts were not stopped, and the train lane's `gate-read` carries it (`train_lane.gate_checks`).
  `lane_health` prints its median over each account's window (`drift_stage`), and ⛔ past 6 minutes
  (`model_rules.json` `lane_health` `drift_stage_min`) with the gates past it, the slowest first: that is the point at
  which the stage's members are chosen again by measured red history. A window with no gate that recorded the stage
  prints it UNMEASURED, with the reason.
- `preflight.py` runs the declared preflight, the drift stage, and its compile-through classes; the governed query is
  gone (the stage is its superset), so a census that is "not named for the code it counts" needs no query to be picked.

### 5.2 READY is a stamp (W5)

`scripts/orchestrator/ready.py stamp <report>` runs `gate.py --audits-only` and `preflight.py` in the branch's worktree
at a committed head clean of work (`ready.dirt`: every change but the NEVER_WORK paths', `coord.NEVER_WORK_PATHSPECS`,
so the harness's own settings file, which it changes in every worktree it runs in, leaves the tree clean) and writes
`**ready-check:** <head> · audits GREEN · preflight GREEN (<n> classes)` into the report when both are GREEN. Each check
runs BelowNormal in a slot of the CHECK POOL that its own `main` takes (`capacity.hold_check`,
DESIGN-test-build-ci.md §3.14.6), whoever starts it; the lane's stamp also holds its landing-class gate slot. Each
check's verdict line is read by the gate's own reader (`ready.verdict`, over `gate_verdict.read_verdict`) as one of
three readings: GREEN; UNJUDGED, a check that did not judge the head (it printed no verdict line, or its line reads NOT
RUN, BUSY or HUNG, as the preflight's `NOT RUN [host-exhausted]` and `NOT RUN [unobserved]` do: sections 3.1 and 5.1);
RED, every other verdict line. A red's answer (`ready.Judged`) carries its reds: the RED lines, then each check that
did not judge, named as not judged, so a red is never hidden by a loss beside it. A check that did not judge the head
stamps nothing and turns nothing back: with no red beside it the stamp refuses (a `Refused` that is no `Judged`), and
the lane's form answers REFUSED, which the lane starts again (below).

**Every red is decided, on evidence of whose it is.** First by a path (`ready.attribute`): an audit's red is attributed
as a train's is, by the one function that does it (`train.audit_offenders`, over `train.path_offenders` and the paths
the branch changes against its merge base with `origin/main`). A finding line that names a path the branch changes
makes the red the branch's (`ready.Red`, answered RED), and the lane turns the report back (below). The gate's audits
stop at the first red (`gate_host.Host.audits`), so before any other red is decided the audits a red stopped are run
at the head by name (`ready.complete`: `gate.py --audits-only --audit <NAME> ...`, `gate.named_audits`, each named
audit alone and none stopped by another's red; a name the tree's gate has not is said ABSENT,
`gate_audits.ABSENT_AUDIT`), and the head's whole red is attributed again.

A red no path explains (main's own; one every tree shares, as the WORK REGISTER audit's reading of the shared train
journals, section 3.1; a red test of a TEST_RUNS audit, whose lines name the test, never the change that broke it; a
red preflight) is decided by THE BASE CONTROL (`ready.Uncontrolled`, for the lane's form). `ready.red_checks` names
each red as a check in the probe's spelling (`probe.check_of`, section 4): a red audit `audit::<NAME>`; a red TEST_RUNS
audit by its red tests, `selftest::<path>`, from their report lines (`self_tests.reported`); a red preflight by its
red cases, `<assembly>::<case>`, from the lines it prints before its verdict (`preflight.RED_CASE`, one per failed case
of a declared class). What cannot be named so stays in the answer: UNNAMED (`Named.unnamed`: a preflight red no case
accounts for, `preflight.RED_CASELESS`, such as a declared class that ran no case or a host red with every case passed;
an audits run red before any audit ran; a TEST_RUNS red that names no red test) or UNJUDGED (`Named.unjudged`: a
self-test that hung, an audit a red stopped that no named run judged, a check that did not judge beside the red). The
lane's form runs THAT SAME CHECK again, alone, at the branch's merge base (`probe.observe`, the probe's one
observation: the audit through the base's own `gate.py --audits-only --audit <NAME>`, the self-test through its own
`self_tests.py --only <path>`, the case built by the gate's build and run by the gate's host), and decides
(`ready.decide`):

- A check that passes at the base, or that the base does not have (ABSENT: no audit of that name in the base's gate, no
  self-test at that path or none its runner discovers there, no case of that test method in the base's listing), is
  the branch's: RED, its answer naming each red check and its answer at the base (`control`), and the report is turned
  back as for a red a path names.
- Every red check fails at the base too, and the red holds nothing unnamed or unjudged: the red is the base's, and the
  report IS stamped (WRITTEN), by THE BASE'S STAMP (`ready.BASE_STAMP`), which names the base and the checks (at most
  `BASE_STAMP_CHECKS`, the rest counted; the journal's `control` holds every one):
  `**ready-check:** <head> · audits <GREEN|RED> · preflight <GREEN (<n> classes)|RED> · red at its base <base12> too: <checks>`.
  `Report.stamped` reads it as it reads the GREEN stamp (`reports.READY_CHECK`), the one reader, so the branch is
  offered to a train like any stamped one, and the base's red is met there by the train's gate and its search, which
  records it as main's (section 4.1).
- Anything else decided nothing (a check UNOBSERVED or NOT RUN at the base, a red unnamed or unjudged, no merge base,
  no worktree the control could run in): REFUSED, started again as a check that did not judge is (below).

The hand form (`ready.py stamp <report>`) runs no control: a red no path explains is refused there, naming that the
lane's stamp controls it. Every answer of a red carries the merge base its paths and its control were read against
(`merge_base`), journaled with the reds, the findings and the control.

**The controls' store.** A control's answer is kept per (base, check) beside the lane's whole-population base gates
(`<lane>/controls/<base>.json`, section 4 step 4): `<lane>/controls/<base>/<sha1 of the check>.json` holds the check,
its answer and what was observed (`ready.control_file`, `kept`, `keep`). The stamp reads it before any control runs and
again under the stamp worktree's lease (another stamp may have run the check meanwhile), so READY branches on one base
with one red cost one control of it, every one of them stamped by the base's stamp. Only an observation is kept (PASS,
FAIL, ABSENT): a check no control observed is asked again by the next stamp.

`Report.stamped` is true for a report whose `ready-check` head is its HEAD (`reports.READY_CHECK`), the GREEN stamp's or
the base's. `Report.ready` is the one "READY for a train" predicate: the report says READY and is stamped.
`Report.unstamped` is its complement among READY reports: no stamp at its HEAD. Every reader of readiness reads these
two and nothing else (`train._readiness`, under `ready_branches`, `unstamped_branches` and `waiting_ready`; the survey's
READY arm). A READY branch with nothing to land (`subject.landed`: on main, or `subject.nothing_to_land`) is no
READY branch: it is neither stamped nor carried, and the survey reads it LANDED. No train carries an unstamped report (`ready_branches` refuses it as `train.UNSTAMPED`, and the planner
counts only stamped members) until the lane has stamped it, so no READY branch written before the stamp existed is
stranded outside every train.

**What the lane offers a train or a stamp is ONE test** (`train_lane.offered`): a branch whose row in the landing
lane's survey (the survey the tick this step runs in wrote) reads READY, the state the survey gives a READY report at
its tip, stamped or not, whose stamp the lane has not parked. Both lists the lane starts work from pass through it
(`Effects.ready`, the trains' members; `Effects.unstamped`, the stamps: a stamp is a starter), and every other reading
keeps the branch off both, said once per tick with the row's own evidence: HELD (section 7.5), IN FLIGHT in a hand
integration that lands it (section 6.2), DECISION (an abandon record, `land_lane.step_held`; a parked stamp), LANDED,
and a branch the survey has no row for.

**The train lane stamps.** It never skips an unstamped READY branch the survey reads READY, and never runs the stamp
inside its tick. Each tick runs two stamp steps (`train_lane.STAMP_STEPS`) before the train steps, so a branch stamped
GREEN is planned in the same tick:

- `read_stamps` reads back each stamp in flight, the way a gate is read back (`ready.answer`: the process first, then
  its answer file): a running stamp is waited for; one that ended with no answer journals `stamp-died`; an answer
  journals `stamped-by-lane` (WRITTEN), `stamp-red` (RED) or `stamp-refused` (REFUSED) with its fields, its base control
  among them. It starts nothing, so an observing tick (section 9.2) reads the stamps back the same way
  (`observe_stamps`, by `read_stamp`, counting no fault).
- `ensure_stamps` lists the unstamped READY branches (`Effects.unstamped`, through `train_lane.offered` as
  `Effects.ready` is, so the first tick after the survey reads a branch READY starts its stamp) and runs one ROUND per
  branch and HEAD, acting on a round only while its branch is listed at the round's head: a RED round whose branch the
  survey keeps off waits, unmarked, and is marked once it reads READY; a report moved on or stamped is never listed at
  that head again, and a SPLIT one only once it is READY there again. A PARKED round whose account was never told (the
  lane stopped between the park and its notice) is told here, listed or not, since the survey reads a parked stamp
  DECISION and its branch is listed no more. Each round is `ensure_stamp`, an ensure. The round's head is the branch
  tip's whole sha (`Ready.tip`, from `git rev-parse`), which `train._readiness` has proved the report's HEAD names: the
  lane's own record never carries a spelling an agent wrote into a report. With no stamp started or answered in the
  round, it starts one (`stamp_next` START): `ready.launch`, detached, an ensure on its answer file
  `<lane>/stamps/<branch>-<tip12>-<try>.json`, the try numbered after the stamps the round ran, then `stamping` with the
  pid. A stamp in flight is waited for, so one stamp runs at a time per branch. A RED one turns the report SPLIT under
  `## Ready stamp RED at <tip12>` with its reds, the findings of its red audits and, when its base control decided it,
  each red check and its answer at the merge base, then `marked`: the fifth turn-back (`reports.stamp_red_heading`
  writes it, and `reports.is_turn_back` is the one reading of a turn-back heading), so the report is TURNED BACK and the
  review lane's finisher job takes it, its brief the section the stamp wrote (section 7.4). The heading names the head,
  so the mark is an ensure. The account is not told: the turn-back's job is its owner step. When that job closes, the
  report is READY at its tip and the lane stamps it: at a new head, a new round; at the head whose red it marked (the
  finisher pushed nothing), the round's next try, and a second RED there parks the round, marked once. A stamp that
  died, or that ended with nothing stamped (REFUSED: a check that did not judge the head, a base control that decided
  nothing, or no worktree that could prove the head; or WRITTEN while the report carries no stamp), is started again up
  to `STAMP_TRIES` (2) stamps in all, and then the round is PARKED and its account told once. FAULT_MAX faults of a
  round in a row park it too. A failure to list the branches is the lane journal's `stamp-fault`, and the train steps go
  on.
- One journal per branch, `<coord>/train-lane/<account>/stamps/<branch, percent-encoded>.jsonl`, written and read as a
  train's (`train_state.append`, `read`). Every event carries the round's head, the tip's whole sha, as a train's
  journal carries its members' tips. `train_state.fold_stamp` folds it into the branch's newest round: an event naming
  another sha starts a new round (plain equality: both are the lane's own whole shas), so a branch that moves on is
  stamped afresh and a parked round ends there. `train_state` imports no lane code: `work.py check` reads it (3.1).
- A journal may hold an answer no stamp gives (`train_state.RETIRED`: `stamp-unattributed`, a red no path of the
  branch explained, on which the lane parked the round and told its account with nothing decided). `read` reads it and
  `append` never writes it. `fold_stamp` REOPENS its round: no phase, its stamps counted, and the park and the notice
  given to that answer belong to no reopened round. The survey reads the branch READY again, the lane's work and no
  DECISION; `lane_health` counts no park. The next acting tick starts the round's next stamp, numbered after the one
  that gave the retired answer, so its answer file is its own, and that stamp's base control decides the red: one
  ensure. Its stamp is the round's second (`STAMP_TRIES`), so a stamp that again ends with nothing stamped parks the
  round and tells its account once more.

**Where a stamp runs.** The lane's form, `ready.py stamp <report> --answer <file> --fallback <dir> --controls <dir>`
(`ready.lane_stamp`; `--controls` is the lane's `controls/`, `train_lane.CONTROLS`), proves the report's HEAD in the
first worktree that can:

- The branch's own worktree, under a `train` lease (section 9.1). A live lease (its implementer at work) is waited for,
  every 30 s, with the report read again each time: a report found stamped, or not READY at that head, ends the wait
  with nothing run. Any other live lock (an agent harness's, an operator's hold, a hand lock), a path that is no linked
  worktree, a tree with a change that can be work (`ready.dirt`), at another head or moved while the checks ran, or a
  git failure falls back.
- The lane's own stamp worktree, `.claude/worktrees/lane-stamp-<account>`, checked out at the report's HEAD under the
  same lease. The stamps that fall back take turns there. It is not the probe's worktree: the lane holds that one under
  its own lease for a whole search (section 9.1), so a stamp there would wait out every search. It is created on first
  use under an OS lock beside the answer files, since two stamps can find it absent at once.
- The tree is proved fit (`proved_head`) before the gate slot is taken, so an unfit tree costs no wait for a slot. The
  slot is a gate slot of class `landing` (`capacity.GateSlots`), so the stamps in flight are bounded by the gate slots,
  not by a count of the lane's own.

The base control runs after the head's holds are given back, in the lane's stamp worktree (created at the base when
absent) under its lease, checked out at the merge base and proved clean there before and after the control
(`ready.unchanged`), inside a `landing` gate slot of its own: it waits for a lease and a slot as a stamp does, and a
report stamped or moved meanwhile ends the wait with nothing run. The answer file is written whole, after every hold is
released; a stamp that left none died.

The survey reads the rounds (`train_lane.stamp_rounds`): an unstamped READY branch is READY, the lane's work, "being
stamped" while its round runs, and a DECISION only once the lane has PARKED its stamp. The lane's own worktrees, the
probe's and the stamps' (`train_lane.lane_worktree`, one rule for both names), read IN FLIGHT however idle: the lane's,
so no `decide` unit is spent on them. `lane_health` counts the branches
being stamped, which are never stalled, and prints ⛔ for a stamp parked in the window (section 10). The implementer's
prompt says to run the command; the lane does not depend on its having done so.

The stamp is taken on the member's own base. What only the merged tree shows (one member adds a property, another adds
its reader) is met by the train gate's drift stage minutes after the build and located by probe.

### 5.3 Settlers: derived counts are recomputed after every clean merge (W8)

Some pinned values are a pure function of the merged tree that no branch can have measured: a count that only falls
(the `walkUses` counts of `architecture-edges.json` and its `census`), the citation baseline's entries that have stopped
occurring, the semgrep baseline's entries that match no finding of the tree (5.4). Two correct branches merge them clean
into a wrong value (both lower 18 to 17; the tree holds 16), and the next gate is red on a pin nobody mis-edited.

- `scripts/settle.py` holds ONE table of settlers: a name, the command, the files it may write, the proof that its
  output is a function of the tree alone and can only shrink, the identity of its files' entries (`entries`: a parsed
  file to the multiset of its entries, so "only shrinks" is "holds no entry its parent did not"), and, for a command
  that reads a build, the test assembly whose build it reads (`built`). The edges ratchet "never adds a pair or a row,
  raises a count or names a remover"; `audit_code_citations.py --write-baseline` "refuses to add an entry". The table's
  self-test refuses a settler that can add an entry, raise a count, write a classification (a pin `pins.json` gives a
  kind of `pin_growth.CLASSIFICATIONS`, named by its file or by a directory that holds it: each entry is a decision) or
  write a source file, and a built one whose assembly is no test target's or whose files that target does not read.
- The table holds three settlers. The citation baseline's (`audit_code_citations.py --write-baseline`) reads the tree
  alone: its entries are `(citation, kind)` per source, the audit's own key, read by the audit's own reader of a
  baseline file (`audit_code_citations.baseline_entries`). An entry's source is the path of the file that holds it,
  never a key of its own: the reader refuses an entry carrying a key the format does not have (a `file` naming another
  source would move its toleration there with its identity unchanged), so neither the audit nor a settled commit reads
  one. The semgrep baseline's
  (`scripts/semgrep/verify.py --update-baseline`) reads the tree alone: it rewrites `scripts/semgrep/baseline.json` from
  the merged tree's own scan, and only after verify.py's checks show that scan measured every file; it keeps each entry
  a finding matches, with its reason, and refuses to add one. Its entries are verify.py's identities
  (`baseline_identities`, 5.4), so an entry whose match or ordinal moved is growth and a reworded reason is none. It runs
  three semgrep scans (the rules' controls, the parse census of the product tree, the rules over it), so on a host
  without semgrep it fails and the tree stays as merged. The edges ratchet's is
  `ArchitectureEdgesDriftTests.RatchetCommand`, word for word (a run of `EveryProductDependency` with
  `WISEOWL_COBOL_ARCH_EDGES_RATCHET=1` over the RepoDrift build): it deletes the pairs the walk does not measure, lowers
  `uses` and `walkUses` to what the census and the walk count, deletes a row both count at zero, and keys the file to the
  newest census record. Its entries (`settle.edges_entries`) are each row and its plan, each remover of a row and of a
  pair, one entry per counted use and per walked use, each pair, and the layer rules as one frame entry; the `census` key
  is none (it names the tree's newest record, which the census drift test checks). A pair, a row, a remover or a count
  added, or a plan or a layer rule changed, is growth. The ratchet writes the file only when its text changes, and
  whole (written beside and moved over it), so a reader of the tree never sees half a file.
- **A settler never resolves a conflict and never touches a judged value.** `settle.run(worktree)` runs only in a
  worktree on a branch of work with no merge in progress and nothing uncommitted (it refuses `main` and a detached
  HEAD; the paths that are never work, `coord.NEVER_WORK`, are no uncommitted path: the harness edits its tracked
  settings file in every agent's worktree), and commits the settlers' own writes, and nothing else, as one mechanical
  commit (`settle: <names>`), which review coverage excuses like the other mechanical commits, and only it:
  `settle.settled_commit` excuses a one-parent commit whose subject starts `settle:`, whose every path is a file a
  settler owns, and whose every such file, read from the commit's own blobs, holds no entry its parent did not. A
  baseline grown by hand (`--write-baseline --grow`), under any subject, is read by a reviewer. A conflict, in any file, is a finisher's: plain git does every merge and nothing picks a side (the owner's
  decision, kb/Work PB5110). `RuntimeAbi.pin` has no settler: its counters are decisions (`abi_pin.py`'s own rule that
  its merge "is never a line edit"), and a conflict in it stays the finisher's with `abi_pin.py settle`. A hand-judged
  pin has no settler: its red is a member's and is located.
- The settlers that read the tree alone (`settle.MERGED`) run after a merge git completed clean: `train.build`'s merges
  and `enqueue.land`'s merge of `main`. A built settler runs in the gate (`Gate._settle`), after the build and before
  everything that measures the head: the tracked-file list (3.3), the exclusive stage (3.2), the drift stage (5.1) and
  the population. It runs when the gate tests the target whose build it reads (`settle.built_for`: the edges ratchet
  when RepoDrift is not up to date at its key). Its own run is the one host not handed the list: the edges ratchet reads
  the build and the census, not the list.
- **The gate settles before it fixes the head it measures.** The settler runs in the gate's slot, from the environment a
  test host starts from (`test_population.test_host_env`); `settle.run` drops every variable that narrows a `dotnet test`
  run from whatever environment it is handed (`test_population.scrubbed_env`). When it changed something, the commit
  waits for the audits begun at the head the gate began with; a RED one puts the writes back and the gate ends RED on
  it, at the tree as merged. The audits outlast the build in most gates (58 of 80 recorded runs), so they are waited for
  only when there is something to commit. After the commit the head, its trees and every target's key are fixed again at
  the settle commit; a target whose key the commit moved is tested; the audits run again there; and the record names the
  settle commit as its `head` and the head the gate began with as `settled_from`. A reader that finds a launch's record
  by the head it launched at reads a record of that head, one whose `settled_from` is that head, or one of a commit that
  head reaches through settle commits alone (`reports.answers_for`, over `settle.settled_over`: `train_lane.launch_record`,
  `Report.gate_state`): a try that settled and ended without a verdict leaves the worktree at its settle commit, and the
  next try, launched at the same head, measures that commit with nothing left to settle. A landing reads the tip, which
  is the settle commit, and `train.release` lists it among the commits after the build. The gate never reports a
  settled value for a lane to commit: what it measured is what lands.
- A settler whose command is a filtered `dotnet test` runs only when the population guard (`filter_population.check`,
  which every filtered run under `scripts/` calls) finds a test its filter names in the project it runs: vstest answers a
  filter that matches nothing with a passing run of no test, which would read as nothing to settle. A dead filter fails
  the settler before it writes.
- A settler that fails or adds an entry has its writes put back. A path outside the running settler's files that
  changes while it runs ends the settle (`settle.SettleError`): a stray write and a person's edit look alike, so that
  path is left as it is and only the settlers' own files are put back. A put-back that git refuses ends it too, so a
  rejected write never rides a commit, and a worktree `settle.run` refuses runs no settler. The gate then judges the
  tree as merged, its record and its verdict line say why (`unsettled`), and a `walkUses` both branches lowered is the
  drift stage's red, located like any other.
- The self-test runs planted settlers over planted clean merges, among them the design's case above replayed with a
  planted ratchet (both branches lower 18 to 17; the tree holds 16; the settle commit holds 16), and fails when a path
  outside a settler's files is put back or committed, when a put-back git refuses is not raised, when a second run
  changes anything, when its output differs from a fresh computation on the merged tree, or when the edges row's command
  is not the drift test's or the semgrep row's is not verify.py's own, a commit of it excused only where it drops
  findings; the gate's self-test plants the settle step.

### 5.4 No scalar summary in a pin (W8)

A count, a ceiling or a hash of the entries, stored beside the entries, is the one shape plain git merges wrongly:
two branches each raise `135` to `136`, git sees one identical edit, and the true count is 137
(`NameTableOwnershipDriftTests`' ceilings, `cite-resolve-baseline.json`'s `count`, a `walkUses` both branches lowered).

- The pins and baselines are declared once, in `tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json`: each file by path (a
  path ending in `/` is every `*.json` file under it) with the kind of its entries. `RegistryShapeDriftTests` holds
  each to entries only (`ScalarSummaries`: no top-level number named as a count, a total or a ceiling, and no top level
  of numbers alone, a count per name), and a declared path that names nothing is red. A ceiling is the number of
  entries, computed where it is read. The census is a compiler test and it opens every declared pin, so a pin is one
  of that test's inputs: a pin under a tooling tree carries a `CODE_READS` entry in `scripts/lane_classification.py`,
  and the INERT LANE audit reads the declaration and refuses a declared pin in the tooling lane, on every host
  (`source_reads.PATH_DECLARATIONS`; DESIGN-test-build-ci.md section 3.18).
- "The file only shrinks" is the PIN GROWTH audit (`scripts/pin_growth.py`, a gate audit, `gate_audits.BASE_SCOPED`),
  in place of a literal a merge can corrupt. Each declared file the change touches is read at the change's merge base
  and at its head, as committed, and its entries are compared by identity, as a multiset: each entry the change adds
  carries its decision in the entry (a classification's or a baseline entry's `reason`, a tolerated row's `plan`, a
  tolerated pair's `removedBy`, a recorded suite verdict), and a removed, kept or moved entry passes. The declarations
  at both ends are read, so a change cannot take a pin out of the audit in the change that grows it; a file is read at
  the base only where the base declares it a pin of the kind it is judged as, so a pin a change declares held no entry
  there and each entry it lists carries its decision. A file the change deletes is read at neither end: it can add no
  entry, so a pin whose entries move to files of another shape is judged by the files that hold them at the head. A pin
  it cannot read, or a kind it has no reader for, is NOT RUN, never a pass. Two branches that each add a decided entry merge into a file that passes, where a ceiling both raised
  reads one short.
- `scripts/semgrep/baseline.json` lists each finding of `scripts/semgrep/invariants.yml` in the product tree that
  stands, by its identity and with its `reason`, never a count per rule: two branches that each fix a different
  `no-biginteger` finding would both lower 17 to 16, and the tree holds 15. `scripts/semgrep/verify.py` computes the
  identity from semgrep's own output (`Finding`, `identified`): the rule its `check_id` ends with; the path,
  forward-slashed; the text between the result's byte offsets, read from the file (semgrep prints the matched lines only
  to a logged-in scan), with each run of white space read as one space; and the finding's ordinal, from 1 in file
  order, among the rule's findings in that file with that text. No line number is part of it, so a line added above a
  finding moves no entry, and the ordinal tells equal findings of one file apart. Check 3 fails on a finding no entry
  names and reports an entry no finding matches; `--update-baseline` drops those entries, keeps the reasons of the
  rest and refuses to add one; `--update-baseline --grow --reason <why>` lists each new finding with that reason (a
  rule that lands over findings that stand). verify.py writes the one text (`baseline_text`: the entries sorted by
  identity, two-space JSON), so two branches that drop entries apart merge clean to a file that lists neither, and two
  that drop adjacent entries conflict, a finisher's (5.3). Within a group of equal findings the ordinal is a count: two
  branches that each fix one of a file's two `BigInteger` findings each drop the entry of ordinal 2, the merge keeps
  ordinal 1, check 3 reports it as matching no finding, and the settler (5.3) drops it; until it does, that entry
  accepts a new finding of that text in that file. The PIN GROWTH audit reads the entries as kind `findings`.
  verify.py's self-test replays the two branches over a recorded scan (`scripts/semgrep/testdata/greenfield-scan.json`:
  its results and the text each matched; no self-test runs semgrep): the merge lists 15 `no-biginteger` findings and
  neither fixed one, and a new finding fails check 3, where the same merge of a count per rule reads 16 and passes it.
- `cite-resolve-baseline.json`, the file named in 3 of 13 train landing conflicts, becomes one file per source file
  under `scripts/spec/data/cite-resolve-baseline/` with no `count`, the registry shape every shared registry already
  has: two landings that touch different sources touch different files.
- A per-row count that must stay exact (`walkUses`) is a settler's (5.3), so its merge is settled, not trusted.
- What an entry was measured from is the entry's own, never a shared file's and never a settler's: recomputed from the
  merged tree, it would call every entry current. `conformance-suite/wiseowl/points/<test id>.json` carries its test's
  text, catalog and reading digests beside its points (DESIGN-conformance-suite.md, the record), so two slices that record
  different tests write different files, and a test recorded under an older catalog is refused by its own record; the
  one shared map of those digests it replaces was named in 4 of the 22 landing conflicts of a 72-hour measurement.
- The suite's other records of the tests a slice adds are one file per test at each edition the same way: a compiler's
  baseline (`conformance-suite/baselines/<compiler>/<edition>/<test id>.json`) and measurement
  (`measurements/<compiler>/<edition>/<test id>.json`) and WiseOwl's status reads
  (`wiseowl/status-reads/<edition>/<test id>.json`). What is no test's entry is the entry's own or a file no slice
  rewrites: each status read names the reading that made it, and the measurement's version line and complete editions
  are `measurements/<compiler>/record.json`, which `measurements.py record` rewrites only when either changes. Two slices
  that record different tests merge with plain git; one test's entry changed on both sides conflicts on its file alone.
  A branch that still writes one of these records as a single file meets a modify/delete conflict at its merge of main,
  which `scripts/carry_retired_registers.py` resolves (DESIGN-conformance-suite.md section 8).
- A document keeps no figure a command prints about the tree; it names the command. The NIST crosswalk's step log
  (DESIGN-conformance-suite.md, Stage 4), named in 3 of those 22, names each step by what it adjudicated, never by its
  place among the steps, and leaves the map's counts to `crosswalk.py`.

## 6. The train shape

The train stands as section 17 of the loop's design has it: N measured, two READY branches build a train at once, a
lone branch waits its bound while a branch of its account could join its train (6.1). What changes is what a red costs
and who it blames:

| | As measured | With sections 3 to 5 and 7.4 |
|---|---|---|
| A gate that could not observe a case | RED, bisected, a member SPLIT (25 trains) | NOT RUN, one gate of the unjudged cases |
| A pin red | 11.3 h after the population, then bisection | the drift stage's minutes, a control probe and a member probe, a named member or MAIN RED |
| Attribution of a red train | 65 whole-population subset gates | 1 + n probes and one remainder gate |
| A red of `main` | every train red until someone notices | the first control probe stops the line |
| A landing check refusing a GREEN, reviewed train | dissolved: its gate and its reviews thrown away, its members gated again in later trains (3 trains: over 305 GREEN gate-minutes, 9 review rounds) | STOPPED as any branch: one refusal finisher on the train's branch, its gate and reviews kept (section 7.4) |

`measured_params.train_n` keeps moving N by the red rate; a `NOT RUN` train is no sample, as now, and a MAIN RED train is
none either.

### 6.1 The lone branch's wait

A lone READY branch waits for a partner so that two branches share one gate (`model_rules.json` `train.wait_source`), and
it waits only while a partner could come: with none, the wait buys nothing and costs the whole bound, once per branch of a
serial build. `train.possible_partners`, a pure function, names the branches that could join its train from the rows of
the survey the landing tick wrote in the same tick (`land_lane.survey_path`; the tick writes it before it steps the train
lane), read through the lane's `survey` effect (`train_lane.tick_survey`). A possible partner is a row that:

1. the lane's account owns: another account's branch rides that account's train, and a branch whose owner cannot be read
   is no partner;
2. reads IN FLIGHT by its own work, with no `carrier` (`land_lane.row_dicts` writes the branch a row lands through,
   `prune_worktrees.contained`: contained in it or replayed by it, and such a row is in flight only as its carrier is),
   or is a READY branch whose stamp the lane still owes or is running (section 5.2; `train_lane.stamps_owed`: its READY
   report carries no stamp at its HEAD, and the stamp round at that tip is absent, in flight or to be started again; a
   round RED or PARKED waits on its finisher or on a person and makes no partner): its GREEN stamp makes it a READY
   branch, which the next plan takes with the lone one;
3. holds no READY report stamped at its HEAD: the lone branch itself, a READY branch `select` left out as stale or as
   waiting on the chosen member, and a member a live train carries hold their reports already and join no new train;
4. shares no unlanded commit with the lone branch (`train_lane.shares_unlanded`: a merge base of the two tips is not on
   `main`): a branch built on the lone branch, or one the lone branch is built on, lands after it or with it. An ancestry
   question git cannot answer counts as sharing nothing, so the row stays a partner.

The ancestry is asked only of the rows the first three admit. `train.train_due` takes the partners: with none the one
READY branch is due at once, docs-only or not ("no branch of its account could join its train"); with some, its bound
applies (`train.lone_wait_min`, or `train.docs_lone_wait_min` for a docs-only diff). A survey that is missing, unreadable
or older than `land_lane.SURVEY_MAX_AGE_MIN` answers unknown: the bound applies, so an unknown never shortens the wait
and never lengthens it. The lane's waiting line names the partners (three, then a count) or says why the survey was not
read. The `planned` event of a train of one carries `partners` (the list, null when the survey was unread), so the
journals count the lone trains that waited for a partner that could not come. Two chosen branches are due already: the
partners are asked of a train of one only.

The fix of MAIN RED (4.1) is no lone branch that waits: while the record stands it is the one branch a train may carry,
so the planner asks no partner for it, applies no bound and plans its train at once; its `planned` event carries the
record (`fixes`) and no `partners`.

### 6.2 A hand integration

A hand integration is the operator's one landing of several finished branches: one branch that merges them, one gate at
its head, one `enqueue.py land <branch> --lane registrar`, and no lane review. It is taken only by a recorded
`kind: decision` note. Its name is its one declaration: a branch named `integration-<slug>`
(`landing_states.INTEGRATION_PREFIX`; `landing_states.integration` reads the local branch and origin's copy of it). No
report, record or flag declares one, and a branch of any other name is none.

The survey reads it as a carrier from the first survey after the branch exists, whatever its own state
(`prune_worktrees.contained`). While its content is not on `main` and no record abandons it, every branch the survey can
read as carried (`CARRIED_STATES`: DECISION, READY, WAITING FOR REVIEW; never one with uncommitted edits) whose tip its
tip contains, that very commit included, reads IN FLIGHT: its `carrier` is the integration, and its evidence says
`contained in integration-<slug> (a hand integration, <its state>), which lands it`. A carrier a report names comes
first, then a train that lists the READY branch, then an integration, then the replay arm: a branch inside both a
reported carrier and an integration is the nearer carrier's. A report-less branch of any other name carries nothing, so
a successor in flight never holds its READY predecessor. No lane trains, stamps, reviews, closes or decides what an
integration carries, and no finisher is planned for it: a carried row is its carrier's (7.4). A carried branch reads IN
FLIGHT, so no reviewer is sent over it and no `decide` unit is asked about it. The train lane offers a carried READY
branch no train and starts it no stamp (5.2): `train_lane.offered`, the one test of both lists the lane starts work
from, reads its row in the survey the landing tick wrote, IN FLIGHT and not READY, keeps it off them as it keeps a held
one (7.5), and says so once per tick with the row's why: a stamp of a branch that rides no train is a heavy run for
nothing. The steps that read the jobs ask that survey through one reader, `landing_states.carried` (7.4); the planner
reads what an integration carries through `landing_states.integration_carried`, the same reading over its own survey, of
the carriers that are integrations. A stamp already running when the branch became carried is read back as a held
branch's is: a RED round stays unmarked while the branch is off the list, and turns its report back once the branch is
listed again. The integration answers what its parts owe: a part's unfinished work, its open review findings and its
commits past its report's head are answered on the integration before it lands, so the planner reads no carried branch.
One test in `plan_wave.plan_held`, before every arm, keeps it off them all: each note the part holds waits with one line
(`<branch>: contained in integration-<slug> (a hand integration), which lands it and answers what it owes`), and no
finisher, rider, landing wait or judgment row is planned from it. A TURNED BACK, STOPPED or BOUNCED part is in no
carried state and keeps its own finisher: once that finisher moves it, the part's tip is a commit the integration never
merged, and the integration merges the new tip or lands without it. A red train's mark of a carried member is withheld
the same way (section 4): it would turn the branch back, and a turned-back branch is no carried one, so a finisher job
would start for a branch the integration lands.

Its own row keeps its own lifecycle: IN FLIGHT while it changes, then DECISION once idle, decided as any DECISION is
(7.4), and its decision decides what it carries. An operator who keeps one idle past the survey's age rule holds its
worktree with the operator's hold (a lock reason that begins `HELD`, which `worktree_lease.lock_kind` reads as a hold,
section 9.1), which reads IN FLIGHT. Once its content is on `main`, each branch it carried reads LANDED by content. Once
a record abandons it (the landing lane's record, `land_lane.py abandon`, or a kb/Work note's line, both read by
`prune_worktrees.abandon_records`), each returns to its own lifecycle: a READY branch rides a train again and a finished
branch waits for its reviewer. The replays are in the self-test of `scripts/prune_worktrees.py`: the READY branch a
fresh, report-less integration merged; the integration idle, with no report and with a status-less one naming it; the
same graph under another name; and the release, abandoned and landed. The lanes' replays: `test_train_lane.py` stamps a
carried READY branch only once its integration is abandoned, and `test_planner.py` plans from a carried part (FINDINGS
at its tip, a SPLIT report, a commit past its report's head naming a note) only then.

A hand integration has no report, so no `**account:**` field: it belongs to the one account that owns every part it
carries (`prune_worktrees.assign_integration_owners`, after the carriers are set). Seen from the other account it reads
OTHER ACCOUNT like any foreign branch, and its alerts (below, section 9.4) go to its owner. An integration whose parts
are two accounts', or carry no readable owner, has no owner: the alert goes to the running account and says so.

## 7. The train lane's state machine (W7)

### 7.1 The journal

`<coord>/train-lane/<account>/trains/<train id>.jsonl` is the train's journal and its only state. One writer at a time:
the account's landing driver in its tick, or `train_lane.py step` run by hand, each inside the landing lane's tick lock
(section 9.3). Each line is one event with a sequence number; the reader
ignores a torn last line. `cycle.json` and `history.jsonl` are gone: the cycle is the fold of the open train's journal
(`train_state.fold`), and the history is every journal read in order (`train_lane.py status`, `lane_health`,
`landing_measure`). `hold.json` and `main-red.json` are the lane's two own records, each written by one `ensure`. Each
branch the lane stamps has a journal of its own beside the trains' (`stamps/`, section 5.2), written by the same driver.

### 7.2 Phases

| Phase | Entered by event | The step that leaves it | Leaves on | Deadline, and then |
|---|---|---|---|---|
| PLANNED | `planned` (id, members and the tips `select` merged, base, why; a train of one, its `partners`, section 6.1; the fix of MAIN RED, its `fixes`, section 4.1; a train of a split, `alone` and the members still to ride alone, `split`, section 4) | `ensure_built`, the worktree born leased to the subject or its lease taken (section 9.1) | `leased`, then `built` (branch, head, base, merged, dropped, lease); `build-failed` | 2 ticks; fault |
| NOT_BUILT | `build-failed` (the TrainError's kind) | `end_unbuilt` | `finished` with no outcome (the planner held HOLD_MIN unless the kind is CONFLICT), carrying the next train of a split | 2 ticks; fault |
| BUILT | `built` | `ensure_gate` (try k), under the subject's lease (`take_lease`) | `gate-launched` (pid, log, try, lease) | 2 ticks; fault |
| GATING | `gate-launched` | `read_gate` | `gate-read` (run, class, minutes, checks) | the gate lock's holder dead and no record: `gate-read` class NONE |
| GREEN | `gate-read` GREEN; `unobserved` (each case observed only the second time, section 3.1) | `ensure_released`; a GREEN composed from a second observation through `hold_release` | `released` (report); `notified` once while the release is held | 2 ticks; fault. A release held for its defect waits with no deadline, ⛔ in `lane_health` with its case and evidence |
| RELEASED | `released` | the released worktree handed over (`unleased`), then `ensure_recorded` | `finished` green | 2 ticks; fault |
| UNJUDGED | `gate-read` NOT RUN, HUNG or NONE: a hang of the train is a sample, never a test red and never MAIN RED | `ensure_gate` (try k+1) in the same worktree; after GATE_TRIES, `ensure_hold` (HOLD_MIN) and then try 1 again, the train kept | `gate-launched`; `held` | none: the hold is the wait, and `lane_health` prints ⛔ at the second hold of one train |
| RED | `gate-read` RED (UNJUDGED TWICE included); `probe` | `ensure_shelved`, then `search` (`train.locate`); a probe under the lane's lease of the probe worktree | `probe-launched` (the base, one member, or the train's head); `located` (named, main, main_red, flake, split) | 2 ticks; fault |
| PROBING | `probe-launched` (target, members, checks, the answer file) | `read_probe` | `probe` (an answer per asked check) | PROBE_MAX_S of acting time (`State.acting_s`); then fault: a probe that neither ends nor dies |
| LOCATED | `located` | `ensure_marked`: each named member marked from the train's record (its report SPLIT under `## Train gate RED`: TURNED BACK, 7.4; held or not, section 4), MAIN RED written (`main-red.json`, notified `main-red`), a flake filed (`file_flake`) and journaled `flake` with its notes, then `finish` and `ensure_remainder` | `finished` red, carrying the remainder's train id, or the next train of a split, when there is one: the event ends this journal and that train's `planned` opens the next | 2 ticks; fault |
| HELD | `held`: the gate's hold (`until`, from UNJUDGED), or OBSERVE (`cause` `observe` and the tick's why: one event per hold, over the phase it holds) | the gate's hold: `resume`; OBSERVE: `step` itself (`end_hold`), first, at the first tick in which the driver acts | the gate's hold: `gate-launched` (try 1) once `until` passes; OBSERVE: `hold-ended` (cause, why, the phase under the hold, minutes held), and the train goes on from that phase in the same tick | none: no deadline runs while a train is HELD |
| PARKED | `parked` (why) | none: terminal for the lane | | ⛔ in `lane_health` until a later train carries its members green |
| FINISHED | `finished` | none: terminal | | |

A remainder is a new train with its own journal whose `planned` event names its parent; the parent's `finished` is
written first, so at most one train per account is open, as now. A deadline counts only ticks in which the driver acts
for the train's lane. A tick in which it does not (sections 9.2 and 9.4: a stop addressed to the lane, HALT, its quota
line, an account the driver cannot act as) holds the open train where it is (HELD, cause OBSERVE) and faults nothing;
MAIN RED holds no train, because it plans none but its fix's (section 4.1); a take another holder's lease refuses holds
the train in its phase and faults nothing (section 9.1). The fold keeps the phase under an OBSERVE hold
(`State.held_phase`) and when it was entered (`State.held_entered`): a gate or probe read back inside the hold moves it,
and `hold-ended` returns the train to it. A release held for its defect (section 3.1) keeps its notice under the hold
(`train_lane.held_key` reads `held_entered`): the account is not told again when the driver acts, and `lane_health`
prints the held release, ⛔, while the driver observes. The time under the hold is no time in that phase
(`State.acting_s`, which PROBE_MAX_S and `lane_health`'s stall read), and `held` and `hold-ended` count no fault and end
no run of faults.

**The lease is an effect of the machine** (section 9.1, the train lane's take). `leased` (worktree, lease, holder),
`unleased` (worktree, lease; `gone` when its worktree went with it) and `lease-refused` (the holder named) enter no
phase, as `shelved` and `marked` do not: the take before an act, the handover at RELEASED and a refusal are journaled in
the phase that does them. A refused take ends the tick with no fault (`LeaseWait`): the train waits in its phase on
another holder's live lease. Every lease a train holds when it ends, FINISHED or PARKED, is given back by the planner the
step after (`unlease_ended`), which is why no terminal row names a give-back. An observing tick takes, hands over
and gives back no lease and journals no lease event (section 9.2).

**Membership is decided by the merge, before a train exists.** A train whose every member conflicted at its build is a
train with no outcome: an id, a history line and an hour's hold for nothing built. The planner holds no note
for a shared file (kb/Work PB6982, PB6985: a shared file never holds work), so branches
that edit one file are READY together more often, and the lane does not answer by restoring a file hold at the train.
`train.select` computes the members with `git merge-tree --write-tree`, no worktree and no train id: each READY branch,
oldest first, is merged in memory onto the base and the members already chosen.

| The in-memory merge | The branch | Its report |
|---|---|---|
| clean | a member | unchanged |
| conflicts with the base alone | not a member: it is stale against `main` | SPLIT under `## Train merge CONFLICT`: TURNED BACK (7.4), and the lane's finisher job merges `main` |
| clean on the base, conflicts with a chosen member | not a member of THIS train: it waits for that member to land | unchanged, READY; `waits-on` in the lane's journal names the member |

A branch that waits on a member is offered again when that member lands or leaves the train; it is then stale against
`main` or clean, by the same table. The planner holds it back itself (`train_lane.still_waiting`): its newest `waits-on`,
at the tip the branch still has, names a member that a live train still carries (`lane_import.carried_by_trains`: the train's report
pending or released and its branch not on `main`). A finished train is not a landed one: until its branch reaches `main`
a merge onto `origin/main` lacks the member and would call the waiting branch clean. A new tip (the branch merged `main`)
ends the wait. No finisher is sent to merge a `main` that does not yet hold the conflict. When
`select` chooses nobody, no train is planned and nothing is held. `train.build` then performs the merges `select` proved; a conflict there (the base moved between
the two) returns the train to `select`, and is no drop.

### 7.3 Crash safety

- **Persist, then act, then persist.** The event that enters a phase carries everything its step needs. The step is an
  `ensure`: `ensure_released` looks for a released report that names the train and returns it; only when it finds the
  pending one does it release. `ensure_shelved` accepts a report already shelved. `ensure_gate` reads the gate lock and
  the run store before it launches: a gate running or a record made after the phase's event is that launch. The step's
  result is appended as the next event. A crash before the append repeats an `ensure` that finds its work done; a crash
  after it resumes at the next phase. There is no pair of writes to tear. The functions under the steps are rewritten
  to that contract, not wrapped: `train.build` adopts a train branch and worktree that already exist at the merges the
  `planned` event names (it creates them otherwise, and removes one that holds anything else); `mark_red` and
  `turn_split` return when the report is already SPLIT with their section as its newest turn-back (one the lane wrote
  READY again is turned back again under a new section, 7.4); `release` and `shelve` return the report already
  released or shelved. The worktree's lease is taken before the act and journaled `leased`; a crash between the take and
  the act repeats a take that resumes the train's own lease (`worktree_lease.own`, section 9.1), wherever it stands in
  the lock, even under the gate or probe the act started.
- **Typed errors.** `train.py`'s functions raise `TrainError` (`MISSING`, `MALFORMED`, `NOT_GREEN`, `MIXED_OWNERS`,
  `CONFLICT`, `NOT_READY`, `GIT`); its `main` turns one into an exit code. The self-test `no_exit_in_library` parses
  `scripts/orchestrator/*.py` and fails on a `raise SystemExit` or `sys.exit` outside a function named `main` or listed
  as a command verb.
- **The tick's guard.** `land_lane.step_trains` catches `BaseException` less `KeyboardInterrupt` and journals `fault`
  (phase, error type, text). The landings of the tick go on. The same phase faulting FAULT_MAX (3) acting ticks running
  parks the train: `ensure_parked` shelves a report still pending, tells the account's lane, and ends the journal
  whatever those answer (a shelve that failed there is finished by the planner before it plans, `reshelve_parked`, so
  the pending report never keeps carrying the members: the case the sweep found; a shelve that fails there again is
  journaled `reshelve-fault` in the lane journal and the planner plans on, and `lane_health` counts it with `plan-fault`
  in its faults and names the train ⛔ unshelved until its report is shelved). Only
  a fault parks: a gate with no verdict holds (the UNJUDGED row), and a held train faults nothing. A hold between two
  faults neither ends their run nor adds to it. The observing read of section 9.2 has a guard of its own: what it fails
  is said and journals no fault, and the next acting tick meets the same fact in its own step. The members of a
  parked train are READY again unless the train was released, in which case it is the landing lane's: a released train
  is parked only when the recovery of its refusal finisher is exhausted (section 7.4, `train.park_released`), and its
  members are then READY again too. A park never holds
  the lane: the next tick plans the next train. Members parked twice at the same phase with the same error are not
  offered again until the kb/Work defect the second park names lands (`lane_health` prints ⛔ with the fault until a note
  carries its `lane_fault` key): a lane defect stops the line for those members, not for the others.
- **No wait without an end.** A phase waits only on a fact with a liveness reading (a gate lock's holder, a probe's
  pid, another holder's lease: its heartbeat, and a host restart frees it). A dead holder is an event, never a wait.

### 7.4 The states of a branch

The survey (`prune_worktrees.lifecycle`) keeps deriving a branch's state from the report, git, the review stamp, the
attempts and GitHub. Rule 6 is held over it by one table, `landing_states.STATES`, and its drift test: every state the
survey can return names its owner step, its exit, its deadline and its recovery, and a state with no owner fails.

**The survey reads READY where the train lane takes the branch.** `lifecycle` reads READY by `train.ready_branches`' own
test: the branch's newest report says READY and its HEAD is the tip (`reports.same_commit`), and the branch is not on
`main`. The report's coverage (`report_since`) is not that test: it reads a tip past the HEAD by mechanical commits
alone (a clean merge of `main`, a register-only commit) as covered, the train lane takes no such tip, and a READY row no
lane takes would hold the driver at its fast cadence. A train carries its READY members whatever its own state, as
`lane_import.carried_by_trains` does (`prune_worktrees.contained`): a READY member of a released train that reads DECISION is in
that train, whose own row has the owner. A hand integration carries what its tip contains whatever its own state (6.2),
and the train lane offers no train a READY branch the survey reads carried, whoever carries it (below). The survey
indexes no pending train report, so the members of the train being gated read READY, and `landing_driver.paths` names
them once, as that train's path. A READY report the tip moved past, by any commit, is the table's row "the tip is past
the report's head". `close_tip` (8.3) takes a finished report alone (`jobs.subjects`), never a READY one, so the survey
reads it IN FLIGHT while it is fresh, then DECISION naming the commits since the HEAD; it measures `report_since` for a
finished or a READY report and for no other.

**A carried row is its carrier's: no lane step acts on it.** The survey computes carriage into the row: IN FLIGHT, its
`carrier` named (`prune_worktrees.contained`: a train's member, a branch a reported carrier contains or replays, a hand
integration's part, 6.2; `prune_worktrees.carrying_landing_branch`: a branch an enqueued pull request contains). Whoever
the carrier is, it lands the row's commits, so no lane step makes a subject of the row. The train lane offers it no train and starts it no
stamp, since its row is not READY (`train_lane.offered`, 5.2). Each step that reads no state asks the one reader,
`landing_states.carried`: the review lane starts it no agent, a registered job's start included (its tick keeps the
carried rows off every arm, beside the HELD ones), and the jobs step resumes no dead job of it and closes nothing of it
(`jobs.real_step`, `jobs.subjects`, 8.3), saying so once per tick, with the row's own why. The steps that read a state
take no carried row, since it reads IN FLIGHT: a reviewer starts on WAITING FOR REVIEW, a conflict, refusal or bounce
finisher on STOPPED or BOUNCED, a findings finisher on a FINDINGS DECISION (`prune_worktrees.lane_findings_file`), the
landing lane on WAITING TO LAND, NOT QUEUED and BOUNCED, and the `decide` unit on a parked row (`next_unit.triage`,
`jobs.decide_refusal`). The planner keeps a hand integration's part off every arm (6.2); a part a reported carrier
carries keeps the planner's arms that name its carrier, since such a carrier answers neither its findings nor its
unfinished work. Once the carrier lands, the row reads LANDED by content; once the carrier carries it no more, the row
goes back to its own lifecycle. The replays, for a hand integration and a reported carrier alike: `test_jobs.py` (no
close of a carried part; its job's DONE closed as landed, or as before once the carrier is abandoned),
`test_review_lane_jobs.py` (no start of its registered job, no resume of its dead one) and `test_train_lane.py` (no
stamp).

| State | Owner step | Leaves on | Past its deadline |
|---|---|---|---|
| READY with no stamp at its HEAD | train lane `ensure_stamps` (section 5.2) | stamped: READY; a RED stamp: TURNED BACK; a carrier carries it (above) | `STAMP_TRIES` stamps, then PARKED (⛔ in `lane_health`, a DECISION in the survey) |
| READY | train lane `plan` (while MAIN RED stands, the fix of `main` alone, section 4.1) | a train carries it, or another carrier does (above) | the lone bound builds the train |
| in a train | the train's journal | `finished`, `parked`, or named | section 7.3 |
| WAITING FOR REVIEW | review lane `launch` (a reviewer job) | the stamp at the tip | its runner ends it (ENDED STALLED); one that ended with no verdict at the tip is started again, and `ATTEMPT_LIMIT` such ends are a hold (`review_lane.plan_review`); one dead with no end is resumed (section 8.2), and PARKED it is a hold |
| FINDINGS | review lane (a findings finisher job) | the tip moves and the lane closes it (section 8.3) | the finisher's recovery (resumed dead, section 8.2; started once more when it ended at an unchanged head: `review_lane.plan_findings`), then a hold, which hands the branch back to the planner |
| WAITING TO LAND | landing lane `launch` | an attempt at the tip | relaunch |
| STOPPED (conflict, refusal) | review lane (a finisher job from the attempt's brief: the conflict brief, or the refusing check's own lines); a train's branch as any other's | the tip moves and the lane closes it | the finisher's recovery (resumed dead, section 8.2; a conflict finisher that ends at the head it found is a hold; a refusal finisher runs once more first: `review_lane.plan_stop`), then a hold; a released train's refusal hold PARKS the train (`train.park_released`): each member that takes the train's own commits is TURNED BACK under `## Train PARKED`, and a later train carries the others |
| ENQUEUED | landing lane `watch_queue` | merged, or a bounce | the queue's own state is read each tick |
| NOT QUEUED | landing lane `requeue` | `enqueue.py land` at the tip | relaunch once, then PARKED |
| BOUNCED | landing lane `classify_bounce`: a red of a pipeline class (INFRA, RUNNER) is re-queued once per landing and once per cause, a red check's included; a watch that ended at a red is a BOUNCE stop, the review lane's (a finisher job from the watch's own record; a train's branch as any other's), or, held for its cause's fix, the operator's alert; DIRTY or a foreseen conflict: the conflict finisher's | the tip moves and the lane closes it, or merged | the finisher's recovery (resumed dead, section 8.2; once more at an unchanged head: `review_lane.plan_stop`), then a bounce hold, which parks nothing: the train stays a train for the operator |
| the tip is past the report's head | landing lane `close_tip` (section 8.3) | the lane's head line covers the tip | immediate: no agent is asked |
| TURNED BACK | review lane (a finisher job from the lane's own brief) | its job returns DONE and `close_tip` writes READY at the tip | the job's recovery (8.2), then PARKED; so is a branch with no worktree to start the job in, and the third turn-back of one report (`TURN_BACK_MAX`) |
| HELD | landing lane `step_held` (7.5: no agent, no gate, no train) | the branch holding it lands (the lane abandons it), or is parked or abandoned first (it goes on) | the holding branch's own deadlines |
| PARKED | the `decide` unit and the operator | a recorded decision: a landing, an abandon record, or a `decide` job (IN FLIGHT until the lane closes it, 7.5) | ⛔ every probe |
| LANDED | none: terminal | | |
| SHELVED | none: terminal (`prune_worktrees.py --apply`, the chooser's housekeeping) | removed once idle and no member's report takes the train's own commits | |

DECISION is left with one meaning: a subject the lane parked. The three orphans the measurement found (a BOUNCED branch
whose finisher finished, NOT QUEUED, commits no report describes) each get an owner above. The survey still reads
DECISION for a branch a finisher answers (`finisher_answers`: its review findings, or a branch the planner continues)
and for a finished branch whose tip is past its report's head (`lane_closes`: the landing lane closes it, 8.3);
`prune_worktrees.parked` is the one meaning, a DECISION row neither of them owns, or a branch an abandon record ends.
The survey carries it on every row (`parked`), and the chooser gives a `decide` unit those rows alone
(`next_unit.triage`; 7.5, **The `decide` unit**).

**TURNED BACK.** A branch whose READY report a lane turned SPLIT: dropped because it conflicts with the base alone
(7.2), named by a red train's search (`locate`), dropped by the build's audit pre-check, a member of a released train
parked with commits of its own that it takes (**A parked train's own commits**, below), or found red at its head by
the train lane's READY stamp with a red the branch brought (5.2: a finding names a path it changes). Its implementer's
work is
done; a lane stopped it. A refusal at enqueue turns no member back: the refused train stays a train (**A refused train
stays a train**, below), STOPPED, and the refusal finisher fixes the train's own branch. A turn-back is read from what
the lane wrote, never from prose: `train.turn_split` is the one writer of a turn-back, and it appends one of five
headings, which `reports.is_turn_back` alone reads: the closed vocabulary `reports.TURN_BACKS`
(`## Train merge CONFLICT`, `## Train gate RED`, `## Train audits RED`, `## Train PARKED`) and the stamp's
`## Ready stamp RED at <tip12>` (`reports.STAMP_RED`, written by `reports.stamp_red_heading`: it names the head, so the
stamp's mark is an ensure); a SPLIT report whose newest such heading stands (`Report.turned_back`, `turn_backs` the
count) is TURNED BACK. An implementer's own SPLIT
carries none and stays the wave planner's. The planner neither plans nor counts it: `reports.unfinished` is false for
it (so are `planner_continues` and the survey's `finisher_answers`), and `plan_wave.plan_held` waits on its notes
("TURNED BACK"); `next_unit.triage` reads DECISION rows only, and a TURNED BACK row is none. For the in-flight rule it is
a READY branch: its members hold work.

Its owner step is one rule, `jobs.turn_back`, over the job records: START when the turn-back has no job, WAIT while a
job of the branch is alive (or dead with no result: 8.2 resumes it), CLOSE when its job returned DONE, PARKED when it
ended BLOCKED or PARKED, or when the turn-back stands at a head whose earlier job returned DONE (a train turned back,
unchanged, what a finisher called fixed), and when the report carries `TURN_BACK_MAX` (3) turn-backs with no landing
between them: the lane starts no finisher after the second, since a fix a train turns back again twice is a judgment's.
A job registered and never started is STARTed again, never waited for. One job per turn-back: `tb-<branch>-<head12>-<n>`,
the head the report describes and the count of its turn-backs, so a report the lane wrote READY and a train turned
back again gets a new job. The survey reads PARKED as DECISION, the `decide` unit's, and so is a TURNED BACK branch
with no worktree to start its job in (its why says so). The review lane STARTs it in its tick, so only where the
lane's finishers start: in ACT (the driver's OBSERVE cycle is the landing tick alone), under no stop, with the quota
line's `go`, for its own account (another account's branch reads OTHER ACCOUNT), and within its MAX_AGENTS, which
counts the lane's finisher jobs alive (`jobs.lane_finishers_running`: turned-back and red-gate); it takes them after
the conflict and findings finishers and before the reviews. A report that cannot be read, or that does not carry the
turn-back the survey read, is said and skipped, never an end of the tick (`reports.read_text`, the one reader of a
report's text, reads an undecodable byte as U+FFFD). The
brief is the lane's own record: the report's newest turn-back section verbatim (the base and the files in conflict, or
the train, the probes and the gate log that named the branch, or the parked train's own commits and how to take
them) and, for a merge conflict, the conflict brief against
`origin/main` (`land_lane.py conflict-brief`); the agent fixes the branch, pushes it, runs no whole gate and returns
through `jobs.py finish`. The job runs `cobol-finisher` (on the light model when the conflict is mechanical, as a
conflict finisher does) for at most the state's deadline per start (8.2). Its close is 8.3's: READY at the new tip,
ungated and with no stamp there, so the train lane stamps it (section 5.2) before a train carries it.

**A refused train stays a train.** A released train is one branch to the landing. A landing check's refusal (exit 6:
DEVLOG, register, diagnostic prefix, retired names, code reads, edges, comment history, the conformance suite; or NO
ENTRY) STOPS it like any other branch, and nothing dissolves it for the stop: its report, its members' reports, its gate
record and its review stand. Every exit-6 stop is the review lane's: it starts ONE refusal finisher on the stopped
branch, the train's own branch for a train, briefed by the attempt's verdict line and the refusing check's own lines of
its log (`enqueue.refusing_output`, `review_lane.refusal_brief`; a refusal that ran no check has its verdict line alone),
and collects the attempt. The finisher's commits close as every finisher's do (section 8.3): a gate when no GREEN record
covers the new tip, the new commits reviewed, then the landing lane lands the train. A finisher that ends with the head
unchanged is started once more; the second exhausts the stop's recovery (section 8.2): a REFUSAL hold, and for a
released train the PARK (`train.park_released`: the members that take the train's own commits turned back, then its
report shelved `.red` under `## Parked`), so the train carries no member (`lane_import.carried_by_trains`) and the planner offers
each member not turned back, at the tip the train merged, to the next train. A park is the only end of a GREEN train
short of `main`. No refusal finisher starts under a stop file, in OBSERVE (the driver's
cycle is the observing landing tick alone) or above the quota line: the review lane's own guards. The park writes no
journal event: the train's journal ended `finished` at its release and the landing tick is its one writer, so the hold
(`review_lane.py status`, the account's mail) and the report's `## Parked` section record it.

**A parked train's own commits.** A train's OWN COMMITS are the non-merge commits reachable from the train's tip (its
local branch and origin's copy, `train.train_tips`) and from neither its build's head (`**built:**`) nor `main`: a
finisher's fix, a DEVLOG stamp, made on the train after its build. They exist on no member's branch, so deleting the
train's branch deletes them; `train.own_commits` is the one reader of them, from git. A park of a train that has own
commits turns each member that takes some back BEFORE the report is shelved: the member's newest report turns SPLIT
under `## Train PARKED`, whose record names the train's branch, its head, how the member takes them and each commit
(sha and subject). It is TURNED BACK, so the review lane's finisher job owns it with the lane's own brief. Who takes
what is one rule, `train.parked_takers`: a train of one member gives it every commit, to MERGE (the train's branch
contains the member's tip; the stamped DEVLOG entry comes with it and keeps its number, and the next stamp folds into
it: `devlog.own_entries`, `fold_into_own`); a train of several gives each member every commit that changes a path it
changed against the train's base, to CHERRY-PICK, a commit that changes two members' paths to both, a commit that
changes no member's path to the first member, so no commit is left behind, and a DEVLOG stamp to nobody (each member
keeps its own pending entry, which the train that lands it stamps). A member whose tip moved past the tip the train
merged is turned back the same way, at its newest report. The park is an ensure, the members first and the shelving
last, so a tick that dies between them leaves a live train whose next park completes it; a member that takes commits
and whose newest report is neither READY nor already turned back under `## Train PARKED` stops the park (TrainError
NOT_READY): nothing is shelved, and the review lane's next hold parks it again, saying why. A train with no commit of
its own turns nobody back. The recorded case: a train of one member whose review finisher and bounce finisher committed
on it after its build (five commits) was dissolved with its member offered at the tip the train merged, and the five
commits were on no member; the replays (`scripts/selftests/orchestrator/train/test_train.py`) park a planted train of
that shape (the member turned back with the five commits, the train's branch kept until the member's report is READY
at a tip that contains them, then deleted), a train of two members (each member's record names the commits that
change its paths) and a train with no commit of its own (parked as before).

**A train that is over is SHELVED.** A train's branch whose train report is shelved (`.red`: a RED train, or a
released train parked) and that no live report names (`train.shelved_branches`) reads SHELVED: terminal,
since nothing lands it and its members ride later trains on their own branches. A train whose own gate read RED
(`train.red_trains`, by any account's journal) is over whatever report names it later: its members went to its
remainder train, the trains of its split and their own branches, so a finisher that takes its branch whole and reports
it cannot revive it, and a member never lands a second time inside its parent. `prune_worktrees.py --apply` deletes it
once idle (the chooser's housekeeping runs it, `next_unit.housekeeping`), but never while a member's newest report is
turned back under `## Train PARKED` naming it (`Row.takers`, `Report.parked_by`): the row's why names those members,
and the housekeeping does not count it. The recorded case: three train branches whose reports were shelved at enqueue
read DECISION, a question for no owner (`test_train.py`).

**A train that is over closes its pull request.** A train whose report is shelved (`.red`: a RED train, or a
released train parked) is over: no lane gates, reviews or lands it, and its members ride later trains on
their own branches. Its pull request must not outlive it, because an open pull request owns the DEVLOG entry it adds.
`enqueue.open_predecessors` reads every open pull request into main as a predecessor that will land, so a branch that
carries that entry, or a pending entry of its title beside another (a member's next train, which carries a second
member), ends `enqueue.py land` exit 15, PREDECESSOR QUEUED, and `land_lane.predecessor_free` holds it while that pull
request is open: for ever, since no lane lands it. So the landing tick closes it (`land_lane.close_shelved_trains`,
right after the queue watch, on the facts the survey read): each open pull request into main whose head branch is a
train whose report is shelved and that no live train report, pending or released, names (`train.shelved_branches`) is
closed with a comment naming the shelved report (the `close` effect: `gh pr close`). GitHub's own state is the record:
a closed pull request is not among the open ones the survey reads, so the close is an ensure, whichever account's tick
reaches it first. One in the merge queue is left and said; the queue's outcome is read on a later tick. Whatever holds
the tick's landings holds it (HALT, a stop file, OBSERVE: section 9.2): nothing is closed and each one is said, and
facts GitHub did not give close nothing. A close that fails is said on every tick and tried again on the next, and the
tick that acts writes the closes that failed to `<coord>/land-lane/unclosed-prs.json`, which `lane_health` prints with
⛔ (section 10). The recorded case: a released train of one member ended with its report shelved and the member READY
again, and its pull request stayed open for hours, owning the stamped entry that the member's own pending entry is
titled by; `close_shelved_trains` closes it on the first tick. The close deletes no branch (`gh pr close` without
`--delete-branch`): the branch reads SHELVED (above), and only `prune_worktrees.py --apply` removes it, never while a
member still takes the train's own commits.

**A bounced branch is the review lane's.** The landing lane's queue watch classifies each merge-group red that removes a
pull request it queued (`classify_bounce`) and re-queues a red of a pipeline class once. Every other end of the watch
at a red (a class it does not re-queue, a second red of a landing it re-queued, a re-queue that failed or did not take,
too many red cases at once) is a BOUNCE stop, read by one rule (`land_lane.bounce_stop`): the survey reads the branch
BOUNCED, its pull request is not DIRTY and no conflict with a queued entry is foreseen (both the conflict finisher's),
the branch's latest landing attempt queued it at the head the branch still stands at, and that attempt's watch ended
at the red it recorded last. The review lane starts ONE finisher per head for it, a train's branch as any other's and
fixed on the train's own branch, briefed by the bounce's own record verbatim (`review_lane.bounce_brief`: the attempt,
the watch's last reading, each red's run, removal, class, why and act, and the failed run's results in
`TestResults/ci-bounce` with the run their provenance marker names). Starting it collects nothing: the ENQUEUED
attempt's leads and landing record stay the enqueue unit's. Its recovery is the refusal finisher's (section 8.2): once
more where the first ended with the head unchanged, then a BOUNCE hold, which parks no train: a train dissolved for a
red its Windows gate cannot see would be built, gated, reviewed and bounced again, so it stays held, a train, for the
enqueue unit or the operator to re-arm (`land_lane.py rearm`) once the cause is gone. A red HELD for its cause's fix
(`HOLD_BOUNCE`) waits for that fix on main: the operator's alert, no finisher. What is left to the enqueue unit
(`land_lane.agent_work`) is a BOUNCED branch whose watch ended at no red: a required check that failed on the head
before the queue took it, or a pull request the lane did not queue at that head.

### 7.5 Two branches that carry one note: the rule of evidence

The planner's part is its own rule (a live branch whose report names a note holds that note). When two
branches carrying one note exist anyway, which one goes on is decided by `landing_states.prefer`, a pure function of
recorded evidence, never by a unit's reading. The order, first difference wins:

1. a review stamp CLEAN that covers the tip;
2. a GREEN gate record at the tip (`enqueue.tested_locally` against origin/main, its default base, the one reading
   `close_tip` makes too: a record of an earlier commit counts only when every commit since is main's or
   register-only; `prune_worktrees.green_at_tip`);
3. a finished report (DONE) whose head covers the tip, then a READY stamp (5.2);
4. the older report.

A commit past the report's head is never evidence against a branch: `close_tip` (8.3) gates and describes it. The
branch that loses is HELD (no agent, no gate, no train) until the winner lands, and only then abandoned, by the lane,
with a record that carries both branches' evidence rows; if the winner is parked or abandoned first, the held branch
goes on. `abandon` (the one writer of an abandon record, used by the lane and by the `decide` unit) refuses to abandon
a branch that `prefer` ranks above a live branch carrying the same note, unless the owner's words are passed
(`--owner "<words>"`). The `decide` unit keeps PARKED subjects only, and it starts an agent through a job (8.1,
`jobs.py decide`), so it takes the worktree's lease like every lane (9.1). The recorded case: a `decide` unit abandoned a branch with a CLEAN
review and a GREEN gate at its head in favor of a branch with no report and no gate, for a reason the abandoned
branch's own report contradicted; `prefer` reads rows 1 and 2 and keeps the first.

**The hold.** The survey's last rule before the owners (`prune_worktrees.hold_rows`) reads, for each note, the live
branches that carry it (`notes_carried`: the report's lead while that note is open, or with no report the open notes
the branch's own commits name, `own_named` over `Ancestry.own`: its first-parent line beyond main, merges aside, so a
branch merged into it lends it none of its notes; a train carries none, its members having been weighed before they rode; a LANDED or
abandoned branch is not live). Where two carry one note, `landing_states.holds` ranks them by `prefer`: the first that
is not parked goes on (a parked branch goes nowhere, so it holds nothing), and it holds every carrier it outranks but a
branch an agent, a job or the queue has (IN FLIGHT, ENQUEUED: `UNHELD`; a branch whose job is alive, `Row.job`, whatever
its state reads) and a branch one of whose tips contains the other's (one line of work: the one lands through, or
before, the other). A branch whose hold is recorded while it is unheld (an agent took it up after the lane recorded the
hold) cannot win: it goes on under its agent, and its record stands, so two branches never hold each other. A held row reads HELD, a row of the states table
(7.4), its why naming the winner, the note and both evidence rows. HELD is one question every starter asks,
`landing_states.held` over the survey's rows: the landing lane's landings, retries and re-arms, the jobs step's gate
(`jobs.subjects`) and its recovery of a dead job, the review lane's agents, the train lane's riders and its READY
stamps (`train_lane.offered`, the one test of both lists the lane starts work from, its real `ready` and `unstamped`
effects, offers only a branch whose row reads READY: a stamp runs the audits and the preflight in a gate slot, so a
held branch gets no stamp, and the tick says it once however many of its steps read the lists), the planner's finishers (`plan_wave` waits on the held branch's
unit, naming the winner) and the queue watch, which re-queues no held branch (a held branch's red or its pull request
out of the queue is recorded and said, never re-queued). A mark starts nothing, so it asks none of this: the member a
red train's search names is marked from the train's record, held or not (section 4), and its finisher job, the review
lane's, starts when its hold ends.
For the in-flight rule a held branch is idle (`inflight.IDLE_STATES`): nobody works on it, so it holds no member.

**The record and the end.** The landing lane's `step_held` (every tick, every mode, never fatal) records each hold of
its own account under `<coord>/land-lane/held/<branch>.json`, so a hold stands whatever the order says later: the
survey keeps a recorded hold while `landing_states.hold_step`, over its winner's reading and whether the held branch
still carries the hold's note, says HOLD (the winner goes on) or ABANDON (the winner LANDED, or the note it carries
did). RELEASE (the held branch carries the note no more, `prune_worktrees.carries_note`: its own report leads another
note, or with no report its own commits name it no more and it did not land; or the winner parked, abandoned, or gone
with the note open) ends it: the lane drops the record and the branch reads its own state again. In ACT (no stop, not
OBSERVE) each branch whose step is ABANDON is abandoned through the one writer, its record carrying the hold's two
evidence rows as the hold recorded them and the held branch's evidence read at the abandon (`at the abandon:`); the
branches one winner held are abandoned together, so the refusal does not weigh them against each other. An abandon
record the lane wrote for a hold (`landing_states.hold_abandon_why`, read back by `hold_abandon_note`) whose note its
branch carries no more ended nothing: the survey reads the branch's own state and names the record `unsupported`, and
the next acting tick withdraws the record and says so. A record the `decide` unit or the operator wrote is theirs, and
stands. The replay (`test_held.py`): a branch held for a note while it had no report, whose own report leads another
note by the time its winner lands, is released and not abandoned, and an abandon record of that hold is withdrawn. The
lane keeps the record of a branch a job has, and an abandon record does not end such a branch under its agent.

**The one writer.** `land_lane.abandon` writes `<coord>/land-lane/abandoned/<branch>.md`
(`landing_states.abandon_text`: the branch, the word ABANDONED, who and why, then the evidence rows the decision read).
It refuses another account's branch, and one `prefer` ranks above a live branch carrying one of its notes unless the
owner's words are passed. The `decide` unit and the operator reach it through `land_lane.py abandon <branch> --why ...
--by ...`, which refuses a survey older than SURVEY_MAX_AGE_MIN. A branch the record abandons reads DECISION, its why
naming the record, until `prune_worktrees.py --apply --abandon` removes it. `prune_worktrees.abandon_records` reads the
lane's record of a branch (the file of its slug whose first line names it) and, for the planner and the chooser, a
kb/Work note's line; the survey reads the lane's records alone, the register being two seconds of reading. The replay
of the recorded case carries it on (`scripts/selftests/orchestrator/landing_states/test_held.py`): the branch with no
report and no gate reads HELD where the lifecycle alone reads a DECISION a finisher continues, nothing starts on it,
the winner landing abandons it with both rows, and the winner parked or abandoned first lets it go on.

**The `decide` unit.** Its subjects are PARKED rows only: `next_unit.triage` gives it a DECISION row the survey reads
`parked`, never one a finisher answers (`finisher`), the landing lane closes (`lane_closes`) or a job has
(`job_holds`), and it never chooses between branches that carry one note (the rule of evidence did, and the survey
holds the lower one). Each of its answers changes the row's state: LAND (`enqueue.py land`), ABANDON (`land_lane.py
abandon`, the one writer) and FINISH, which is a job. `jobs.py decide <branch> --brief F` (`jobs.start_decided`, the one
start of a `decide` job; `jobs.py register` takes none of the roles the lanes start, `jobs.LANE_ROLES`) refuses a branch
the fresh survey does not read parked, one whose report names no head, since the lane could close nothing for it, and
one whose job at the same tip already ended (its prose is the answer); it registers
`decide-<branch>-<tip12>` (an ensure: one job per decision at a tip) with the finisher's command, the branch's worktree
(where none holds the branch, one made before the registration and born leased to the job, the branch checked out
where it stands: 9.1, **A writing job never starts without its worktree**) and tip, a deadline per start of a
finisher's (the TURNED BACK row's), and a brief the lane writes around the unit's words (the job it returns through,
never the report's head), and starts it. The job is the decision: from its
registration until the lane closes its DONE it has the branch (`jobs.holding`: the branch's newest job, with no outcome
and alive or resumable, or a `decide` job whose DONE is not yet closed), so the survey reads the branch IN FLIGHT
(`prune_worktrees.job_rows`: the planner holds its notes, no hold weighs it) and the chooser, which reads the job
records itself because the survey it reads may predate the job, neither asks a unit about it nor puts it to the
operator. The jobs step resumes it dead (8.2) and closes its DONE at the tip, moved or not, once (8.3): gated and
written DONE, so a stale branch goes back to review, or written READY when a lane turned the branch back. A job that
ended BLOCKED holds nothing: the branch is the unit's again, asked anew at a new tip, put to the operator at the same
one. A `decide` job's DONE that names no worktree holds nothing: the lane could not read the branch it would close. The
replays (`scripts/selftests/orchestrator/jobs/test_decide.py`): a dead conflict finisher's branch, one merge commit past
its finished report's head, goes to the lane's close and to no `decide` unit; the `decide` unit of the recorded
DECISION class, its answered row a FINISH job registered during the unit, leaves that row the job's, not a question for
the operator; a FINISH that pushed past the head and ended BLOCKED is closed for nobody and asked about again.

## 8. Jobs: the lane supervises its agents (W9)

### 8.1 The job record

A job is `<coord>/jobs/<id>.json`: the subject, the role, the worktree and its lease, the brief, the head at the start,
the runner's pid and when that process started, the agent's process the runner started, the open claim of the next
start (8.2), the agent's session id, a heartbeat the runner writes each poll, the resumes so far, the outcome, and
the facts of what happened to it, each with its time (`facts`, section 10.1). A job the lanes read no more leaves this
directory for the retired store (8.4).
There is one shape for every role. `scripts/orchestrator/jobs.py` holds it (`register`, an ensure on the job id, read
and created in one step under the record's lock, so of two starters that register one id at once the second gets the
first's record; `beat`; `finish`, the agent's DONE or BLOCKED with its prose and the worktree and branch it actually
worked in; `update`, the one writer of a field after the registration, which re-reads the record under that lock). The
record names the account
that registered it (`owner.mine`): only that account's jobs step resumes it, as each account's lanes act only on their
own branches. A job that carries its agent's command (`argv`, `cwd`, `deadline_min`) is one the lane starts and resumes:
`jobs.launch` writes the prompt beside the record and starts `jobs.py run` detached, for the first start
(`jobs.start_registered`, `jobs.py start <id>`) and every resume alike. Every agent a lane starts is such a job: the
review lane's reviewer and its conflict, refusal, bounce and findings finishers (roles `reviewer`, `conflict`,
`refusal`, `bounce`, `findings`: `review_lane.launch`), a turned-back branch's finisher (7.4), a red gate's at the
lane's close (8.3), `main`'s, which the review lane starts for MAIN RED from the train lane's record (`main-red.json`,
4.1), the `decide` unit's of a parked branch (7.5) and the enqueue unit's of a landing stop (role `stop`,
`units/enqueue.md` step 4). A finisher a hand registers with its agent (`jobs.py register --agent`) is one too, and
returns through `finish`: one of a review lane role is not the review lane's (`review_lane.agents` reads only the jobs
whose exit is their result). A hand registers the job BEFORE it writes the brief
and starts it AFTER, under an id it chooses that names the brief (`<role>-<branch>-<tip12>`, the form of the lane's own
`decide-`, `red-` and `tb-` ids), so a session that dies between the steps leaves a job the lanes read, never a brief no
job owns: a registered job nobody started is DUE (8.2), and its start is said and counted until its brief exists. A job
binds its agent to its subject by REGISTRATION, never by a prompt's text: the dispatch registers an implementer job for
each group it renders (`make_dispatch_specs.py`, or `jobs.py register` by hand) naming its scratch directory and no
command (the dispatch starts its agent; the lane neither starts nor resumes it), and `progress.py` reads that
directory's acts and the job's heartbeat as the group's, so a group whose job is alive is never NOT STARTED, wherever
its scratch sits and however its prompt is worded (the recorded case: a wave's three hand-dispatched groups, reported
NOT STARTED while they worked).

**One field rule.** A fact a rule or a reader reads after the start is a field of the job, never of a record beside it:
a review's `round` and its `findings` file; and, for a job whose exit is its result (`ends_at_exit`: the review lane's,
whose agent ends with its result line and never calls `finish`), the end its runner records (`rc`, `end_head`, the
`verdict` its findings file holds, and `end`: STALLED past its deadline, STOPPED by a loop stop, DIED for a run adopted
dead) and the lane's marks of an ended job (`published`, `judged`). Such a job ends ENDED, never DONE: the review lane
judges it, and a close answers it only when it ENDED with the head moved (8.3, `jobs.exit_answer`). So is the
worktree's lease of a start (`lease`, the id its runner presents, beats and gives back, section 9.1) and why a start
was refused (`refused`, naming the holder). An input only the prompt reads (the report, the previous head, the label, a
restart) stays in the brief.

**One runner.** `jobs.py run` (`jobs.run_job`) is the runner of every job: it runs the agent's command with the prompt
on stdin and the loop-session mark of every agent the loop starts (`COBOL_LOOP_UNIT` = `jobs.LANE_UNIT`: the agent
answers no inbox, arms no watcher and loads no skill), beats the heartbeat each poll and records the end
(`jobs.end_start`). It is the one holder of the start's worktree lease (section 9.1, the job runner's take): it presents
the lease to its agent, beats it each poll, and gives it back once the agent has exited, whatever the end. It holds the
one copy of the deadline rule: an agent still running `deadline_min` after its start is ended, and a job whose exit is
its result is then ENDED with `end` STALLED; any other is left with no result, for its recovery (8.2). A lane job's
deadline is its state's row of section 7.4 (`landing_states.STATES`, read by `review_lane.deadline_min`): 90 minutes for
a reviewer, 240 for a finisher. A loop stop ends the agent of a job whose exit is its result (`end` STOPPED, and its
lane starts it again); any other job's agent runs on to its result.

**The review lane's run records are adopted once.** A run record (`review-lane/runs/<id>.json`) is the review lane's
record of an agent that is not a job, with a runner of its own (`review_lane.py run <record>`, a verb this code does not
have). `review_lane.adopt_runs`, run by each review tick before it judges and by the jobs step before it recovers,
registers each record's job under the run's id (its command, its prompt as the brief, its log, its ceiling as the
deadline, the account of the survey row that owns the branch), records the end the record holds, and removes the file. A
run with no end stays alive under its own runner: while `coord.runs_python` reads that runner running its record, the
adoption beats the job, so it is never resumed beside its agent. That runner's end is read from its record: the runner
writes its end there when its agent exits, through `land_lane.update`, which writes a record it does not find, and the
next adoption records that end on the job and removes the file again; a runner gone with no end leaves the job dead, and
`jobs.recover` resumes the agent's own session under the lane's preamble. The directory goes once it is empty and no
adopted run's runner runs. No reader reads a run record: the driver's paths, the stall detector, `agent_work`, `status`
and the close read the jobs. The replays (`scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py`, from the live
directory's records) hold it: a live and an ended record of every kind read after one tick as jobs with the same alive
and ended subjects, no run file left and no second agent for a live one, an end the old runner writes after the adoption
recorded, a runner gone resumed; and every reader gives the answers the run-record readers gave over the same directory.

### 8.2 Alive, dead, resumed

A job the lane starts (it carries its agent's command) is alive while it has no outcome and its runner stands
(`jobs.runner_stands`: the recorded pid is a running Python whose command line names the job, started when the record
says it was), whatever its heartbeat's age: a host that slept, or a lane that did not tick, for longer than
`HEARTBEAT_MAX_S` leaves the runner and its agent at work, and a resume beside them would be a second paid agent in one
worktree. Any other job (an agent a session dispatched, which beats for itself) is alive while its pid is alive and its
last act is under `HEARTBEAT_MAX_S` (30 min) old. A job that carries its agent's command and never started
(`jobs.started`: no runner's pid, no start's log) runs no agent and is not alive. Such a job
is DUE once `DUE_GRACE_S` (120 s) passed since its registration, its registrar's time to start it (`jobs.due`), or at
once when its worktree refused its start (`refused`: an operator's hold on it, or another holder's live lease, section
9.1): the review lane's START starts it (`review_lane.due_starts`, `jobs.start_registered`, an ensure), within its
MAX_AGENTS, under no stop, in ACT and with the quota line's `go`, a start that fails said and counted, never an end of
the tick. A refusal is no failure: said once per cause, asked again each tick, and the job takes no agent slot while it
waits. The lane's free slots count starts: a candidate whose worktree refuses its start, or that is left for the next
tick, takes none, and the next candidate is tried. A due job the lane moved past is never started: one a newer job of
its subject replaced, or whose head is not its branch's tip (`jobs.overtaken`), is ENDED OVERTAKEN by the review lane's
tick (`jobs.end_overtaken`, journaled `job-overtaken`), and counts as no attempt of anything.

**One start runs one runner, and one runner one agent.** Every start, the first and each resume, is claimed under the
record's lock before anything is spawned (`jobs.claim`): a job that ended, whose start another starter claimed, or that
was started since it was read is not started. The start's record completes the claim (`jobs.start_recorded`), or the
runner's own first act does (`jobs.take_start`): a runner of a job with an outcome, or of a start another runner took,
starts no agent. The runner records its agent's process on the job at the spawn (`Job.agent`: the pid and when it
started). However its loop ends other than at its agent's exit (an exception, or its lease gone from the worktree's lock
on `LEASE_MISSES` polls running), the runner ends its agent's process tree and writes why on the job; it records no end,
so the job is dead with no result.

A job dead with no outcome after a start is the lane's to recover, in the tick that sees it, unless an operator
holds its worktree (below):

1. An agent of the job's last start that outlived its runner is ended first (`jobs.end_agent`: its process tree, read
   with its start time so a stranger on a reused pid is not it; journaled `job-agent-ended`). While it stands, nothing
   is resumed and nothing is parked.
2. The lane reads the worktree: the commits since the job's start head, and whether the tree is clean.
3. It starts the job again (`resumes` + 1, at most 2): the same brief under a preamble the lane writes (the commits the
   dead agent made, the tree's status, "continue from here"), resuming the agent's own session when its id is known.
   The new runner goes on under the job's own lease (section 9.1, a job's resume rule); another holder's live lease of
   the worktree refuses the resume, which waits: not resumed this tick, no resume counted, not parked, said once per
   holder.
4. After the last resume fails, the subject is PARKED with the job's logs.

**An operator's hold starts nothing.** A worktree an operator holds (a `git worktree lock` whose reason begins `HELD`,
the hold `worktree_lease.hold_of` reads and `prune_worktrees.py --holds` lists, on top of the lock or under the leases
nested over it: `jobs.operator_hold`) is the lanes' to leave alone, whatever the job's role, a reviewer's included: a
reviewer on a held branch is the lanes acting on it too. The jobs step reads the hold before the steps above: a dead job
on a held worktree is not resumed, no resume is counted and it is not parked, and the hold is said once per hold, in its
own words (`jobs.recover` reads "held"). Every start reads it first, before the worktree's lease is taken
(`jobs.launch`), so a first start is refused the same way and a held worktree's lease is never taken. Every reading of
how the job stands calls it held by the operator, never dead or stalled (`jobs.standing`: `jobs.py list`, the close's
wait, a turned-back branch's WAIT, the review lane's status). When the operator lifts the hold, the next tick applies
the rule above: the job is resumed at its commits, then parked. A hold is the operator's and ends when the operator
lifts it; a lease is a lane's own holder and ends with its process.

**A job that waits is told as waiting.** To the steps that act, a job with no outcome that is neither alive nor held is
DEAD: the jobs step starts or resumes it (`jobs.standing`, the word `recover` and the close read). A line that tells a
person of the job says what it waits for, through the one reader of a job for such lines (`jobs.narration`: `jobs.py
list`, the review lane's plans and its status): `waiting for its worktree (<the refusal's own words>)` for a start its
worktree refused (`refused`: another holder's lease, or the operator's hold), `registered, not started` for a job that
never started, and DEAD only for one that ran and whose runner is gone. The review lane's tick lines say `is running`
of a job that is alive or dead (the jobs step resumes a dead one in its tick) and `is not running: <what it waits
for>` of the others (`review_lane.at_work`), so a finisher that waits for a leased worktree is never read as one at
work.

A job whose agent died after a commit (a merge of `main`, a fix) is therefore resumed at that commit by the lane within
one tick, not read as an undescribed commit for eight hours. `jobs.recover` is the step; a job that carries its agent's
command (`argv`) is started again through `jobs.py run`, which writes the heartbeat each poll and resumes the agent's
session (`jobs.agent_argv`: the `--session-id` the lane gave the first start becomes `--resume`, else the session the
agent reported). A job past its deadline is ended by its runner (8.1): one whose exit is its result is ENDED
STALLED, and any other, dead with no result, is the lane's to recover, then PARKED. A dead job whose branch the survey
reads HELD (7.5) is not recovered: it waits, untouched, for the hold's end.

The review lane's jobs end at their agent's exit, so what follows an end is the lane's rule, not recovery, read from the
jobs alone: a review that ENDED with no verdict is started again in the same round (the lane first mends a cut-off
append of its findings file), and two at one head are a hold (`ATTEMPT_LIMIT`); a CONFLICT finisher that ended with the
head unchanged is a hold; a REFUSAL, BOUNCE or FINDINGS finisher that did is started once more at the same head, and the
second exhausts the stop's recovery: a hold (`review_lane.plan_stop`, `plan_findings`; a FINDINGS hold hands the branch
back to the planner). One a loop stop ended (STOPPED) is started again however often it came, and an adopted run read
DIED counts as one that ended. A released train's REFUSAL hold parks the train; a BOUNCE hold parks nothing (section
7.4). A review lane job its recovery PARKED at the head it started at is the hold of its kind at once, naming the job
and its logs, and no third agent starts: a reviewer's branch, like a stop's, is then the enqueue unit's (its holds,
`review_lane.agent_work`), since a review its agents cannot finish is no judgment on the branch. A finisher PARKED after
it moved the head leaves a tip no lane closes (`jobs.ended_short`), and the survey reads the branch parked. The survey
reads a lane job like any job of its branch: one with no result has the branch (`jobs.holding`: a parked branch reads IN
FLIGHT, and no unit is asked about it), and a lane finisher that ENDED after a BLOCKED or PARKED job is the branch's
newest finisher job (`jobs.ended_short`), so its tip is the close's again. A resumed reviewer whose agent died
mid-append finds its findings file torn at the last line, which every writer refuses: it ends with no verdict, and the
round starts again mended.

### 8.3 The lane closes a job and writes the head

An agent returns a result file (`DONE` or `BLOCKED`, and prose); it does not edit the report's header. The lane closes
four kinds of subject (`jobs.subjects`, `jobs.main_subjects`). A finished report's subject whose tip is past its
report's head, whoever moved it: the lane gates it itself (step 3) and writes it DONE. A TURNED BACK branch whose
finisher job returned DONE: closed at its tip whether or not the tip moved, never gated alone (step 3 is skipped: the
train is the gate of a READY branch), and written READY. The branch of a `main` job that returned DONE (4.1), this
account's: closed at its tip and written READY, never gated alone, as a turned-back branch is: the train of it alone is
its gate, and a gate at the close would gate one tree twice; with no stamp at that tip, the train lane stamps it
(section 5.2) before its train carries it. It has no fix-lane report before the job, so the close writes the first one
(`jobs.main_report`): the lane writes it, in the reports directory, named `w0main<base12>-<lead>-report.md` (wave 0,
since no wave dispatched it; the base keeps two reds' reports apart), its header the status, `**branch:**`,
`**worktree:**`, `**base:**` (the record's base), `**account:**` (the job's: the owner rule reads it, so the job's
account trains it) and `**lead:**`, the note the finisher filed: the lowest kb/Work id whose note the branch adds since
the base (`kb/Work/PB<n>.md`), else the lowest whose note it adds a finding beside (`kb/Work/PB<n>/...`), read from git
(`jobs.main_lead`). A DONE whose branch adds no note since the base is PARKED (`ended_short`): nothing names its report,
and the red is the account's again. A branch whose newest job is a `decide` job that returned DONE (the `decide` unit's
FINISH of a parked branch, 7.5): closed at its tip whether or not the tip moved, gated like the first and written DONE
(READY and ungated when a lane turned it back), once: the lane marks the job closed (`jobs.close_job`), and until then
the job has the branch. A branch whose newest finisher job is one of the review lane's (its exit is its result: ENDED,
never DONE) that ENDED with the worktree's head past the head it was given, by its own commit or by anyone's
(`jobs.exit_answer`), is closed the same way, whatever its exit code and whatever its report reads: the review lane's
findings, conflict, refusal and bounce arms read a branch only at the head their finisher was given, so the close is
the one step that takes that tip, and a report left unfinished or already naming the tip (an owning session that
committed the fixes itself and wrote its report WORKING at that head) must not leave it to nobody. A
finisher that ended at the head it was given is no such answer: the review lane starts it once more, then holds the
branch. A branch the survey reads HELD is none of them (7.5: no gate while the branch holding it goes
on), and nor is one it reads carried (7.4: a carried row is its carrier's): its tip past its report's head is not
published, gated or written, and the DONE of its job stays as it is until the carrier lands (the branch reads LANDED,
and the DONE is closed as landed) or carries it no more (the close goes on as before); the step says so once per tick,
with the row's own why. An abandoned branch is closed for nobody, and a LANDED one is published, gated and written for
nobody: the DONE of its job that worked on it in its own worktree is closed as landed (`jobs.Subject.landed`), once, so
no later subject of the name reads it as its answer. Nor is a branch whose newest finisher job ended BLOCKED or PARKED
(`jobs.ended_short` over `FINISHER_ROLES`): its agent stopped short of DONE, so the tip it left is no DONE of anyone's;
the survey reads it parked (`Row.ended` keeps `lane_closes` false), the `decide` unit's until a newer job answers it.
The job a close answers is the subject's newest finisher job when it returned DONE and is not closed (`jobs.answered`):
its prose alone is the report's `## Finisher`, and the lane marks it closed. A subject whose worktree or tip cannot be
read is said, never closed in silence. For each, `close_tip` runs:

1. No job has the subject and no live lease or lock holds its worktree: otherwise wait for it. The close waits for the
   newest job of the subject (on its branch, on the branch its report names, or in its worktree) without a result that
   is alive or that the lane starts or resumes (`jobs.RealClose.holder`, read by `RealClose.live`), since its agent
   commits in the worktree while it runs: the close never publishes or gates a finisher's half-done commit beside it.
   It then waits for a live lease or lock of the worktree, naming its holder (`jobs.lock_holder`: a train's, an
   implementer's, a hand's, an operator's hold); a stale lease holds nothing, and the gate the close starts takes it
   over (section 9.1).
2. The tree is clean. A tip with nothing to land (`subject.nothing_to_land`, the survey's LANDED rule, read at
   the tip the close found, which the survey's row read at the tip before cannot know) is closed as landed there: no
   publish, gate or write, and no READY for a train to gate an empty diff. A finisher that found its branch's work
   already on main and merged main, or a finisher whose merge of main dropped a duplicate entry after its branch
   landed, is answered this way, and the branch is never gated or reviewed again. Otherwise the tip is pushed
   (`publish`, as now).
3. A GREEN gate record covers the tip (`enqueue.tested_locally` against origin/main, its default base, as the rule of
   evidence reads it: a record of an earlier commit covers the tip only when every commit since is main's or
   register-only, and where origin/main cannot be read none does). If none does, the lane gates the worktree itself,
   the way it gates a train (a detached gate, read back, started by the train lane's one launcher
   `train_lane.launch_detached_gate`). It presents no lease: step 1 read nothing holding the worktree, so the close
   holds none to hand over, and the gate takes its own `gate` lease (section 9.1). Every call of the launcher binds to
   its signature (the drift case of `scripts/selftests/orchestrator/jobs/test_job_lease.py`). A gate that ended BUSY, another holder's lease standing at its
   take, ran nothing and is no verdict: the close reads it as none and gates again once step 1 reads the worktree free,
   never RED and never a finisher (`RealClose.gate`). A RED gate registers a finisher job
   (`jobs.RealClose.finisher`, role `red-gate`, one per tip: `red-<branch>-<tip12>`) with the finisher's command and,
   as its brief, the lane's record of the red gate (`jobs.red_gate_record`: the gate's line, its run and log, the red
   cases of its trx files); the review lane's START starts it (8.2), and its DONE is closed like any finisher's, the
   pushed head gated. No finisher is asked again where the tip's reds were asked already (its job ended, or a later
   job's DONE left that tip RED) or `RED_GATE_MAX` (2) red-gate jobs were asked since the lane last closed the branch
   (`jobs.red_since_close`): the DONE that left the gate RED is PARKED instead, the job the close answers (the tip's
   own, a later red gate's, a `decide` job's), so the branch is parked (`ended_short`), the `decide` unit's. The
   close's FINISHER line says which: the job registered, the job that has the reds with no result yet, the job
   PARKED, or the job that ended short. A turned-back subject and a `main` job's skip this step: the gate line
   reads that the next train gates it.
4. The lane writes the report: `**HEAD:**` the tip, `Status: DONE` (READY for a turned-back subject, in every header
   status line its turn-back wrote SPLIT, and for a `main` job's, whose report this write creates), the gate's line,
   `## Commits since <old head>` from
   `git log`, and the job's prose under `## Finisher`. It commits nothing in the branch for this: the report lives in the
   coordination directory. The head is the lane's own header line, `**Lane:** head `<sha>` · gate: <line> · closed <time>`
   (`reports.write_lane_head`), which the report reader reads before any other head field: the lane writes what the lane
   reads, and an agent never writes that line.
5. The subject is WAITING FOR REVIEW by the survey's own rule, and the review lane takes it; a turned-back one, and a
   `main` job's, is READY, and the train lane takes it (a `main` job's alone while MAIN RED stands, 4.1).

A finisher that pushed a green tip and never touched the report, a finisher that died after its gate, and a hand merge
all end the same way: reviewed at the new tip. BOUNCED after a finished finisher cannot stall on a report nobody wrote.
The tip is read from git, never from the agent: when `origin/<branch>` is past the lanes' worktree (an isolated
finisher pushed from its own worktree), the lane fast-forwards a clean worktree to it first; when a finished job names
another worktree or branch than its subject's (a finisher that cut a new branch), the subject is read there and the
lane's write names that branch and worktree in the report. `close_tip` runs as the landing tick's step 5
(`jobs.real_step`, under no stop and not in OBSERVE). Two DECISION-class readers follow the same rule of recorded
evidence: a `decide` unit's answer that is an enqueued, unmerged pull request is PENDING, not a failed answer
(`next_unit.pending_keys`), and a report's `**Lead:**` header field, not its file name, names the note the survey reads
"superseded" from.

### 8.4 The retired store

Every tick of both lanes reads every record of `<coord>/jobs/` (`jobs.load`) to find the few it acts on. Nothing removed
a record: the recorded directory held 877, every one with an outcome, 459 of them with their last act over seven days
before, so a tick's cost grew with the lanes' whole history. A job the lanes read no more is RETIRED by the landing
tick's jobs step, after its close and under the tick lock (`jobs.retire_step`, the last act of `jobs.real_step`): its
record, its brief and each start's prompt move to `<coord>/jobs/retired/<yyyy-mm>/`, the month the job was registered
in, under the record's lock (`jobs.retire`: the brief and the prompts first and the record last, so a move cut short
leaves the record where every reader still finds the job).

A job is retired when all of this holds (`jobs.retirable`):

- **It has an outcome.** A job with no outcome is never retired, whatever its age: it is alive, due, dead or held, and a
  lane step owns it.
- **Nothing the lanes read names its subject or its branch:** no row of the account's survey, and no standing MAIN RED
  record (`jobs.red_subjects`: the fix branch of each record's base and the subject and branch of the job the record
  names, which `jobs.main_red` reads from the record for as long as it stands, whatever the survey lists). Every rule
  that counts a subject's older jobs (the turn-backs of one report, the red gates between two closes, the attempts at
  one head) reads the jobs of a subject that is still listed, so none loses a job it counts.
- **Its last fact is over `jobs.RETAIN_DAYS` (7) old** (its newest fact, its end, its heartbeat): the window of the
  measurement and of the health line (`lane_health.WINDOW_DAYS`, held equal by the replay), which read every job of
  their window from the live records and the store together.

The step retires its own account's jobs and those that name no account, as each account's lanes act only on their own
branches. A survey with no row retires nothing: an empty survey is one that failed or has not run, never evidence that
every subject is closed. A step that retired any says so once and appends one `jobs-retired` event to the account lane's
journal (the count, the first and the last id); a step that retired none says and journals nothing. A job the store
refuses (its move fails) is said and stays live, and the tick goes on. The step takes its clock from the tick, as
every step that compares ages does.

**One door back.** An id that is a function of its subject can be formed again after its job was retired
(`decide-<branch>-<tip12>`, `main-<base12>`, a hand's `<role>-<branch>-<tip12>`). `jobs.register` is an ensure on the id
over the live records and the store: a retired job of that id is moved back beside the live ones (`jobs.revive`) and
returned with its outcome, so the second starter reads that the job already ran, as it did before the retirement, and
two records of one id never exist. A starter that asks before it writes a brief asks `jobs.known` (live or retired). No
other reader decides anything from the store: `jobs.py list --retired` prints it, and the measurement reads it (section
10.1).

The replay (`scripts/selftests/orchestrator/jobs/test_facts.py`, the recorded directory's roles) holds it: one step
retires exactly the jobs past the window that nothing lists, with their files; the next retires and journals nothing; a
job with no outcome, a job of a listed subject or branch, another account's job and a MAIN RED record's job stay; that
last one goes once its record is gone; and a retired id registered again is the retired job, live again with its
outcome.

## 9. Worktrees and the driver

### 9.1 The worktree lease (W10)

`scripts/pipeline/worktree_lease.py` is the one lock on a linked worktree; its holder model and the identification
of an agent's harness lock are `DESIGN-pipeline.md` 5.5. Its storage is git's own worktree lock
(`<git dir>/worktrees/<name>/locked`), with one line as the reason: `lease ` and percent-encoded `key=value` fields (a
reason holding a double quote or a backslash is C-quoted by `git worktree list --porcelain`, which every porcelain reader
would then have to undo): the lease's id, the holder's kind (`job`, `implementer`, `train`, `gate`, `land`, `probe`,
`hand`), its id (the job id, the implementer's branch, the train's subject or the train lane), the host's boot time, the
time taken, why, its heartbeat, and the reason it nests over (`under`). `worktree_lease.lock_kind` is the one
classification of a layer of the lock (a live or stale lease, a hold, a live or dead agent harness's lock, a hand lock);
`worktree_lease.layers` is the one walk of the lock's stack, top first, and `worktree_lease.live_holder` the one reading
of who holds the worktree: the stack read through its stale layers to the first live one, so a gate killed over an
implementer's lease leaves the implementer holding it. The take, the survey's IN FLIGHT rule
(`prune_worktrees.lifecycle` and `locked`), the dispatch and commit guards, the close (`jobs.lock_holder`), the stamp's
refused take and `worktree_lease.py show` read the live holder; a holder's own lease wherever it stands (`own`,
`surrender`, `beat`, `train.unlease_own`) and an operator's hold at the stack's bottom (`jobs.operator_hold`,
`prune_worktrees.hold_lines`) are read on the same walk. `git worktree remove` and the operator's `HELD` holds already
read that file; the lease gives it one writer and one shape. The lease lives in the worktree, never in a process's
environment: the implementers of one wave are subagents of one session and share its environment and its pid.

- **Exclusion is at the take.** `worktree_lease.take` is an atomic create and refuses a worktree that holds a live
  lease, naming the holder. Every starter of work in a worktree takes it first and starts nothing on a refusal: the
  job runner, at every start of a job whose role writes its worktree (8.1, below); the train lane for a train's and the
  probe's worktree; the dispatch that
  creates an implementer's worktree; the train lane's stamp (`ready.py stamp`'s lane form, section 5.2) for the branch's
  worktree and the lane's stamp worktree; `worktree_lease.py take <worktree> --why "<words>"` by hand, journaled as a
  hand event. The dispatch guard hook (`scripts/hooks/dispatch_guard.py`) refuses any Agent call whose prompt names a
  worktree whose live holder is a lease the call does not present (the lease's id is in the prompt the starter wrote:
  each start of a job names it, `jobs.lease_line`), so an operator's hand dispatch into a leased worktree is refused
  before the agent exists, under a killed gate's stale layer too.
- **A gate, a landing and a probe are holders too.** `gate.py`, `enqueue.py land` and `probe.py run` take the lease
  for their run when it is free, and run under another holder's lease only when handed its id (`--lease`); the
  `pre-commit` and `pre-merge-commit` hooks under `.githooks/` refuse a commit in a worktree whose live holder is a
  `gate`'s, a `land`'s or a `probe`'s lease (a killed gate's layer over a landing's lease leaves the landing's). A commit
  made mid-gate by another agent, the TreeMoved red, is refused at the commit.
- **Nesting.** A gate, a landing or a probe handed a lease's id, and one that finds a lock that is no lease (an agent
  harness's `(pid N)` lock, an operator's hold), nests: its lease records the old reason in `under`, and its release
  writes it back. A starter of work (`job`, `implementer`, `train`, `hand`) never nests over a live lock that is not a
  lease, save its own harness lock (`worktree_lease.own_harness_lock`): an implementer the harness gave a worktree of its
  own (`isolation: worktree`, locked `claude agent <agent id> (pid N)`) nests its lease over that lock, which its release
  writes back. The lock is the taker's own only when it is live and all three hold: its agent id is the worktree's git
  directory name (the harness names the worktree after its agent), its pid is the taker's session's (`CLAUDE_PID`, which
  the harness sets in every process of its session; no process ancestry is read), and the taker works inside the
  worktree (the harness starts each agent's shell there). Every subagent of one session carries the session's pid, so
  the pid alone cannot tell a sibling's worktree from the taker's own; the working directory does, and a sibling is
  refused. A self-test's process writes no lock outside the temporary directory (`worktree_lease.SCRATCH_ONLY_ENV`, set
  by the self-tests' runner in every self-test and by `selftest_cases.run`): a fixture naming a recorded worktree would
  otherwise take that real worktree's lease on the host that recorded it. Stale layers nested over a live lock (a gate killed under a train's lease or an operator's hold) are no holder:
  a take sets them aside and reads the live lock beneath; over nothing live, the whole stale stack is taken over at once.
  A holder creating its worktree creates it BORN LEASED (`worktree_lease.mint`, then `git worktree add --lock --reason`),
  with no moment unlocked.
- **Alive.** A lease is alive while its heartbeat is fresh: a job's runner (`jobs.run_job`, section 8.1) touches its
  file each poll, wherever the lease stands in the lock (under its agent's own gate too, so that gate writes back a live
  lease; quiet at most 15 minutes); an implementer's is its worktree's own writes (its index and HEAD's log, quiet at
  most 90 minutes: an implementer dispatched by hand has no ledger entry), the take itself counting as the newest of
  those writes, so a file older than the take (a job's from its earlier start) leaves a new lease alive; a gate's and a
  landing's is their own process, read with its start time so a reused pid is not its writer (a probe's too); a hand
  lease has none and lives until released, and so does the train lane's, until the lane gives it back. A lease with a
  stale heartbeat or another boot's time is stale; the next taker takes it over and journals `lease-stolen`. A host
  restart therefore frees every lease and leaves every job dead with no outcome: section 8.2 resumes each that carries
  its agent's command, the review lane's reviewer and finishers among them.
- **Events.** A take-over appends `lease-stolen` (the taker, and every stale layer it took over) to
  `<coord>/landing/leases.jsonl`; a hand take appends `hand` there and to `<coord>/landing/hand.jsonl` (section 10),
  which `lane_health` counts.
- **The train lane's take** (`train_lane.py`, THE LEASE; an effect of the machine, section 7.2). The train lane is a
  holder that outlives its processes: its state is its journal. Its leases are kind `train` with no heartbeat, and their
  holder is the subject the lane acts for: the train, or the lane's flake branch (`flake-<train>`, section 4, held
  only while `file_flake` writes it); the account's probe worktree, which every train of the lane probes in, is held by the lane itself
  (`train-lane <account>`). The build creates the subject's worktree born leased, or takes the lease of the one standing
  (`train.build`'s `lock`; `train.adopt` gives back the train's own lease, wherever it stands in the stack, before git
  removes a half-built worktree). The build's lease reaches the journal only through its answer, journaled `leased`
  before the step's other effects (`ensure_built`), so a build that ends any other way, a TrainError or anything else
  it raises, gives the lease back itself, and a train parked on such faults leaves no lock. The gate and the probe take
  theirs before they start (`take_lease`). Each take is journaled `leased` (a take that
  resumes the lease the journal holds is not journaled again), and the lease is held across the train's phases. The gate the lane starts presents the lease (`WISEOWL_COBOL_LEASE` in its
  environment) and nests its own over it; the probe gets it as `--lease` and nests a `probe` lease, its process the
  heartbeat (MAIN RED's probe, started by the planner with no train open, takes its own alone).
- **The resume rule** (section 7.3, `worktree_lease.own`). After a crash the lane takes again, by kind and holder: a lease
  whose holder is the subject (or the lane) is the train's own, resumed wherever it stands in the lock, on top or under
  the gate or probe the lane started; one of another boot is taken over and journaled `lease-stolen`. Another holder's
  live lease is a refusal: the lane journals `lease-refused` once (a refusal the journal already stands on is not
  journaled again), says it, and waits in its phase, with no fault, until that lease is released or goes stale; it never
  takes a live lease over.
- **The job runner's take** (`jobs.py`, THE WORKTREE'S LEASE; sections 8.1 and 8.2). The job runner is the one holder
  of a job's lease. `jobs.launch` takes it at every start (`jobs.take_lease`), the first and each resume, for a job
  whose role writes its worktree (`jobs.WRITES`, one answer for every role of `jobs.ROLES`, a drift case holding the
  two together: an implementer and every finisher write, a reviewer takes none): kind `job`, held by the job's id, its
  heartbeat a file beside the lock, a take-over journaled in the coordination directory; a path that is no linked
  worktree takes none. The take comes before anything of the start is written; the lease's id is written on the job
  (`lease`, 8.1's field rule) before its runner starts, and the start's prompt ends with it (`jobs.lease_line`), so the
  agent's own Agent calls into the worktree carry it past the dispatch guard. The runner presents it to its agent and to
  no other (`WISEOWL_COBOL_LEASE`, never one its own environment carried), touches its heartbeat each poll, and gives it
  back once the agent has exited (`surrender`), before it records the end, whatever the end: the agent's result,
  STALLED, STOPPED, a crash. The takers built are every job a lane or a unit starts: the review lane's conflict,
  refusal, bounce and findings finishers, a turned-back branch's finisher, a red gate's at the close, `main`'s, the
  `decide` unit's and the enqueue unit's `stop` job. An implementer's job carries no command: its agent's take is the
  dispatch's (`.claude/agents/cobol-implementer.md`).
- **A writing job never starts without its worktree** (`jobs.born_leased`). A job whose role writes its worktree is
  registered naming a worktree that stands. Where no worktree holds its branch, its starter makes one before it
  registers the job, born leased to it: the job's `job` lease (`worktree_lease.mint`, held by the job's id, its
  heartbeat a file beside the job's record, which stands before the worktree's git directory does) is the lock's
  reason when git creates the worktree (`train.add_worktree`, the lanes' one creator of a worktree), so no take but
  the job's own succeeds between the worktree's creation and the job's start. The runner's take above goes on under
  that lease at the first start and at each resume (the job's resume rule, below). The starters that make one call that
  one function: `main`'s (`review_lane.start_main`, its branch made at the record's base, section 4.1) and the `decide`
  unit's on a parked branch no worktree holds (`jobs.start_decided`, the branch checked out where it stands, section
  7.5). Every other starter's job names a worktree that stands: the survey row's (the review lane starts a conflict,
  refusal, bounce or findings finisher, a turned-back branch's finisher and a reviewer only on a row with one), the
  close's subject's (a red gate's), or the one its registration names (`jobs.py register --agent` refuses a writing
  role with no `--worktree`; the enqueue unit's `stop` names the branch's); an implementer's job carries no command,
  and a run record the review lane adopts names the worktree its run started in.
- **A refusal starts nothing.** An operator's hold on the worktree is read before the take (`jobs.operator_hold`,
  section 8.2), for every role: a held worktree's lease is never taken, and the job waits for the hold's end as below,
  in the hold's own words. Another holder's live lease refuses a job's start with nothing of it written: no pid, log or
  resume. The job stays registered and not started, its refusal recorded (`refused`, naming the holder) and said
  once per holder, as the train lane's `lease-refused` is journaled once; the review lane's START asks again each tick
  (`jobs.due` reads a refused job due at once), and a job that waits takes no agent slot. A resume it refuses
  (`jobs.recover`) waits likewise: not resumed this tick, no resume counted, not parked. `jobs.py start` and `jobs.py
  decide` exit 3 for it.
- **A job's resume rule** (`worktree_lease.own`, as the train lane's). A lease whose holder is the job is the job's own:
  a runner that died while it was fresh left it, and the resumed runner goes on under it, wherever it stands in the
  lock, with no event. A stale one (another boot's, or quiet past `worktree_lease.JOB_QUIET_S`, 15 minutes) is taken
  over by the take's atomic rename and journaled `lease-stolen`, which the lease line of `lane_health` prints as a `job`
  lease held by the job: a stale lease is any taker's, so even the job's own is won by the take, never resumed by a
  read that another taker's take-over could overtake. Another holder's live lease is a refusal.
- **Given back** (`worktree_lease.surrender`: on top, or under stale layers set aside). At RELEASED the released subject's
  worktree is handed over, journaled `unleased`: from then it is the review and landing lanes'. Every lease a train holds
  when it ends (FINISHED, PARKED) is given back by the planner the step after (`unlease_ended`), before it reads MAIN
  RED, so MAIN RED's probe finds the probe worktree free; one lying under a gate or probe still running waits for that
  holder to end and write it back; one the lock does not hold (taken over, or its worktree removed) is journaled given
  back. A take that finds its worktree removed journals `unleased` with `gone`: the lease went with it.
- **The train's lease and a finisher's.** A finisher the review lane starts on a train's branch works in the train's
  worktree. The train lane holds that worktree from its build to its release, so a finisher's job started before the
  release is refused, naming the train, and waits registered until the train's lease is given back; after the release
  the lane never acts in it again. While the landing
  is STOPPED or BOUNCED and a finisher works, the finisher's `job` lease holds the worktree: its own gate nests under it
  (presented), `enqueue.py land` is refused while it stands, and any act of the lane there would be refused at its take.
  Where a host restart freed the train's lease and a finisher took the worktree first, the lane's regate is that refused
  take: journaled once, waited on, and gated under a new lease of the train's once the finisher's ends. The recorded red
  was exactly a gate started beside a finisher's agent, whose commit moved the tree the gate measured (TreeMoved). The
  lane's close waits for a live lease of the worktree, naming its holder (`jobs.lock_holder`, 8.3 step 1), and a gate it
  started that ended BUSY, another holder's lease standing at its take, is no verdict: the close reads it as none and
  gates again once the worktree is free, never RED and never a finisher.
- **While the driver observes** (section 9.2). A tick in which the driver does not act takes no lease, hands none over,
  gives none back and journals no lease event (`leased`, `unleased`, `lease-refused`): it starts nothing that writes a
  worktree, so it needs none, and `lease` and `unlease` are not in its row of `train_lane.PHASE_EFFECTS`. A lease a train
  holds when the driver turns to OBSERVE stays the train's, and its gate may still run under it; the first acting tick
  finds it by the resume rule. A train's lease has no heartbeat, so nothing counts it stale for the time the driver
  observed: only another boot's time does. The planner's give-back of an ended train's leases (`unlease_ended`) is
  acting work, never done under OBSERVE.
- **The stamp's lease beside the lane's** (one mechanism, two `train` holders). The stamp (`ready.lane_stamp`, section
  5.2) holds the worktree it stamps in, the branch's own or the account's stamp worktree `lane-stamp-<account>`, under
  the branch's name through `worktree_lease.hold`, its own process the heartbeat, from before its gate slot to its end.
  The lane holds the worktrees it builds (the train's) under the subject's name, and
  the account's probe worktree `lane-probe-<account>` under `train-lane <account>`, through `own` and `surrender` with no
  heartbeat, across the train's phases. The two never ask for one worktree, since a train is built in a worktree of its
  own from its members' commits (a member's worktree being stamped while a train is built from its branch is held by
  the stamp alone) and the lane never takes the stamp worktree nor a stamp the probe's; one that met the other's live
  lease all the same would take nothing over, the stamp asking again every 30 s and the lane journaling `lease-refused`
  once and waiting in its phase, while a stamp that died leaves a stale lease that the next taker takes over as
  `lease-stolen`, which the lease line prints as a `train` lease held by the branch.

The gate lock stays as a gate run's lock: it names the run a live gate writes and orders the gates of the main
checkout, which has no lease. A landing's one exclusion is its `land` lease, and a landing runs only in a linked
worktree.

### 9.2 A lane observes while it cannot act (W11)

A pull request the merge queue bounces while a lane is stopped must still be seen, so a lane that may not act still
reads.

- Each account lane has two modes in each driver cycle. **ACT** runs its steps. **OBSERVE** runs while a stop addresses
  the lane, its account's quota is above its line, or the driver cannot act as its account (section 9.4): the lane's tick
  still reaps, surveys, reads gates back, runs `watch_queue` and writes its journals; it starts no agent, no gate, no
  train and no landing. No supervisor, session or logon decides a mode.
- **A bounce is an event.** `watch_queue` appends `bounced` (the pull request, the removal, the class) to the subject's
  landing journal (`<coord>/landing/<branch slug>.jsonl`) for every removal GitHub reports, watched attempt or not, so a
  bounce is recorded once whenever it is first seen, and `lane_health` prints each open one with its age.
  (`land_lane.journal_bounces`, run by every tick right after its survey, in either mode; `cleared` ends an open bounce
  when the pull request is queued again, pushed past its removal, or gone.) A lane's mode is `landing_driver.plan_lane`,
  read each cycle; an OBSERVE lane's steps are its landing tick with `--observe <why>` alone, and `run.json` records each
  lane's mode, why and cause for `lane_health`'s `driver` figure.
- **The train lane reads its gate back.** A landing tick in which the driver does not act for its lane (OBSERVE: a stop
  addressed to the lane, its quota line, an account it cannot act as; or HALT) runs the read-only half of the train step
  in place of `step` (`land_lane.observe_trains`, `train_lane.observe`): the open train is HELD for the tick's why, one
  `held` per hold (an ensure: a tick that finds the hold open journals nothing), and the read of the phase under the
  hold runs. Each stamp in flight is read back first, with or without an open train (`train_lane.observe_stamps`:
  `read_stamp`, the read the acting tick's `read_stamps` makes, section 5.2), so a stamp that ended is journaled
  (`stamped-by-lane`, `stamp-red`, `stamp-refused`, `stamp-died`) by the first tick that reads
  it; no stamp is started,
  marked, parked or told, and a read that fails is said and counts no fault. The train's reads are
  `train_lane.OBSERVE_READS`, GATING `read_gate` and PROBING `read_probe`, each the phase's own acting step, so an
  observing tick reads exactly as an acting one does and journals the same `gate-read` or `probe`. What the acting tick
  then does with the read, the observing tick neither does nor journals; it says it (`train_lane.acting_next`, its words
  per phase in `OBSERVE_NEXT`): of a HUNG or NONE gate, the second gate in the same worktree or the hold (section 3.1);
  of a GREEN composed from a second observation, its `unobserved` events and the held release with its one notice; of a
  GREEN, the release; of a RED, the shelve and the search. Where the first acting tick takes a lease before the step the
  words name, they say so only where a refused take would change that step: an UNJUDGED train's second gate is launched
  under the subject's own lease of the worktree, and a refused take makes it wait in UNJUDGED until the other holder's
  lease ends (`next_unjudged`; section 9.1: the observing tick itself takes, hands over and gives back no lease). Inside
  a hold only the reads are journaled. Its effects are the `observe` row of `train_lane.PHASE_EFFECTS` (`outcome`,
  `hang`, `probe_answer`, `stamp_answer`), and `train_lane.observed` refuses every other one: nothing is planned, built,
  launched, released, shelved, located, probed or stamped. A gate that ends while the driver does not act is journaled
  at the first tick after its end, with the minutes it ran. The first tick in which the driver acts journals
  `hold-ended` and goes on from the phase under the hold (section 7.2). A train at FAULT_MAX is not read: its next
  acting step parks it.

### 9.3 The tick lock's wait

Each lane's `tick.lock` (`land-lane/tick.lock`, `review-lane/tick.lock`) is an OS lock that its holder's death frees,
with the holder's label at its start. It keeps one cycle of a lane running at a time while the driver's steps for both
account lanes (section 9.4) and a hand tick or step share one coordination directory. A taker that finds it held waits for
it up to `land_lane.TICK_LOCK_WAIT_S` (90 s), trying again each `TICK_LOCK_POLL_S` (1 s), and then runs, saying how long it
waited and for whom. Only a wait that runs out ends `nothing done`, saying how long it waited and who held the lock.
Every taker waits by the one mechanism, `land_lane.take_tick_lock` over `capacity.ExclusiveLock.take` (the bounded wait
`gate.py` takes the run store's lock with): the landing lane's tick, acting or observing, the review lane's tick, and the
verb `train_lane.py step` run by hand (`train_lane.hand_step`). The train lane's step runs inside the landing lane's lock,
the landing tick's own, and the verb takes that same lock and runs `real_step` inside it, so a train journal has one
writer at a time (section 7.1). A step that cannot take the lock says who holds it and exits 1, having written and started
nothing. `real_step` takes no lock itself: each caller of it is a taker, and a drift test holds the callers to the landing
tick's `step_trains` and the verb's `hand_step`. `train_lane.py status` takes none because it writes nothing (an expired
`hold.json` is removed by the planner's read inside the lock, never by `status`).

Three rules bind the hand verbs that write what a tick writes.
- **A stop stops every taker.** A step by hand reads the stops a tick reads, by the tick's own reader
  (`land_lane.stop_reason`: the loop's STOP and fleet stop, the owner's global stop, the queue's HALT), before it takes the
  lock, so a stop that stands costs no lock, and again once it holds it, for a stop written while it waited. A stop is
  said with its file and the step exits 1, having written nothing; a person who wants to step removes the stop first. (A
  tick under a stop observes; a step by hand does nothing.)
- **A step that acts is one hand event.** It appends one line to `<coord>/landing/hand.jsonl` through
  `lane_health.hand_event`, the writer of every lane verb run by hand (section 10), after its reads and before it steps; a
  step that a stop or the lock refuses writes none.
- **A verb that rewrites a record a tick also writes re-reads it under the record's lock, and the tick writes it under
  the same lock.** `review_lane.py collect` marks a hold collected through `land_lane.update`, which re-reads the hold
  under its own lock and sets `collected` only on a hold that is still there and still names the head the unit read. The
  review tick writes a hold (`review_lane.hold`) and removes one whose head moved (`review_lane.drop_stale_holds`) under
  that same lock, so a hold the tick replaced at a new head, or removed, since the unit read it is left as the tick left
  it, never written over or written back; `collect` says so and exits 1.

The bound is measured from the landing driver's `steps.jsonl` over three days. The land step held the landing lane's
lock 47.5 % of the time the driver ran: 2178 steps, median 34 s, 90th percentile 79 s, 99th 185 s, longest 407 s. The
review step's median is 1 s and its longest 72 s. Half the other account's ticks met the lock and did nothing: 647 of
the 1271 in its `lanes-loop.log`. A tick that meets a land step finds it still running 90 s later 8 % of the time, so
about 4 % of ticks end for the lock, against 47.5 % with no wait, and each ends at most 90 s after it began, inside the
loop's 180 s period. Each further 30 s of wait saves under 2 % of ticks.

### 9.4 One driver serves every account lane and needs no session

Work reaches main only while something drives its lane, so nothing a person does or stops doing may leave a lane
undriven: not a host restart with nobody logged on, not a session that ends, not a list of branches that has landed.
The driver therefore serves every account, acts on its own, and is started by the host.

- **One driver per coordination directory serves every account lane.** Its cycle runs, for each lane of
  `mailbox.PARTIES` in turn (`operator`, then `mythos`), that lane's steps (`land`, `review`), each a process launched as
  the lane's account: `landing_driver.lane_account` finds the one row of the account table whose environment
  `owner.mine` reads as that lane, and `account_env` sets `CLAUDE_CONFIG_DIR` to the row's `child_config_dir` (unset for
  the default account). Each lane's tick so surveys and acts on its own branches, and the agents it starts spend that
  account's quota. A lane that no row, or more than one, runs as observes and runs no step. A step record
  (`steps.jsonl`) and the run record name the lane; `landing_measure.step_gaps` measures the wait between two steps of
  one lane in one cycle. A lane's paths in flight (`paths`) are its open train and the branches its own survey reads
  as its own, the attempts and review runs among them.
- **An alert about a branch is mailed to the account that owns the branch**, never to "the account the loop runs under":
  one driver process ticks both accounts' lanes, so the process's own account names nobody's branch. The one function that
  decides it is `owner.alert_lane`, and `land_lane.notify_account` (every lane alert's one writer) requires the owning lane
  (`owner_lane`): a survey row's `owner` (the review lane's stall and hold), a job's `account` (a parked job), the train's
  account (the train lane's notices), and the running lane (`owner.mine`) for an alert that is about the lane itself (the
  queue watch, a halted landing lane, the Linux wait). An owner that cannot be read falls back to the running account's lane
  and the tick says so, with the remedy (`owner.REMEDY`). `mailbox.TO_ACCOUNT` is the command line's `--to account`
  (a session writing to its own lane) and addresses no alert.
- **A lane acts unless something says it cannot**, read each cycle in this order (`plan_lane`); an OBSERVE names its
  cause (`stop`, `quota`, `account`) and why:
  1. *A stop addressed to it* (`land_lane.loop_stop(cdir, lane)`, which the landing tick and the review lane read for
     their own lane too, and `review_lane.stop_line` names to the agents of that lane). The owner's global stop
     addresses every lane. The loop's STOP and its fleet stop address the lane of the supervisor that runs or last ran
     the loop, and every lane while no supervisor has recorded one (`coord.loop_lane`, `coord.loop_addresses`). That
     lane is the one the supervisor's lock names: Take-Lock records `owner.py --lane` in `orchestrate.lock` as the
     supervisor takes the loop, and as it ends Release-Lock moves the lock to `orchestrate.last.json`, so its lane
     outlives it. A lock without a lane (a supervisor older than this code) is never read past. A stop a person wrote
     (the loop's STOP, the global one) stands until a person clears it (`stop.ps1 -Clear`). The fleet stop
     `scratch/STOP-loop` is the supervisor's own, for its wind-down (the hard context cap, or a person's STOP): it
     records its writer (`{writer, pid, started_at, why}`) and ends with that supervisor, which removes it as it ends; a
     reader that finds its writer ended removes it (`coord.loop_fleet_stop`; a fleet stop that names no writer is the
     loop lock's holder's). The OBSERVE line names who wrote the stop.
  2. *Its account's quota above its line*: `budget.py` read as that account (`quota_decision`), at the owner's grant
     in force for it (section 9.5), the one statement of borrowed days: no setting passes any. A quota that cannot
     be read counts as above the line. The OBSERVE names the grant its line is (`hold-day; no owner's grant in force`,
     the grant that expired, a grant file problem, or the grant in force when even its line is passed), and a lane
     that ACTs by a grant names it.
  3. *The driver cannot act as its account* (`can_act`): the account's config directory exists and names a signed-in
     account, `gh auth status` succeeds and `git ls-remote origin HEAD` answers, both run in the account's environment
     with every prompt turned off. Checked each cycle, never assumed.

  The agents a lane starts are started exactly as its own tick starts them: the driver adds no permission mode, model
  or cap.
- **A step runs in the host's environment, never a session's** (`step_env`). A driver that a session's `ensure` started
  inherits that session's environment. A step gets the driver's own environment without what a Claude Code session
  exports (`CLAUDECODE`, `CLAUDE_PID`, `CLAUDE_EFFORT`, `AI_AGENT` and every `CLAUDE_CODE_*` name), with the host's own
  `CLAUDE_CODE_*` settings put back (`host_env`: the machine's and then the user's persistent environment, as the
  scheduled task's process gets them), and the lane's `CLAUDE_CONFIG_DIR`.
- **Every child the driver waits on is bounded and unattended** (`detached.run_bounded`, the one bounded wait): a step,
  `can_act`'s checks, the HEAD reading, `adopt_main`'s git and gh, and the task query. It runs with every prompt turned
  off and with git ending a stalled transfer itself (`GIT_HTTP_LOW_SPEED_LIMIT`, `GIT_HTTP_LOW_SPEED_TIME`). At its
  deadline its whole tree is killed and its pipes are read for a bounded time: `subprocess.run(timeout=)` kills the
  child alone, and a grandchild that inherited its pipes (git's `git-remote-https`) would keep the wait open.
- **The supervisor configures; it does not own.** No driver is bound to a supervisor, and none ends with one. The
  supervisor's `ensure --supervisor-pid $PID` passes `--claude`, `--permission-mode`, `--max-agents` and
  `--telemetry-dir`; `ensure` records them, with the supervisor and its lane, in `landing-driver/supervisor.json`
  when that supervisor holds the loop's lock (`configure`), and they are that lane's settings for as long as it holds
  the lock (`settings_in_force`). The lane is the one the supervisor's lock names, never the environment of the
  `ensure` that passes the settings; a lock that names no lane records nothing, and says so. `--max-agents 0`
  (`-ReviewAgents 0`) gives that lane no review step. Every other lane, and every lane whose supervisor is gone, runs
  on the lanes' own tick defaults. No setting carries borrowed days: the owner's grant does (section 9.5). Settings
  passed without `--supervisor-pid` are refused;
  `-LandLaneSeconds 0` calls nothing.
- **`ensure` is the one way the driver starts.** Anything may call it, and it is idempotent under the driver's OS lock
  (`landing-driver/driver.lock`): the supervisor every lane period, the session-start hook, `autostart.ps1` (before its
  STOP check) and the scheduled task `install-driver-task.ps1` registers. It starts the MAIN checkout's driver
  (`account.main_checkout`: a call from a worktree never starts a branch's code), in that checkout, and writes the start
  to `<coord>/logs/landing-driver.log` before the launch, so the start precedes the driver's first line. Every handle
  to that log comes from `detached.open_shared_log`, the one opener of a log a process shares, which appends: the
  start's, the handle the driver inherits from the launch, and the streams of a driver under `pythonw.exe`, which has
  no stdout or stderr and so has `main` point both at the log (`streams_to_log`): what a verb says, an argument error
  and the traceback that ends it are read there. A running
  driver older than this code (its run record names no lanes) holds the lock, so `ensure` starts none; `ensure`,
  `status` and the health line name it and what ends it (`older_driver`). The driver outlives its caller
  (`detached.spawn_detached`, whose self-test proves each case on Windows): a session that ends (its tree is killed;
  the session host's job, which kills on close, lets the driver break away); a console that ends (the driver owns a
  console and a process group of its own); a scheduled task's action that exits (Task Scheduler's job of a task
  refuses breakaway, so the driver stays in it, which the launcher writes to the log: it outlives the action's exit
  and ends only if the task is ended or stopped, so the task has no execution time limit). A caller under the
  windowless interpreter (`pythonw.exe`, the task's action) starts the driver under its console twin
  (`detached.console_interpreter`), so nothing the driver starts opens a window. A caller inside a job that kills on
  close and refuses breakaway (the gate's own) would see the driver end with that job; the log says so; a launch that
  fails for any other reason raises.
- **It adopts main itself when no supervisor does** (`follow_main`, between cycles). While a live supervisor holds the
  loop's lock, adoption is the supervisor's (between its units); with none, the driver runs the same adoption
  (`adopt_main.adopt`, the AVAILABLE and STABLE rule of DESIGN-orchestrator-loop.md section 4.10) and says its line when
  it changes. Two adoptions never run at once: `adopt` holds `<coord>/adopt-main.lock`, and one that finds it held keeps
  the checkout and names the holder. Each step runs the checkout's lane code as it stands, so an adoption reaches the
  steps at the next cycle. The driver's own code is every module it has loaded from the checkout (`_own_files`, read from
  the process, as `SUPERVISOR_FILES` names the supervisor's); when the checkout's HEAD has changed one of them since the
  driver started, whoever moved it, the driver hands over: it starts `drive --successor-of <pid>` on the adopted code,
  the successor records `landing-driver/handover.json` naming its predecessor, and the predecessor ends, its lock released
  as it exits. The successor waits up to `HANDOVER_S` for that lock (`take_lock`): the lock is the predecessor's
  liveness, never its pid, which the system may have handed to another process. A fresh driver waits for the lock the
  same way, so an `ensure` holding it for the instant of its probe delays it and never ends it; `wake` takes no lock
  and reads whether a driver runs from its run record (`running`: `coord.lock_held` on its pid and start). The lock is
  handed over and never left behind, and two drivers cannot both hold it. A successor that does not start or record
  within `HANDOVER_S` leaves the old driver driving, said, and none is started again at that commit. A commit the driver
  could not read as it started is never taken as current: HEAD is read again after every cycle, and once it reads, the
  driver's own code counts as changed and it hands over; until then it says so once and drives on.
- **The health line knows a lane nobody drives.** `lane_health.driver_state` reads, per lane, the run record: ACT;
  OBSERVE with its cause and why (the lane's plan in the record); or NOT RUNNING, for no record, a record whose process
  has ended (`coord.lock_held` on its pid and start, never a probe of the driver's lock), a live driver silent for
  longer than its longest step, an idle wait and a hand-over together (`driver_stale_s`, read from the driver's own
  constants), a driver older than this code (`older_driver`), or a driver that does not serve the lane. NOT RUNNING, or
  OBSERVE for any cause but a stop, prints ⛔ while
  any subject of that lane is not terminal: an open train of its journals, or a row of its own survey whose state
  `landing_states` does not mark terminal (a row of another account is not its own). A stop is a person's decision,
  so a lane stopped on purpose is no alarm. A lane with a survey and no train journal still has its line.
- **The host starts it.** `install-driver-task.ps1 [-LogonType Interactive|S4U|Password] [-Remove] [-WhatIf]` registers
  the scheduled task `\WiseOwl\COBOL landing driver` and is the owner's to run (elevated: only an administrator may
  create a boot trigger); it registers nothing unless run. Its action runs the main checkout's `landing_driver.py ensure`
  under `pythonw.exe`, with `ensure` idempotent under the driver's lock. Its triggers are at startup, at logon and every
  5 minutes. Its settings are: no execution time limit (the driver lives in the task's job); a new instance run beside
  any that still runs (`Parallel`), so no instance that has not ended, whether it waits on the driver in its job or on
  an `ensure` that hangs, keeps the next start from running; a missed start run when the host is next available; and
  no idle, battery or network condition. The logon type decides what runs with nobody logged on:
  - `Interactive` (the default) stores no credential, and nothing runs before a logon.
  - `S4U` runs, but without the user's stored secrets, so each lane observes on `can_act` until a logon.
  - `Password` runs with every secret, and Task Scheduler stores the password. The password reaches
    `Register-ScheduledTask` as text and the script drops it as that call returns; PowerShell module logging, where it
    is on for the ScheduledTasks module, records it with the call's parameters (the help says so).

  `-WhatIf` prints the task's XML, which `test_install_driver_task.ps1` checks. The ScheduledTasks functions are a
  module's (CDXML), out of reach of the script's `$ErrorActionPreference` when it runs from a prompt, so each call
  states `-ErrorAction Stop`, and the script says the task is registered only once it has read it back
  (`Register-DriverTask`), and removed only once it has found it gone (`Unregister-DriverTask`); the test replays a
  failure of each against planted module functions.

  Nothing else registers, changes or removes the task: no lane, hook, `ensure`, `autostart.ps1` or test does, and a
  drift test holds every script but the installer to naming no route that changes a scheduled task, in any case: the
  ScheduledTasks and ScheduledJob cmdlets, `schtasks`, and the Task Scheduler's COM object (`Schedule.Service`). The
  driver only asks (`landing_driver.task_registered`, `schtasks /Query`). While the task is not registered, the lanes'
  health line and `landing_driver.py status` print `landing_driver.task_line`, which names the task and the one line to
  run, elevated, from the repository root (`landing_driver.INSTALL_COMMAND`):

  `pwsh -NoProfile -File scripts\orchestrator\install-driver-task.ps1 -LogonType Password`
- **At the cutover** a person ends what runs older code: the hand loop (`lanes-loop.sh`), and any driver older than
  this code (`older_driver` names its pid; ending it ends it, and the next `ensure` starts the main checkout's driver).
  Every live worktree merges main, so no supervisor or session in it runs an older `ensure`, which starts its own
  checkout's driver.

### 9.5 The owner's quota grant

The quota plan is `CLAUDE.md`'s, and its line is borrow 0: an account above `budget.py`'s line at borrow 0 starts no
worker, fleet or landing. When the owner allows an account to spend past that line, the allowance is the owner's own
words, recorded with an expiry. That record is the one statement of borrowed days. No flag, setting or argument of a
supervisor, a driver, a lane, the planner or a review tool carries borrowed days, so an allowance cannot be held by
one process and missed by the others.

- **The record.** `<coord>/quota-grants.json` (`budget.GRANTS`) is a JSON list that is only appended to; no entry is
  ever edited. A GRANT is `{account, days, expires_at, set_at, set_by, owner_words}`: `days` a whole number from 1
  to 6 (`budget.MAX_GRANT_DAYS`), both times ISO with a zone, `owner_words` the owner's quote. An END is
  `{account, days: 0, set_at, set_by, why}`. The write is `budget.record_grant`, beside `budget.record`, with the
  same file discipline as `readings.json`: the list read, the entry appended, the file replaced.
- **When a grant is in force.** At a time `now`, take the account's entries whose `set_at` is at or before `now`.
  The newest of them (by `set_at`; on a tie, the later in the file) decides alone: a grant is in force when it is a
  GRANT and `now` is before its `expires_at`. An END ends it. An older grant never revives: once a newer entry
  exists, whether a grant that has expired or an end, the older grant is history.
- **One reader.** `budget.grant_in_force(cdir, account, now)` returns the grant in force, the newest grant when
  it has expired, and what is wrong with the file, the way `live_reading` treats the meter file. A missing file
  means "no grant", quietly. A file that cannot be read, is not a list, or holds a malformed entry of that account
  (a missing field, a time without a zone, days out of range) leaves NO grant in force, and every output says what
  is wrong (`GRANT FILE PROBLEM: ...`). An entry whose account cannot be read is treated as malformed for every
  account, because the reader never guesses whose it is. Another account's entry moves nothing, well-formed or
  not. `budget.current` reads the grant of the account it estimates and passes its days to `estimate`, whose
  `borrow_days` stays the pure function's argument.
  Its output carries `borrow_days`, `grant`, `grant_expired`, `grant_problem`, `grant_note` (the words every line
  prints: `GrantReading.words`) and `plan_allowance_pct`, the allowance at borrow 0. budget.py's line reads, for
  example, `account1: weekly ≈ 30.0 % of an allowance of 57.2 % (day 1, borrowing 3 days by the owner's grant
  until <expiry>, set by <who>: "<words>"; the plan's line is 14.3 %)`. An expired newest grant adds `(the owner's
  grant of 3 days expired <expiry>)`, and a problem adds `(GRANT FILE PROBLEM: ...)`. Every reader of the quota
  reads it this way: the driver's `quota_decision`, each lane's own tick through `budget.current` as its account,
  the supervisor's gate, `plan_wave.py --from-budget` (which passes its `--coord`), and the R2 tools' room.
- **What a grant moves.** It moves only the day line: `allowance = min(weekly cap, (day + days) × daily_pct)`. The
  weekly cap and the session's soft and hard stops stand. `stop-week` stays `stop-week`, and a session above its
  stop still holds.
- **The verb.** `landing_driver.py grant --account NAME --days N --expires ISO --by WHO --owner-words TEXT` records
  a grant, and `grant --account NAME --end --by WHO [--why TEXT]` records an end. The verb records the owner's
  words and decides nothing. Each refusal exits 2 with one line and writes nothing. It refuses:
  - an account that is no row of `model_rules.json` `accounts`;
  - days outside 1 to 6;
  - an expiry without a zone, or not after now;
  - an empty `--by`;
  - missing or empty `--owner-words` (the owner's quote is required);
  - `--end` with days, an expiry or owner's words, and a grant with `--why`;
  - a grants file that cannot be read as a list (nothing is appended to a record that cannot be read).

  A recorded entry prints budget.py's line for that account (`budget.line`; its telemetry from `--telemetry-dir`, a
  test seam as budget.py's own) and wakes the driver (`wake`), so its next cycle plans at the new line.
  `landing_driver.py status` prints, under each lane, its account's grant in force or its expired newest grant (or a
  grant file problem), read from the record.
- **The driver.** `plan_lane` reads each lane's quota as its own account, with that account's grant
  (`QuotaRead`). An ACT by a grant carries the grant's words in the plan, the run record (`grant`) and the cycle's
  line (`driver: mythos: ACT (borrowing 3 days by the owner's grant until ...)`). An OBSERVE for the quota says
  which case holds: `(hold-day; no owner's grant in force)`, `(hold-day; the owner's grant of 3 days expired
  <expiry>)`, a grant file problem, or `(hold-day; borrowing 3 days by the owner's grant until ...)` when even the
  grant's line is passed.
- **The health line** (`lane_health.lane_grants`) ends each account lane's line with its account's grant in force.
  It reads the grant from the record through `budget.grant_in_force`, never from the driver's run record, so the
  line is right with no driver running. A grant file problem prints ⛔ on the line.

### 9.6 A read of a worktree takes no lock

The lanes read every worktree: the survey's `uncommitted` (`prune_worktrees.py`, which the session probe and the landing
driver run over all of them), `checkpoint.py`, `ready.py`, `settle.py`, the job runner's and the close's dirty reads
(`jobs.py`), the adopter (`adopt_main.py`) and the landing's own state read (`enqueue.worktree_state`). Each asks
`git status`, and `git status` refreshes the index and writes it back when it can, holding `index.lock` while it does,
even when nothing changed (the index of this repository is about 9 MB). A read of a worktree could so hold the lock at the
instant a writer there asked for it, and git refuses the writer: a landing's merge of main stopped with `Unable to create
'<worktree git dir>/index.lock': File exists` while nothing else wrote the worktree.

- **Every git command a live tool runs goes through the one door** (`scripts/pipeline/git.py`, DESIGN-pipeline.md 5.7):
  `--no-optional-locks` on every command keeps `status` off the index, and a work-tree `diff` or `describe --dirty`,
  which rewrite the index with or without that flag, runs against a private copy of the index, so the repository's
  `index.lock` is neither created nor waited on.
- **The rule is held, not remembered.** `scripts/selftests/pipeline/git/test_door.py` refuses any git process a live
  Python, shell or PowerShell file starts outside the door, and `test_lock_rule.py` runs every read verb against a real
  repository with a writer's `index.lock` held and with every entry's stat information stale. `prune_worktrees.py
  --self-test` replays the survey's read: the bare `git status` (the control) rewrites the index, the survey's read
  leaves it as it was, and with a writer's `index.lock` in place the read answers the same and leaves the lock.
- **The landing names no lock outcome of its own.** A merge git refuses for a held `index.lock` is `MERGE NOT COMPLETED
  [merge-blocked]`, exit 2 (`gate_verdict.NOT_RUN_CAUSES`: git refused a write of the merge, an ENVIRONMENT cause), with
  git's own words on the line, which name the lock; the lane retries it once. With the reads lock-free, the lock's holder
  is a real writer of that worktree or a lock a killed git left, and both are what `merge-blocked` already says: no
  finisher fixes them, and a second refusal at the same head is the operator's.

## 10. Observability (W1)

- **Events.** The train journal's `gate-read` carries the gate's class, its minutes from launch to verdict, its failed
  and unjudged checks, its members and the drift stage's seconds (`drift_stage_s`, null for a gate that ran no stage:
  section 5.1); `probe`, `fault`, `parked`, `flake`, `unobserved`, `main-red`, `leased`, `unleased`, `lease-refused`
  and `lease-stolen` are events (the last in the lease journal, section 9.1), and so are a stamp journal's `stamping`,
  `stamped-by-lane`, `stamp-red`, `stamp-refused` and `stamp-died` (section 5.2); `held` and `hold-ended` bound a hold
  (the gate's, or OBSERVE's with the tick's why). A gate's minutes run from its launch to the tick that read its end,
  acting or observing (section 9.2), so a gate that ended while the driver did not act counts at most one tick period
  more than it ran. A lane verb run without the driver's `COBOL_LANE_ACTOR` in its environment (a hand `train.py`,
  `train_lane.py step`, `land_lane.py rearm` or `clear-halt`, a hand lease) appends a `hand` event to
  `<coord>/landing/hand.jsonl`.
- **`scripts/orchestrator/lane_measure.py`** is the measurement of kb/Work PB7073 as a command: it reads the journals
  (and, for trains older than the journal, the retired `history.jsonl` with the gate logs) and prints the tables of
  section 1. Over the recorded logs to the train in flight at the export it prints 204 trains built, 128 green, 73 red,
  275 gates, 111.6 gate-hours (54.6 not green) and 65 subset gates: the baseline. Its self-test plants a
  world of journals and logs and holds the two readings equal.
- **`scripts/orchestrator/lane_health.py`** prints one line per account lane (each with a train lane journal directory
  or a survey of its own) for the last 24 hours and the last 7 days, and
  `session_probe.py` shows it as `lanes  :` in every session (the figures whose events a later workstream adds, the
  probes, the unobserved cases, MAIN RED and a bounce, join the line with those events).
  A train of the window that is older than the lane's journals is taken from `lane_measure.py`'s reading of the retired
  record and counted with the journals' trains, so a lane that ran never prints as one that did not:

  `lanes  : mythos 7d: 61 trains, 9 red (15 %) · wasted 6.1 of 31.0 gate-h (20 %) · 4 probes, 2 remainder gates · 5 unobserved · stalled max 38 min · 1 stamping · 0 faults, 0 parked · drift stage median 4.2 min (31 gates) · 1 hand · 0.0 trains with no outcome per 100 built · 0 notes on two branches (3 h old) · driver ACT`

  A train an OBSERVE hold holds prints after the stall as `held <train> in <phase> N min (why)`, with no ⛔: the time
  under the hold is no time in its phase (`State.acting_s`), so the stall counts acting time only and a held train is
  never stalled; it counts no fault; and `held twice` counts the gate's holds only. Each figure has a threshold in
  `model_rules.json` `lane_health`, and a figure past it prints the line with ⛔ and the subjects behind it:

  | Figure | ⛔ when |
  |---|---|
  | red rate of trains, 7 days | over 15 % |
  | gate-hours not green, share, 7 days | over 20 % |
  | whole-population gates spent on attribution (section 4, step 4) | over 2 in 7 days |
  | a release held for a case observed only the second time (its case and evidence); a train held twice by its gate | any |
  | the drift stage's median wall time | over 6 min |
  | a subject past the deadline of its state (section 7.4) | any, with its age |
  | faults, 24 h (a train's, the planner's, a stamp's); a parked subject (a train, a stamp parked in the window) | any |
  | MAIN RED standing (with the job that has it, its state and its age against its deadline, section 4.1); a bounce open | any, with its age |
  | a pull request of a train that is over that the landing tick could not close (section 7.4) | any, with GitHub's answer |
  | hand events, 24 h (a hand take of a lease among them) | over 2 |
  | a lease stolen (its holder died holding it), 24 h | any: a line of its own after the accounts', each stolen lease with its holder and its taker, and the hand takes counted; none stolen, no line |
  | a finisher job in flight past the 90th percentile of its present phase, 7 days (section 10.1) | any: a line of its own after the accounts', each such job with its role and subject, the phase, its minutes and the percentile; a phase fewer than 5 jobs of the window had, no line |
  | trains with no outcome per 100 built; notes carried by two live branches (both asked of `flow_numbers.py`, which owns them: never computed a second time here) | none: `flow_numbers.py` and `model_rules.json` define no threshold for them, so the line prints both and ⛔ never names them |
  | driver, per lane: ACT, OBSERVE with its cause and why, or NOT RUNNING and why (section 9.4) | not running, or observing for any cause but a stop, while a subject of the lane (an open train, a held one among them, or a row of its own survey; beside a driver that is not running at all, a stamp that runs: nobody reads it back) is not terminal; a subject is one branch, so a stamp that runs stands for its branch's survey row (it says more), and the stop counts and names each branch once |
  | the owner's grant in force for the lane's account, in its words, read from the record (section 9.5) | a grants file that cannot be read (`GRANT FILE PROBLEM`) |

  The thresholds are the acceptance measures of the workstreams (section 12): a lane inside them prints one plain line.

- **The two flow figures are asked of their owner at every print.** `lane_health.flow_figures` calls
  `flow_numbers.train_figures` over the line's own window, 7 days (the call `flow_numbers.py` makes for its sixth number,
  over the trains of every lane of both accounts), and `flow_numbers.kept_duplicates`, the last full reading of duplicate
  work, with its age on the line (`(3 h old)`). The full reading is about half a minute of git: only
  `python scripts/orchestrator/flow_numbers.py` takes it, and the line never runs it. The first call reads the journals and
  the retired record, as `account_health` does, and the second reads one file: both take well under a second on the
  coordination directory, so the line asks them directly. A figure its owner cannot measure (no train record, no train
  built in the window, no reading kept, a reading that cannot be read) prints its words, then
  `flow_numbers.why_unmeasured` (`UNMEASURED` and the owner's reason in brackets, the wording the report and `--brief` print
  too), never a bare `UNMEASURED` and never a number. The window is `WINDOW_DAYS`, which `account_health`'s
  default and the `7d` of the line also read.

### 10.1 The facts of a job and the phases of its wall time

A finisher's hour was one number, its start to its end. The measurement of section 1 could say that the conflict
finishers took 34 hours in 72 and nothing of where in the hour, so a faster finisher had no measured basis to be designed
from. A job's record holds what happened to it and when (`Job.facts`, each `[kind, epoch seconds]`), each fact written at
its source and never derived later from a log:

| Fact | Written by | Read from |
|---|---|---|
| `registered` | `jobs.register` | the registration |
| `start` | the start's record (`jobs.start_completed`), once per start | the claim's completion |
| `merge` | the runner, with the start's end (`jobs.worktree_acts`) | the first merge commit the branch gained over the job's head: its commit time |
| `gate-start`, `gate-end` | the same | each gate run begun in the worktree since the start: the run store's own reading of a run's start (`gate_runs.run_started`) and its verdict file's last write; a gate cut off has a start and no end |
| `push` | the same | each push of the branch since the start, in the reflog of its remote-tracking ref; a fetch that moved the ref is no push |
| `finish` | `jobs.finish` | the agent's DONE or BLOCKED |
| `end` | the runner (`jobs.end_start`), once per start | the agent's exit |
| `close` | the lane's close (`jobs.close_job`) | the tick that closed the subject |

The runner reads the worktree as its agent exits, while its records are there, and writes the acts in the same write as
the end. The reading is a measurement: whatever it meets is said, and the end is recorded without the acts (a job with
no end recorded is a dead job, which the lane would resume).

**The phases.** A job's wall time is the sum of the gaps between consecutive facts in time, each gap named by the fact
that begins it (`lane_measure.PHASE`, `lane_measure.phases`): waiting for its start; at work, before its first recorded
act; after its merge; gating; after a gate; after its push; after its finish; ended, waiting for the lane; after its
close. After an account's trains, `python scripts/orchestrator/lane_measure.py` prints per role, the conflict finisher
first, each phase's jobs, its median and 90th percentile in minutes and its share of the role's wall time
(`phase_table`, `render_phases`), over the jobs registered in the window (`--since`, else the last `jobs.RETAIN_DAYS`
days), the live records and the retired store together (`window_jobs`). A job with fewer than two facts has no phase and
is counted apart (`N more with no facts`), never as a job whose phases took no time: every record written before the
facts were is one. The table is the measured basis a redesign of the conflict finisher is decided from; it is a
measurement, and it changes nothing a finisher does.

**A finisher past its phase.** `lane_health.finisher_line` names each finisher job in flight (`jobs.FINISHER_ROLES`)
whose present phase has run longer than the 90th percentile of that phase over the window's jobs of its role: its id,
its role and subject, the phase, its minutes, and the percentile with the count behind it. A phase that fewer than
`PHASE_MIN` (5) jobs of the window had has no percentile to be past, and prints nothing. A start's acts reach the
record only when the start ends, so the line reads the present start's acts itself, from the job's worktree and by the
runner's own reader (`lane_health.seen_now`): the record of a finisher in its gate holds its registration and its start
and nothing more, and read alone it would name every finisher past its first minutes. A job whose worktree cannot be
read is one the line says nothing of, and the window's ended jobs are read only while a finisher is in flight.

## 11. The replay harness (W7)

`scripts/selftests/orchestrator/lane_replay/` runs the lanes against planted worlds through their effects tables
(`train_lane.Effects`; the landing and review lanes' `effects`), no git, no gate and no agent.

- **Incidents.** `scripts/orchestrator/testdata/lane_replay/<name>.json` holds a recorded failure (the harness is
  `scripts/orchestrator/lane_replay.py`, its self-test `scripts/selftests/orchestrator/lane_replay/`): the world at its start (journals, reports), the
  answer each effect gives on each tick, where a crash is injected, and what must hold at the end (a terminal state
  within K ticks; events that must and must not appear). The first incidents are the recorded ones: the train released
  and then killed before its state was written (it must finish green with no second gate); a conflict finisher dead
  after its merge commit (a job of the review lane: it must be resumed at that commit within one tick,
  `scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py`; and a tip past the report's head that no job has is
  closed with the lane's head, never parked, `scripts/selftests/orchestrator/jobs/test_decide.py`); two takers of one
  worktree (the second must be refused: `two-takers-of-one-worktree.json`, a finisher reaching the train's worktree
  while its gate runs); a gate started beside a finisher (`gate-beside-a-finisher-20261212T220115Z.json`: after a host
  restart a finisher holds the train's worktree, and the regate is refused, journaled once, and run only after the
  finisher's lease ends; and with a finisher job running in a worktree, a gate that does not present its lease ends
  BUSY and a landing is refused while the finisher's own gate nests,
  `scripts/selftests/orchestrator/jobs/test_job_lease.py`);
  a finisher DONE and green on a BOUNCED branch whose report it never touched (it must reach review);
  a bounce while the driver observes (it must be journaled and printed); a gate that ended while the driver did not act
  (`gate-ended-while-the-driver-did-not-act-20261212T074209Z.json`: the gate ended at 08:24:39Z and the first acting
  tick read it at 08:34:22Z; replayed on the recorded ticks, the observing tick of 08:27:14Z must journal its end inside
  the hold, with the minutes the gate ran). W2's are a train whose host hung twice in one test and one whose host died
  twice (each gated again in its own worktree, then RED naming no check: the train of two split, each member alone,
  the train of one naming its member, no probe and no attribution gate), one whose second run was
  host-exhausted (one hold, the same train gated again, its member riding no other train), and a GREEN composed from a
  second observation (held, told once, released on the tick an open defect names its case); `lane_replay.kept` reads a
  kept train's gates, holds, trains, notices and `unobserved` events, an OBSERVE hold's events none of them
  (`train_state.observe_hold`). The search's reading of ABSENT (section 4): a train of two whose red is a self-test its
  second member adds (`red-on-a-self-test-a-member-adds.json`: ABSENT at the base and with the first member alone, FAIL
  with the second; the second is named from three probes, with no attribution gate, and the first rides the
  remainder), beside `locate`'s own cases in `train_lane/test_train_lane.py`. Attribution by probe only
  (DESIGN-pipeline.md 5.2): a recorded bisection re-expressed as probes
  (`bisection-re-expressed-as-probes-20261204T045640Z.json`: two subset gates of 79 minutes named d3a-2 with no
  control; the base probe passes both checks and d3a-2 alone fails them: five probes, no gate); a red already on the
  base (`main-red-blamed-a-member-20261129T031339Z.json`: one probe, named to nobody, MAIN RED); a flake
  (`flake-filed-not-retried.json`: passing at the base, with each member and at the head; filed, nobody named, the
  members GREEN on the next train); a combination (`combination-split.json`: red only with two members merged, red
  again at the head; split, each member alone GREEN, nobody turned back). `lane_replay.py recorded <measurement>`
  searches every recorded red train again and prints the whole-population gates the retired search spent and this one
  spends (none). The stamp's (section 5.2): the two
  members whose trees `generate.py` refuses, which cost two recorded trains five whole-population attribution gates
  (`stamp-red-refused-generation-20261213T013219Z.json`), replayed
  unstamped with their recorded audit blocks, which name no path either member changes (each stamp's base control finds
  POINTS RECORD 85 passing at the member's merge base: RED, each report turned back under the stamp's heading naming
  its control, nothing parked, the train planned without them, no attribution gate); the base control's own replays
  (`scripts/selftests/orchestrator/ready/test_ready.py` and `train_lane/test_train_lane.py`): a red green at the base
  (turned back, naming the control), a red that fails at the base too (a recorded census pin red: the base's stamp
  written, and the branch carried), one control that did not judge (REFUSED, started again, then PARKED), one shared red over
  seven branches on one base (one control, kept, every branch stamped), a self-test the branch adds (ABSENT at the
  base: RED), and a round parked on the retired answer (reopened, decided by one stamp); the READY reports written
  before the stamp (each stamped, then carried); a stamp
  that dies once (started again) and twice (PARKED); a tree that moves during the stamp; a kill between a stamp's start
  and its event, and between its end and its read-back (one stamp, the same end). An incident may give the recorded
  ticks (`schedule`: each tick acting or observing, at its time) and what the read must be (`read`: its class, the
  tick that reads it, when, its minutes).
- **The leases.** The world keeps each worktree's lease as the lock would: the lane's take resumes its holder's own
  live lease, takes over one of another boot (`reboots`) and is refused by another holder's live one; a planted second
  starter (`starters`: a finisher, a hand dispatch) tries the same take at its tick and holds the worktree or is refused,
  its refusal naming the holder. A gate or probe started while a second starter holds its worktree is counted
  (`beside`, the two-takers harm), and the outcome the sweep compares carries the leases the lane still holds, so every
  crash must leave none behind; the world ticks on while the lane holds a lease or a starter is still to act. The host
  and the second starters move at every tick, acting or observing.
- **The sweep.** For every phase of section 7.2, the two stamp steps (`train_lane.STAMP_STEPS`, their rows `stamp-read`
  and `stamp` of `PHASE_EFFECTS`) and every effect, the harness injects each of `SystemExit`, `OSError`
  and a kill, once before the effect and once after it and before its event, then ticks. It requires: a terminal state
  within K ticks; every effect's result applied once (one release, one record, one SPLIT per member); no fault repeated
  past FAULT_MAX without a park. A phase or an effect added to the lane is swept without a new case, because the sweep
  enumerates the table. The self-test runs it in parts, one kind at one point each (`lane_replay.sweep`'s `kinds` and
  `whens`), each part a case file of its own (`test_sweep_<kind>_<when>.py`), so the self-test runner deals the parts
  as it deals files; `test_lane_replay.py` holds the parts to `KINDS` x `WHENS`, each once, so a kind or a point added
  to the sweep is red until a part runs it.
- **The observed runs.** Each scenario also runs with OBSERVING (2) ticks in which the driver does not act before every
  acting tick, and each injection into an effect of the `observe` row (a gate's, a probe's or a stamp's read) runs
  that way. Such a run must end as the acting run alone ended (the same outcome and faults, a stamp journal's among
  them), with one `held` per hold, nothing but `gate-read` and `probe` journaled inside a hold, and no effect outside
  the `observe` row called while the driver does not act (`lane_replay.observed_failures`). The world's gate and probe
  may run for a while (`gate_s`, `probe_s`; the `slow` scenario), so an observing tick meets each of them running and
  ending; its stamp reads RUNNING once, then its answer, so an observing tick meets each stamp running and ending too.
- W9, W10 and W11 each add their incidents and their effects to the same harness.

## 12. The workstreams

Ordered by gate-hours saved for the work; each lands alone. The acceptance figure is read from `lane_measure.py` over the
seven days after the landing.

| Workstream | What | Files | Its test | Acceptance | Model |
|---|---|---|---|---|---|
| W1 | Journal events of today's lane, `lane_measure.py`, `lane_health.py`, the probe line | `train_lane.py` (the events only), `lane_measure.py`, `lane_health.py`, `session_probe.py`, `model_rules.json` | planted journals and logs: both readings equal; each threshold prints ⛔ | the baseline tables of PB7073 reproduce from the command | Sonnet for `lane_measure.py` (a port); Opus for the rest |
| W2 | UNJUDGED by evidence; UNJUDGED TWICE; the hold after an exhausted second run; the release waits for a `flaky_cases` defect | `gate_legs.py`, `gate.py` `_verdict`, `gate_verdict.py`, `gate_reuse.py`, `host_resources.py`, `train_lane.py`, `train.py` `release`, `work.py` | gate self-test arms: each evidence class; twice (case, hang, host death); twice under exhaustion; train-lane cases: the hold keeps the train, the release waits | gates RED whose every failed case is a non-observation: 31 (26.7 h) to the UNJUDGED TWICE ones; trains released over an unobserved case with no defect: 0 | Opus |
| W3 | `probe.py`, `train.locate`, the re-observation at the head, the filed flake, the split, MAIN RED | `probe.py`, `train.py`, `train_lane.py`, `gate_host.py` | `locate` cases: main, one member, a train of one, two members, a flake, the combination, a red naming no check, a different red in a probe | whole-population gates spent on attribution: 65 (25.4 h) to 0; members named with no control observed the same way: 0 | Opus |
| W4 | The `build-graph` target, the exclusive stage (every gate slot), the drift test | `build_targets.json`, `gate_legs.py`, `capacity.py`, `buildgraph.py`, `tests/WiseOwl.Cobol.Tests.BuildGraph/`, `NoBuildInThePopulationDriftTests`, the solution, the weights file, `.github/workflows/build-and-test.yml` | the drift test; a gate self-test arm for the stage and the key | gates naming `AnalyzerBuildsOnceDriftTests`: 14 (14.0 h) to 0 outside a build-file change | Opus |
| W5 | The drift stage by rule; `ready.py stamp`; the lane's detached stamp | `build_targets.json`, `buildgraph.py`, `preflight.py`, `gate_legs.py`, `gate.py`, `reports.py`, `train.py`, `train_lane.py`, `ready.py`, the implementer's prompt | gate self-test arms for the stage (red ends the gate; no case runs twice; an unmeasured class runs); `ready` cases (stamp, stale head, the lane's stamp read back, a dead stamp) | drift-class reds after the population: 23 (11.3 h) to 0; the stage's median wall time under 6 min | Opus |
| W6 | The tree observer; the handed tracked-file list | `tests/_shared/ProcessObserver.cs`, `OemConsoleCli.cs`, `TrackedTree.cs`, `gate_host.py` | observer witnesses: a grandchild holding a file, a tree that survives | file-in-use and `git ls-files` gates: 6 (4.4 h) to 0; child non-observations named by tree | Opus |
| W7 | The journal, the phases, membership by the merge, the `ensure` rewrite of `build`, `release`, `shelve`, `mark_red`, typed errors, the guard, the harness and its sweep | `train_lane.py`, `train_state.py`, `train.py`, `land_lane.py` `step_trains`, `landing_measure.py`, `lane_measure.py` and `lane_health.py` (they read the journals), `lane_replay/` | the sweep; the released-then-killed incident; `select` cases (stale, waits on a member, nobody chosen) | wedged time 9 h 16 min to 0; `fault` events never repeat past FAULT_MAX; trains with no outcome per 100 built: 22 to 0 | Opus |
| W8 | `settle.py` after both clean merges; no scalar in a pin; the citation baseline per source file | `settle.py`, `train.py`, `enqueue.py`, `audit_code_citations.py`, `RegistryShapeDriftTests`, the two ceilings | settler cases (clean merge only; never a judged value; equals a fresh computation); the registry-shape rule | landing conflicts naming the citation baseline: 3 of 13 to 0; reds on a count two branches both moved: 0 | Opus; Sonnet for the baseline split |
| W9 | Jobs, resume, `close_tip`, the lane's head | `jobs.py`, `review_lane.py`, `land_lane.py`, `reports.py`, `landing_states.py`, the finisher brief | the dead-finisher and BOUNCED incidents; the states table's drift test; `prefer` cases and the recorded abandon (7.5) | a subject past its state's deadline: 446 and 480 min to under one deadline; hand finisher dispatches: 9 to 0 | Opus |
| W10 | `worktree_lease.py`, its takers, the dispatch guard and the commit hooks | `worktree_lease.py`, `gate.py`, `enqueue.py`, `prune_worktrees.py`, the dispatch ledger, `scripts/hooks/dispatch_guard.py`, `.githooks/` | the two-takers incident; guard and hook cases (a second dispatch refused, a commit mid-gate refused, a stale lease taken over) | a second starter in a leased worktree: refused at the take | Opus |
| W11 | OBSERVE mode; `ensure` without a supervisor; `bounced` events | `landing_driver.py`, `land_lane.py`, `scripts/hooks/session_start.py` | the bounce-while-stopped incident | a bounce first seen later than one tick after GitHub reports it: 0 | Opus |

Order of dependence: W1 is first because every acceptance figure is read through it. W2 to W6 are independent of one
another: without W3, an UNJUDGED TWICE red of W2 names no member against a control, and without W6 a file-in-use red
is a test red that W3's re-observation at the head files as a flake rather than blaming a member. W7 replaces
the history file with the journals and moves W1's two readers to them in the same change; it carries the harness
that W9, W10 and W11 extend. W9 uses W10's lease where it is built and the job's own heartbeat where it is not.
