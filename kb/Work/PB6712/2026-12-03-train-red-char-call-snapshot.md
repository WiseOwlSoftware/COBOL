# PB6712: the solo train went red on the char_call snapshot at 85; the branch is to FINISH (resume unit, 2026-12-03 evening)

This file stands beside the note (CLAUDE.md rule 8).

`worktree-wf_c55d71f4-ce3-8` (report `w20262301f-PB6712-report.md`, SPLIT, tip f8d056670d) was gated in two trains, both RED:
`train-20261203T165926Z` (report `w20262302t1-PB6730-report.md.red`, the other two members landed through later trains) and
then alone in `train-20261203T165926Z-b3` (report `w20262301t6-PB6712-report.md.red`, run 000001-20261203T173729Z at d853a9a6ef).
The solo run's one failure is `preflight-Characterization`: `EmittedCSharpSnapshotTests.EmittedCSharp_MatchesSnapshot(name:
"char_call", edition: 85)`. The branch changes the emitted CALL (`CallEmitter.NotFoundRuleText` passes the edition's
not-found rule to `ProgramTable.CallProgram`), so the 85 snapshot of a CALL changes on purpose. The finisher regenerates the
snapshot, confirms that its diff is exactly that argument, and gates again.

Decision: FINISH. `git cherry origin/main worktree-wf_c55d71f4-ce3-8` marks both commits `+` (unique against main).
