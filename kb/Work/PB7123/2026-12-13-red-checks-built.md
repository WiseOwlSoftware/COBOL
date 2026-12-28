# PB7123 — built: a red check is a red case, read from data

**What landed.**
- The self-tests write their verdict as data: `scripts/self_tests.py` (`verdict_name`, `verdict_record`, `write_verdict`,
  `read_verdict`, `main`) writes `self-tests.<platform>.<phase>[.<shard>].json`, every discovered file with its state,
  into `--verdict-dir`: the gate's run directory (`scripts/gate_host.py` (`Host.verdict_dir`, `Host.gate_form`,
  `Host.built_self_tests`), `scripts/gate.py` (`Gate._gate`)) or `TestResults/self-tests/` in CI, where each job that
  runs it uploads the directory as its own `test-results-*` artifact (`.github/workflows/build-and-test.yml`, three
  upload steps). `scripts/shard_weights.py` (`_refuse_shards_without_trx`) counts only shard artifacts.
- `scripts/orchestrator/queue_facts.py` (`_keep_jobs`, `bounce_jobs`, `fetch_bounce_results`) keeps the failed run's
  jobs that failed or were stopped, and their steps that did not pass, from the jobs API as `JOBS.json` beside the
  results.
- `scripts/orchestrator/land_lane.py` (`check_name`, `step_kind`, `shown`, `job_verdicts`, `red_checks`, `record_checks`,
  `branch_change`, `cause_text`, `RedFacts`, `classify_red`, `red_facts`, `classify_bounce`, `cause_note`): the red's
  checks against the record's, by one name; GENUINE for the branch's own check, RUNNER for one the record ran GREEN,
  MERGE for one it lacks, UNCLASSIFIED for one whose detail is unread, INFRA only for a job that died in machinery or
  was stopped (its time ran out, or it was cancelled: a verdict never comes from the clock), naming the job and the
  step. `scripts/orchestrator/landing_measure.py` records the checks as causes. A red's why is kept whole in the
  watch's record (`classify_bounce`) and the landing record (`landing_measure.record_red`), never cut to a line's
  length: the bounce finisher's brief quotes it, every check it names included (`test_red_checks.py` case_010).

**Witness tests.** `scripts/selftests/orchestrator/land_lane/test_red_checks.py` (9 cases, 19 expectations: the replays
below, the parts of a red, the old trx arms pinned, the live workflow's machinery and checks and each self-test job's
artifact, a job stopped in its self-test step); `scripts/orchestrator/queue_facts.py --self-test` (the jobs kept, read
back, refused); `scripts/self_tests.py --self-test` (the verdict file; every CI job that runs the self-tests uploads it
under `test-results-*`);
`scripts/selftests/gate/test_driver.py` (the gate hands its run directory); `scripts/shard_weights.py --self-test`.

**The acceptance figure.** The week's seven INFRA reds, replayed from their recorded jobs: run 49096111159 (merge 240f466e9d),
49055416390 and 49056857341 (#2746) and 48579409876 (merge d6d68a803e) read GENUINE with the file named and no re-queue
(48583734508, merge d6d68a803e's second red, failed the same job at the same file as 48579409876's `audits (selftests)`); 48789570759
(merge 16292c1366) reads RUNNER, re-queued once, and the same check red on another pull request is HELD; 48405268565 (merge 91e5ae87a1) stays
INFRA, naming `Linux shard 5/16` at its checkout. Origin/main's classifier reads the four replayed bounces INFRA.
Six of seven INFRA reds become one; the two blind second runs, 48583734508 and 49056857341, do not happen.

**Left, and why.**
- One spelling of a check across two streams: `land_lane.check_name` spells it here, and PB7077's `scripts/probe.py`
  (`check_of`, `audit_check`), not yet on main, spells it there. Whichever lands second calls the other's, and this note
  reads `landed` then.
- The figure on live reds: the share of INFRA reds that name a machinery step, read from `landing_measure.py`'s `reds`
  once merge groups run with the verdict files.
