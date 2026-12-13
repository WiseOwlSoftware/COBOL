## PB6747 addendum (2026-12-12): a fleet self-test held off the processor for 120 s twice in a finisher's gate

The finisher's gate of branch `worktree-agent-ae2fcb22f9da60a07` at head `68d52bf8cf` (run
`TestResults/build-local/000003-20261212T174017Z` in that worktree) went RED on one RepoDrift case. It is a HARNESS
NON-OBSERVATION, not a value mismatch:

| case | leg | attempt 1 / 2 | own CPU | host busy | worst durable flush |
|---|---|---|---|---|---|
| ArchReviewFleetDriftTests.EachFleetInstrument_PassesItsSelfTest(script: "file_census_notes.py") | RepoDrift | TimedOut / TimedOut at 120 s | 0.3 s / 0.4 s | 84 / 100 % | 445.7 ms / 2641.7 ms |

The RepoDrift leg's total was 63 attempts, 1 retried and 1 unobserved. The killed trees had 4 and then 3 processes, none
managed (`hung-stacks-44476-1767363.txt`, `hung-stacks-8780-1900629.txt`). In each tree, one process could not be
inspected ("Unable to inspect process"), so the process that was waiting is again unnamed, as in PB6644.

The same minutes (17:46-17:51Z) also stalled one Unit case that was not part of the observer's own deliberate `ping`
timeouts: a `cmd.exe /c …\probe.cmd` of the console-listing tests ran 120 s on 0.0 s of CPU
(`hung-stacks-44036-1963348.txt`), then passed on its retry.

The case is the same class as PB6644 (`ArchReviewFleetDriftTests`): there it was the node dry run, here the
`file_census_notes.py --self-test` python child. Run alone in the same worktree right after the gate,
`python scripts/arch/file_census_notes.py --self-test` printed `self-test OK` and `self-test R2 OK` in 1.0 s wall.
Nothing the self-test imports changed on the branch (`git diff --name-only origin/main HEAD -- scripts` names only
`scripts/spec/facility*.py`, `inventory_schema.py`, `row_fields.py` and their self-tests). The self-test passes its own
id pool to every `file_r2` call, so it never reaches the locked `alloc.py`. The python process used 0.3 s of CPU in
120 s, and its git children (`ScratchRepo`) are not counted. That fits a child that never got the processor, not a
deterministic wait. The cause is still this note's open one.
