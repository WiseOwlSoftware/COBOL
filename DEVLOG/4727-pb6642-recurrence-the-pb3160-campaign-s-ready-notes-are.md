## Entry 4727 — 2026-12-12 18:37 PST — PB6642 recurrence: the PB3160 campaign's ready notes are excluded as awaiting landing

A new finding filed beside PB6642 records that the loop ran three campaign units for PB3160 on 2026-12-12, each reporting 13 ready notes, and each time `plan_wave.py` planned 0 groups. The planner excludes those notes as awaiting landing, because they sit on branches that have not landed. So `next_unit.py` counts as ready what the planner excludes, in addition to the same-member collisions PB6642 already names. The note says one shared "plannable" predicate would cover both exclusions, and that a replay test should carry a cluster whose every ready note sits on an unlanded branch. This change adds only the note.

