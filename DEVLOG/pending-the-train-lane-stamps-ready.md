## The train lane stamps every READY report that has no stamp; a train carries only a stamped one

kb/Work PB7078, built from docs/rearchitecture/DESIGN-landing-pipeline.md section 5.2 and the drift stage's wall time of
section 5.1.

**Before.** `ready.py stamp` existed, but nothing required it. `Report.ready` read the status word, so a member whose
own tree failed the gate's audits rode a train. The train's gate went red, and the lane bisected to find the member.
Two members whose trees `generate.py` refused cost trains 20261213T013219Z and 20261213T035157Z five bisection gates.
On 2026-12-13 the live reports held 307 READY reports, and not one was stamped.

**The predicate.** `Report.ready` is READY with a stamp at the HEAD, and `Report.unstamped` is READY with none.
`train._readiness` is the only reader of the two. A train never carries an unstamped report: `ready_branches` refuses
it (`train.UNSTAMPED`), and `unstamped_branches` lists it for the lane.

**The lane's stamp.** Each tick runs `read_stamps` and `ensure_stamps` before the train steps. Each branch has one journal
(`<lane>/stamps/<branch>.jsonl`) and one round per HEAD:
- The lane starts `ready.py stamp` detached (`ready.launch`, an ensure on its answer file) and journals `stamping`.
- It reads the stamp back on a later tick:
  - GREEN gives `stamped-by-lane`, and the branch is planned in the same tick.
  - RED gives `stamp-red`, and the report turns SPLIT under `## Ready stamp RED at <head12>` with the reds and the red
    audits' findings.
  - A death or an answer that stamped nothing starts the stamp again once. The second failure parks the round and tells
    the account.

`read_stamps` starts nothing, so an observing tick can read stamps back.

**Where it runs.** `ready.py stamp <report> --answer --fallback` takes the branch's worktree under a `train` lease and
waits for an implementer's live lease. It proves the HEAD before it takes a `landing` gate slot. When the branch's
worktree is held by an agent, gone, dirty, at another head or moved, the stamp runs in the account's stamp worktree
(`lane-stamp-<account>`). It does not use the probe's worktree, because the probe takes no lease. The gate slots bound
how many stamps run at once.

**Seen.**
- In the survey, a branch being stamped is READY. It reads DECISION only once its stamp is PARKED.
- The lane's probe and stamp worktrees (`train_lane.lane_worktree`) read IN FLIGHT, so no `decide` unit is spent on an
  idle one.
- `lane_health` prints `N stamping` and never counts a stamp as a stall. It prints ⛔ for a stamp parked in the window
  and for a stopped driver while a stamp runs.

**The drift stage's wall time (section 5.1).** Before, no record said how long the drift stage ran: it shares the
preflight's hosts, and the record's `preflight_s` covers both. The gate writes `drift_stage_s` beside its other stage times
(`Legs.preflight`), and only when the stage ran: the finish of the last of the stage's hosts. The train lane's
`gate-read` carries it (`gate_checks`). `lane_health` prints the median over each account's 7 days (`drift_stage`), with
⛔ past `drift_stage_min` (6 minutes) naming the gates past it, slowest first. A window with no gate that recorded the
stage prints UNMEASURED and the reason.

**The replay.** `lane_replay` stamps planted unstamped reports, and its crash sweep covers both stamp rows. Six
incidents hold:
- **The refusals of 20261213T013219Z, from their recorded audit blocks.** Both stamps are RED and both reports SPLIT.
  The train carries the other two members, with 0 attribution gates where the recorded trains spent five.
- **The seven READY-at-tip branches.** Each is stamped, then carried.
- **A dying stamp.** A stamp that dies once is started again; one that dies twice is parked.
- **A moving tree.** A tree that moves during the stamp is stamped on the second try.
- **Two kills.** One comes after a stamp's start, and one before its read-back. Each ends with one stamp and the same
  end as with no kill.

A mutated copy of each incident fails it.

**Evidence.** These self-tests are GREEN: `test_ready`, `test_train`, `test_owner`, `test_train_lane`,
`test_lane_health`, `test_lane_replay` and `test_preflight`. So are the survey's readers: `test_stranded_branches`,
`test_tick`, `test_triage`, `test_planner` and `test_settle`. The drift stage's three cases (`test_preflight`
`case_01c`, `test_train_lane` `case_055`, `test_lane_health` `case_028`) each fail on the code before them.
