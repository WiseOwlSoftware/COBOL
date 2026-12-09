# PB6641 addendum (2026-12-03): AnalyzerBuildsOnce non-observed again, host 99 % busy

**Source:** gate run `TestResults/build-local/000003-20261203T133914Z` of worktree `train-20261203T120035Z` (the CONFLICT
finisher of train 20261203T120035Z), head `35ae26e4b5`, gate slot 2 of 3; log
`E:\COBOL-coord\scratch\conflict-train-20261203T120035Z\gate.log`.

- RepoDrift `AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll`: the Release build of the
  runtime `TimedOut` at 360000 ms with 10.7 s of its own processor time, the host 99 % busy across the attempt; durable-flush
  median 318.6 ms (worst 593.7 ms). Attempt 2 was not run: the run directory could not be reset
  (`UnauthorizedAccessException` on `src\WiseOwl.Cobol.Analyzers\bin\Release\netstandard2.0\WiseOwl.Cobol.Analyzers.dll`,
  the killed build's tree still holding it; the kill-path lead of 2026-12-02-kill-path-untested.md). The other 253 RepoDrift
  cases passed; Conformance, Unit and Characterization passed whole.

**What this adds.** The change on this head over the branch's reviewed tip is a clean merge of main plus one regenerated JSON
(`scripts/spec/data/cite-resolve-baseline.json`): no build, analyzer or project input. A held file blocking the retry's reset is
a second mechanism beside the hang: the observer's kill does not release the tree's file handles before the restore.
