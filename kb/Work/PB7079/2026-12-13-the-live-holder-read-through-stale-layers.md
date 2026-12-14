## The lock's live holder is read through its stale layers, and a train's build gives its lease back however it ends

Built on branch `pb7079-job-lease` (fast-forwarded to the integration's head `fde9719655`), from a read-only review of
that head, per DESIGN-landing-pipeline.md section 9.1.

**Finding 1 (critical): the readers of a lock read its top layer only.** The dispatch guard parsed the lock's reason as
one lease and asked whether it was alive. A gate killed over an implementer's live lease (or a job's) left a stale top
layer: the guard read a dead lease and let a second agent into the worktree. The survey's IN FLIGHT rule
(`prune_worktrees.lifecycle`, through `live_lock`), its `locked` map (the planner's lock wait), the commit guard, the
close's lock reading (`jobs.lock_holder`), the stamp's reading of a refused take, `worktree_lease.py show` and
`train.unlease_own` read the same top layer; only `take` walked down (`_stale_layers`).

- **Built.** `scripts/worktree_lease.py`: `layers` (the lock's one stack, top first), `leases`, `Holder` and
  `live_holder` (the stack read through its stale layers to the first live one). `take`, `own`, `surrender` and `beat`
  read through them; `live_lock`, `_stale_layers` and `_beneath` are deleted. The readers: `dispatch_guard.leased_refusal`,
  `lease_commit_guard.refusal`, `prune_worktrees.lifecycle`, `locked`, `lock_owner` and `hold_lines` (a hold at the
  stack's bottom), `jobs.lock_holder` and `operator_hold`, `ready.real_host`'s `lock_kind`, `train.unlease_own` (the
  train's own lease anywhere in the stack, live or stale) and `show` (the live holder, then each stale layer over it).
- **Cases.** `test_lease.py` case_d (the live holder replaces `live_lock`) and case_l (a dead gate over a live
  implementer: the live holder is the implementer, a job's take is refused naming it, `show` names both; over a stale
  implementer nothing holds it; a hold under a dead gate holds it); `test_dispatch_guard.py`'s LAYERED cases (the
  dead gate over a live implementer refuses a finisher's dispatch, exit 2, and passes the implementer's own; over a
  stale implementer it passes); `test_guard.py` case_c (a dead gate over a landing's lease refuses the commit; over a
  job's it refuses nothing); `prune_worktrees.py --self-test` (the worktree reads IN FLIGHT, locked by the implementer,
  and `locked` names its lease; over a stale lease it is not IN FLIGHT; a hold a gate nested over is still listed);
  `test_job_lease.py` case_120 (the close names the holder under a dead gate's layer); `test_train.py` case_026 (a
  half-built train whose own lease lies under a killed gate's layer is given back, removed and built again).
- **The sweep** (`git grep -n "read_reason\|Lease.parse" -- scripts`). Read the top layer only and were wrong: the
  dispatch guard, the commit guard, the survey (`lifecycle`, `locked`, `lock_owner`, `hold_lines`), the close
  (`lock_holder`), `train.unlease_own` and `show`. Read the top only and was benign: the stamp's refused take (it asked
  again, and its take set the layers aside). Read the top by design and stay so: `release` (the top lease's holder
  gives it back; `surrender` is the anywhere form) and `Held.release`. Walked already, and now walk the one stack:
  `take`, `own`, `surrender`, `beat`, `operator_hold`. Exact-content reads in self-tests (`enqueue.py`'s and
  `review_lane.py`'s) assert what the lock holds and stay.

**Finding 2 (low): a train's lease leaked when its build raised anything but a TrainError.** `real_effects.build` gave
the lease back only on `TrainError`; the lane's guard counts any exception as a fault, so FAULT_MAX builds raising
anything else parked the train with `train-<id>` locked and no `leased` event to give it back from.

- **Built.** `scripts/orchestrator/train_lane.py`: `real_effects.build` and `build_control` give the lease back in a
  `finally` whenever the build did not end built; `ensure_built` journals `leased` before `record_built`, so a record
  that cannot be written faults with the lease already the train's, given back by the planner when it parks.
- **Cases.** `test_train_lane.py` case_168 (three builds raising OSError park the train with no lock on its worktree;
  a control whose head check raises leaves none either) and case_169 (a record that cannot be written: the lease is
  journaled once and given back the step after the park).
- **The other takes.** The probe's (`probe.py`, `hold` and `release` in a `finally`) and the stamp's (`ready.py`'s
  `attempt`, `host.release` in a `finally`) give their lease back however their run ends, and their heartbeat is their
  process: neither has this shape.
