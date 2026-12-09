# PB6811: the three perf trains are abandoned (resume unit, 2026-12-07)

This file stands beside the note (CLAUDE.md rule 8); the note's body is unchanged.

`git log --no-merges origin/main..<train>` lists no commit for any of the three: every member branch they merged
(pb6810, pb6811, pb6812, pb6813, pb6816, pb6819, pb6822, pb6823, pb6824 -perf) landed on main by its own pull request,
and PB6810, PB6811, PB6822 and PB6823 read `status: landed`. The trains carry only their own merge commits, and the
"added files absent from main" prune reports are the `DEVLOG/pending-*` entries that main holds numbered (4443, 4446).

- `train-perf1` ABANDONED: its seven merges are of branches already on main; nothing of its own.
- `train-perf3` ABANDONED: its three merges are of branches already on main; nothing of its own.
- `train-perf4` ABANDONED: its two merges are of branches already on main; nothing of its own.
