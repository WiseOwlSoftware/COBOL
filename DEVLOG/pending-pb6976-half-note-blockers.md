## PB6976: PB6902 and PB6906 name their blockers, so the planner stops dispatching them as no-ops

Wave 20262432's fix-lane plan, made at b3b19acc05, held one group: a finisher for PB6902 and PB6906. Wave 20262428a had
already re-probed both notes earlier that day and found them waiting on other families' producers. Its addenda named those
producers, but neither note's `blocked_by` was changed. The hatch ratchet still held the same 22 `OoEmitter.cs` and 30
`SequentialIoEmitter.cs` entries, so the group was not launched, and `plan_wave.py --release 20262432a` freed it.

This change files the two producers as notes: PB6974 (OoEmitter's EXTERNAL and BASED backings, and the by-ref property node)
and PB6975 (SequentialIoEmitter's shell runs). PB6902 is now blocked by `[PB6974, PB6975]`, and PB6906 by
`[PB6902, PB6907, PB6908, PB6909]`, with the landed PB6954 dropped. PB6976 records the defect. It stays `half`, because the
implementer's report contract has not yet been changed to make a "blocked, not started" outcome set `blocked_by`.
`work.py check`: 5966 work items, all well-formed.
