# PB6728: the resume unit's DECISION rows of 2026-12-04 05:20 UTC

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main a295ed3eaf) listed 24
DECISION rows. This unit ran `--apply --abandon train-20261203T214230Z-b1`, which `2026-12-04-resume-decisions-d.md`
decided ABANDONED. Four READY rows ride `train-20261204T045640Z` (gating, report w20262314t2 pending):
`worktree-wf_26b0b935-cca-1` (PB2622), `-cca-2` (PB6741), `-cca-3` (PB6744) and `worktree-wf_4c63b440-d3a-2` (PB6711).
The FINISH decisions of the earlier files stand for the other rows. Two rows had no decision of their own:

| Branch | Evidence | Decision |
|---|---|---|
| `worktree-wf_af12e80d-f4b-2` | w20262252b (SPLIT), PB6608; `git cherry origin/main` marks 4 of its 7 commits equivalent, and the other three landed under new SHAs (d78c2b494b, da1fbd9822, e532ca5b98); PB6607, PB6608, PB6609 and PB6611 are all `status: landed` | ABANDONED |
| `worktree-wf_4367e3b9-98d-1` | w20262315a (READY, tip 0fce05ca12), PB6183 open; no train contains its tip | TRAIN (PB6183): its report is READY at its tip, so the train lane carries it |

`worktree-wf_af12e80d-f4b-2` ABANDONED, superseded: wave 20262252 group B landed on main (d78c2b494b and its siblings). Its
only change main lacks is one paragraph of its pending DEVLOG entry (e05bc21b37: the oracle and Linux gate verdicts).
That paragraph is history, not code, and the entry is already on main.

The PB6448 (`worktree-wf_0054a8b7-11a-2`) and PB2248 (`worktree-wf_dd592772-57f-2`) rows stay FINISH. Each waits on the
1985 code re-read step that PB6510 owns, as their addenda record. They keep holding their members until the PB6728 fix
lands or that step runs. A finish decision cannot release them.
