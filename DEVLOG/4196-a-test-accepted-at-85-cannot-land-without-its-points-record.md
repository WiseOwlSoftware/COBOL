## Entry 4196 — 2026-11-30 14:12 PST — A test accepted at 85 cannot land without its points record

`suite_status.py --edition 85` read ERROR on main: five tests (PB6074, PB6150, PB6277, PB6351, PB6497) were accepted at 85 with no `wiseowl/points/` record, and no landing check ran the status line. Re-probed on a fresh build, the same five. `coverage.py --edition 85 --record` re-measured every record (2455 tests; some changed tests' digests in `points-inputs.json` had drifted too), so the line reads INCOMPLETE again, points 1006.

The root fix is `coverage.py --check`, exit 1 whenever `unmet` refuses (a test with no record, a changed test, another catalog or reading), printed with every test named: the ERROR message used to print only the first three. It runs as the landing check `coverage.py --check` in `enqueue.CHECKS` (the merged head's own copy, exit 6) and as gate audit `POINTS RECORD 85`, so an implementer's `--audits-only` sees it. Tests: `enqueue.py --self-test` (seven checks, each refusal and unreadable code mapped), coverage self-test case 19 (six unrecorded tests all named, exit 1). Removing one record by hand made the check print STALE, exit 1.

Notes: PB6563 landed; no inventory row closed.

