# PB6642: the two recurrence branches are abandoned

Branch `pb6642-examine-live-lock-recurrence` ABANDONED: its one commit (1cd2cda7c5) adds only a recurrence addendum and its DEVLOG pending file, asking that the campaign chooser and the planner share one plannable predicate covering notes waiting for an examination and notes on a live-locked branch. That predicate is on main as 0e12309525 ("PB6642: one plannable predicate, owned by the planner, read by next_unit"): `next_unit` asks `plan_wave.plannable_cluster`, which reads `plan_wave.plannability` over a dry-run plan, and plannability counts only the notes of planned or skipped groups. The planner puts a note on a live-locked branch (`locked_units`, `lock_wait`) and an examination-held note (`examine_wait`, `EXAMINE_WAIT`) in `waiting`, never in a group.

Branch `pb6642-other-account-awaiting` ABANDONED: its one commit (4cb8cb9562) likewise adds only a recurrence addendum and its DEVLOG pending file, for campaign notes held on another account's branches. The same planner loop puts a note on a branch another account owns, or whose owner cannot be read (`foreign_units`, from `prune_worktrees.foreign_rows`), in `waiting`, so `plannability` excludes it too.

Neither branch carries code. Both describe behaviour that 0e12309525 removed, so neither has anything left to land.
