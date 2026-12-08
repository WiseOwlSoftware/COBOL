## Entry 4506 — 2026-12-07 23:23 PST — Resume unit 2026-12-07: the DECISION rows after the loop's two-day stop

The loop's last resume unit (2026-12-05) ended without a handoff and left 13 DECISION rows and three OWNER UNKNOWN
branches. This landing records each decision in kb/Work:

- The perf trains `train-perf1`, `train-perf3` and `train-perf4` are abandoned (PB6811 addendum). Every branch they
  merged had already landed by its own pull request, so the trains held only their merge commits.
- `train-20261205T150425Z` is abandoned (PB6793 addendum): it was merged and held no commit of its own.
- PB6798's bounded connect lands through `train-20261205T184917Z`. Its R1-1 review fix still needs main merged in, a
  gate and a round-2 review. `worktree-wf_d3f74101-d85-1` is abandoned because the train carries the same three
  commits.
- Three SPLIT branches from waves 20262213, 20262221 and 20262227 (PB6431, PB2248, PB3236) now name `operator` as their
  account. Their finish decisions, recorded 2026-11-30 and 2026-12-01, stand. While no owner could be read, no lane
  planned their finishers.
- Five detached scratch worktrees are removed (PB6759 addendum).

