## Addendum 2026-12-03 (train 20261203T043632Z, PB5580): the review finisher updates the Status line but leaves `**HEAD:**` stale

Filed by the resume unit of 2026-12-03. This is the same mechanism as this note: the header contract of a returned report
is checked at no point between the agent's return and the branch survey. This time the stale field is HEAD, not Status.

**Symptom.** The train's round-1 review finisher answered R1-1 with commit `44a00174b1`, added notes-only addenda in
`dd6b284b98` and gated GREEN at `dd6b284b98` (run 000003-20261203T055321Z). Its rewrite of
`E:\COBOL-coord\scratch\reports\w20262279t1-PB5580-report.md` wrote `HEAD dd6b284b98c5` into the Status line. The
header's `**HEAD:** 2d094de3688f` field still held the head the review had stamped. `prune_worktrees.report_since`
reads that field, so `44a00174b1` counted as a commit that no report describes. The branch survey therefore filed the
train as a DECISION ("a resumed agent rewrites its report") when it was WAITING FOR REVIEW (round 2).

**Interim handling.** The resume unit set the field to `dd6b284b98c5`, the tip that the report's Finisher section
describes. The survey then read the train as WAITING FOR REVIEW, and its member `worktree-wf_69d25966-556-1` as IN FLIGHT
through it.

**Fix shape.** This is item 2 of this note's fix shape. The returning agent runs the survey's own coverage test on its
report before it returns: a report whose `**HEAD:**` is not the branch tip fails, and the agent repairs the field.
