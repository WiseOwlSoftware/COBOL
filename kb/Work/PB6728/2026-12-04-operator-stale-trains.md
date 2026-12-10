# PB6728: three stale one-member trains ABANDONED (operator, 2026-12-04 15:00 PT)

This file stands beside the note (CLAUDE.md rule 8). Account 1 asked (mail
`20261204-145541-mythos-question-abandon-stale-local-trains-073602z-14103`): its planner holds the PB5580 and PB5761
finishers, and PB6498 and PB6752, behind three of account 2's train branches that the survey lists IN FLIGHT. Each train
had one member and went RED on it. Each holds no commit that its member branch and origin/main do not also hold:
`git log --no-merges <train> ^<member> ^origin/main` lists nothing for any of the three (run 2026-12-04 at origin/main
dd8237b507).

| Branch | Its one member | Evidence | Decision |
|---|---|---|---|
| `train-20261203T073602Z` | `worktree-wf_f57ded5e-f53-1` (PB5761 group) | RED on its member, which is SPLIT; account 1 finishes it | ABANDONED |
| `train-20261203T141038Z` | `worktree-wf_d1fa6548-dfb-2` (PB5580 group) | RED on its member, which is SPLIT; account 1 finishes it | ABANDONED |
| `train-20261203T211021Z` | `worktree-wf_df8e84d4-234-1` (PB6669 group) | RED, genuine (PhysicalAdvanceDriftTests reads `private static long ExactPhysicalAdvance`, the branch made it `internal`); the member's finisher owns it | ABANDONED |

`train-20261203T073602Z` ABANDONED, replayed by `worktree-wf_f57ded5e-f53-1`.
`train-20261203T141038Z` ABANDONED, replayed by `worktree-wf_d1fa6548-dfb-2`.
`train-20261203T211021Z` ABANDONED, replayed by `worktree-wf_df8e84d4-234-1`.

The member branches keep all the work; each rides a later train or its owner's landing.
