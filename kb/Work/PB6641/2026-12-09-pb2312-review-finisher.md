# PB6641 addendum (2026-12-09): AnalyzerBuildsOnce non-observed again, host 62-64 % busy

**Source:** gate run `TestResults/build-local/000006-20261209T174231Z` of worktree `wf_05bb8d55-c0a-4` (branch
`worktree-wf_05bb8d55-c0a-4`, the review-findings finisher of the PB2312 group, round 1), head `aeef51e843`, gate slot 3 of 3;
log `E:\COBOL-coord\scratch\findings-worktree-wf_05bb8d55-c0a-4\gate1.log`.

- RepoDrift `AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll`: the Release build of
  `WiseOwl.Cobol.Runtime.csproj` `TimedOut` twice at 360000 ms with 10.6 s and 7.1 s of its own processor time, the host 62 % and
  64 % busy; durable-flush medians 1.3 ms and 3.4 ms (worst 162.6 ms). The other 307 RepoDrift cases passed, and Conformance
  30,531, Unit 45,920 and Characterization 39 all ran and passed.

**What this adds.** The change since the branch's GREEN gate at `7dc1244564` is four kb/Work notes and three doc-comment
citations: no build, analyzer or project input. It is a third observation of the hang at a host well under saturation (after
`2026-12-08-hang-at-55-percent-busy.md`), which again points at a wait (lock, child or pipe), not CPU starvation.
