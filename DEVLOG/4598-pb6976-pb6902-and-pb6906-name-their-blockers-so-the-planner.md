## Entry 4598 — 2026-12-09 17:01 PST — PB6976: PB6902 and PB6906 name their blockers, so the planner stops dispatching them as no-ops

Wave 20262432's fix-lane plan, made at b3b19acc05, held one group: a finisher for PB6902 and PB6906. Wave 20262428a had
already re-probed both notes earlier that day and found them waiting on other families' producers. Its addenda named those
producers, but neither note's `blocked_by` was changed. The hatch ratchet still held the same 22 `OoEmitter.cs` and 30
`SequentialIoEmitter.cs` entries, so the group was not launched, and `plan_wave.py --release 20262432a` freed it.

This change files a note for every producer that keeps a ProgramShell member on the hatch ratchet. PB6974 covers
OoEmitter's EXTERNAL and BASED backings, `EmitExternalDescribes` and the by-ref property node. PB6975 covers
SequentialIoEmitter's implicit CLOSE. PB6977 covers the transaction and communication members, including `EndStorage`'s
retirement run. PB6978 covers the report writer's selectors and members, PB6979 `ActivatedFormalEmitter.EmitCallMethod`,
and PB6980 `ProgramEmitter.Emit` as the unit mechanism. The branch review found the last four missing (round 1, R1-1 and
R1-2). A door's runs are no family's and hold no flip (PB6906 decision 9), so they get no blocker. PB6902 is now blocked by
`[PB6974, PB6975, PB6977, PB6978, PB6979]`, and PB6906 by `[PB6902, PB6907, PB6908, PB6909, PB6980]`, with the landed
PB6954 dropped. PB6976 records the defect. It stays `half`, because the implementer's report contract has not yet been
changed to make a "blocked, not started" outcome set `blocked_by`.
`work.py check`: 5970 work items, all well-formed.

The round-1 answer was itself a notes-only commit, and the review lane then dispatched two more finishers at the answered
head instead of re-reviewing it. The survey's coverage rule (`prune_worktrees.mechanical`) counts every register-only commit
as covered by the head before it. That is right after a CLEAN stamp. After a FINDINGS stamp it is wrong, because a note
commit there is the answer. Now, after FINDINGS, the only register-only commit the rule covers is the landing's DEVLOG number
stamp (`stamp_only`), so a note commit makes the branch WAITING FOR REVIEW. The self-test's `findings-noted` row pins this.
With the rule change taken out, that row reads DECISION and the self-test goes RED (2). The design doc's coverage paragraph
(DESIGN-test-build-ci.md, REGISTER-ONLY commits) says the same.

