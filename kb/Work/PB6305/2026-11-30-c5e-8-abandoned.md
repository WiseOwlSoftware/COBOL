# PB6305: the SPLIT branch `worktree-wf_b4c2565d-c5e-8` is abandoned; its work is on main (resume unit, 2026-11-30)

The resume unit of 2026-11-28 decided this branch "to finish". Since then, wave 20262216 group A replayed it onto main
(237e107173 "replay w20262184d onto main", d886c63bc0, 0a9a05fc0d, 17fb111192, 250b3e5d4a). On origin/main 8933812278 all
seven of its landed notes (PB6305, PB6306, PB6240, PB6249, PB6238, PB6293, PB6239) read `status: landed`, and its five
new tests (MethodRosterLookupDriftTests, InheritanceClosureDriftTests, MethodHeaderBuilderDriftTests,
OoNameResolutionDriftTests, PrototypeUnitRulesTests) are in main's tree. Its three commits that `git cherry` still marks
`+` are the pre-replay versions of the same changes.

- `worktree-wf_b4c2565d-c5e-8` ABANDONED, superseded: the wave 20262216 replay landed its work on main. It held PB6219's
  finisher behind a same-member collision on `EcBinder.cs#RaisingObjectMismatch` (plan_wave.py dry run, 2026-11-30).
