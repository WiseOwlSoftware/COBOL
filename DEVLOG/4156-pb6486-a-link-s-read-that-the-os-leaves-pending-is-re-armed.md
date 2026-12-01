## Entry 4156 — 2026-11-29 20:51 PST — PB6486: a link's read that the OS leaves pending is re-armed, so a killed server's end reaches a waiting RECEIVE

**The hang.** A gate's Unit host waited 110 minutes in `MessagingPeerTests.AServerKilledWithAnActiveMessageIsAbnormalTerminationAtTheRequestor`.
The requestor's RECEIVE (no CONTINUE AFTER) never saw the end of the server it was waiting on after `server.Abort()`.

**Re-probe.** The scenario does not hang when it runs alone. 500 serial runs, 3,200 runs on 16 lanes with the thread pool
loaded, and 4,000 runs under forced compacting GCs all passed. It does hang inside the whole Unit host: 3 of 6 runs of an
8-lane copy of the scenario, run beside the other 43,449 tests, hung at least once. A reflective dump of a hung run showed the
link registered and not ended, its pump awaiting a header read, nothing queued, and the socket polling readable with
`Available = 0`, so the end had reached the socket. A `dotnet-dump` of the host showed the receive's `NativeOverlapped` still at
`STATUS_PENDING` (0x103). The OS had never completed the read, and nothing else could post the `LinkLost`. Of the note's three
candidates it was the second (a Windows AF_UNIX receive that misses its peer's close); the dump rules out the registry and
the wake.

**Fix.** Every read a `PeerLink` pump issues now runs under its own token (`ReadSomeAsync`). `PeerLink.Rearm` cancels that
token, and the pump issues the same read into the same buffer again. A read that did not complete transferred nothing, so
no byte is lost. `McsFrame.ReadAsync` now takes the pump's read as a function, and every caller changed with it: the pump, the
bell reader and the async-versus-sync frame test. `MessagingPeer.Run` waits at most `RearmInterval` (one second, on the wake's
own wait, since it is no COBOL deadline) and calls `SocketTransport.RearmReads` after each interval with nothing taken. Design
§5.5 of DESIGN-message-control.md records the rule.

**Tests.** A new seam, `SocketTransport.ReadStreamAsync` (`MessagingPeer.ReadStreamAsync` at the peer), leaves a read pending
until it is cancelled, as the OS did, so the mechanism reproduces deterministically:
`SocketTransportTests.AnEndTheOsLeavesPendingIsSeenOnceTheReadIsRearmed`,
`SocketTransportTests.ARearmedReadLosesNoByteOfAFrameItWasHalfWayThrough` and
`MessagingPeerTests.ARequestorWhoseReadsTheOsLeavesPendingStillTakesItsFramesAndSeesItsServerKilled`. With `Rearm` disabled
all three fail by the guard, not by a hang. Every statement of `MessagingPeerTests` now runs under the guard (`Within`), and
the notify tests' accepts wait through a guarded `Accepted`. In the whole Unit host the 8-lane scenario then ran with 0 hangs,
and one RECEIVE took a re-arm interval, the rescued case.

**Self-review.** Rearm racing a read that completes: a cancel of a disposed token is caught, and data that completes the read
wins over the cancel. A cancel of `_stop` (the link's end) still ends the pump and posts `LinkLost` once. `RearmReads`
enumerates the concurrent dictionary without a snapshot. The per-read linked token is one allocation per socket read, which
is small beside the system call.

**Verdicts.** Unit (messaging classes) `Passed! - Failed: 0, Passed: 127`; RepoDrift `Passed! - Failed: 0, Passed: 264`;
Conformance messaging `Passed! - Failed: 0, Passed: 69`; the whole Unit host with the probe: 43,452 passed, the probe's report
the only failure.

