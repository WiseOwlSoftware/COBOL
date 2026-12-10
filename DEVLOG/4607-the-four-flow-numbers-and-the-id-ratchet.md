## Entry 4607 — 2026-12-09 23:51 PST — The four flow numbers and the id ratchet

The tooling review (REPORT section 4) found no throughput goal against which a tooling change could be refused. Two pieces
land (kb/Work PB6987, adopted in PB6982).

`scripts/orchestrator/flow_numbers.py` prints the four numbers over a window: compiler notes landed per day (a first-parent
commit on main that turns an open status into landed, on a note whose `process_only` is not true); median and p90 hours
from actionable to merged (from the start of the note's `filed` date, since no actionable moment is recorded); the share of
actionable notes waiting and why (the record `plan_wave.py --dry-run --from-budget --json-out` writes: planned, skipped and waiting notes); dollars and gate minutes per landed compiler note (telemetry `cost_usd` through
`usage_report.total_cost`, a new function over the reader `usage_report` already had, and the landing records'
`local_gate_s` through `landing_measure.read_all`). An unreadable input prints UNMEASURED and its reason. A full run keeps
its waiting figure in `<coord>/flow-numbers.json`; the session probe's `flow` line is `--brief` and reads it.

First reading, 7 days to 2026-12-09 evening: 82 compiler notes landed (11.71 a day, with 128 process-only notes beside
them), median 45.1 hours and p90 446.5 hours from filed to merged, 24 of 24 actionable notes waiting (22 for an
examination, 2 for a same-member collision), $53.38 and 116.5 gate minutes per landed compiler note.

`scripts/orchestrator/id_ratchet.py` counts the distinct `PB<digits>` ids under `scripts/orchestrator` (269 today) and its
self-test case fails unless the count equals `id_ratchet.json`; `--lower` records a fall in the change that makes it.

Cases: `scripts/selftests/orchestrator/flow_numbers/` (the landing parse, the compiler/process split, the filed-date hours,
the planner's waiting line, the cached brief reading, each UNMEASURED reason) and `.../id_ratchet/`. Documented in
DESIGN-orchestrator-loop.md section 18 and the DOC_INDEX row of the loop.

