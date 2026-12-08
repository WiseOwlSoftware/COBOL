# PB6640 addendum (2026-12-02, operator): the ListingCli probe killed again, in PB6706's gate

`ListingCliTests.ToStandardOutput_TheListingIsUtf8_AndTheDisplayLinesFollowIt(format: "html")` in gate run
000003-20261202T182515Z (branch `pb6641-drain-on-own-threads`, which reads every child stream on a thread of its own):
`cmd.exe /c probe.cmd` was killed at 120 s three times (18:33:35Z, 18:37:45Z, 18:39:49Z), with 0.0 s of its own processor time,
writing nothing to either stream, on a host 100 % busy. Since the harness's drain no longer waits for the thread pool, the
stall is in the probe's process tree (`cmd.exe` and the `cobol` it starts), as PB3412 records for process creation under load.
