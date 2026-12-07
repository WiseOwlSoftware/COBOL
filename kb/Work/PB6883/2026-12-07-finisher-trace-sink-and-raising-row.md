# PB6883 addendum 2026-12-07 (finisher): the trace's sink, and the 1985 row that named the deleted RAISING visitor

The gate at `2d944bf603` was red on two tests; both are fixed at the cause.

## 1. The I-O status trace opened a host path outside HostFile

`SharedExtendOpenDriftTests.OnlyHostFileOpensAHostPath` flagged `IoStatusTrace.cs`'s `File.AppendAllText`. The test has no
exemption category, and none belongs to it: the trace is an implementor diagnostic, no COBOL file connector, so `HostFile` (the
opener of a connector's paths, §2023:9.1.15) is not its opener either. The runtime already had the mechanism for a diagnostic log
several writers append to: the message server's log (`ServerLog`, DESIGN-message-control.md §5.4.5, kb/Work PB4745), shared
`ReadWrite | Delete`, positioned at the end before every write under one lock.

**Decision.** That class is now the runtime's one multi-writer log, `SharedAppendLog` (`src/WiseOwl.Cobol.Runtime/Control/`, moved
from `Messaging/` and renamed, every caller changed), and the trace writes through it: one sink per process
(`IoStatusTrace.Sink`), so every run unit and thread of a process appends through one handle and one lock. `File.AppendAllText`
opened `FileShare.Read`, which refused a connector of the run unit that wanted to write the same path and was refused by one that
held it for writing, and its `IOException` arose inside the `FileConnector.Status` setter, where a connector's own handlers read it
as the statement's host failure: the trace could change the status the program was told. A trace that cannot be opened or written
is now a `CobolImplementorFatalException` (no exception condition, caught by no connector; the run stops at its activation
boundary, and `critical_status.py` reads a trace with no `end` as `unrun`). Across processes the log keeps its documented residual
(a write that starts inside another process's seek-and-write); the harness gives each run its own trace file.

Witness: `tests/WiseOwl.Cobol.Tests.Unit/IoStatusTraceTests.cs` (eight threads by 400 lines through one sink, each line whole and
once; the trace's handle and a connector's read-write, read and write handles admit each other in either order; an unwritable trace
is `CobolImplementorFatalException` at its first and every later event, never an `IOException`).

## 2. 1985-FMT-X.5.4.2 named `VersionConformancePass.cs#VisitRaisingPhrase`

Superseded by round 2 (`2026-12-07-finisher-round-2.md`): `VisitRaisingPhrase` is restored and the row is as main has it.

PB6883 deleted the phrase visitor (the RAISING gate is asked once per statement). The row's witness was retired through
`record_verdicts.py --edition 1985` (verdict CONFORMS restated unchanged; the prose names `VisitExitStatement`, already a witness, as
the refusal; the earlier PB2410 retirement mark kept). No other row of any edition names the member. `code_read_landing.py --base
origin/main --rev HEAD`: "no stored code read names code this change moves or rule text this change changes", so no code read is owed.
