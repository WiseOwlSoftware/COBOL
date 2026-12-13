## PB7089, PB7090: the land lane reads a red audit as a red case, never INFRA, and hands every BOUNCED end to its owner

**The lane failure (stop-the-line, kb/Work PB7068).** Pull request #2746 (`train-20261213T002418Z`) left the merge queue
twice. Merge-group runs 49055416390 and 49056857341 both failed in `audits (selftests)` alone: one self-test,
`scripts/selftests/hooks/lease_commit_guard/test_guard.py`, was RED on Linux because a hook had been committed without its
executable bit. No trx case failed. The land lane's watch read the first red as INFRA ("no test failed ... a job died")
and re-queued it, and the second run failed the same way. The watch then ended BOUNCED. No mailbox message reached
`to-mythos`, and the train's report stayed DONE. The bounce was found by hand 30 minutes later.

**Re-probe.** `gh run view 49056857341 --log-failed` printed 408 lines: 290 from `audits (selftests)` (the line
`self-test ...test_guard.py: RED (exit 1)`, two indented `FAIL` lines naming `.githooks/pre-commit`, and
`=== SELF-TESTS: RED — 1 of 258 failed`) and 118 from `ci-gate` (`ci-gate FAILS — audits=failure`). The attempt record
`001660-...-train-20261213T002418Z.json` holds both reds as class INFRA, acts `requeue-bounce` then `finisher`.
`gh run download 49056857341 --pattern test-results-*` returned rc 0 with every trx case green. `red_facts` therefore built an
empty `failed`, and `classify_red` read that as INFRA.

**PB7089, the fix.** `queue_facts.fetch_bounce_results`, GitHub's one reader, now writes the run's failed jobs' log beside
the results (`FAILED-LOG.txt`). A later fetch of the same run asks for the log alone. `failed_steps` reads each failed
(job, step), its `=== <NAME>: RED` verdicts and the self-tests it ran RED. `land_lane.check_reds` turns them into red cases:
`self-test:<path>`, and `audit:<NAME>` for a verdict line or for a failed step that runs a gate audit. The new
`gate_audits.ci_step_audits` reads which audit each CI step runs from the workflow, and drops a command that is a prefix of
another, so the 1985 verify_publishable step names one audit. A GREEN record lists every audit and passed the ones its lane
ran (`gate_audits.audits_run`). That is now the one rule, and `gate_host.Host.audit_commands` calls it too.
`classify_checks` classifies checks by the existing rules: GENUINE when the record's gate did not run the check, RUNNER
when it ran GREEN there. The decision is recorded above `REQUEUE_BOUNCE`: an audit or self-test is deterministic, so a red
one never earns the re-queue (`bounce_step`). INFRA now means a failed run with no red test and no red verdict. A run whose
failed log was not fetched is UNCLASSIFIED.

**PB7090, the fix.** `WatchEffects.bounced` (`land_lane.finish_bounce`) runs on every watch that ends BOUNCED: one from a
classified merge-group red, and one from a required check red before the queue, which is now the `FINISH` act so a stop
holds it. A train is released as a refused one is: `train.refuse` now takes the `## Merge queue BOUNCED` section and its
event, and a member named by a red line (`red_evidence`: self-test RED and `FAIL` lines, never the verdict summary that
lists unrun tests) turns SPLIT. Any other branch's own report turns SPLIT from READY or DONE (`train.turn_split` now takes
its statuses). The owner's account lane, read from the survey row, gets one mailbox question with the PR, run, class,
reason and what was marked.

**Tests (replays).** `scripts/orchestrator/testdata/run-49056857341-log-failed.txt` is a 46-line excerpt of the run's
selftests and ci-gate lines. `test_queue_watch.py` cases 024–026 cover four things:
- `failed_steps` on it.
- `red_facts` and `classify_red`. The trx alone still read INFRA; with the log the red is RUNNER, and the self-test case is
  GENUINE when the record ran no tooling. A ci-gate-only log is INFRA, a missing log is UNCLASSIFIED, and a failed
  line-endings step with no verdict is `audit:LINE ENDINGS`.
- The watch on PR #2746. It ends BOUNCED at the first red with no re-queue, tells owner `mythos` once, and a stop holds it.
  A pre-queue red is told to its owner `operator`.
- `finish_bounce`. It shelves a train, turns a DONE report SPLIT, reports a report it cannot mark, and writes one inbox
  question per bounce.

The queue_facts self-test covers the log fetch and the backfill.

**Sibling sweep.** Grepping `red_cases|fetch_bounce_results|bounce_source|CI_BOUNCE_RESULTS|no test failed|INFRA` across
scripts found nothing else that classifies a merge-group red. `gate_legs.py` reads the bounce's trx only to order a gate,
`landing_measure.py` records the class it is given, and `enqueue.py` classifies none.

**Verdicts.** Targeted self-tests (land_lane, train, train_lane, owner, gate, queue_facts):
`=== SELF-TESTS: GREEN — 24 ran in 167s`. test_queue_watch.py after cases 024–026: `=== SELF-TESTS: GREEN — 1 ran in 40s`.
`work.py check`: 6083 work items, all well-formed.
