## The lease is built; the train lane's take and the jobs' take wait for PB7066 and PB7080

Built on branch `w20262477c-pins` (wave 20262477 group C), per DESIGN-landing-pipeline.md section 9.1:

- `scripts/worktree_lease.py`: the lease in git's own worktree lock (`lease ` and percent-encoded fields, so the porcelain
  listing never C-quotes it), the atomic take, nesting with `under`, take-over of a stale lease or a dead agent's lock with
  a `lease-stolen` event, the `take`/`release`/`show` command (a hand take is a `hand` event), and `lock_kind`, the one
  classification of a worktree lock, moved here from `prune_worktrees.py`.
- Holders: `gate.py` (`Gate.run`, BUSY on another holder's live lease; `--lease`), `enqueue.py land` (exit 13 on another
  holder's live lease; `--lease`), the review lane's conflict and findings finishers (`review_lane.launch`, a `job` lease
  its runner beats, presents and releases), and the implementer (its agent definition takes and releases it).
- Guards: `scripts/hooks/dispatch_guard.py` refuses a write-capable Agent call naming a leased worktree without its id;
  `.githooks/pre-commit` and `pre-merge-commit` (`scripts/hooks/lease_commit_guard.py`) refuse a commit under a live gate
  or land lease not presented.

**Left, and why.** The train lane's take of a train's and the probe's worktree belongs in the train lane's journal and
effects table, which PB7066 (group A of wave 20262477) rewrites; adding a take to today's `train_lane.py` would be
rewritten with it. The lane's `job` runner and the `decide` unit's job start are PB7080's `jobs.py`, not yet built; the
review lane's runner is the job runner that exists, and it takes the lease. The replay harness's two-takers incident
(`lane_replay/incidents/`) waits for that harness (PB7066); the same incident is replayed today by
`scripts/selftests/worktree_lease/test_lease.py` (`case_a`), the dispatch guard's self-test and the review lane's
self-test. `lane_health.py` (PB7082) does not exist yet; the events it counts are journaled.

**Acceptance.** A second starter in a leased worktree is refused at the take: `test_lease.py case_a` (a second taker
refused), `test_dispatch_guard.py` (a hand dispatch into a leased worktree refused), `review_lane.py --self-test` (a
finisher in a leased worktree not started), `enqueue.py --self-test` (a landing in one refused, exit 13), and
`test_runs_and_locks.py` (a gate in one BUSY). Before: no take refused anything (no lease existed).
