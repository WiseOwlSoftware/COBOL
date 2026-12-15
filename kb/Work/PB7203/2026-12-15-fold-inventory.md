# PB7203 — the subject fold (DESIGN-pipeline.md 5.4, build step 4): every decider, its rule, where they disagree

The duties inventory (`2026-12-15-duties.md`, family 1) counted 13 deciders of landed / nothing to land, 13 of carried, 10
of READY and 9 of finished. Step 4 enumerated them again mechanically: the drift test
(`scripts/selftests/pipeline/subject/test_drift.py`) reads every tracked Python file under `scripts/` for a function whose
own body holds the git argument `--is-ancestor` or `cherry`, or `rev-list` beside a name of main, or whose name says it
decides a state (landed, carried, carrier, contained, ready, stamped, unstamped, finished, unfinished, lifecycle,
`nothing_to_land`, `on_main`). Before the step it found 85 sites, at the base `7c4d854682`. Each is listed below with its
rule and what became of it. Line numbers are those of the base.

## Landed / nothing to land

| Function | Rule | Disposition |
|---|---|---|
| `prune_worktrees.nothing_to_land` :328 | git's merge of the branch into main leaves main's tree, or changes only DEVLOG entries main carries or deletes a stamped one | moved: `subject.nothing_to_land`, the one rule; deleted here |
| `train.landed` :640 | the tip is an ancestor of origin/main, else `nothing_to_land` | deleted; callers read `subject.landed` |
| `train_lane.real_effects.on_main` :2056 | the commit is an ancestor of origin/main | now `subject.nothing_to_land(commit) is not None` |
| `enqueue.land` :1231, :1237 | the head is origin/main, or an ancestor of it | now `subject.nothing_to_land(head, main=origin/main)` |
| `jobs.RealClose.landed` :1467 | `nothing_to_land` at the tip | reads `subject.nothing_to_land` |
| `prune_worktrees.classify` :627, :630 | `nothing_to_land` | reads `subject.nothing_to_land` |
| `landing_measure.done_times.is_ancestor` :827 | a report's head is an ancestor of the upstream | declared, moves at step 8 (the LANDED event) |
| `flow_numbers.landed_at_from.by_head` :302 | a head's landing time by ancestry and the first-parent log | declared, moves at step 8 |
| `train.contained_in` :651 | a member is an ancestor of the branch being landed | declared, moves at step 8 (CARRIED) |
| `train_lane.shares_unlanded` :1900 | two tips share a merge base main lacks | declared, moves at step 8 (integrate's partner rule) |
| `prune_worktrees.lifecycle` :1146 | the survey's state rule over its measured row | declared, moves at step 8 (the survey) |
| `checkpoint.worktrees` :81 | commits not on main (`rev-list --count origin/main..HEAD`) | declared, moves at step 8 (the survey) |
| `land_lane.note_landed` :1665, `flow_numbers.landed_notes` :133 | a kb/Work note's status | other question: the work register's state, not a subject's |
| `review_lane.publication` :891, `jobs.RealClose.ancestor` :1461, `prune_worktrees.drop_remote` :2217 | a tip against its own pushed branch | other question |
| `adopt_main._decide`, `require_current`; `git_merge.merge`; `enqueue.merge_main`, `queue`, `open_predecessors` | adoption, a fast-forward, a merge of main already held | other question |

## Carried

| Function | Rule | Disposition |
|---|---|---|
| `train.live_trains` :963 | a pending or released train report whose branch exists unlanded carries each member at the tip it merged; the last report read wins | deleted; `lane_import.carried_by_trains` folds the train reports |
| `prune_worktrees.carried` :458 | a retired applier's manifest took the head, or every commit is a clean merge, or `git cherry` reads every commit on main | declared, moves at step 10 (section 9's import reads it once into LANDED events) |
| `prune_worktrees.contained` :1626, `answered_by_carrier` :1768 | a reported carrier's tip contains the branch; its review answers the findings | declared, moves at step 8 |
| `inflight.branch_carrier` :76 (and its `carried`) | the newest finished report's branch that contains it | declared, moves at step 8 |
| `landing_states.carried` :265, `integration_carried` :278, `carried_why` :286 | the survey row's `carrier` | declared, moves at step 8 |
| `lane_replay.World._carried` :340 | the replay's planted carriage | declared, moves at step 8 |
| `devlog.carrier_of` :282 | an entry whose body or section main's log already has | other question (the DEVLOG rule; `subject.nothing_to_land` reads it) |
| `landing_check.check.contained`, `flow_numbers.carried_notes`, `prune_worktrees.notes_carried`, `land_lane.LinuxQuestion.carried`, `gate.Gate._losses_carried`, `gate_growth.carried_line`, `gate_verdict.Reading.branch_carried` | file content, a report's notes, a gate's carried results | other question |

