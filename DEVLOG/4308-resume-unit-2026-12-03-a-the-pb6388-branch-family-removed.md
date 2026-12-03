## Entry 4308 — 2026-12-03 00:19 PST — Resume unit 2026-12-03 a: the PB6388 branch family removed; PB6716's sibling in prune_worktrees filed

PR #2329 merged (771366e281), so the resume unit removed the five PB6388 branches it records ABANDONED
(`worktree-wf_8f89a62f-e55-1`, `worktree-wf_bcff6b2b-23b-3`, `train-20261202T115221Z-b1`, `train-20261202T130428Z-b1`,
`train-20261202T130428Z-b3`) with `prune_worktrees.py --apply --abandon`. Run from the main checkout, the command
refused: the checkout sat on an operator branch behind origin/main and `abandon_record` reads kb/Work from the working
tree. The addendum `kb/Work/PB6716/2026-12-03-sibling-prune-worktrees-abandon.md` files that as PB6716's second site.
The other 22 DECISION rows each already carry a recorded decision on origin/main.

