## Entry 4356 — 2026-12-04 12:05 PST — Resume unit: the red PB6744/PB6741 trains are abandoned for their bisection child and members

The resume unit of 2026-12-04 19:50 UTC removed the four LANDED branches and decided three new DECISION rows, recorded in
`kb/Work/PB6728/2026-12-04-resume-decisions-j.md`. `train-20261204T071813Z` and its bisection child `-b1` are ABANDONED: every
non-merge commit they hold is on a member branch whose READY report stands at its tip, and `-b2` (PB6744 alone) is gating.
The PB6751 branch `worktree-wf_a205b365-ce4-1` is READY at its tip, so the train lane carries it. All the red runs failed
the same host-load cases (PB5970, PB3412), not a member's change.

