# PB5970 addendum (2026-11-30): three sequential NIST cases and AnalyzerBuildsOnce, again at about 60% host load

**Source:** gate run `TestResults/build-local/000001-20261130T223701Z` of worktree `wf_726ce45f-4bb-1` (wave 20262229 group A,
PB6560 review finding R1-1), head `4fda2764f8`. The branch changes a unit test, the cite-resolve baseline and two kb/DEVLOG files;
no NIST program and no runtime build reaches it.

- `NistProgram_MatchesGolden` SQ204A (P0), SQ214A (P4) and SQ224A (P0): each `TimedOut` twice at 120000 ms. SQ204A's two
  attempts used 2.7 s and 2.4 s of processor time with the host 58% and 60% busy; the durable-flush probes had medians of 1.5 ms
  and 3.9 ms. Conformance was 29,881 of 29,884.
- RepoDrift `AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll`: the Release build of the
  runtime `TimedOut` twice at 360000 ms, using 10.6 s and 11.2 s of processor time, with the host 59% busy.

**What this adds.** The host was not saturated (about 60%, not the 98-100% the note's evidence recorded), and each hung process
used a few seconds of processor time in 120 s. So these processes were waiting, not starved of CPU, which matches the earlier
addenda's "harness wait no CPU measure explains". The root-cause step they name (a dump of the hung process before the kill)
still has not been taken. Not probed in this filing.
