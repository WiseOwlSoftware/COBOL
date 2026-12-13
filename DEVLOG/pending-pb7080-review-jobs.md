## The review lane's reviewer and finishers are jobs: one record, one runner, one recovery, one reader (PB7080)

The landing pipeline's W9 (DESIGN-landing-pipeline.md sections 8.1 to 8.3) left one registry outside the jobs: the
review lane kept its agents as run records (`review-lane/runs/<id>.json`) with a runner of their own, ceilings of
their own, a reaper that read a dead runner DIED, and a restart from nothing. When the host restarted on 2026-12-12,
conflict finishers 000781 and 000782 had each committed a merge of main; the lane read both DIED, pushed the head as
it stood and started nothing at it again. Every reader (the driver's paths, the stall detector, `agent_work`, `status`,
the close) read two registries.

**One record.** `review_lane.launch` registers a job (roles `reviewer`, `conflict`, `refusal`, `bounce`, `findings`;
`jobs.ROLES` gains `refusal`) and starts it through the job runner, `jobs.py run`. A fact a rule reads after the start
is a job field: the review's `round` and `findings` file, and for a job whose exit is its result (`ends_at_exit`) its
end (`rc`, `end_head`, `verdict`, `end`: STALLED, STOPPED or DIED) and the lane's marks (`published`, `judged`). Such
a job ends ENDED, never DONE. `jobs.update` is the one writer after the registration.

**One runner and one ceiling.** `jobs.run_job` runs every job's agent with the loop-session mark (`jobs.LANE_UNIT`, now
for every job's agent: the close's finishers ran unmarked), ends it past its deadline (an `ends_at_exit` job ENDED
STALLED, any other left for its recovery) and, for an `ends_at_exit` job, on a loop stop (STOPPED). A lane job's
deadline is its state's row of `landing_states.STATES` (`review_lane.deadline_min`); REVIEWER_CEILING_MIN,
FINISHER_CEILING_MIN, `run_agent`, `reap`, `runs` and the `run` verb are gone.

**One recovery.** A dead lane job is `jobs.recover`'s: its own session resumed under the lane's preamble, at most twice,
then PARKED; a job PARKED at its head is the hold of its kind, and no third agent starts. What is not recovery stays the
lane's, read from the jobs alone: a review ENDED with no verdict is started again and two at one head are a hold, a
finisher that ended with the head unchanged, the round cap, STOPPED, the stamp grace.

**One reader, and the adoption.** The driver's paths, the stall detector, `agent_work`, `status` and the close
(`RealClose.live`, any job of the subject with no result) read the jobs. `review_lane.adopt_runs`, in each review tick
and in the jobs step, turns each run record of the live directory into its job once: a live run stays alive under its
own runner (beaten while `coord.runs_python` reads that runner), the end that runner writes into its record later is
folded onto the job, a runner gone with no end is resumed, and the directory goes once empty.

**Replays** (`scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py`, from the recorded runs in
`fixtures.REVIEW_LANE`): the conflict finisher dead after its merge is resumed at that commit within one tick; a dead
reviewer is resumed, never restarted, and held after its last resume with no third agent; two reviews ended with no
verdict at one head are held from the jobs alone; the live directory's records are adopted (no record left, no second
agent for a live run, an end written after the adoption recorded, a runner gone resumed); and the driver's paths,
`agent_work`, the stall line and `status` give over the adopted directory the answers the run-record readers gave
(pinned from that code).
