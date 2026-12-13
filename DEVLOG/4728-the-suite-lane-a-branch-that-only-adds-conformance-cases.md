## Entry 4728 — 2026-12-12 22:00 PST — The suite lane: a branch that only adds conformance cases gates in minutes (PB7097)

A branch whose diff only adds conformance cases, with the points, measurement, status and crosswalk records that grow with
them, a note and a DEVLOG entry, now takes the local gate's SUITE lane: the audits, the generated suite, and the added cases
run on the built compiler by the suite's own harness, with no slot and no whole population. CI's classification is
unchanged, so the merge group still runs every population. On PB7034's slice the lane ran its 15 cases GREEN in 128 s
(110 s of it a cold build); the full lane had queued 40 minutes for a slot first. An edited or deleted case, a harness
script or the compiler still takes the full lane.

