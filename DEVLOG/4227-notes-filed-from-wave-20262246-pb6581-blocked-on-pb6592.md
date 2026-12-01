## Entry 4227 — 2026-12-01 04:04 PST — Notes filed from wave 20262246 (PB6581 blocked on PB6592; PB6601)

Wave 20262246 (campaign PB6561) ran two groups. Group A (PB6580's fourth mechanism) returned READY on its own branch.
Group B (PB6581) returned BLOCKED with no commits. Every `## Fix` item is on main, but test-matrix merge groups still take
22-28 min, and the next step, PB6592, is in flight on `train-20261201T102651Z` over the same files. The addendum
`kb/Work/PB6581/2026-12-01-blocked-on-pb6592.md` records the measurement and the next step. kb/Work PB6601 files the
planner gap that dispatched the note anyway: the in-flight filter does not see a blocker whose note exists only on an
in-flight branch.

