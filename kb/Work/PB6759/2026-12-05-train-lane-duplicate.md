# PB6759: the train lane built a duplicate train of another account's branch (2026-12-05)

This file stands beside the note (CLAUDE.md rule 8).

**The incident.** At 2026-12-05 00:12:09Z account 1 built `train-20261205T001209Z` of its branch
`worktree-wf_37bfdf80-1fa-1`. At 00:12:10Z account 2's train lane built `train-20261205T001210Z` of the same branch. The
operator hold on the branch did not stop it, because the train lane reads the reports directory and never the branch
survey or its locks. Both trains read one READY report, and nothing in that report said which account owned the branch.
Account 2's train was gated twice, NOT RUN both times. It is abandoned
(`kb/Work/PB6728/2026-12-05-duplicate-train-001210z.md`).

**What this change does.** Every branch has one owning account, read by one reader, `scripts/orchestrator/owner.py`:
- the report's account field, which the dispatch spec now tells the implementer to write;
- else a train's members' owner;
- else the dispatch ledger's lane of the report's wave;
- else UNKNOWN, which every lane refuses loudly and never reads as its own.

The train lane's member selection (`train.ready_branches`) offers only this account's READY branches and names each one
it refuses. A train of two accounts' branches is never built (`train.train_owner`). The branch survey reads another
account's row OTHER ACCOUNT and an unknown one OWNER UNKNOWN. The landing and review lanes take neither, and each tick
names every row it passes over. The planner plans no finisher over either. Case 030 of
`scripts/selftests/orchestrator/owner/test_owner.py` replays the incident: account 2's `train_lane.real_effects(...).ready()`
never returns `worktree-wf_37bfdf80-1fa-1`, and account 1's does.

**Still open.** The train lane still reads no operator HOLD lock. Ownership no longer depends on one, but a hold that an
account sets on its own branch does not stop its own train lane.
