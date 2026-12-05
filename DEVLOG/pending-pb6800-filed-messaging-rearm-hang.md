## PB6800 filed: a requestor never saw its killed server under gate load

PB5977's full gate went red on `MessagingPeerTests.ARequestorWhoseReadsTheOsLeavesPendingStillTakesItsFramesAndSeesItsServerKilled`:
its RECEIVE after the server's kill timed out at the 3.5-minute guard, on a tree that already carried PB6789's fix. The note
records the failure and the rearm path it points at.
