## Entry 4440 — 2026-12-05 19:46 PST — PB6828: file the ServerActivationTests notify-and-end flake

Merge-group run 47578426814 (Linux shard 14/16, 2026-12-05T22:47Z) failed on PR #2454 (pb6818-perf, lazy catalogs), which
touches no server-activation code: `ServerActivationTests.ACommandThatNotifiesAndEndsAtOnceStillCountsAsStarted` reported
"the start command of server 'SERVED' ended with exit code 0 before its server was published". This entry files
`kb/Work/PB6828.md`, a MINOR process-only test-infrastructure defect related to PB6793 and PB6802. No code changed.

