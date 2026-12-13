## The branch survey reads a READY branch READY where the train lane takes it

No row of the branch survey ever read READY. The READY arm of `prune_worktrees.lifecycle` asked for the report's
coverage, and the survey measured that coverage only for a finished report, which a READY report never is. Every branch
waiting for a train read IN FLIGHT while fresh and DECISION after, so the landing driver never saw a `build` path, the
`decide` unit was offered branches whose only wait was a train, and the planner read them as nobody's work. The
mythos survey of 18:14Z held 96 rows and none READY, while the train lane, reading the same reports, took one branch
and refused four others as the members of a released train (kb/Work PB7127; PB6499 filed the cause two weeks earlier).

The arm now reads the train lane's own test: the report's HEAD is the tip, by `reports.same_commit`, the function
`train.ready_branches` calls. The coverage would have read a tip past the HEAD by a merge of main or a register-only
commit as covered, and the train lane takes no such tip, so the driver would poll a READY row nobody takes every 30
seconds. A READY report the tip moved past reads DECISION once idle, naming the commits since its HEAD: the landing
lane's `close_tip` is its designed owner and takes a finished report alone (`jobs.subjects`), never a READY one. A
released train carries its READY members whatever its own state, as `train.live_trains` does, so the four members
read IN FLIGHT beside their train's one DECISION rather than READY with no lane to take them.

`prune_worktrees.py --self-test` replays the survey over a planted repository and checks it against the train lane
itself: the survey's READY rows equal `train.ready_branches`' taken set, and `landing_driver.paths` names the branch
with `build`. Its control runs the finished-only coverage rule over the same rows and reads no READY row. With the old
rules restored, the self-test reads RED (10).
