## Entry 4239 — 2026-12-01 09:26 PST — kb/Work PB5674: the first fix branch is recorded as superseded

The resume unit of 2026-12-01 found `worktree-wf_3da4b722-0ee-22` (report w20262150h, DONE 25 h, never landed) wholly
contained in `worktree-wf_2fd6cbd8-660-2`: `git cherry` printed no commit of its own. The addendum
`kb/Work/PB5674/2026-12-01-0ee-22-superseded.md` records it ABANDONED for that reason, so `prune_worktrees.py --apply
--abandon` may remove it; PB5674 lands through the other branch's finisher. No code changed.

