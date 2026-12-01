# PB5970 addendum (2026-12-01): AnalyzerBuildsOnce timed out twice with the host 100% busy

**Source:** gate run `TestResults/build-local/000002-20261201T111204Z` of worktree `train-20261201T102651Z` (the review-findings
finisher of PB6592's train), head `694ad29da3`, gate slot 2 of 3. The branch changes `.github/workflows/nightly.yml`, CI shard
counts, `tests/_shared/test-weights.json`, the one-leg declaration and docs; no runtime or analyzer source.

- RepoDrift `AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll`: the Release build of the
  runtime `TimedOut` twice at 360000 ms (11:21:59Z and 11:28:13Z), using 9.3 s and 10.6 s of processor time itself, the host
  100% busy across both attempts; durable-flush medians 1.7 ms and 490.4 ms (worst 2667.6 ms). Conformance was 29,940 of
  29,940 in the same run; the other 250 RepoDrift cases passed.

**What this adds.** Unlike the 2026-11-30 addendum (about 60% load), this host WAS saturated, and the run volume's flush
latency rose to half a second in the second attempt: the same test is a non-observation at both loads, so load alone is not
its cause. The parent's named root-cause step (a dump of the hung `dotnet build` tree before the kill) is still untaken.
