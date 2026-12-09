## Entry 4148 — 2026-11-29 14:42 PST — kb/Work PB6369: the train branch train-20261129T182540Z is abandoned as superseded by main

The resume unit of 2026-11-29 found `train-20261129T182540Z` among the DECISION rows of `prune_worktrees.py`. Its only commit merges `worktree-agent-ad37fdd65681429c7` (PB6369). Main already has that merge through `train-20261129T205212Z` (`378c5caf40`, pull request #2172), and `d42bb6c416`, the merged branch's tip, is an ancestor of main. The one file the train adds that main lacks is the pending DEVLOG entry that the landing stamped as 4146. The addendum `kb/Work/PB6369/2026-11-29-train-182540z-superseded.md` records the branch as ABANDONED, which lets `prune_worktrees.py --apply --abandon` delete it.

