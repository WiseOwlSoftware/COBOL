# PB7120 — landed from main, ahead of the train it was built on

**Why from main.** The two finishers were built on a base that held the unlanded train `train-20261213T083925Z` and the
unlanded branch `w20262486c-jobs`. That train is the bounce the BOUNCE finisher replays: merge 240f466e9d was left
BOUNCED at 7c573d5c96cd with no owner on account 1 (the loop's own alert, "has read BOUNCED for 61 min ... nothing is
working on it"), and every branch stacked on the train waited behind it. The lane code that gives the train an owner
could not land after the train it must finish, so branch `pb7120-stop-finishers` carries the same seven commits on
`origin/main` (over `pb7122-log-append`, whose opener the review lane's runner uses).

**What applied as built.** Everything in `2026-12-13-built.md` and `2026-12-13-bounce-finisher.md` except the three
items below: the commits' own change conflicted with main in two files only (`git merge-tree --merge-base ffdd22a792
origin/main pb7120-refused-train-stays`).

**What waits for the train and the jobs branch, and why.** The stacked branch `pb7120-refused-train-stays` keeps them:
- `scripts/orchestrator/landing_states.py` (`STATES`: the STOPPED and BOUNCED rows). The table arrives with the jobs
  branch; main has no such file.
- `test_refused_train.py`'s last expectation of each replay, that the driver in OBSERVE runs the observing landing tick
  alone and so starts no finisher. `landing_driver.mode` and OBSERVE arrive with the jobs branch.
- One sentence of `train.path_offenders`' doc, which still names `refuse` as a caller. The train rewrites those three
  lines, and a second edit of them on main would make merge 240f466e9d conflict: a bounced pull request that is also
  DIRTY gets the conflict finisher, whose brief carries nothing of the red, and the red would return.

**Checked before the landing.** This branch merged with the train's head (trial commit d22b5f30c7): no conflict, and
`python scripts/self_tests.py` on the merged tree reads `=== SELF-TESTS: GREEN — 279 ran in 836s`. Merged with the
jobs branch (675b9a3cd4): no conflict, and the lanes' and the jobs' self-tests read `=== SELF-TESTS: GREEN — 11 ran in
26s`. On Linux (a clone under WSL at b20f068277) the changed self-tests read `=== SELF-TESTS: GREEN — 8 ran in 4s`.
Read only against the live coordination directory, `review_lane.stop_cause` reads `train-20261213T083925Z` as a bounce
stop whose plan is "a bounce finisher", and no other row as a stop.

**At the landing.** Account 1's lanes run from the main checkout, which the attended session fast-forwards
(`python scripts/orchestrator/adopt_main.py adopt`). The review lane's next tick after that reads merge 240f466e9d as a BOUNCE stop
and starts its one finisher on the train's branch.
