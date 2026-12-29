# PB4401: a script self-test red classed INFRA, a new witness (2026-12-05, merge 67827fbe21)

This file stands beside the note (CLAUDE.md rule 8). It is a new witness of the note's section "A third wrong class, made
more frequent by PB4409".

**Seen.** merge 67827fbe21 (branch `notes-pb6769-plan-landed-note`) bounced from the merge queue twice: merge-group runs
47522791777 and 47524435566. Both failed the job "Windows script self-tests 1/2" on
`scripts/selftests/spec/code_reads/test_code_reads.py` case 35 (kb/Work PB6776, a deterministic witness defect). The lane
classed the first red INFRA ("no test failed ... a job died before or outside its tests"), re-queued it once, and the
second run was red again.

**Cause.** `scripts/orchestrator/land_lane.py` `red_facts` (line 910) reads a bounce's red cases only from the run's `*.trx`
files, and `classify_red` (line 876) returns INFRA whenever that set is empty. A Python self-test job writes no trx: its red
is a `FAIL` line and `=== SELF-TESTS: RED` in the job log, so a deterministic self-test failure reads as an infrastructure
death.

**For the fix.** `red_facts` reads the run's failed self-tests (the job log's self-test `FAIL` lines, keyed by case file)
into `failed`, so PB5483's one-re-run-per-cause holds them. INFRA is left for a run with no red trx case AND no red
self-test.
