# PB6641 addendum (2026-12-08, account 1): the same hang with the host only 54-59 % busy

The PB6913 gate (`acct1-PB6913`, run `000001-20261208T111037Z`, head b08d76c715) went RED on
`AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll` alone, a HarnessNonObservation:

- attempt 1: TimedOut at 360000 ms, 11.4 s of processor time, host 59 % busy
- attempt 2: TimedOut at 360000 ms, 10.8 s of processor time, host 54 % busy

Every other test passed: Conformance 30,522, Unit 45,708, RepoDrift 308 of 309, Characterization 39. One other gate
(the PB6912 branch) ran beside it.

The note's earlier observations had the host 95-98 % busy, which leaves starvation as a possible cause. Here about
half of 32 processors sat idle for both attempts, and the build used about 3 % of one processor's time. So starvation
for CPU does not explain this hang. The build is waiting on something: a lock, a child process or a pipe, as
`2026-12-02-git-ls-files-wrote-then-hung.md` found. The root-cause work should look there. Raising the time budget
would not fix it.
