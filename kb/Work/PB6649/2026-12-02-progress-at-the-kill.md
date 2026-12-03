# PB6649 addendum (2026-12-02, operator): the dry run was progressing when it was killed

Branch `pb6641-drain-on-own-threads` (kb/Work PB6706) gated at 19:4x Z, and `TheWorkflow_DryRunDrivesEveryArm` was killed at
120 s on both attempts. Each run used 0.1 s of processor time itself, on a 32-processor host that was 100 % busy.

Since PB6706, the harness drains a child's streams on threads of its own, and the KILLED-TAIL shows how far each attempt got:
- Attempt 1 had 21 `PASS` lines. The last was "a decided pair starts no agent on a relaunch"
  (`scripts/arch/test_wf_r2_review.mjs:212`).
- Attempt 2 had 16.
- Unloaded, the run takes about 5 s.

Each arm runs `launch`, which calls `spawnSync(python, r2_collect.py --launch …)` (`:121`), so node blocks on a Python
child for every arm. The two attempts stopped at different arms, each after steady progress. That points to Python children
that run slowly on a starved host, not to one child that hangs: node waited, and the processor time went to its children,
which the observer does not count.

The fix direction stands: count the children and name the one being waited on. A per-observation job object is not the
way to count them. `KillOnCloseJob.Assign` binds a child that is already running, and binding after the start is the
PB6117 race. Walking the observed process's live descendants at the kill (parent process id, start time, processor time)
needs no binding.
