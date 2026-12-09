## Entry 4164 — 2026-11-29 22:47 PST — kb/Work PB6505 filed: a push before the queue's removal reads BOUNCED for ever

Filed kb/Work PB6505, a tooling defect. When a conflict finisher pushes to a pull request that is still in the merge queue, the push precedes GitHub's removal event, so `queue_facts.pushed_since_removal` reads False and the fixed tip reads BOUNCED. Neither the review lane nor the landing lane takes a BOUNCED branch, so it strands until a unit re-arms it by hand. PR #2183 hit this. The note records the mechanism, the evidence and the fix shape (read the removal's `beforeCommit`).

