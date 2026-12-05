## Entry 4419 — 2026-12-05 08:36 PST — Server activation no longer waits on the thread pool (PB6793)

PB6789's transport fix left `ServerActivation.Launch` (PB4745) waiting on pool work: `listener.AcceptAsync`, `process.WaitForExitAsync` and two `CopyToAsync` pipe drains. Under a starved pool a SEND that activates a not-yet-running server waited for the pool to grow, as the in-process SEND had.

Re-probe: the new `ServerActivationTests` queue `ProcessorCount * 8 + 16` blocking pool items and launch a server whose command connects to `WISEOWL_COBOL_MCS_NOTIFY` (python's socket module has no AF_UNIX on this host). On the unmodified `ServerActivation.cs` two of the three tests failed after 34 s and 37 s; the exit-before-notify test passed because it never needs the accept.

Fix at the one launch: the accept (`AcceptOnce`) and each pipe drain (`Drain`) run on `MessagingThreads.Start` threads, and `Launch` waits itself, in 20 ms slices, on the accept's task and `Process.HasExited`, checking the kill between slices. The exit code is read with the synchronous `WaitForExit`. A connection that arrives after the start was abandoned is closed by the accept thread (`TrySetCanceled` before the listener closes). The cleanup continuations run synchronously on the draining thread. Cost: two background threads per started server for as long as its pipes last, where the async drains held none.

Sibling sweep: no other `Async`, `Task.Run` or `ContinueWith` pool wait remains in `src/WiseOwl.Cobol.Runtime/Messaging/` (the two `*Async` members of `SocketTransport` and `MessagingPeer` are test seams with synchronous defaults). The PB6789 review's R1-1 (stale test comments that say the transport runs on the pool) is corrected in `MessagingPeerTests` and `SocketTransportTests`.

Branch review R1: the tests' started command is one C# program compiled once per class with Roslyn and run as `dotnet server.dll <mode>`, where each test had built a file-based `dotnet server.cs` inside the starved-pool window (about 11 s each, and a build cache left under `%TEMP%/dotnet/runfile` per run); the class now runs in under a second. A fourth test pins design 5.4.5's kill: a requestor killed while its server has not notified ends the wait with an interrupted start and the launched command is killed. With the kill check dropped from the wait loop it fails at the guard.

Goldens: none; this is runtime plumbing with no COBOL-visible behaviour. Rows re-verdicted: none.

