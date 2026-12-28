# PB6728: the resume unit's DECISION rows of 2026-12-04 01:15 UTC

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main cdcd77f100) listed 25
DECISION rows. Twenty-two of them were decided by `kb/Work/PB6728/2026-12-03-resume-decisions.md`, `-afternoon.md`,
`-evening.md`, `-night.md` and `-late.md` (the last is in the merge queue as merge 4ef79b3445). Those decisions stand. The three
new rows:

| Branch | Evidence | Decision |
|---|---|---|
| `pb6183-prose-hold` | finisher `worktree-wf_4367e3b9-98d-1` (w20262315a, READY, tip c095f61986) cherry-picked its three commits onto main | ABANDONED |
| `train-20261203T214230Z` | its gate was RED (w20262312t1, run 000001-20261203T214559Z); train `train-20261203T233643Z` re-trains its other three members | ABANDONED |
| `notes-pb6720` (detached) | its tip 9160baced0 is on origin/main; no in-flight group or checkpoint names it | removed |

`pb6183-prose-hold` ABANDONED, replayed: the PB6183 finisher `worktree-wf_4367e3b9-98d-1` carries every commit of it
(d847e6c4a6 as da5ff94757, 7555074818 as d0d7711ff1, bca92dcf94 as ed2378a3d6). It also resolved the PB5900 conflict that
dropped the branch from train `20261203T214230Z-b1`. The PB6183 work lands through the finisher.

`train-20261203T214230Z` ABANDONED, superseded: its gate went red. Its members `worktree-wf_bcfd9bc6-898-1` (PB5908),
`worktree-wf_fd7670df-b20-1` (PB6713) and `worktree-wf_4c63b440-d3a-2` (PB6711) are re-merged in train
`train-20261203T233643Z`, together with PB6744. That train's gate is running (w20262314t1, pending). Its fourth member,
`pb6183-prose-hold`, lands through the PB6183 finisher. The train lane owns the classification of the old train's red.
The new train's gate verdict settles whether a member caused it.
