# PB6417: it happened again on 2026-12-03 (two READY reports, one 13 h stall)

This file stands beside the note (CLAUDE.md rule 8). Two READY reports carried no HEAD field:
`w20262302b-PB6711-report.md` (branch `worktree-wf_4c63b440-d3a-2`, tip 61a8592214, report written 08:26 PST) and
`w20262306a-PB6713-report.md` (branch `worktree-wf_fd7670df-b20-1`, tip 0c86f4ce3d, written 10:05 PST). `train.py plan`
listed each as "the report's HEAD none is not the branch tip <sha>: it describes no commit of it". Three trains were built
past them, and `prune_worktrees.py` showed them as DECISION rows. Two resume units read them as READY and moved on.

The night resume unit stamped `HEAD: <tip>` into each report by hand. It first checked that each tree was clean and that
each report was written after its tip commit, 8 min and 2 min after. `train.py plan` then took both. The fix the note
asks for is still owed: refuse a READY report without a HEAD when the implementer returns, or stamp the HEAD from the
structured return. Until then, each recurrence costs a hand stamp and hours of stall.
