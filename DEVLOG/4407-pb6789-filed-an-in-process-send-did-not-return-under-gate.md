## Entry 4407 — 2026-12-05 04:45 PST — PB6789 filed: an in-process SEND did not return under gate load

`MessagingPeerTests.ARequestAndItsReplyCrossTheSocketsAndTheTagsRouteThem` timed out at its 2 m 13 s guard in a full gate of a
branch that reaches no messaging code. It was not reproduced in 8 concurrent runs of the class alone. Filed beside PB6134,
whose class it repeats, with thread-pool starvation as the first hypothesis.

