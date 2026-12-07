**2026-12-07, the same failure on Windows, in a local gate.** The whole-population gate of `train-20261207T021148Z` at
68893b1657 (run `TestResults\build-local\000001-20261207T021413Z`, slot 2 of 3 with a second gate holding slot 1, 31 of 32 host
child slots held) went RED on this one Unit case alone: `ACommandThatNotifiesAndEndsAtOnceStillCountsAsStarted` [445 ms], "the start
command of server 'SERVED' ended with exit code 0 before its server was published" (ServerActivationTests.cs line 160). The branch
changes no C# (the conformance suite's Python lint and four test programs), so the race is not Linux-only: it shows on Windows
under a loaded host too. Its server log was in the test's temp directory, which the test removed.
