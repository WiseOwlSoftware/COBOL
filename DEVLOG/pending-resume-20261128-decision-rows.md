## kb/Work: the resume unit of 2026-11-28 decides the branch survey's DECISION rows

The branch survey (`prune_worktrees.py`) showed 11 DECISION rows. The resume unit read each one's report, review record and git ancestry:

- `worktree-wf_bfd20f03-a44-2` ABANDONED: `worktree-wf_b4c2565d-c5e-2` replayed it (`git cherry` leaves one commit unmatched, and the replay carries that commit's content).
- Finish (a finisher planned by plan_wave.py): c5e-2 (PB2306, PB2335), c0a-2 (PB2324), c0a-4 (PB2312), c0a-5 (PB2316), c5e-10 (PB6301), c5e-8 (PB6305).
- A finisher answers the round-1 review findings on a59a4c5f (PB6219) and aa5a72e7 (PB6342).
- Held: c3a-1 (PB2737). It merged the 2002-frozen 0ee-22 (PB5674, PB6167), so its worktree is locked with the same hold.
- closed-hierarchies-wave1 was already decided (land) in kb/Work/PB6168 on 2026-11-27.
