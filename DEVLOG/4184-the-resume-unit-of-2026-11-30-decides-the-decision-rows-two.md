## Entry 4184 — 2026-11-30 09:23 PST — The resume unit of 2026-11-30 decides the DECISION rows: two abandoned, one to land, six to finish

`prune_worktrees.py` listed 21 DECISION rows under the owner's drain (`STOP-drain`). A drain dry run
(`plan_wave.py --dry-run --drain`) plans finishers for five of them (PB5575, PB2248, PB6148, PB2410, PB6487) and holds
the rest behind same-member collisions. The decisions recorded as kb/Work addenda:

- **Abandoned.** `worktree-wf_b4c2565d-c5e-8` (PB6305): wave 20262216 group A replayed it onto main, so all seven of its
  notes are landed and its five tests are in main's tree. `worktree-wf_3f84eda1-74d-1` (PB6452): it is replayed by
  `worktree-wf_2fd6cbd8-660-1`, inside the train that is waiting to land.
- **To land.** `golden-2002-8` (PB5597, PR #1759): GREEN at e27732a4c0. It needs a review of the commits after its CLEAN
  round-1 head, 9d52319d7e.
- **To finish.** `pb6470-step1-iocontrolbinder-w20262218c` (PB6470), once 27 1985 code reads are re-read. It holds
  about 30 notes behind collisions, including four drain finishers. Also the five branches released from the 2002
  freeze on 2026-11-29: c3a-1, 26c-2, 26c-3, 26c-8 and 27d-6.

