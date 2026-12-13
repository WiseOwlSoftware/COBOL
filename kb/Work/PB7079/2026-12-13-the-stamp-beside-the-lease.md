## The lane's READY stamp beside the lease and the observing tick

On branch `pb7079-lease-takes`, the train lane's take, the observing tick of PB7081 and the lane's READY stamp of
PB7078 are one machine, per DESIGN-landing-pipeline.md sections 5.2, 9.1 and 9.2:

- **One mechanism, two `train` holders.** The stamp (`ready.lane_stamp`) holds the worktree it stamps in, the branch's
  own or the account's stamp worktree `lane-stamp-<account>`, under the branch's name. It takes the lease through
  `worktree_lease.hold`, its process the heartbeat, from before its gate slot to its end. The lane holds the worktrees
  it builds under the subject's name, and the account's probe worktree under `train-lane <account>`, through `own` and
  `surrender` with no heartbeat. The two never ask for one worktree: a train is built in a worktree of its own, the lane
  never takes the stamp worktree, and no stamp takes the probe's. A live lease of the other's is waited on and never
  taken over: the stamp asks again every 30 s, and the lane journals `lease-refused` once. A stamp that died leaves a
  stale lease, and the next taker takes it over as `lease-stolen`. The lease line prints it as a `train` lease held by
  the branch, which is true.
- **One rule for the lane's worktrees.** The lane's probe worktree is `train_lane.lane_worktree(repo, "probe",
  account)`, the rule the stamp's worktree and the survey already read.
- **One creation.** The lease split the probe's worktree creation (`probe.create`) out of its checkout, which runs
  under the lease and creates nothing. The stamp's host created its worktree through the checkout, so after the union
  an absent `lane-stamp-<account>` was never created. A replay over a scratch repository raised NotADirectoryError,
  and every stamp that fell back would have answered REFUSED. `ready.real_host` creates through `probe.create`.
- **The observing tick reads the stamps back.** `train_lane.observe` reads each stamp in flight first
  (`observe_stamps`: `read_stamp`, the read `read_stamps` makes) and never runs `ensure_stamps`. The `observe` row of
  `PHASE_EFFECTS` gains `stamp_answer`, the one read it lets through. A failing observing read is said and journals no
  fault: `read_stamps`' guard would journal one, and an observing tick counts none. Beside an observing driver a stamp
  that runs is a plain figure of `lane_health`, since that driver reads it back; beside a driver that is not running at
  all it is a stop, joined to a held train's.

**Witness tests.** `test_train_lane.py` case_119: a stamp that ends while the driver observes is read back, and no
stamp starts for a second unstamped branch until the first acting tick. Its controls: `ensure_stamps` over the observed
effects is refused its reading and journals `stamp-fault` at each observing tick; over the tick's own effects it starts
the second branch's stamp. `test_ready.py` case_l: the real host creates the absent stamp worktree and then checks it
out. `test_lane_health.py` case_060: exact lines with an OBSERVE hold, a stamp that runs, a stamp parked, the drift
stage's median and a stolen lease. The replay sweep's OBSERVED runs inject into the observing stamp read.
