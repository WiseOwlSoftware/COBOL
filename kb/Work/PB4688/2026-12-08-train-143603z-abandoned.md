# PB4688: the train branch `train-20261208T143603Z` is abandoned (resume unit, 2026-12-08)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

train-20261208T143603Z ABANDONED: nothing unique remains. `git log train-20261208T143603Z --not main
worktree-wf_7eeaf108-ca0-1 worktree-wf_4bbfdd19-d75-5 worktree-wf_4bbfdd19-d75-7` lists only its three merge commits
(752c3fcf04, 28aada93ea, 59b3699b53), and `git show --cc` of each prints an empty combined diff, so no merge carries a
conflict resolution. Each member lands elsewhere:
- `worktree-wf_4bbfdd19-d75-7` (PB6887): an ancestor of main.
- `worktree-wf_4bbfdd19-d75-5` (PB5580/PB6712/PB6804): `git cherry worktree-wf_af1b1144-7b3-1 worktree-wf_4bbfdd19-d75-5
  main` marks all four commits `-`, so the finisher branch 7b3-1 (wave 20262387, READY) carries them; its sub-train
  20261208T143603Z-b3's gate was RED on this member, which 7b3-1 fixed.
- `worktree-wf_7eeaf108-ca0-1` (PB4688): `git cherry train-20261208T164656Z worktree-wf_7eeaf108-ca0-1 main` lists
  nothing, so train 20261208T164656Z (in flight, its review findings being finished) contains every commit.
