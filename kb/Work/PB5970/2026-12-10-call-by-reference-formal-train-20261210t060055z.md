# PB5970 addendum (2026-12-10): call_by_reference_formal_passed_on timed out twice in a train gate, host 54-79 % busy

**Source:** train 20261210T060055Z's gate, run `TestResults/build-local/000001-20261210T060344Z` of worktree
`train-20261210T060055Z` (log `E:\COBOL-coord\logs\train-lane-20261210T060055Z-gate1.log`); its bisection ended on branch
`worktree-wf_455e4a24-d9a-1` (PB6962, PB6963: a preprocessor change to COPY ... REPLACING operands only).

- Conformance `ConformanceSuiteTests_P22.SuiteTest_IsNoWorseThanItsVerdictAllows(edition: "2023", id:
  "call_by_reference_formal_passed_on")`: the program `TimedOut` twice at 120000 ms with 5.0 s and 7.8 s of its own processor
  time, the host 79 % and 54 % busy, the volume probes fast (write-through append median 22.9 ms and 0.1 ms). The 2014
  run of the same case (`suited80aa3f638ff`) timed out once at 8.1 s of processor time and recovered on its retry.
- Both stack captures (`hung-stacks-166020-94374449.txt`, `hung-stacks-175508-94666174.txt`, and the 2014 one
  `hung-stacks-211728-95555646.txt`) show the main thread in `ActivationStack.RunOnRunUnitThread`'s `Thread.Join` and the
  `COBOL run unit` thread inside the recursion (`_PRG_CBRP_DPN.__Dispatch` / `ProgramTable.Activate` repeated), its top frame
  a `[DynamicHelperFrame]` under `CobolNum.FormatImage`, `ManagedPointer<T>.Cell` or the module's `Register` lambda. No
  thread waits on a lock, a pipe or a child: the run unit is RUNNING, at a runtime helper, and slow.
- Alone, at the branch head merged with origin/main e43fa0d3c2, the case passes in all three editions in 23.1-24.6 s each,
  compile included: `dotnet test tests/WiseOwl.Cobol.Tests.Conformance --no-build --filter
  "DisplayName~call_by_reference_formal_passed_on|DisplayName~pb5472|DisplayName~pb6963|DisplayName~pb6962"`, 17/17 Passed.

**Not the branch's.** The case's source (`conformance-suite/cases/14.9.4-CALL/call_by_reference_formal_passed_on.cob`) has
no COPY or REPLACE statement, so the branch's only compiler change (`ReplacingOperandReader`, `StatementCursor`) is never
reached and the compiled program is the one main compiles.

**Again at the finisher's gate, and beside it on another branch.** The finisher's gate of the same branch merged with
origin/main e43fa0d3c2 (run `000001-20261210T094444Z` of `wf_455e4a24-d9a-1`, head 9cea64f632) went RED on the same two
cases: the 2023 run of this case TimedOut twice at 120000 ms (7.0 s and 5.8 s of processor time, host 61 % busy, durable
flush median 393.4 ms on the first attempt) at 10:36-10:41Z, its 2002 and 2014 runs passing in 36.1 s and 31.0 s; and
AnalyzerBuildsOnce, this time its `git add -A` TimedOut twice at 120 s with 0.5-0.6 s of processor time (PB6641). In the
same window the concurrent gate of `wf_12a71ea2-48a-7` (run `000001-20261210T094126Z`, another branch) ran this case's 2023
form in 1 min 44.8 s, within its budget by seconds, while the earlier gates of the day ran it in 8-35 s. The run time is the
host's, not the branch's.

**Its cost alone.** Compiled at 2023 on the branch's build (`run_probe.py`, the case behind a `>>SOURCE FORMAT IS FREE`
line) the program prints the expected nine lines and takes 11.7-16.4 s of wall time and 9.7-11.2 s of its own processor
time over three runs, the heaviest single program of the suite by an order of magnitude: three chains each recursing to the
stack check. The whole `ConformanceSuiteTests_P22` class run alone passes 648/648, this case in 9.4 s. Under a gate it
received 5-8 s of processor time in 120 s with a third of the host idle, so it spent most of the attempt waiting, not starved of
CPU.

**Lead for the root cause.** This case differs from the NIST sightings: its three chains each recurse until the stack check
refuses an activation, about 100,000 activations deep on the 384 MiB run-unit stack (`ActivationStack.RunUnitThreadStackBytes`,
DESIGN-runtime-library §2.1). Every garbage collection during the descent walks the whole managed stack, so the run's cost
grows with the square of the depth; a `[DynamicHelperFrame]` top is where a thread parks for a GC suspension. On a host
where other gates allocate heavily the collections and the stack walks slow together, which fits a program that used only
5-8 s of processor time in 120 s. Measure the case's GC count and pause time (`DOTNET_gcServer=0`,
`dotnet-counters`) alone and beside a gate before choosing between a cheaper case (a bounded depth through an environment
knob the harness sets) and a budget the observer derives from the case.
