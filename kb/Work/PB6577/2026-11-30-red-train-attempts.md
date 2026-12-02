# PB6577 addendum, 2026-11-30 (resume unit): the red train attempt branches and the replayed member snapshots

Each branch below carries nothing that is not already on main or on the member branch that replays it, checked at
main 42734feac3 with `git cherry <member> <branch>` and `git cherry origin/main <branch>`, so each is abandoned and
its worktree removed. Its members' finishers carry the work (plan_wave.py plans them once these stop counting as
in-flight collisions).

- `train-20261130T161940Z` ABANDONED, superseded by its member `worktree-wf_2fd6cbd8-660-2`: its RED train attempt
  (`train-runs.jsonl`, 2026-11-30T08:50:05-08:00). Every commit absent from that member is on main (87c64e9fac,
  d56634ec55, 1f827ecd66 are ancestors of origin/main); the rest are patch-equivalent on the member.
- `train-20261130T161940Z-b1` ABANDONED, superseded by `worktree-wf_2fd6cbd8-660-2`: its bisection subset; `git cherry`
  shows no commit absent from the member.
- `train-20261130T223032Z` ABANDONED, superseded by its member `worktree-wf_719c2b9f-32b-1`: RED at
  2026-11-30T15:10:52-08:00. Its three commits absent from the member (PB6548 1b6aad684c, b5b91587c8, DEVLOG 4195
  8945578a93) are patch-equivalent on main.
- `worktree-wf_3c08b65c-051-3` ABANDONED, superseded by `worktree-wf_719c2b9f-32b-1`: no commit absent from it.
- `worktree-wf_9e122fdb-920-3` ABANDONED, superseded by `worktree-wf_2fd6cbd8-660-2`: no commit absent from it.
- `worktree-wf_f60b9cb3-27d-3` ABANDONED, superseded by `worktree-wf_f60b9cb3-27d-6`: no commit absent from it; the
  PB5612 finisher works on 27d-6.

PB6577's root fix (a finished red train is not in-flight work) stays owed; these hand abandonments are its last
manual instance.
