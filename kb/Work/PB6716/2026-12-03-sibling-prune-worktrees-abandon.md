# PB6716 sibling: `prune_worktrees.py --abandon` reads the abandon record from the main checkout's working tree (resume unit, 2026-12-03)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

The same mechanism as PB6716 (a tool that reads kb/Work from the main checkout's working tree instead of from
origin/main) has a second site, with the opposite symptom: a decision committed on origin/main is invisible.

`apply()` in `scripts/prune_worktrees.py` takes `work_dir = REPO / 'kb' / 'Work'`, and `abandon_record` searches that
directory. At 2026-12-03 the main checkout sat on the operator's branch `notes-1985-diag-defects-20261202` at 981d8ea791,
behind origin/main cc50b2a062, which carries `kb/Work/PB6388/2026-12-03-e55-1-family-abandoned.md` (PR merge cc50b2a062). Run from
E:\COBOL, `--apply --abandon worktree-wf_8f89a62f-e55-1` printed "not abandoned: no kb/Work note records the decision to
abandon worktree-wf_8f89a62f-e55-1" and removed nothing. The same command run from a checkout of the merged merge cc50b2a062 tip
(E:\COBOL-wt\notes-resume-20261202n, where `REPO` resolves to the script's own tree) printed "abandoning
worktree-wf_8f89a62f-e55-1: decision recorded in kb/Work/PB6388.md" and removed it, then the four branches it replayed.

Fix direction: one shared reader of the committed register (origin/main's tree, the base every lane works from) for
every orchestrator tool that decides from kb/Work: `clusters.load_notes` (PB6716's site) and `abandon_record` here,
with a drift test that no orchestrator script globs `kb/Work` in the working tree.
