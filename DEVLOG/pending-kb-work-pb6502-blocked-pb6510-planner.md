## kb/Work: PB6502 blocked by code re-reads in wave 20262215; file PB6510 (the planner offers code-read-bound moves to an implementer)

Wave 20262215 (campaign PB1754) planned one group, PB6502, and its implementer returned BLOCKED without making a
change. The extraction moves members that 15 stored 1985 code reads name, and `code_read_landing.py` refuses that move
until an independent reader and refuter redo each read. An implementer cannot dispatch either one. The addendum
`kb/Work/PB6502/2026-11-30-w20262215-blocked.md` records what unblocks the note. The new defect PB6510 records the
planner gap: `plan_wave.py` does not check a group's members against the stored code reads.
