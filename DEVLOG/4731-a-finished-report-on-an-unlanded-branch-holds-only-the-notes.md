## Entry 4731 — 2026-12-12 22:24 PST — A finished report on an unlanded branch holds only the notes its branch carries; One plannable predicate: the campaign rule asks the planner

### A finished report on an unlanded branch holds only the notes its branch carries

The campaign unit planned 0 groups at 18:10 on 2026-12-12 with PB7024..PB7034 listed as awaiting landing on one READY
branch whose report said it had landed one note, started one, and left six untouched. `plan_held` put every note the
report's dispatch group listed in `awaiting`, so six independent 1985 slices could not be planned until the branch
landed. A landed branch's report already left such notes to the cluster arms; the unlanded arm did not.

Fix: in `plan_held`, a finished report on an unlanded branch holds its lead, each note the branch's commit subjects name
(`inflight.unlanded_branch_notes`, read from `s.unlanded` before `plan_held` drops the entry of a branch a carrier
replays in full, so such a branch's commit-named notes stay held and are never a finisher continuing the carrier) and each note it flips to a terminal status (the new
`Report.closed`, set by `add_closed_notes`). Other group notes are undecided and drop out of `newest`, so the cluster
arms plan them. The test sits above the whole elif chain, so the stamped, findings, gate and finisher arms read the same
carried set; `SPLIT` and `NOT STARTED` reports keep their finisher over the unstarted notes. case_244 replays the shape
(four listed, one named by a commit) and fails on the old code; case_245 replays it on a branch a train replays
in full; one older case that expected an unstarted note of a DONE
report to await landing now expects only the carried one. kb/Work PB7087 records it; the design doc's awaiting rule is
corrected.

### One plannable predicate: the campaign rule asks the planner

The loop started campaign units for PB3160 at 18:01 and 18:07 on 2026-12-12 and a wave unit after them, each planning 0
groups: `next_unit.py` read a lead's notes as ready from the register alone, while `plan_wave.py` refuses notes that
await landing on an unlanded branch, collide on a member with running work or are held. kb/Work PB6642 (filed 12-01 for
the same-member collisions, recurred 12-02 and 12-12).

Fix: `plan_wave.plannability` is the one predicate (a plan that places a group is plannable; one that places none names
what holds the notes) and `plan_wave.plannable_cluster` runs the planner's own dry-run plan for a lead.
`next_unit.campaign_choice` takes a `planner`, asks each register-ready lead in turn order, runs the first plannable
one and sets the others `waiting` with the planner's reason, so `units.jsonl` records them waiting and no starvation is
measured for them. A planner that cannot read the work is said on stderr and in the reason (the register decides that
lead); `--work` fixtures ask no planner. The dry-run plan costs minutes of git reads on a busy tree and runs only when
a campaign unit could start. The fix lane's own wave choice is not asked yet. `test_plannable.py` in both self-test
folders replays the awaiting-landing and collision shapes and fails on the old code; the design doc's campaign rule is
corrected.

