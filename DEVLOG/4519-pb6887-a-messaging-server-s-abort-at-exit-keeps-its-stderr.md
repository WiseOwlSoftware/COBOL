## Entry 4519 — 2026-12-08 08:19 PST — PB6887: a messaging server's abort at exit keeps its stderr, and the transport's threads let no exception out

A messaging server printed every expected line and died with 134 (the CLR's unhandled-exception abort) in a Linux merge group; the exit-code assertion kept only the number.
Not reproduced on this tree (MessagingProcessTests 25/25, SocketTransport/MessagingPeer/LiveProcess unit classes 63/63, Windows).

Fix. `LiveProcess.ExpectExit` asserts the exit code with the program's stderr in the failure message, and every exit assertion in `MessagingProcessTests` uses it, so the next
occurrence names its exception. The transport's own threads (no caller to catch for them) no longer catch a named few: `SocketTransport.AcceptLoop` (accept and adoption) and
`ReadRing` catch every exception, `PeerLink.Pump` posts `LinkLost` even when dropping the stream throws. Witnesses: `LiveProcessTests.AnExitCodeThatIsNotExpectedFailsWithTheProgramsStderr`,
`SocketTransportTests.AnAcceptFailureOfAnyTypeLeavesTheServerAccepting`. Note PB6887 is `half`: the thrown type was never seen.

