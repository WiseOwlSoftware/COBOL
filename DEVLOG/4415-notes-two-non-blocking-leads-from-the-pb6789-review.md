## Entry 4415 — 2026-12-05 07:32 PST — Notes: two non-blocking leads from the PB6789 review

The branch review of PB6789 left two non-blocking leads. PB6797 files the three messaging test comments that still say the transport's accept loops and pumps run on the thread pool (`MessagingPeerTests.cs` lines 22 and 46, `SocketTransportTests.cs` line 19). PB6798 files `SocketTransport.ConnectTo`'s unbounded blocking `Socket.Connect`, which blocks indefinitely against a full listener backlog now that PB6789 removed the 10 s connect timeout. No code changed; both notes are open.

