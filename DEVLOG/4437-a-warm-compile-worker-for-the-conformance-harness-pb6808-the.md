## Entry 4437 — 2026-12-05 19:35 PST — A warm compile worker for the conformance harness (PB6808, the open half)

A cold `cobol.exe` compile of a 40-line program costs 1.8 s of CPU even after ReadyToRun, and the same compile in a process that has already compiled once costs 0.45 s, so the runner-drift family, which started one cold compiler per program, paid the process again and again. This branch adds `cobol serve`, a compile worker that answers one JSON request per line and one answer per line, and makes `conformance-suite/harness/run.py` send the WiseOwl adapter's compile and flag operations to a few of them.

**The worker.** A request carries the arguments, the working directory and the whole environment of the cold command it stands for. The worker sets exactly those, runs the command through `Program.Parse` (the one route of every verb), captures both streams as bytes and restores its own directory and environment. Those two are the only process-global inputs of a compile (the compiler reads them through `CompilationInputs`), and requests run one at a time, so none is visible to the next. `--run` (any spelling), a nested `serve`, a bad line and an unenterable directory are refused with status 64 and a `refused` field; output past the request's limit ends that compile and is answered `overflowed`.

**The harness.** The adapter's new `compile-server` names the command and the operations it serves; `run` is never served, so a program is still its own process. `run.py --compile-workers` (default a quarter of `--jobs`, 0 is the cold path) holds the pool. A worker that dies, hangs, refuses or overflows ends only its request (NO VERDICT) and is replaced. A flagged test's control is compiled once per edition and run, and only a judged compile is remembered, so one crash is not copied to every test naming that control.

**Measured.** Two of the family's 32 shares (62 tests each, `--jobs 8`, a loaded host): CPU 239 s and 256 s before, 45.5 s and 49.4 s after; wall 59.5 s and 40.9 s before, 19.8 s and 22.1 s after. A worker holds 177 MB after its first compile and 235 MB after 60.

**Proved.** A differential over every compile of the suites, the diagnostics population and NIST (15,280, cold process against warm worker in the same directory, exit status, both streams and the hash of every file written): 7 differ, all programs that read WHEN-COMPILED, whose output holds the compilation instant and differs between two cold compiles as well. The silent-failure review found two real gaps (a refusal read as an exit status, a crash memoized onto a control) and two lesser ones (an unvalidated base64 answer, no output cap); all four are fixed with self-test arms. Two bugs of mine surfaced in the unit tests: `Resolve` throws for a parse with no source (`--version`), and a `MemoryStream` subclass whose span overload recursed through the array overload.

**Tests.** `run.py --self-test` (worker arms: same verdicts as cold, control compiled once, dead, hung, refusing and flooding workers), `CompileWorkerTests` (4, the worker as a real child process against cold twins), `CompileWorkerDriftTests` (3, which refuses a harness that starts a cold compiler per program).

**The child budget.** With PB6807 on main, `WorkerPool.request` holds one host-wide child slot for each compile request, its hang guard starting inside the slot; an idle worker holds none. `run.py --self-test` measures the hold on a one-slot pool (a mutant without the wrap fails it), and `ChildBudgetDriftTests` pins its place.

**Left open.** `scripts/guard-compile.sh`'s cold `--nist` loop.

