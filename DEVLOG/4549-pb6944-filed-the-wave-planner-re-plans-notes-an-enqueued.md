## Entry 4549 — 2026-12-08 22:11 PST — PB6944 filed: the wave planner re-plans notes an enqueued train carries

Wave 20262401 planned PB6914 and PB6931 from a checkout nine commits behind main, while train PR #2565 already held both notes.
PB6914 came back DISCHARGED with no change. PB6931's implementer found its members gone and swept six more caller-less builders.
The new note records the gap: the planner's exclusion set does not include the notes of an enqueued train. Only the note is filed here; the fix belongs to the fix lane.

