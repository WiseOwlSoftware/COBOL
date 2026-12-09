## Entry 4158 — 2026-11-29 21:31 PST — kb/Work: four superseded branches recorded ABANDONED, and PB6499 filed

The resume unit of 2026-11-30 found four DECISION rows in `prune_worktrees.py` whose work main already carries. The
addenda record each ABANDONED so `prune_worktrees.py --apply --abandon` can delete it:
`worktree-wf_d0763057-145-1` (PB5763) and `worktree-wf_d0763057-145-2` (PB6486), each superseded by the train that
landed the same branch, and `train-20261130T004807Z` and `train-20261130T014814Z` (PB6258), both superseded by train
20261130T031748Z-b1 (PR #2179).

The same unit filed PB6499: the branch survey never computes a READY report's coverage, so every READY branch reads
DECISION. This entry lands the note with the addenda (one landing, notes only).

