## Entry 4193 — 2026-11-30 12:07 PST — kb/Work PB6561-PB6563: account 2 returns to the COBOL-85 suite; Stage 2 opens

The owner (2026-11-30): "Switch account 2 back to the 1985 suite work". Since the Stage 1 pilot (PB3178, 2026-11-23) no
note carried Stage 2, so account 2's loop ran the PB1754/PB2119 campaign from a resume note that never re-checked the
owner's 2026-11-22 rule (account 2 owns 1985). PB6561 records the decision and the starting measure (`obligations.py`:
2,888 of 2,985 observable rows lack a cleared test; 2,190 accepted-uncleared). PB6563: the 85 status line reads ERROR
because fix-lane landings add 85 tests without a points record, and no landing check sees it. PB6562: the pilot's
scratch `clear.py`/`rewrite.py` land as harness tools and clear the 85 catalog in one landing. The loop restarts with
`-Cluster PB6561`.

