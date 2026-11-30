# PB6219: the reviewed branch is replayed in the PB5575 group, so it is abandoned

The resume unit of 2026-11-30 (third) decides the DECISION row `worktree-agent-a59a4c5fbc48d5a8f`
(report w20262179a-PB6219-report.md, DONE at 41d91cc18f, review round 1 FINDINGS R1-1).

`worktree-agent-a59a4c5fbc48d5a8f` is ABANDONED, superseded by `worktree-wf_dd592772-57f-1`. Wave 20262221 A
(report w20262221a-PB5575-report.md) cherry-picked all six of its commits onto ecfe312f6d. `git cherry -v
worktree-wf_dd592772-57f-1 worktree-agent-a59a4c5fbc48d5a8f` shows three as patch-identical. The other three were
re-applied over conflicts and carry the same subjects (a0c734d0ec, a84f57587f, 1c526d89a1). The same group then
fixed R1-1 in 354810547d: `Sr7ToLast` cites §2002:14.1.2 SR7–SR9 and `EditionPinnedCitationTests` pins all three
editions. Nothing on the abandoned branch is missing from the group branch, so PB6219 lands with the PB5575 group.
Removing the old branch also clears the same-member collision that held PB5612's finisher (`OoExpansion.Expand`).
