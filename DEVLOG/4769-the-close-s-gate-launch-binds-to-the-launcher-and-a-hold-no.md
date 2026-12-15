## Entry 4769 — 2026-12-14 15:00 PST — The close's gate launch binds to the launcher, and a hold no longer abandons a branch for a note it stopped carrying

Two live lane faults of 2026-12-14, each fixed at its root with a replay in its module's self-test file.

**The jobs step crashed every tick (kb/Work PB7176).** `jobs.RealClose.launch_gate` called
`train_lane.launch_detached_gate(worktree, log)`; PB7079 had made the launcher's third parameter, the lease a
train's gate presents, required, and updated only the train lane's own call. Every close that found no GREEN gate
raised `TypeError: launch_detached_gate() missing 1 required positional argument: 'lease'` (seven times in
landing-driver.log), so `suite85-points-key` at fdae71edc9 was never gated. No test reached it: `close_tip` is driven
through planted effects, and the train lane's test calls the launcher directly. The close now passes `None`: it
starts its gate only once step 1 read nothing holding the worktree, so the gate takes its own `gate` lease (section
9.1). `case_130` of `test_job_lease.py` drives `RealClose.launch_gate` through the real launcher (only the detached
spawn planted) and binds every call of `launch_detached_gate` under `scripts/` to the launcher's signature with
`ast` and `inspect`, so a launcher that changes its parameters without its callers fails there. RED on the code
before (`orchestrator/jobs.py:1487: missing a required argument: 'lease'`), GREEN after. The sweep: the launcher has
two callers, `jobs.py` and `train_lane.py` (through `fx.launch`, already three arguments).

**The land lane abandoned `suite85-computer-name` (kb/Work PB7177).** It was HELD by `suite85-pins` for PB7142 on
12-13, when neither had a report and the survey read the notes their commit subjects name (computer-name had merged
pins). By 12-14 pins had landed with PB7142 still open and computer-name had its own report leading PB7151; the
recorded hold stood regardless, read ABANDON because the winner LANDED, and the lane wrote an abandon record with the
hold's day-old rows (`report none` for both). Three fixes: a recorded hold stands only while the held branch still
carries its note (`prune_worktrees.carries_note`, asked by `landing_states.hold_step`); the abandon record carries
the held branch's evidence read at the abandon beside the hold's rows; and `named` reads a branch's own commits
(`Ancestry.own`: its first-parent line beyond main, merges aside), never a branch merged into it. The wrong record is
undone by the lane: the survey reads a hold's abandon record (`landing_states.hold_abandon_note`) whose note the
branch carries no more as `unsupported`, and the next acting tick withdraws it and says so. `case_090` of
`test_held.py` replays the incident, with a control (a held branch with no report whose own commits name the open
note is still abandoned, and its record stands): RED on the code before (HELD at ABANDON, the record written and said
`ABANDONED, afc4e6 landed with PB4683`, the merged branch's note counted), GREEN after. Note for the record: computer-name's
own commit 989edf6c20 names PB7142 too (it adds an addendum beside it); its report's lead decides once it has one.

Design: DESIGN-landing-pipeline.md section 8.3 step 3 (the close's gate presents no lease) and section 7.5 (the hold's
carriage, the abandon record's rows, the withdrawal).

