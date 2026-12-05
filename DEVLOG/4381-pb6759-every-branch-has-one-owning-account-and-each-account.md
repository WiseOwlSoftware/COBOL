## Entry 4381 — 2026-12-04 19:17 PST — PB6759: every branch has one owning account, and each account's lanes take only their own

The owner's rule of 2026-12-04 is that each account runs its own branches start to finish. Until now only hand-set HELD
locks kept it, and the train lane does not read those. On 2026-12-05 at 00:12:10Z account 2's train lane built
`train-20261205T001210Z` of account 1's branch `worktree-wf_37bfdf80-1fa-1`, one second after account 1 built its own
train of the same branch. Account 2's train was gated NOT RUN twice and is abandoned (kb/Work PB6728).

This change gives every branch one owning account, its lane (`operator` or `mythos`), and one reader of it,
`scripts/orchestrator/owner.py`. The reader takes the report's `**account:**` field first. A train with no field takes
its members' owner. Otherwise it uses the dispatch ledger's lane of the report's wave. If none of these gives an owner,
the owner is UNKNOWN, which every lane refuses loudly with the remedy and never reads as its own.

How the owner is recorded:
- `make_dispatch_specs.py` records the dispatching lane in the ledger and the spec.
- The implementer writes it into its report.
- `plan_wave.py` writes it into the groups file, and a groups file planned under the other account renders nothing.

How the lanes use it:
- `train.ready_branches` offers only this account's READY branches.
- `train.train_owner` refuses a train of two accounts' branches.
- The branch survey reads another account's row OTHER ACCOUNT and an unknown one OWNER UNKNOWN.
- The landing and review lanes take neither, and each tick names every row it passes over.
- The planner plans no finisher over either.

The drift test `scripts/selftests/orchestrator/owner/test_owner.py` plants reports and rows of two accounts. It asserts
that each account's train lane, survey, landing lane and review lane take only that account's own branches, and that an
unknown owner is refused loudly.

