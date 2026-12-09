# PB6509: the replayed trains recorded ABANDONED (resume unit, 2026-11-30, account 2)

At main `f59bdca6d6`, `python scripts/prune_worktrees.py` read each branch below IN FLIGHT as "replayed by <carrier>
(DECISION): every commit of it is on that branch, patch-equivalent or identical". Each carries nothing its carrier does
not, and each holds its files against every group, the carriers' own finishers included (the cycle this note files). So
each is abandoned in favour of its carrier, whose finisher lands the work; the abandon record also takes the branch out
of `replay_view`'s sources. The fix of the class stays PB6509's.

- `train-20261129T031339Z` ABANDONED, replayed by `worktree-wf_532ad453-91f-1`: every commit of it is on that branch.
- `train-20261129T031339Z-b1` ABANDONED, replayed by `worktree-wf_532ad453-91f-1`: every commit of it is on that branch.
- `train-20261129T034344Z-b1` ABANDONED, replayed by `worktree-wf_532ad453-91f-1`: every commit of it is on that branch.
- `train-20261129T044350Z-b3` ABANDONED, replayed by `worktree-wf_532ad453-91f-4`: every commit of it is on that branch.
- `train-20261129T051505Z` ABANDONED, replayed by `worktree-wf_399fd4fa-38d-1`: every commit of it is on that branch.
- `train-20261129T051505Z-b1` ABANDONED, replayed by `worktree-wf_399fd4fa-38d-1`: every commit of it is on that branch.
- `train-20261129T052059Z` ABANDONED, replayed by `worktree-wf_399fd4fa-38d-1`: every commit of it is on that branch.
- `train-20261129T052059Z-b1` ABANDONED, replayed by `worktree-wf_399fd4fa-38d-1`: every commit of it is on that branch.
- `train-20261129T061915Z` ABANDONED, replayed by `worktree-wf_8d29eb54-bcc-1`: every commit of it is on that branch.
- `train-20261129T065133Z` ABANDONED, replayed by `worktree-wf_399fd4fa-38d-1`: every commit of it is on that branch.
- `train-20261129T220229Z` ABANDONED, replayed by `worktree-wf_387f14c3-cd3-1`: every commit of it is on that branch.
- `train-20261129T232916Z` ABANDONED, replayed by `worktree-wf_3f84eda1-74d-4`: every commit of it is on that branch.
- `train-20261129T232916Z-b1` ABANDONED, replayed by `worktree-wf_3f84eda1-74d-4`: every commit of it is on that branch.
- `train-20261130T002329Z` ABANDONED, replayed by `worktree-wf_3f84eda1-74d-1`: every commit of it is on that branch.
- `train-20261130T044546Z` ABANDONED, replayed by `worktree-wf_02caab65-271-1`: every commit of it is on that branch.
- `train-20261130T044546Z-b1` ABANDONED, replayed by `worktree-wf_02caab65-271-1`: every commit of it is on that branch.
- `train-20261130T044546Z-b2` ABANDONED, replayed by `worktree-wf_02caab65-271-1`: every commit of it is on that branch.
- `train-20261130T052148Z-b1` ABANDONED, replayed by `worktree-wf_02caab65-271-3`: every commit of it is on that branch.
- `worktree-wf_53280479-6a9-1` ABANDONED, replayed by `worktree-wf_532ad453-91f-1`: every commit of it is on that branch.
- `worktree-wf_532ad453-91f-8` ABANDONED, replayed by `worktree-wf_399fd4fa-38d-1`: every commit of it is on that branch.

Two notes branches are superseded by `notes-pb6509-replay-hold-cycle`, which carries their records:

- `notes-abandon-trains-20261130` ABANDONED, superseded: its one commit (6cf1067c2e, five trains recorded ABANDONED)
  is cherry-picked onto `notes-pb6509-replay-hold-cycle`, which lands it with this note.
- `notes-resume-abandon-20261130b` ABANDONED, superseded: its record of three trains (`train-20261130T011315Z`,
  `train-20261130T021321Z`, `train-20261130T031748Z`) repeats what `notes-abandon-trains-20261130` records, now
  carried by `notes-pb6509-replay-hold-cycle`.
