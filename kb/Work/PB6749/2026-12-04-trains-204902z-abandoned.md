# PB6749: the two shelved trains 20261204T204902Z and -b3 abandoned (resume unit, 2026-12-04 evening)

This file stands beside the note (CLAUDE.md rule 8). Both trains aged into DECISION rows after every member they merged
reached main by another road:

- `train-20261204T204902Z` ABANDONED: its four commits are merges of `worktree-wf_26b0b935-cca-1` (PB2622, tip c47321d99824),
  `worktree-wf_4367e3b9-98d-1` (PB6183, tip 6663a80906d2), `worktree-wf_a205b365-ce4-1` (PB6751) and
  `worktree-wf_e93f9432-caf-1` (PB6749). The first two landed through train -b1 (merge c42c7908d8), PB6751 through
  train -b2 (merge 198751c85a), and caf-1 on its own (merge 4dddb0aa3e, DEVLOG 4374); `git cherry origin/main` lists nothing beyond main.
- `train-20261204T204902Z-b3` ABANDONED: the subset train of caf-1 alone; caf-1 landed through merge 4dddb0aa3e, so it carries nothing.

Their "added files absent from main" are DEVLOG `pending-` files that main numbered on landing.
