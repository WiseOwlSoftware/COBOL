# PB6728: the resume unit's DECISION rows of 2026-12-04 02:10 UTC

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main c97044576a) listed 26
DECISION rows. Twenty-four were decided by the earlier files beside this note; those decisions stand, and this unit ran
`--apply --abandon` on the two that `2026-12-04-resume-decisions.md` decided ABANDONED (`pb6183-prose-hold`,
`train-20261203T214230Z`). The two new rows:

| Branch | Evidence | Decision |
|---|---|---|
| `worktree-wf_26b0b935-cca-2` | w20262314b (READY, tip 81445f739a), PB6741; no train contains its tip | TRAIN (PB6741): its report is READY at its tip, so the train lane carries it |
| `worktree-wf_26b0b935-cca-3` | w20262314c (READY, tip 8bd9bf8490), PB6744; merged into `train-20261203T233643Z` (765d1d12e2) | TRAIN (PB6744): it lands through train 233643Z, whose gate (w20262314t1) is pending |
