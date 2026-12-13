## Entry 4748 — 2026-12-13 04:56 PST — A failed self-test or audit in the merge group is a red check, never INFRA

Six of the seven merge-group reds the landing lane called INFRA in the week to 2026-12-13 were a script self-test that
failed. The lane counted reds only in trx files, so a red self-test read "no test failed" and was re-queued blind. Five
of the six were the branch's own self-test; three were re-queued, and two of those failed again before a finisher was
woken (kb/Work PB7123).

A red's cases are now its trx red cases and its red checks, read from data:

- `scripts/self_tests.py` writes its verdict as a file, every discovered self-test with its state, into the gate's run
  directory or `TestResults/self-tests/`, and every CI job that runs it uploads that as a `test-results-*` artifact.
- `queue_facts.py` keeps the failed run's failed jobs and steps from GitHub's jobs API beside the downloaded results.
- `land_lane.py` tells each failed step apart by the workflow it ran under, machinery (checkout, cache, setup, upload,
  GitHub's own steps, ci-gate's Verdict) or a check (a self-test, an audit, a test run, a step only CI runs), and names
  each check one way: `selftest::<path>`, `audit::<NAME>`, `step::<job>: <step>`. The branch's gate record is spelled
  the same way, so the two compare by name.

The branch's own red check is GENUINE, its finisher's at once, the file named. A red check the branch's gate ran GREEN
is RUNNER, re-queued once per cause and held on its second sighting. A check only CI runs is MERGE. A self-test step whose
job left no verdict file, as every run before this one, is UNCLASSIFIED with the reason. INFRA is left for a job that
died in machinery or was stopped (its time ran out, or it was cancelled), and its reason names the job and the step.

Replayed from the recorded runs, #2765, #2746 and #2646 read GENUINE, #2692 reads RUNNER, and #2607's checkout stays
INFRA. `scripts/selftests/orchestrator/land_lane/test_red_checks.py` holds the replays and the workflow's machinery list.

