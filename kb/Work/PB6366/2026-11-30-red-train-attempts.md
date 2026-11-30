# PB6366, 2026-11-30: the two red train attempts that carried it

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

Train 20261130T023852Z merged four members, among them `worktree-wf_e4e7138e-440-5` (PB6366) and
`worktree-agent-a80e2624f1601b50e` (SymbolTable train B, PB6477-PB6480). Its gate was RED and the bisection
(`train-runs.jsonl`, 2026-11-30T03:12:31Z) ended on `worktree-wf_e4e7138e-440-5`; subset b2 (train B alone) was GREEN
and released, and train 20261130T044856Z carries that work forward. The two attempt branches hold nothing that is not on
main, on train 20261130T044856Z, or on `worktree-wf_e4e7138e-440-5` itself (commit 3de048ee68):

- `train-20261130T023852Z` ABANDONED: a red train attempt; its released members ride train 20261130T044856Z and its red member stays on its own branch for a finisher.
- `train-20261130T023852Z-b1` ABANDONED: the red bisection subset of the same train; same members, same disposition.

`worktree-wf_e4e7138e-440-5` stays: its report (w20262200e-PB6366-report.md) is SPLIT with the train's RED recorded, so
the next wave plans its finisher (kb/Work PB6398).

(resume unit 2026-11-30, `prune_worktrees.py` DECISION rows)
