## Entry 4434 — 2026-12-05 17:04 PST — One host-wide budget for every child process the tests and run.py start

**Defect (kb/Work PB6807).** One Conformance test host ran 31 `conformance-suite/harness/run.py --jobs 8` processes, 203 `cobol.exe` on
32 processors at 100% CPU: each of the runner-drift comparison's 32 partitions sized its own parallelism, and nothing bounded the sum.
A second gate doubled it, and the load turned unrelated cases into non-observations (PB5970).

**Fix.** One counting semaphore per machine, sized to the processors (DESIGN-test-build-ci.md section 3.11.3). It extends the gate cap's
mechanism rather than adding a second: `scripts/gate_slot.py` `ChildSlots` reuses its lock primitives and slot directory
(`<git common dir>/cobol-gate-slots/child-slots/<k>.lock`, an OS byte-range lock the OS drops when the holder dies) and leaves out what
a process pool does not need (tickets, classes, commit admission, job binding). `tests/_shared/ChildSlotPool.cs` speaks the same
protocol (`FileStream.Lock` is `LockFile` on Windows and `fcntl` on Linux, which is what Python's `fcntl.lockf` is), so a C# holder
and a Python holder exclude each other; within one process a slot is claimed in memory first, because POSIX locks do not exclude
threads of one process. The cap is the directory's `cap` file, else the processors.

- Only a leaf holds a slot, for its life: run.py's `execute`, and `ProcessObserver.Observe` for every budget but a supervisor's. The
  supervisor (run.py under `PythonInstrument`, `ObservationBudget.ForSlotHolders`) holds none, or 32 supervisors would hold all 32
  slots and starve their children; no holder ever waits for a slot, so the pool cannot deadlock.
- A child's clock starts when it holds its slot (run.py's hang guard runs from `Popen`; the observer's budget starts after
  `Acquire`), so one program's hang costs another program nothing. A supervisor's budget is credited with its children's recorded waits
  over its parallelism (a ledger file the observer names in `WISEOWL_COBOL_CHILD_WAIT_LEDGER`; `WaitForExitWithCredit`, tested with a
  stepped clock).
- `ConformanceSuiteRunnerDriftTests.Jobs` is now the constant 8, a ceiling on one run.py's threads. `gate_slot.py child-run -- <cmd>`
  holds a slot around a command; `status` lists the held child slots.
- Siblings: the `ForChildren` caller left (`AnalyzerBuildsOnceDriftTests`, a `dotnet build`) is one leaf; the seven other
  `Environment.ProcessorCount` sites in tests (thread counts, report text) and ArchOracle's `--jobs` carry `child-budget-exempt:`
  reasons. `ChildBudgetDriftTests` refuses a new site, a run.py observed any other way than as a supervisor of slot holders, and a
  run.py launch that does not acquire before it starts.

**Measured** (one gate's Conformance project, 30,235 tests, `dotnet test --no-build`, Debug, cold cache, 32 processors at 100% with
other gates running; peak = `cobol.exe` descendants of the test host, sampled every 300 ms): before `aa2026f619` peak 244, wall 1,261 s,
above 32 in 107 of 376 samples; after peak 32, wall 1,020 s, above 32 in 0 of 492; the same 30,235 passed.

**Tests.** Unit `ChildSlotPoolTests` (6: cap, threads, cap file,
the leaf/supervisor split, the credited budget, the ledger sum), Conformance `ChildSlotCrossLanguageTests` (a Python holder excluding the C# pool and freed by the OS when killed; the git common directory); `gate_slot.py --self-test` arm 17;
RepoDrift `ChildBudgetDriftTests` (4); `run.py --self-test` (its stub processes draw slots from a pool of their own).

