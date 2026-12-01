# PB6148: the finished branch and the two it replayed carry nothing main lacks (resume unit, 2026-11-30 d)

`worktree-wf_dd592772-57f-3` ABANDONED: its three commits (f52259e6b8, 2c80be0a48, ee063de29a) are patch-equivalent
to commits on main (`git cherry origin/main worktree-wf_dd592772-57f-3` prints `-` for each, at main 252629e878), and
PB6148 is `status: landed`. The file named as absent from main is its `DEVLOG/pending-*` entry, numbered at landing.

`train-20261130T181415Z` ABANDONED: it carries the same three commits (each `-` under `git cherry`) plus its train merge.

`worktree-wf_532ad453-91f-1` ABANDONED: its two commits (1635e39850, bd2fe50596) are patch-equivalent on main.
