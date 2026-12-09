# PB6475: the train branch `train-20261201T194333Z-b1` is abandoned (resume unit, 2026-12-01)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`train-20261201T194333Z-b1` is a bisect leg of the red train `train-20261201T194333Z` (abandoned in
`kb/Work/PB6606/2026-12-01-train-194333z-abandoned.md`). Its one commit, 7b686365fe, is the merge of
`worktree-wf_af12e80d-f4b-3` (PB6475). That member is superseded by `worktree-wf_b1c3551b-824-1`
(`kb/Work/PB6475/2026-12-01-f4b-3-superseded.md`), which landed on main in `train-20261201T221138Z` (6b52afce0a,
DEVLOG 4251). The branch carries no other work.

train-20261201T194333Z-b1 ABANDONED: a bisect leg that only replays the superseded `worktree-wf_af12e80d-f4b-3`, whose
work is on main through `worktree-wf_b1c3551b-824-1`. `prune_worktrees.py --apply --abandon train-20261201T194333Z-b1`
once this file is on main.
