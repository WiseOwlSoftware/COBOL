## Entry 4334 — 2026-12-03 13:20 PST — Resume unit: the first PB6308 branch is abandoned, PB6713's READY branch rides a train

A night resume unit on 2026-12-03 decided the two new DECISION rows of `prune_worktrees.py`
(`kb/Work/PB6728/2026-12-03-resume-decisions-night.md`). `worktree-wf_d4ca7bff-d2b-1` is ABANDONED because its finisher
`worktree-wf_bcfd9bc6-898-1` replayed every commit of it (one by regenerating a conflicted citation baseline).
`worktree-wf_fd7670df-b20-1` (PB6713) is READY at its tip and goes to the train lane. The unit also gave `pb6183-prose-hold`
a READY report so a train gates it; its own gate had gone red only on host-starved non-observations.

