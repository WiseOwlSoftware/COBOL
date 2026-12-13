## A worktree the operator holds starts and resumes no job (PB7138)

Lane job `tb-w20262477c-pins-03b76de1e265-1`, a turned-back branch's finisher, was running when the operator held its
worktree (`git worktree lock` with a `HELD by the operator` reason) and ended its process tree. The jobs step read a
dead job with resumes left and would have resumed it in the held worktree; the operator closed the job by hand
(`jobs.py finish --outcome BLOCKED`) to keep it dead.

The job runner and the jobs step now read the hold first, through the survey's one reader of a hold
(`prune_worktrees.hold_of`, on the lock's reason, or under the leases nested over it: `jobs.operator_hold`). A held
worktree starts no job of any role, a reviewer's included. `jobs.launch` refuses before the lease's take, so a held
worktree's lease is never taken; `jobs.recover` reads "held" before its park rule, so the job is not resumed, no resume
is counted and it is not parked. The refusal is said once per hold, in the hold's words, and `jobs.py list`, the
close's wait, a turned-back branch's WAIT and the review lane's status call the job held by the operator
(`jobs.standing`), never dead. Once the operator lifts the hold, the next tick resumes the job at its commits, and the
ordinary rule parks it after its last resume.

Replay: `scripts/selftests/orchestrator/jobs/test_job_lease.py` case_110: a turn-back job dead with resumes left and a
reviewer's job with none left, each in a held worktree, ticked twice; a first start in a held worktree; the hold lifted.
On the code before, the two ticks resumed the held turn-back job twice and parked the held reviewer's, and the hold was
said nowhere.
