# PB6417: a third recurrence on 2026-12-05, and the train lane logs nothing about it

This file stands beside the note (CLAUDE.md rule 8). `w20262339a-PB6798-report.md` (branch `worktree-wf_53de319b-9ce-1`,
tip 169be8a31444, commit 08:20 PST, report written 08:22 PST) returned READY with no HEAD field and no Worktree field.
`train.py plan` listed it as "the report's HEAD none is not the branch tip 169be8a31444: it describes no commit of it".
The 2026-12-05 08:56 wave unit read the branch as "awaiting landing" and handed off to an enqueue unit.

The enqueue unit at 09:05 PST checked that the worktree was clean and that the report was written 2 min after the tip
commit, then stamped `Worktree:` and `HEAD: 169be8a31444` into the report by hand. `train.py plan` then took it: "1 READY
branch(es); the train takes 1: worktree-wf_53de319b-9ce-1".

**A second gap.** `train_lane.py` (`real_effects.ready`) passes the refusals of `train.ready_branches` through
`foreign_skips`, which says only the OTHER ACCOUNT and OWNER UNKNOWN reasons. The landing driver's log
(`E:\COBOL-coord\logs\landing-driver.log`) shows `woken (w20262339 A READY worktree-wf_53de319b-9ce-1)` and then no line
naming the branch, so the lane passes over a READY branch of this account without saying why. The function's own
docstring promises a refused READY report is "never silently dropped". The fix this note asks for should also make the
lane say every refusal of this account's READY reports, once per step, as it already does for foreign ones.

Three recurrences in six days (2026-11-29, 2026-12-03, 2026-12-05). Each one cost a stall of hours and a unit's hand stamp.
