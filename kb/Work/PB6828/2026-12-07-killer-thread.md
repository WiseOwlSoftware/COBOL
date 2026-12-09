# PB6828 addendum, 2026-12-07: the killer thread reads an identity that never throws

Round-2 review lead R2-1 of PB6828's branch, carried on the PB6843 group's branch (`worktree-wf_730b9d1b-fff-1`, finisher
round 2). In `ServerActivationTests.KillingTheRequestorWhileItsServerHasNotNotifiedEndsTheWaitAndKillsTheLaunchedCommand` the
killer thread read the hang server's identity with `ProcessIdentity.Of`, which throws `ArgumentException` when no process holds
the id and `InvalidOperationException` when the process ends while its start time is read. Either can happen: `LiveProcess`
retries a start, and the first process's id file is read before the retry writes it again. An exception on that thread is
unhandled and ends the test host, so the whole Unit leg reads as a crash, not as this test's failure.

Fix (tests/WiseOwl.Cobol.Tests.Unit/ServerActivationTests.cs):
- `ProcessIdentity.TryOf(int)` catches both and returns null; the killer thread uses it and leaves `_hung` null, so the test's
  own assertion ("the command's identity was not read") fails the test, not the host.
- The id file is read by `HungPid()`, which treats an unparsable or momentarily locked file (the server writes it by a rename)
  as not yet there, where `int.Parse(File.ReadAllText(...))` could throw `FormatException` or `IOException` on the same thread.
- Test `AnIdentityNoProcessHoldsIsNoneAndNeverThrows`: `Of(int.MaxValue)` throws `ArgumentException` (no process holds that id
  on Windows or Linux) and `TryOf(int.MaxValue)` is null. The `InvalidOperationException` path (a process ending between
  `GetProcessById` and `StartTime`) has no deterministic witness without a clock; it is the same catch.

Evidence: `dotnet test tests/WiseOwl.Cobol.Tests.Unit --filter FullyQualifiedName~ServerActivationTests`: Passed 9, Failed 0.
