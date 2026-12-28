# PB4571 — another occurrence: merge bd37eb1af8, run 46430760608, Windows shard 2/7 (2026-11-30)

**Observed.** Merge-group run 46430760608 (head `gh-readonly-queue/main/pr-2200-c0edc06529…`, branch
`worktree-wf_34857d32-ea8-16`) passed every job but `Windows shard 2/7`. Its steps (`gh run view 46430760608 --json jobs`):
Unit 13:47:02–13:50:17, RepoDrift and Characterization green, then `Conformance, this shard` started 13:50:29 and never
finished; the job's `timeout-minutes: 30` cancelled it at 14:17:52 (job 13:42:52–14:17:52). The other six Windows shards'
Conformance steps took 2 m 46 s to 4 m 49 s. The `Upload test results` step never started, so the run's artifact list
(`gh api repos/WiseOwlSoftware/COBOL/actions/runs/46430760608/artifacts`) holds every shard's `test-results-*` except
`test-results-Windows-shard-2`, and the job log had expired (BlobNotFound) by the time a finisher read it. The landing lane
classified it UNCLASSIFIED: exactly the evidence gap this note names.

**Not the branch (measured on the merged tree).** Finisher of `worktree-wf_34857d32-ea8-16`, at the merge of origin/main
5cea9d4af3 (ea52c76929), Debug (the Windows leg's configuration), `WISEOWL_COBOL_SHARD=2/7`, `--blame-hang-timeout 8m`:
five runs of the Conformance shard 2/7 population, the last four with `CI=true` and `WISEOWL_COBOL_COMPILE_CACHE=off` (CI's
cold store): 4212 passed, 0 failed, no hang, durations 1 m 8 s, 1 m 12 s, 2 m, 1 m 22 s, 1 m 55 s
(`E:\COBOL-coord\scratch\finish-worktree-wf_34857d32-ea8-16\shard2*.log`). Shard 2's ten heaviest classes are
`ConformanceSuiteTests_P29/P12/P25/P26/P16`, `NistDifferentialTests_P1`, `VersionMatrixTests_P6`,
`BothRunnersVerdictDriftTests_P5` and `OptionalWordSubsetDriftTests_P7/P3`. Whether one of them hangs only on a GitHub
runner, or the runner stalled, still cannot be told from the run: the fix shape above (a step-level timeout inside the job's,
`--blame-hang`, the classifier reading the blame sequence) is what would have named it.

**Rate.** Two hung, evidence-less shards on record (run 41779240040, Windows shard 6/7, 2026-11-04; this one), each costing
a bounce and a re-queue or a finisher. In the last 200 merge-group runs this is the only cancelled run whose cancelled job was a
single shard over its time limit (the other two cancelled runs, 46402214306 and 46361064955, were cancelled whole).
