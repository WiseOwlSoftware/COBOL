## File PB6642: the loop starts wave units the planner empties

The seventh consecutive campaign unit for PB6561 at main fd7fb9f2e1 planned 0 groups. `next_unit.py` counts PB6581
ready from the register alone, while `plan_wave.py` refuses it for same-member collisions with in-flight trains and
a DECISION branch. Filed as kb/Work PB6642 (process-only, MINOR) with the fix shape: one plannability predicate,
owned by the planner and read by the chooser.
