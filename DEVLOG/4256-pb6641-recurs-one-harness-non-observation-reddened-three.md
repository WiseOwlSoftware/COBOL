## Entry 4256 — 2026-12-01 18:22 PST — PB6641 recurs: one harness non-observation reddened three trains on 2026-12-01

`AnalyzerBuildsOnceDriftTests` was a HARNESS NON-OBSERVATION in three train gates (20261201T122519Z, 20261201T184213Z and
20261202T012521Z) and in the operator gate of PB6587. Train 012521Z failed on it alone. In each case a Release build was
killed at 360 s after using about 10 s of processor time, on a host 95-100 % busy. Each one-member train was named red
(kb/Work PB6643), went to SPLIT, was restored by hand and waited for the next train: two rounds of about 45 minutes lost.
The addendum `kb/Work/PB6641/2026-12-01-it-reds-every-train.md` records the gates and says what is owed: the root cause of
a build that waits rather than works, not a longer timeout.

