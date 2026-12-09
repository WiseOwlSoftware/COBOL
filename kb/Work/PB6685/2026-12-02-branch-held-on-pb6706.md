# PB6685 addendum 2026-12-02: worktree-wf_202159ae-084-1 is held for PB6706, then lands with a train

Resume unit decision for `worktree-wf_202159ae-084-1` (wave 20262272 C, PB6685 and PB6659, tip `918acf3ac5`, report
`w20262272c-PB6685-report.md`): LAND, held. Trains 20261202T173939Z and 20261202T181952Z were both RED with this branch as
their only member, and both reds were the one harness non-observation of kb/Work PB6706 (`TrackedTree.List()`'s
`git ls-files -z` killed at 120 s with about 0.1 s of processor time, the child's stdout drained through a starved thread
pool), not this branch: its own gate audits were GREEN and the architecture oracle IDENTICAL over 24065 cases. The branch
owes no finisher. It rides the first train after PB6706 (branch `pb6641-drain-on-own-threads`) is on main, or with it; the
operator sets its report READY then.
