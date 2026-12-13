# PB6499 — landed with kb/Work PB7127

**What landed.** The cause this note names, `survey`'s `coverage` measuring `report_since` for a finished report alone
so the READY arm never fired, is kb/Work PB7127's, fixed there at its root: `scripts/prune_worktrees.py` (`lifecycle`)
reads READY by the train lane's own test (the report's HEAD is the tip, `reports.same_commit`, as
`train.ready_branches` reads it), (`survey`'s `coverage`) measures a READY report's coverage for the evidence of a tip
past its HEAD, and (`contained`) a released train carries its READY members whatever its own state. The fix this note
proposed, the READY arm on the coverage, would read a tip past the HEAD by mechanical commits alone READY, which the
train lane refuses; PB7127 records the measurement.

**The second cause, the report's HEAD field.** The implementer report template requires it: line 3 of
`.claude/skills/workstream/templates/implementer-report-template.md` names `**HEAD:** \`<sha>\``, and the train lane
refuses a READY report whose HEAD is not the tip (`train.ready_branches`), naming it. Nothing is left to change.

**Witness tests.** `scripts/prune_worktrees.py --self-test` (the READY replay and its control) and
`scripts/selftests/orchestrator/train/test_train.py` case_090, as kb/Work PB7127's addendum lists them.
