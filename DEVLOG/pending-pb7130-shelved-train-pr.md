## A train that is over closes its pull request (PB7130)

**PB7130: the landing tick closes the pull request of a shelved train (DESIGN-landing-pipeline.md section 7.4).** A
train whose report is shelved is over: no lane gates, reviews or lands its branch, and its members ride later trains.
Its pull request stayed open, and an open pull request owns the DEVLOG entry it adds. `enqueue.open_predecessors`
reads every open pull request into main as a predecessor that will land, so a later landing that carries that entry,
or a pending entry of its title beside a second one, ends exit 15 and `land_lane.predecessor_free` holds it for as
long as that pull request is open. The recorded case is train `20261213T002418Z`: attempt 001666 ended exit 6, NO
ENTRY, its report was shelved and its one member made READY again, and pull request #2746 stayed open, owning
`DEVLOG/4725-the-worktree-lease-the-pin-settlers-and-the-drift-stage.md`, whose title the member's own pending entry
carries.

- **The close.** `land_lane.close_shelved_trains` runs on one new line of `tick`, right after the queue watch, on the
  facts the survey read. Each open pull request into main whose head branch is in `train.shelved_branches` (a shelved
  train report's branch that no live train report names) is closed through a new `WatchEffects.close` effect
  (`close_pull_request`: `gh pr close` with a comment naming the shelved report). GitHub's state is the record, so the
  step is an ensure from either account's tick. One in the merge queue is left and said. Whatever holds the tick's
  landings (`why`: HALT or a stop file, and the driver's OBSERVE where it is built) closes nothing, and each one is
  said. Unobserved facts close nothing.
- **A close that fails** is said on every tick and tried again on the next. The acting tick writes it to
  `<coord>/land-lane/unclosed-prs.json` (`coord.LAND_UNCLOSED`), and `lane_health.py` prints each one with ⛔, read
  from that record and never from GitHub.
- **Tests.** `test_shelved_train.py` replays the incident from its records (one tick closes #2746 once with the
  comment, the next does nothing) and the wedge through the real `enqueue.open_predecessors` and `predecessor_free`
  with a planted `gh`. The controls are live trains, a branch that is no train, a stop, HALT, unobserved facts, the
  merge queue, a failed close on the health line and the real effect. On main's code all eight cases fail.
- **Acceptance.** No open pull request whose head is a shelved train's after the first tick on this code. Before:
  #2746, the 1 open pull request into main at 18:25Z.
