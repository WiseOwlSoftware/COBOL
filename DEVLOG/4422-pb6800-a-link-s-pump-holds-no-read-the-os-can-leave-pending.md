## Entry 4422 — 2026-12-05 09:31 PST — PB6800: a link's pump holds no read the OS can leave pending, so a killed server's end reaches a starved requestor

**Mechanism.** A gate's `MessagingPeerTests.ARequestorWhoseReadsTheOsLeavesPendingStillTakesItsFramesAndSeesItsServerKilled` waited
out the unit guard at the RECEIVE after `server.Abort()`. A re-probe on this tree reproduced it deterministically: the note's seam
(every other read left pending, the rest `stream.ReadAsync`) with every pool thread held timed out at 20 s, and the same kill through
the link's own read passed. Since PB6789 the production pump polls and reads on its own thread; the PB6486 seam still read through
an asynchronous socket receive, which needs a pool thread to complete or to be cancelled, so the re-arm interval could not end it.

**Fix.** The pump never leaves a receive pending: `PeerLink.ReadWhenReadable` polls in 250 ms slices and reads at most
`Socket.Available` bytes (readable with nothing held is the end). The re-arm mechanism (`MessagingPeer.RearmInterval`,
`SocketTransport.RearmReads`, `PeerLink.Rearm`) and its seam (`ReadStreamAsync`) are deleted, and `MessagingPeer.Run` waits on the
wake alone. The accept seams of `SocketTransportTests` (`FailsOnce`, `DeliversAnUnadoptableSocketOnce`) no longer accept through the
pool. Design §5.5 is rewritten.

**Witnesses.** A server killed with every pool thread held, at the peer and at the transport, and a frame that arrives in three
pieces. Targeted: Unit messaging classes 128/128, Conformance messaging 73/73; load (8 concurrent hosts x 3 rounds under a CPU soak)
24/24 hosts green. No inventory row (closes_rows: []).

