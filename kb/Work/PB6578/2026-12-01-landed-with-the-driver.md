# PB6578 - landed with the landing driver (2026-12-01, wave 20262246 A)

The review lane starts the findings finisher itself (wave 20262237 D, review rounds of 20262238), and kb/Work PB6580's last
mechanism makes it the ONLY review finisher: the rolling wave reviews nothing and answers no findings of its own, so the
WAVE arm of `prune_worktrees.findings_answerer` (review R1-1) is deleted and `prune_worktrees.lane_findings_file` is the
one rule the lane and the planner read. The note flips landed with PB6580, as PB6580's `## Done` says. Its `Done:` measure
(DONE -> review clean p90 under 60 minutes over a day of landings) is read with kb/Work PB6579's `Done when`
(`landing_measure.py summary`) once a day of landings has passed; it is that decision's to record.

**Sites:** `scripts/prune_worktrees.py` (`lane_findings_file`), `scripts/orchestrator/plan_wave.py` (`PlanState.lane_findings`), `scripts/orchestrator/land_lane.py` (`row_dicts`)
