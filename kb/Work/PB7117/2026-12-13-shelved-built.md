# PB7117: the shelved train branch is built, so the fix is complete

**Built** on branch `pb7080-decision-owners`; the record is `kb/Work/PB7080/2026-12-13-findings-built.md`. This is the
last sentence of the fix: a train branch whose report is shelved is closed by the lane and never surveyed as DECISION.
- `train.shelved_branches` lists the train branches whose report is shelved (`.red`) and that no live report names.
- The survey reads such a branch SHELVED (`prune_worktrees.shelved_rows`, `lifecycle`), a terminal state of
  `landing_states.STATES`.
- `prune_worktrees.py --apply` removes it once it is idle. The chooser's housekeeping (`next_unit.housekeeping`, the
  supervisor's `Invoke-Housekeeping`) counts it and runs the removal.
- The in-flight rule reads it as gone (`inflight.GONE_STATES`).
- A shelved train whose own commits a member still takes is kept until the member takes them (PB7131).

**Witness.** In `scripts/selftests/orchestrator/train/test_train.py`, `case_108` replays the survey of
2026-12-13T09:30:43Z. That survey read train-20261212T190414Z DECISION, its report shelved at enqueue. The case reads
it SHELVED, and a train with a live report beside a shelved one is not read over. Its CONTROL shows the survey before
this fix, which read a DECISION. `case_106` takes a SHELVED train's branch through `apply`, and
`scripts/selftests/orchestrator/next_unit/test_triage.py` checks the housekeeping count.

**Status.** Every part of the fix is built, so the note is `landed`.
