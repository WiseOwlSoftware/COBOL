## Entry 4530 — 2026-12-08 12:44 PST — PB6926: the loop's enqueue and resume units run on Sonnet

The owner asked to move the orchestrator loop's `enqueue` and `resume` units to Sonnet (2026-12-08). `orchestrate.ps1`'s
`$UnitModel` now maps both to `sonnet`; `wave` and `campaign` stay on `opus`. The reviewers and finishers that an
enqueue unit dispatches still run on Opus: `units/enqueue.md` names the model on each dispatch. The design's unit table
(DESIGN-orchestrator-loop.md section 3) says so, and kb/Work PB6926 records the decision and how to measure it.

Ride-along: the pb5790 85 test's header no longer says WE "is compared". Since PB6904 the program stores WE and never
reads it.

