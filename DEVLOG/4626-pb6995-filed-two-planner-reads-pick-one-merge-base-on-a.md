## Entry 4626 — 2026-12-10 08:12 PST — PB6995 filed: two planner reads pick one merge base on a criss-cross branch

Filed kb/Work/PB6995 from the PB6994 sibling sweep. `inflight._still_differs` and `clusters.closed_by_branch` read one
merge base (`git merge-base`, `origin/main...branch`), and a criss-cross branch has several. Neither site deletes
anything; a wrong base shifts the in-flight file set or the closed-by set. PB6994 fixed the same mechanism in
`prune_worktrees.merge_bases()`. No code changed in this entry.

