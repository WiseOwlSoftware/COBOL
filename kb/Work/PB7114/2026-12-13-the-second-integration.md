# PB7114 — DECISION: a fix found on an integration branch is made in place, by one hand

**Decision.** A defect found on an integration branch before or during its gate is fixed in the integration worktree
by the session that integrates: the fix is written there, the test files it touches are run, it is committed, and the
gate is started again. The gate skips every target whose inputs did not change, so the restart costs what the fix
touched. No builder agent is dispatched for such a fix, no test run of it waits in a queue behind other branches, and
no review round is added for it beyond the one the branch had. A builder agent is for a part that is independent work
of hours, not for a finding.

The owner asked for it: "I do not understand why you cannot work as a developer would. Simply make the fix insitu
rather than run the entire stupidly heavy and lengthy pipeline again", and, of his own practice, "when I find a bug, I
immediately pause the build, fix the build, and restart at the nearest appropriate place. For example, for a compile
error, I restart with the compilation. For a test failure, I recompile only the fixed code and restart at the test".

**What it replaces, measured on the second integration, `acct1-pipeline-all`.** The first integration merged at
21:17Z (merge 65cbd6a377). The second was assembled and pushed by 00:00Z (`b37a23e107`). One review round then reported eleven defects, three of
them critical. Each finding was given to a builder agent in a worktree of its own; each builder's self-test runs
waited in a one-at-a-time queue shared with eight other builders; each fix was to be pushed, merged into the
integration and tested there again. At 00:26Z, three hours after the first integration merged, no fix had been merged: one
was pushed with its test run still queued, one was committed and not pushed, and the largest stood uncommitted in its
builder's worktree. The agents were then stopped.

Finished by hand from 00:30Z: three fix branches merged (two conflicts, each resolved to both sides), the job fix
applied from the builder's working tree as a patch, the fourteen self-test files those changes touch run once (twelve
green), the two red files repaired and each run again alone (`=== SELF-TESTS: GREEN — 1 ran in 85s`,
`=== SELF-TESTS: GREEN — 1 ran in 109s`), committed at 00:51Z as `df50eb2669` and pushed, and the gate started at 00:52Z.

**Why the dispatch was slow.** The builders were not slow at writing: every fix existed by 00:10Z. The time went to
hand-offs. Each fix crossed four of them (the brief, the builder's queue for a test run, the push, the merge into the
integration and its own test run), and each waited behind the other builders at the one heavy-run slot. Two of the
fourteen test files failed only once the fixes met on one tree, which no builder's own run could have shown.

**What stays.** One integration branch per landing, one gate, one `enqueue.py land` (the decision above this one in
`2026-12-13-one-landing.md`). The parts not on this branch land on the next integration branch, collected the same
way: merge what is built, fix what the merge shows in place, gate once.
