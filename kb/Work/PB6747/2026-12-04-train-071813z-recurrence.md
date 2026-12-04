## PB6747 addendum (2026-12-04): train 20261204T071813Z went RED the same way; its bisection did not reproduce it

The loop's train lane (mail `20261204-124324-loop-info-train-lane-train-20261204t071813z-s-fail`) reports that train
`20261204T071813Z` failed its gate (`E:\COBOL-coord\logs\train-lane-20261204T071813Z-gate1.log`, run
`000001-20261204T072233Z`) and that none of its three bisection gates (b1, b2, b3, the last a member alone) reproduced it.
The train lane's `history.jsonl` ends `"outcome": "red", "bisect_gates": 3, "red": null`.

Every red is a HARNESS NON-OBSERVATION, not a value mismatch:

| case | leg | attempt 1 / 2 | own CPU | host busy |
|---|---|---|---|---|
| ListingCliTests.ToStandardOutput_TheListingIsUtf8_AndTheDisplayLinesFollowIt("text") | Unit | TimedOut / TimedOut at 120 s | 0.0 s | 65 / 69 % |
| … ("html") | Unit | TimedOut / TimedOut | – | – |
| … ("json") | Unit | TimedOut / TimedOut | – | – |
| AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll | RepoDrift | non-observation | – | – |

The Unit leg's run total: 74 attempts, 9 retried, 6 unobserved.

**A narrower pattern than the 12-03 gates.** The 12-03 rows were spread across many tests. This red, and train
233643Z's (operator STATE 2026-12-03 18:25), carry the same four cases: the three ListingCli formats and
AnalyzerBuildsOnce. The ListingCli cases run `cmd.exe /c …\probe.cmd` through `OemConsoleCli.Run`
(`tests/WiseOwl.Cobol.Tests.Unit/OemConsoleCli.cs:64`). The probe used 0.0 s of its own processor time over 120 s, twice,
on a host at 65-69 % busy whose worst durable flush in attempt 2 was 2.1 ms. A child that never ran is not a slow child.
Before treating these four as the host's, rule out a deterministic wait in the OEM console probe itself (a console or stdin
handle the `cmd.exe` child inherits and blocks on when the run is not attached to a console), which would show as exactly
this: 0.0 s of CPU and a kill at the budget, independent of load. The fix belongs to whichever cause the measurement shows.
The member branches ride the next train (kb/Work PB6487).
