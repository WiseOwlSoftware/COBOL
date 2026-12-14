## Entry 4766 — 2026-12-14 12:16 PST — The landing lane closes a review-lane finisher that ended with its branch's head moved, whatever its report reads (PB7171)

**The incident.** The review lane stamped `suite85-points-key` FINDINGS 1 at `ca6521a2ec` and started findings job
000869. While it oriented, the owning session committed and pushed the fixes itself as `fdae71edc9` and wrote the
report WORKING at that head. The finisher made no commit, gated `fdae71edc9` GREEN and exited rc 0: ENDED, end_head
`fdae71edc9`, published, judged, no verdict, no prose. For 12 hours nothing moved: the report stayed WORKING under the
round-1 stamp, no round 2 started, and the operator lane had no path in flight.

**The rule it fell through.** A review-lane finisher's exit is its result (ENDED, never DONE), so `jobs.answered`
answered none of them, and the close that writes a finisher's tip into its report (`jobs.subjects`, `close_tip`,
DESIGN-landing-pipeline.md 8.3) took a branch only under a FINISHED report whose head the tip was past. This report was
WORKING and named the tip. The findings arm no longer read the branch (its stamp no longer covered the tip), and the
"no commit of its own: once more, then HELD" rule reads only an unmoved head. The survey read DECISION, parked, nothing
holding it.

**The fix.** `jobs.exit_answer`: a finisher job whose exit is its result and that ENDED with its end head past the head
it was given, by anyone's commit, is answered by the close as a DONE is. It holds the branch until closed (the survey
reads IN FLIGHT), `subjects` takes it whatever the report's status (`Subject.exited`, closed at the tip like a `decide`
job's DONE, `Subject.at_tip`), the close gates or reads the GREEN record and writes the report DONE at the tip, and
`close_job` closes the job once. One with no report naming a head is said. The survey then reads WAITING FOR REVIEW and
round 2 reviews the tip. Design 8.1 and 8.3 and the review lane's module doc say so.

**The sweep.** Every finisher outcome in jobs.py, review_lane.py and land_lane.py: conflict, refusal and bounce
finishers that moved the head under a finished report were already closed (now their jobs are closed too); one that
ended at its head is held or tried once more and held; turn-back, red-gate, `decide` and `main` jobs return through
`finish` (DONE closed, BLOCKED or PARKED parked for the `decide` unit); a dead job is resumed, then parked. The moved
head under an unfinished or tip-naming report was the one outcome with no next owner, for every review-lane arm.

**The witness.** `test_jobs.py` case_130 replays job 000869's record (`fixtures.INCIDENTS`): RED on the code before
(no subject, no holder, nothing written, the job never closed), GREEN after, with a control for a finisher's own
commit past a DONE report's head (closed DONE before and after) and one for a finisher that ended at its head (no close
answers it).

**The Linux run's red, fixed on the way (PB7173).** The Linux tool's selftests leg at this branch went RED on
`process_job.py --self-test` ("a nested job's spinning process: when the outer job's kill returns, nothing of it is left
running"), a module the branch does not touch: under WSL at origin/main it failed 2 of 20 and 2 of 30 runs. A process
the kill signalled reads an empty `/proc/<pid>/environ` once its exit releases its memory, while its stat still says it
runs; a member kept only by its mark (a nested job's root, a detached session) whose parent the same kill ended fell out
of `_PosixTree.read`, so the kill's last read missed it and returned. A process an earlier read found a member now stays
one while it lives (`owners`, which each read already kept). The self-test reads the tree blind to every environment in
the two cases whose deepest member only its mark keeps: RED on the read before, GREEN after; 70 runs after the fix, 0
failures.

