## Entry 4241 — 2026-12-01 10:53 PST — A carried branch whose pending DEVLOG entry was stamped reads LANDED (PB3318)

`prune_worktrees.py` called a branch UNLANDED as soon as one of its added files was absent from main, before asking
`carried()` whether every commit was already on main. Every landing renames the branch's `DEVLOG/pending-<slug>.md` to a
numbered entry, so a branch whose work reached main as other commits (a train, a finisher's cherry-pick) could never read
LANDED. It sat as a DECISION row that each resume unit had to settle by hand. On 2026-12-01 that was
`worktree-wf_31376f43-8da-8` and `train-20261201T143152Z`: PB3255 had landed through pull request #2263 as DEVLOG 4240.

`classify` now asks `carried()` first when a file is absent. The self-test gains a `picked-stamped` branch, which must
read LANDED and be removed by `--apply`. The live survey at main 6d2a655231 reads both PB3255 branches LANDED (DECISION
rows 20 to 18).

