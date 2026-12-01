## Entry 4214 — 2026-11-30 23:17 PST — The resume unit decides five DECISION rows

`prune_worktrees.py` listed 22 DECISION rows. Seventeen already had a recorded decision in kb/Work: either
finish, or ABANDONED as superseded. This change records the other five, one addendum beside each note:

- **PB3252:** `worktree-wf_3a809b99-013-2` is ABANDONED. `git cherry origin/main` marks all 8 of its commits as
  already on main: train-20261201T055452Z landed them with DEVLOG 4211.
- **PB6436, PB6521, PB3236:** each SPLIT branch has commits main does not carry (10, 4 and 17), so it is to
  finish. plan_wave.py plans the finishers.
- **PB6574:** `train-20261201T061642Z` is to finish. The loop's lanes own the finisher for its one blocking review finding.

The four branches whose notes already recorded ABANDONED (271-1, bcc-1, 26c-2, c5e-2) were removed with `--apply --abandon`.

