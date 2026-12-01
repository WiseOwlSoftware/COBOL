## Entry 4225 — 2026-12-01 03:03 PST — The resume unit decides the two BLOCKED code-read DECISION rows

`prune_worktrees.py` listed 15 DECISION rows. Thirteen already had a recorded "finish" decision in kb/Work. This change
records the other two, one addendum beside each note:

- **PB5575:** `worktree-wf_dd592772-57f-1` (25 commits not on main) is to finish. CODE READ LANDING is red on 61 stored
  1985 code reads.
- **PB2248:** `worktree-wf_dd592772-57f-2` (14 commits not on main) is to finish. CODE READ LANDING is red on 32 stored
  1985 code reads.

Neither can finish without a reader and refuter re-read, which a plain finisher cannot dispatch (PB6510). The drain plan
(`plan_wave.py --dry-run --drain`) planned 0 groups. Most held notes wait behind same-member collisions with these two
branches, with `pb6470-step1-iocontrolbinder-w20262218c` (27 reads), or with `worktree-wf_3da4b722-0ee-22`, which waits to land.

