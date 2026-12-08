# PB6580 - the rolling wave hands each path to the landing driver; the note lands (2026-12-01, wave 20262246 A)

Fourth mechanism, the last one the third addendum left open ("the rolling wave still reviews a DONE branch in-wave").

**Re-probe (this tree, 7a82175c58).** `wf_rolling_wave.js` line 526 ran `if (r.finished) r = await reviewed(g, r)`: a DONE
return was reviewed in the group's slot, its FINDINGS answered by the wave's own review finishers up to
`review_fix_rounds`, and a same-file successor waited for that loop (`settled`). The review lane's `plan_review` waited
`REPORT_GRACE_MIN` (5 min) on every fresh report for a wave reviewer that might be coming, and the survey and the planner
read the agents' transcripts (`prune_worktrees.wave_answers`) to tell a running wave's findings from the lane's. The
driver's `wait` read only its end conditions, so a branch returned to an idle driver waited up to IDLE_S (300 s).

**Fix.**
- `landing_driver.py wake --why TEXT` writes `landing-driver/wake.json`; `wait` ends once that record changed after the
  cycle began (`wake_mark`, read before each cycle, so a wake during a cycle leaves no wait). `wake` starts no driver.
- `wf_rolling_wave.js` reviews nothing: each READY, DONE or DISCHARGED return (a settled handed gate or a gate finisher's
  return included) runs ONE `cobol-locator` with `landing_driver.py wake`, logged; a successor starts once its
  predecessor's result is in and merges its branch. Deleted: `reviewed`, `reviewBranch`, `fixFindings`, `lastVerdict`,
  `predecessorEnd`, `predecessorScope`, the finished test (the survey's predicate decides), `reviews`, `leads`, `ready`,
  the args `review_fix_rounds`, `reviewer_ceiling_min` and the groups' `requirements`. It returns `staged` and `handed`.
- `review_lane.py`: the report grace is gone (`STAMP_GRACE_MIN` keeps only the stamp grace); its reviewer prompt now
  tells the reviewer to check each campaign standing requirement the spec carries (what the wave's `reviewerRequirements`
  did, kb/Work PB3359).
- `prune_worktrees.py`: `wave_answers`, `findings_answerer`, `GroupAgents`, `group_agents_reader`, `WAVE`, `LANE` deleted;
  `lane_findings_file(row, cdir)` is the one rule; `land_lane.row_dicts` and `plan_wave` (`lane_findings`) call it.
- Docs: DESIGN-orchestrator-loop 4.9.1, 4.9.2, 9 (requirements), the plan steps; DESIGN-test-build-ci 3.17.2 step 2;
  MANDATORY-PRACTICES I10, O2; rolling-wave.md; workstream and review SKILL.md; units/wave.md, enqueue.md.

PB6578 lands with this (its findings finisher is the review lane's, the only one now). The decision's `Done when` (a day of
landings, DONE -> main p90 under 45 min, `landing_measure.py summary`) is PB6579's to read after the landing.

**Sites:** `scripts/orchestrator/landing_driver.py` (`WAKE`, `wake_mark`, `wake`, `wait`, `drive`, `main`, module doc), `.claude/skills/workstream/templates/wf_rolling_wave.js` (whole: the in-wave review deleted, `handOff`, `HANDED`, `successorNote`, `onResult`, `nextEligible`, `worker`, meta and header), `scripts/orchestrator/test_rolling_wave.py` (whole: rewritten), `scripts/orchestrator/review_lane.py` (`STAMP_GRACE_MIN`, `standing`, `plan_review`, `review_prompt`, `scratch_line`, `review_file`, module doc, `self_test`), `scripts/prune_worktrees.py` (`lane_findings_file`; `wave_answers`, `findings_answerer`, `GroupAgents`, `group_agents_reader`, `WAVE`, `LANE` removed; `contained`, `findings_answered_by`, `carrying_findings` docs), `scripts/orchestrator/land_lane.py` (`row_dicts`), `scripts/orchestrator/plan_wave.py` (`PlanState.lane_findings`, `plan`, `plan_finishers`, `main`, module doc), `scripts/orchestrator/review_findings.py` (`main` comment), `scripts/orchestrator/ruleset-main.json` (a `$` note), `scripts/self_test_arms.py` (`DECLARED` review_lane), `.claude/skills/workstream/check_practices.py` (`BRIEFS` wf_rolling_wave.js, `CODE_PROMPTS` comment), `scripts/selftests/orchestrator/landing_driver/test_landing_driver.py` (`case_160_a_wake_ends_the_idle_wait_within_a_poll_and_starts_the_next_cycle`, `case_170_a_wake_during_a_cycle_leaves_no_wait_after_it_and_wake_alone_starts_no_driver`), `scripts/selftests/orchestrator/land_lane/test_tick.py` (`case_005c_pb6580_a_wave_s_findings_file_is_the_lane_s_to_answer`, `case_005b_pb6578_findings_file_names_the_branch_the_lane_answers`), `scripts/selftests/orchestrator/plan_wave/test_planner.py` (`case_234_pb6578_findings_the_review_lane_answers`, `case_109_plan_wave_py_binds_groups_by_their_notes`), `scripts/orchestrator/units/wave.md`, `scripts/orchestrator/units/enqueue.md`, `.claude/skills/workstream/templates/MANDATORY-PRACTICES.md` (I10, O2), `.claude/skills/workstream/references/rolling-wave.md`, `.claude/skills/workstream/SKILL.md`, `.claude/skills/review/SKILL.md`, `docs/rearchitecture/DESIGN-orchestrator-loop.md` (§4.9.1, §4.9.2, the plan steps, the standing requirements), `docs/rearchitecture/DESIGN-test-build-ci.md` (§3.17.2)
