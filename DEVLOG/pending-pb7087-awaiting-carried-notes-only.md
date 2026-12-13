## A finished report on an unlanded branch holds only the notes its branch carries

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
