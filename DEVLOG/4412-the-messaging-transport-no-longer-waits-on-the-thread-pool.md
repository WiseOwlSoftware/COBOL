## Entry 4412 — 2026-12-05 06:21 PST — The messaging transport no longer waits on the thread pool (PB6789)

A full gate's Unit host failed `MessagingPeerTests.ARequestAndItsReplyCrossTheSocketsAndTheTagsRouteThem` after 2 m 13 s: the requestor's SEND did not return. It did not reproduce alone or in 8 concurrent
class runs, and the note's first hypothesis was pool starvation.

**Re-probe.** A new test queues `ProcessorCount * 8 + 16` blocking items on the pool, then runs the same exchange. On the unmodified tree it failed with the guard's `TimeoutException` (2 m 18 s). So the
runtime's SEND did wait on the pool, and a user program's own blocking work could starve it the same way.

**A first fix that was not enough.** Starting the accept loops and pumps inline instead of `Task.Run` still failed (2 m 19 s). `dotnet-stack report` of the hung test host showed both peers waiting for
events: on Windows the IO poller queues every asynchronous socket completion to the worker pool, and `ConnectAsync(...).GetResult()` waited on it too.

**Fix, at the one place the rule belongs.** `MessagingThreads.Start` starts a dedicated background thread, and every blocking socket job of the transport runs on one: each listener's accept loop
(`Socket.Accept`), each link's pump, each bell ring read (a receive timeout of the ring's 5 s). `Connect` is the synchronous `Socket.Connect` (the 10 s connect timeout went with the async connect; a
listener now accepts on its own thread, so its backlog does not stay full). The pump's own read is `Socket.Poll` in 250 ms slices and a read of what the poll reported, so it holds no receive pending and
stays cancellable for the PB6486 re-arm; a test's `ReadStreamAsync` seam still replaces it. `McsFrame.ReadAsync`/`FillAsync` are gone: `McsFrame.Read(Func<Memory<byte>, int>)` is the one frame reader and
`Read(Stream)` calls it. The accept retry delay waits on the listener's stop handle instead of a timer. DESIGN-message-control.md 5.5 describes the threads and records the rule.

**Witness.** `MessagingPeerTests.ARequestAndItsReplyCrossTheSocketsWhileEveryThreadPoolThreadIsBlockedElsewhere` (fails before, passes in 123 ms after). `SocketTransportTests`'s awaited-versus-synchronous
read test became `TheReadThroughADelegateThatTakesOneByteAtATimeAnswersWhatTheStreamReadAnswers`.

**Tests.** MessagingPeerTests + SocketTransportTests + PlatformAssumptionTests 69/69; 8 concurrent runs of the first two 8 x 57/57; `MessagingProcessTests` 25/25; Unit filter
Messaging|Mcs|ServerActivation|Drift 31,292/31,292.

**Residual.** On Linux the runtime's epoll event loop also hands asynchronous socket completions to the pool; the transport no longer issues one, so nothing there waits on it.

