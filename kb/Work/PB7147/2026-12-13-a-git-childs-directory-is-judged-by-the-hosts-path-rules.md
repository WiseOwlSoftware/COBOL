# PB7147 — the tracer places a git child by its directory under the host's own path rules, so one fixture is hermetic on Windows and refused on Linux

## What was seen

A case of `scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py` gave two jobs made-up worktrees,
`E:/wt/w1a-due` and `E:/wt/w1b-dead`, and ran the real jobs step, which asks git whether a job's worktree is clean
(`git -C <worktree> status --porcelain --untracked-files=no`). On Windows the path is absolute and outside the
repository, so the tracer recorded nothing and the pass stood. On Linux the same string is a relative path, which the
tracer resolves against the test's directory, inside the repository, and the runner refused the pass (UNKEYED READ:
`status` has no declared grammar). The merge group's `audits (selftests)` job was red on it after a green Windows gate
(`kb/Work/PB7139/2026-12-13-the-control-ran-git-in-a-path-of-one-hosts-form.md`, `kb/Work/PB7154.md`).

The case is fixed: its worktrees are names under its own scratch directory. This note is about the tracer.

## What it shows about the tracer

The tracer was right on both hosts by its own rule, and the rule gives a different answer per host for one fixture. A
git child whose directory is neither inside the repository nor under the run's scratch is the same hermeticity defect
everywhere: on Windows it is a command run in whatever that path is on the machine, and on Linux it is a command in
the repository. Today only the Linux reading is refused.

Four other files under `scripts/selftests/orchestrator/` plant a worktree of the form `E:/wt/<name>` in a record
(`jobs/test_decide.py`, `jobs/test_jobs.py`, `landing_states/test_held.py`, `train/test_train.py`). Every one is
green on Linux in merge-group run 49215534943 (281 of 282 self-tests passed), so none reaches a git child with it
today. The next case that does will be green on Windows and red in the merge group, as this one was.

## What would close it

The tracer refuses, on every host, a git child whose directory is outside the traced repository and outside the
run's scratch, with the message it already has ("Make the self-test hermetic"). The scratch is a directory of the
machine's temp directory (`scratch_repo.scratch_dir`), which the tracer does not read today. The rule changes the
verdict of every self-test that runs git anywhere else, so it is built with a whole-population run of the
self-tests on both hosts, not inside a landing that is waiting on one test. It belongs with this note's own fix,
which is in the same function.
