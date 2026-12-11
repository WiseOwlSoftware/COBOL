## Entry 4682 — 2026-12-11 14:56 PST — PB7014: the next choice collects the queued attempts a finished enqueue unit was chosen for

After the 13:00 restart the loop ran fourteen `enqueue` units in a row, each about four minutes and each handing off
"nothing for an agent", while both gate slots stood idle. `next_unit.py` chose the unit every time for 76 branches
whose ENQUEUED landing attempts were uncollected: `land_lane.agent_work` counts such an attempt as enqueue work until
it is collected, and only the unit's model collected, after filing leads; a unit with no leads to file collected
nothing. `next_unit.py` now snapshots the queued, uncollected attempt ids as it chooses an enqueue unit and, at the
next choice, collects exactly those when that unit's handoff says `done`; one queued while the unit ran stays for the
next unit. It lives in the choice because the supervisor calls no lane script (landing_rules.py). The 76 were collected by hand at 14:10, and `next_unit.py` chose a
`wave` at once. Self-test: `test_collect_snapshot.py` (the snapshot's ids, the collect leaving a later attempt, a
repeated collect changing nothing, and next_unit collecting only after a `done` enqueue unit).

