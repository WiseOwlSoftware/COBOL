## Entry 4804 — 2026-12-15 14:17 PST — A non-support row an owner decision closes is met, so the 85 status line stops reading `awaiting 1`

The 85 status line read `awaiting 1` and could never read COMPLETE: the one unit was NIST IF107A F-WHENCOMP-01 on
`1989-RV-A.2.11.3-1`, a DOCUMENTED-NON-SUPPORT row whose departure (the true UTC offset, +14:00 on a Line Islands host) the owner
closed permanently in kb/Work PB191. `awaiting` means a unit that waits for an implementation, and none will ever come, so
`tests/nist/` could never retire. The defect was in the design, not the row: the status term could not tell a non-support row
that waits on work from one a decision settled.

The fix is one rule in one place. `conformance-suite/closed-departures.json` names each such row with its deciding
`kind: decision` note and the conformance document that states the departure (here PB191 and `docs/conformance/3/D-UTC-OFFSET.md`);
`generate.py` `load_closed_departures` refuses an entry whose row is not DOCUMENTED-NON-SUPPORT, whose note is not a landed decision, or
whose document is absent; `obligations.py` gives the row the witness `closed-departure` (unobservable, like `non-support`, so the rows
term is unchanged); the crosswalk's MET admits it as it admits a `determination`. No row is named in code. The ENTER rows, with no entry,
stay `awaiting` (the crosswalk self-test replays both). The operator decision is kb/Work PB7229. DESIGN-conformance-suite.md §6.3 and the
status-line term doc in `suite_status.py` are corrected; `scripts/build_targets.json` judges the three file reads the loader adds.

Status line at 85: before `rows 0 · points 0 · NIST 0 · awaiting 1 · ...` INCOMPLETE; after `=== SUITE 85: COMPLETE ===`. The 2002 line
is unchanged (INCOMPLETE, rows 4623 · points 2365 · second compiler 652).
