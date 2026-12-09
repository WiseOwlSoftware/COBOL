## Entry 4134 — 2026-11-29 09:30 PST — kb/Work PB6401: the red trains 20261129T044350Z and -b1 are abandoned as superseded by their members' branches

The resume unit of 2026-11-29 09:20 PST classified `train-20261129T044350Z` and `train-20261129T044350Z-b1` as DECISION rows with no report. Both gated RED, and every one of their non-merge commits is already on a member branch that lands on its own. The addendum `kb/Work/PB6401/2026-11-29-trains-044350z-superseded.md` records both branches as ABANDONED, so `prune_worktrees.py --apply --abandon` can remove them.

