## PB7014: the supervisor collects the queued attempts an enqueue unit started with

After the 13:00 restart the loop ran fourteen `enqueue` units in a row, each about four minutes and each handing off
"nothing for an agent", while both gate slots stood idle. `next_unit.py` chose the unit every time for 76 branches
whose ENQUEUED landing attempts were uncollected: `land_lane.agent_work` counts such an attempt as enqueue work until
it is collected, and only the unit's model collected, after filing leads; a unit with no leads to file collected
nothing. The supervisor now snapshots the queued, uncollected attempt ids as an enqueue unit starts
(`land_lane.py snapshot`) and collects exactly those when the unit ends `done` (`land_lane.py collect --snapshot`); one
queued while the unit ran stays for the next unit. The 76 were collected by hand at 14:10, and `next_unit.py` chose a
`wave` at once. Self-test: `test_collect_snapshot.py` (three cases: the snapshot's ids, the collect leaving a later
attempt, a repeated collect changing nothing).