## READY

| Function | Rule | Disposition |
|---|---|---|
| `reports.Report.ready` :257, `stamped` :252, `unstamped` | status READY and the ready-check stamp at the report's head | declared, moves at step 8 (VALIDATED at H is the record) |
| `train.ready_branches` :180, `unstamped_branches`, `waiting_ready` :563 (`_readiness`) | newest report READY, this account's, branch tip = report head, not landed, not carried | declared, moves at step 8; its `landed` and `carried` inputs are the fold's now |
| `train_lane.real_effects.ready` | `ready_branches` filtered by the survey (`offered`) | declared, moves at step 8 |
| `lane_replay.World._ready`, `_unstamped`, `stamped_as_expected` | the replay's planted READY | declared, moves at step 8 |
| `plan_wave.PlanState.stamped` :306 | a finished report reviewed FINDINGS | declared, moves at step 8 |
| `linux_gate_record.ready`, `is_ready`, `land_lane.linux_ready`, `clusters.ready_notes_view`, `rendered_views.View.stamped` | another meaning of the word | other question |

## Finished

| Function | Rule | Disposition |
|---|---|---|
| `reports.Report.finished` :273 | DONE, DISCHARGED with work, GATE-PENDING GREEN | declared, moves at step 8 |
| `reports.unfinished` :544 | SPLIT or NOT STARTED not turned back, or a running gate | declared, moves at step 8 |
| `plan_wave.finished_main` :1229 | `Report.finished` as an exit code | declared, moves at step 8 |
| `land_lane.finished` :380, `jobs.finish.finished`, `cancel_superseded.unfinished_runs`, `host_restarts.turn_finished`, `transcript_finished`, `landing_measure.done_times.finished` | an attempt, a job record, a CI run, a transcript, a commit time | other question |

## Where they disagreed

1. **The landing's nothing-to-land test read ancestry alone** (`enqueue.land` :1237), while the survey and the train lane read
   `nothing_to_land` (kb/Work PB7184's fix). A branch whose merge into main leaves main's tree as it is, with no ancestor of
   main among its commits (`worktree-wf_62226f5a-960-1` at 641ff86e51, "The merged tree equals origin/main's"), read
   LANDED to the survey and work to land to `enqueue.py land`, which merged main, gated and queued it. Replays:
   `enqueue.py --self-test` ("a branch whose merge into main leaves main's tree as it is ... is NOTHING TO LAND"), and
   `test_fold.py` case_h, which shows the ancestry test and the one rule apart on that shape and on PB7181's (a branch
   that only deletes a stamped entry).
2. **The MAIN RED fix check read ancestry alone** (`train_lane.real_effects.on_main`): a fix whose work reached main by a
   successor's commits read "not on main", and the red's job waited for a landing that had happened. Now the one rule.
3. **A member two live trains carry** (kb/Work PB7181: train `20261212T074209Z` and its subset `-b1` both carried
   `worktree-wf_6973dfb2-66e-1`): `train.live_trains` mapped the member to the last report it read and said nothing, so
   both trains could proceed. The fold refuses the second carrier and `lane_import.trains` names it. Replays:
   `test_fold.py` case_e and `test_import.py` case_d.
4. **The enqueue self-test's fixtures were degenerate under the one rule**: five branches whose only change is DEVLOG
   entries with the identical body `Why.` read NOTHING TO LAND, since `devlog.carrier_of` reads an identical body as one
   landing's work. The fixture entries now carry distinct bodies; the rule is right (a real entry's body names its work).
