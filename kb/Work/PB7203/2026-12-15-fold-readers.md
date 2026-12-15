# PB7203 — the subject fold, second part: the READY and finished families, the carriage readers, and what step 4 still owes

The fold inventory (`2026-12-15-fold-inventory.md`) listed every decider at the base `7c4d854682` and the drift test's
`DERIVED` table named 23 entries "moves at step 4". This addendum records what the second part moved, what it found, and
the four entries it leaves.

## Moved to the fold

| Decider | Rule | Now |
|---|---|---|
| `reports.Report.ready`, `stamped`, `unstamped` | status READY and the READY stamp at the report's HEAD | deleted; `lane_import.report_events` reads a READY report as SUBMIT, then VALIDATED at H when the stamp is at H; `lane_import.ready` / `unstamped` read VALIDATED / SUBMITTED in the READY lane |
| `reports.Report.finished`, `reports.unfinished`, `plan_wave.finished_main` | DONE, DISCHARGED with work, GATE-PENDING GREEN; SPLIT or NOT STARTED not turned back, a handed gate running or ended | deleted (finished_main reads the fold); OWN lane VALIDATED (then REVIEWED or TURNED BACK by its review stamp) is finished; VALIDATING or RED (the handed gate), or a STOPPED lane submission no lane turned back, is unfinished (`lane_import.finished`, `unfinished`) |
| `plan_wave.PlanState.stamped`, `groups.finisher_pred`'s test | a finished report whose review stamped FINDINGS | `lane_import.findings`: TURNED BACK by its review |
| `train.ready_branches`, `unstamped_branches`, `_readiness`, `waiting_ready`'s reading, `train_lane.real_effects.ready` / `unstamped` | newest READY report, this account's, carried by no live train, branch present, not landed, tip = HEAD | deleted; `lane_import.readiness` folds each branch's newest READY report with CARRIED (its train), ABANDONED (branch gone), NOTHING TO LAND (the one rule) and its tip (H1: `Subject.covers`) |
| `landing_states.carried` (and `integration_carried`, which reads it) | the survey row's `carrier` | `lane_import.carried_by_survey`: an IN FLIGHT row naming a carrier is its branch CARRIED by that carrier |
| `train.contained_in`, `train_lane.shares_unlanded`, `landing_measure.done_times.is_ancestor`, `flow_numbers.landed_at_from` | ancestry: a member inside the branch landed; two tips sharing a commit main lacks; a head on upstream; when main took a head | `subject.contains`, `subject.shares_unlanded`, `subject.landed_at`, each through the reader's own git runner; the two first deleted |

`checkpoint.worktrees` is reclassified "other question": it counts a worktree's commits past main for the operator's
checkpoint and decides no state.

The drift test's detection gained one rule: a function that calls by name a function of its own file that reads the fold,
or defines one (a factory of a reader), reads the fold. Without it the train lane's `ready` effect, which asks its own
`readiness`, and `flow_numbers.landed_at_from`, which makes the reader of a landing time, read as derivations. Its case
`case_b` replays both shapes, and one that calls a local DERIVER, which stays a finding.

`DERIVED` before this part: 73 entries, 23 "moves at step 4". After: 53 entries, 4 "moves at step 4" (18 moved, `checkpoint.worktrees`
reclassified, and the solo refusal's `waiting_ready` and `landing_states.integration_carried` gone with them: both now
read the fold).

## Where they disagreed

5. **The measurements read ancestry; the survey reads the one rule.** `landing_measure.done_times` said in its own doc
   that "plan_wave's branch survey applies the same rule: an ancestor of origin/main landed", and `flow_numbers`'
   `by_head` read a landing time only for a head main holds. The survey has read `subject.nothing_to_land` since the
   first part (kb/Work PB7184's fix), which reads a head whose work main received as other commits (a successor's
   commits, a cherry-pick) as landed too. Such a head stays in a DONE chain of `done_times`, and has no landing time in
   `flow_numbers`, while the survey reads its branch LANDED. The measurements keep the commit test (`subject.contains`:
   a landing time needs the merge that took the head) and the doc now says which rule they read; the LANDED event, once
   the landing journals it, carries the time for both shapes. Replay: `scripts/selftests/pipeline/subject/test_fold.py`
   case_i (a head replayed onto main as other commits: `contains` False, `landed_at` None, `nothing_to_land` "").
   No record of a measurement this changed was found; the disagreement is read from the two rules, not observed.

No reader of the READY or finished families answered differently from the fold over the reports the self-tests plant:
`lane_import`'s case_e reads every status (READY stamped, unstamped, stamped at an older head; DONE, reviewed CLEAN and
FINDINGS; DISCHARGED with and without work; SPLIT, turned back; BLOCKED; GATE-PENDING running, ended, GREEN) and case_f
the readiness refusals, each against the old predicates' answers.

## What step 4 still owes

| Decider | Why it stays for now |
|---|---|
| `prune_worktrees.lifecycle` | the survey's whole state machine over its measured row (lock, pull request, queue, lane attempts, reports, stamps); it reads the fold's READY and finished answers through the report index, but its own states are the survey's |
| `prune_worktrees.contained`, `answered_by_carrier` | the survey's carriage by the batched ancestry graph (`git_batch.Ancestry.beyond`), one graph for every pair; moving it means the graph answers through the fold |
| `inflight.branch_carrier.carried` | the planner's carrier by the same graph (`is_ancestor` injected) |

These four are the survey's own: they move together, with the survey's rows read into facts by the adapter, as the next
part of step 4.
