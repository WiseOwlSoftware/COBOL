## Entry 4535 — 2026-12-08 13:21 PST — PB6887, PB6921: the messaging transport's threads and its end name every fault and abort on none

**Mechanism.** PB6887 (half) was a messaging server that printed every line and then died at exit with 134, the CLR's abort for an unhandled exception. Its first half
put the child's stderr in every exit assertion and made the transport's thread bodies catch everything; PB6921 (review of that half) found those catch-alls discard
what they catch, so a recurrence would exit 0 and name nothing. Re-probe: not reproducible on this tree (the note's own runs: 375 class runs and 940 direct exchanges
under load on WSL; here `MessagingProcessTests` 25/25), so the open half was finished by construction rather than by a named exception.

**Fix shape.** One rule in `MessagingThreads` (design §5.5): a transport thread body catches every exception where it arises and recovers as from an end;
`MessagingThreads.Sort`, the rule's one home that every catch-all calls, keeps a socket's end (IOException, SocketException, ObjectDisposedException, OperationCanceledException, InvalidDataException) quiet, and anything else
goes to the transport's `Fault` seam (default `MessagingThreads.ReportFault`: one stderr line with the exception and stack; a started server's stderr is its log).
Sites: `SocketTransport.AcceptLoop` (accept and adoption arms), `ReadRing`, `PeerLink.Pump` (read loop and stream drop). Sibling sweep: `MessagingThreads.Start` now
takes a fault sink and guards every body (the activation drain's narrow catch and a post after the pump's catch were the uncovered arms). `MessagingPeer.End` now
never throws: each step runs under the same rule, a fault reported as `RunUnit.EndAtProcessExit` reports a failed close (design §5.6). `LiveProcess.ExpectCleanExit`
(exit 0 and empty stderr) replaces every `ExpectExit()` of `MessagingProcessTests`, so a reported fault fails the test with its text.

**Review round 1.** R1-1: `MessagingPeer.End`'s fault arm had no witness; `MessagingPeer.Fault` is now its seam and `MessagingPeerTests.EndNeverThrows_AFaultInAStepIsReportedAndTheNextStepStillRuns` makes a deadline timer's Dispose fault inside End (reported, or quiet for a socket's end) and proves the transport's close after it ran (red with `Ending` reverted to a bare call). R1-2: the pump's catch around the stream's drop reported every exception unfiltered; every catch-all now calls `MessagingThreads.Sort` (its `IsStreamEnd` is private, so no site can filter by hand), and `SocketTransportTests.TheFaultRuleIsQuietOnASocketsEndAndNamesEverythingElse` tables the rule.

**Tests.** New: `SocketTransportTests.AnExceptionInALinksPumpThatIsNoSocketsEndIsReportedAndTheLinkStillEnds`, `LiveProcessTests.ACleanExitFailsOnAnyStderrEvenWhenTheCodeIsZero`;
extended: the any-type accept failure and the unallocatable-length link assert their report, and the malformed frame, the OS accept failure and the non-ringing bell
assert none. Unit messaging and LiveProcess classes 133/133; Conformance `MessagingProcessTests` 25/25. No inventory rows (both notes `closes_rows: []` with reasons).

