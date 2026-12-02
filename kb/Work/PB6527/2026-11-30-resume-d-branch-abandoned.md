# PB6527: the wave 20262225 group A slice branch carries nothing main lacks (resume unit, 2026-11-30 d)

`worktree-wf_3c08b65c-051-1` ABANDONED: every one of its five commits (7924369226, 45d97eebe5, 6fd6239f5b, 4e1dedc9dd,
71fcd0998e) is patch-equivalent to a commit on main (`git cherry origin/main worktree-wf_3c08b65c-051-1` prints `-` for
each, at main 252629e878). PB6527, PB6528 and PB6530 are `status: landed` on main. The one file `prune_worktrees.py`
names as absent from main is its `DEVLOG/pending-*` entry, which the landing that carried the work numbered under
another name. Nothing is lost by removing it.
