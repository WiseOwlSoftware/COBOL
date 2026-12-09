## Entry 4213 — 2026-11-30 23:10 PST — The review lane starts the findings finisher itself (PB6578)

The owner said on 2026-11-30 that a review and merge should not take 1-2 hours each. Over 109 landings since 2026-11-28,
DONE to review CLEAN had a median of 22 minutes and a p90 of 215 (worst 2,104). A review that stamped FINDINGS waited for
the next wave's planner to plan its finisher, and under the campaign-only steer (PB6570) a branch of another lane waited
for the steer to end. The lane already started a finisher for a CONFLICT stop; a FINDINGS verdict had none.

Re-probe on this build: a planted survey row (DECISION, FINDINGS stamp covering its tip) started nothing in the lane and
was planned a finisher by `plan_wave.plan`; both reproduced the note.

Fix, one rule in one place. `review_findings.finisher_due` says whether a last verdict is one a finisher answers
(FINDINGS, blocking findings, not the `capped` round). `prune_worktrees.lane_findings_file` adds the survey side (a
DECISION whose stamp covers the tip, a worktree, a report) and is read twice: `land_lane.row_dicts` puts it on the row
(`findings_file`) for the lane, and `plan_wave.plan_main` builds `findings_answerers` from it, so the planner plans no finisher
for a branch the lane answers (waiting entry names the lane). In `review_lane.py`, `plan_findings` starts ONE
`cobol-finisher` per head, ahead of the reviews and behind the conflict finishers; a finisher cut off by a loop stop is
started again, one that ends with the head unchanged is tried once more (ATTEMPT_LIMIT), then a HOLD with the mailbox
note. `findings_prompt` carries the findings file, round, stop files and scratch directory; `finisher-brief.md` gained a
REVIEW FINDINGS stop; `check_practices.CODE_PROMPTS` pins the scratch sentence in the third prompt too. The finisher's
new tip is reviewed at once (the report grace is skipped for a tip the lane's own finisher ended at), and no reviewer
starts while the branch's finisher runs. The capped round (blocking critical,high) stays the planner's, so the rounds cap
holds.

Tests: `review_lane.py --self-test` section 8b (start on FINDINGS, prompt contents, one per head, re-review of the new
head, no reviewer over a running finisher, the capped round, retry then hold, loop-stop restarts, non-findings rows,
ordering, agent_work); `test_planner.py` case_234 (lane-answered branch planned none, other planned as before; mutation
checked: the arm disabled fails it); `test_tick.py` case_005b (the survey row's `findings_file` rule).

Not done here: the note's `Done:` measure (p90 under 60 minutes over a day of landings) needs landings after this one.

### Review round 1 (wave 20262238, group A)

The train's review (lane-review-train-20261201T052946Z-r1) found one blocking finding and one lead, both answered at the
root. R1-1: the findings HOLD had no resolver (`units/enqueue.md` By hold listed no such case), recorded the lane's own
findings file instead of the FINDINGS file it was answering, and the planner kept skipping the branch. A hold now carries
its `kind`; a `findings` hold names the answered file and hands the branch back to the planner
(`prune_worktrees.findings_handed_back`, read by `lane_findings_file`, so the lane's row names no findings file and
`plan_wave`'s `findings_answerers` drops the branch). The first shape imported the lane from the planner; the fix gate's
`script_layering` self-test refused it (the script DAG), so the holds' reader moved to `coord.review_lane_holds`, beside
`LAND_LANE_DIR`, and `units/enqueue.md` says the unit dispatches nothing
for it. R1-2: after a findings finisher whose verdict sat in a rolling wave's file, the lane re-reviewed as round 1 of its
own file over the whole branch, restarting the cap. `review_lane.review_file` now continues in the file the finisher
answered: round k+1, scoped to the diff since round k's head. Self-test 8b asserts both (round 2 of the wave's file with its
prev head and diff scope; the hold's kind, file, status line, `findings_handed_back`, and that collecting it starts nothing); `test_tick.py`
case_005b asserts a FINDINGS hold at the tip empties the row's `findings_file` and one at another head or of another kind
does not (mutation-checked).

Also fixed: `test_planner.py` case_057 counted the turn cap's digits anywhere in a rendered spec, so a sha or timestamp
holding "400" failed it now and then (the member report's lead); it now counts the cap as a whole number.

The landing driver (PB6580) is a separate mechanism (a sequential process replacing three lanes' polling) and is not
built here.

**Review round 1 of wave 20262238 (R1-1): a running wave answers its own findings.** The reviewer found the lane would hand
a rolling wave's in-wave FINDINGS a second finisher: `wf_rolling_wave.js` dispatches its review finisher the moment its
reviewer stamps `review-w<wave>-<letter>.jsonl`, but once the implementer's DONE report exists nothing in the survey saw
that wave, and self-test 8b even planted a wave file. The rule of who answers a FINDINGS branch is now one function,
`prune_worktrees.findings_answerer` (WAVE, LANE or None): WAVE while the group's newest agent, read from its transcript
(`agent_evidence.group_agents`; every wave prompt names the group's `msg-w<wave>-<letter>.txt`), acted after the file's
last record and holds the group (`agent_evidence.holds_group`: running and idle at most `HOLD_IDLE_MIN` (30), or ended at
most `ENDED_GRACE_MIN` (10) minutes ago; the constant moved from `progress.py`, which now reads the same predicate). The
lane's `findings_file` (`lane_findings_file`) and the planner's `findings_answerers` both read it, and the planner's
waiting line names the wave or the lane. One transcript scan per survey (`group_agents_reader`, only transcripts that
acted in the last 30 minutes). Tests: test_tick case_005c (five agent states, the `since` bound, another group's agent;
RED with the wave arm removed), test_planner case_234 (lane, wave, none).

