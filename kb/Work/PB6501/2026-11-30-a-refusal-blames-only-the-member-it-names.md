# PB6501 addendum 2026-11-30: a refused train blames only the member its refusal names (branch review R1-1 of train 20261130T101001Z)

**Finding (lane-review-train-20261130T101001Z-r1-329, R1-1).** `train.refuse` turned SPLIT every member that a second exit-6
refusal found at the same tip, with the text "Fix the cause on this branch". The refusal was never attributed, so an
innocent member of a twice-refused train went to a finisher with nothing to fix. It then rode no train until it reported
READY at a new head. test_train.py case 105 pinned exactly that behaviour for `b-b`.

**Fix (wave 20262216 group C).** `refuse` now attributes the refusal the same way the train's audit pre-check attributes
an audit red. Both use `train.path_offenders`, now the one matcher.
- A member that is still at the tip the train merged, and whose changed path (against the train report's `**base:**`) a
  line of the refusal names, turns SPLIT at once with that line quoted. The line can come from the verdict line or from
  the REFUSING check's own lines of the landing attempt's log (`enqueue.refusing_output`: the lines after the last
  `enqueue.CHECK_MARK`, which `run_checks` says before each check), which `land_lane.refuse_train` passes as
  `evidence`. A passing check's lines never count (branch review R1-1 of round 1 of wave 20262216 group C:
  landing_check.py's in-flight overlap warnings named the paths of two innocent members of the refused train of
  land-lane attempt 001320).
- Every other member is READY again, on a first refusal and on a repeat alike.
- `refused_tips` is deleted.

A repeat that names nobody does not loop. Every landing check that reads the branch alone is also a gate audit: WORK
REGISTER, RETIRED NAMES, DIAGNOSTIC PREFIX, and now CODE READ LANDING (kb/Work PB6401's addendum of 2026-11-29). So the
next train's pre-check or its gate meets the same red and attributes it, by path or by bisection. Only `devlog.py check`
is not an audit, because it refuses the pending entry an unstamped branch carries. A refusal from it comes from the
train's own stamping, not from any member.

**Test.** `scripts/selftests/orchestrator/train/test_train.py` case 105:
- a second refusal that names no path leaves both members READY;
- a log built through the real `enqueue.run_checks`, where a passing landing check's warning names `src/A.cs` and the
  refusing check names `src\B.cs`, turns only `b-b` SPLIT, with the line quoted (the whole log would name both);
- the paths are measured from the train's base, and only for a member still at its merged tip.

**Sites:** `scripts/orchestrator/train.py#refuse`, `scripts/orchestrator/train.py#path_offenders`,
`scripts/orchestrator/train.py#TRAIN_BASE`, `scripts/orchestrator/land_lane.py#refuse_train`,
`scripts/orchestrator/enqueue.py#CHECK_MARK`, `scripts/orchestrator/enqueue.py#run_checks`,
`scripts/orchestrator/enqueue.py#refusing_output`, `scripts/orchestrator/enqueue.py#_script_runner`,
`docs/rearchitecture/DESIGN-orchestrator-loop.md` (section 17.6, the refused train),
`scripts/selftests/orchestrator/train/test_train.py`
