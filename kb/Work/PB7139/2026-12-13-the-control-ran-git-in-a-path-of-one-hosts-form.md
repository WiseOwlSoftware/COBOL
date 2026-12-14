# PB7139 — the carried row's control case ran git in a worktree path of Windows form: green on Windows, refused on Linux

## What happened

`scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py` case_060 (a carried part gets no agent) passes its
cases on both hosts. On Linux the runner refused to record the pass:

    ⛔ UNKEYED READ: scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py passed, but its trace holds 2 read(s) the tracer cannot place inside the repository, so no PASS is recorded:
       `git status --porcelain --untracked-files=no` in E:/wt/w1a-due: subcommand 'status' has no declared grammar (GIT_GRAMMAR)
       `git status --porcelain --untracked-files=no` in E:/wt/w1b-dead: subcommand 'status' has no declared grammar (GIT_GRAMMAR)

It was found by running the branch's 31 changed self-tests on Linux (30 green), after the branch was queued as pull
request 2778 from a green Windows gate; the merge group's Linux self-test job runs the same file.

## Why

The case registers two jobs with made-up worktrees, `E:/wt/w1a-due` and `E:/wt/w1b-dead`, and its control arm runs the
real jobs step (`jobs.real_step`), which asks git whether a job's worktree is clean (`git -C <worktree> status`). On
Windows that path is absolute and outside the repository, so the read tracer records nothing. On Linux it is a relative
path, which git and the tracer both resolve against the test's own directory, inside the repository: a git command over
the real tree that no key can hold. The tracer is right on both hosts; the case was not hermetic on either, and only
one host's path rules showed it.

## The fix

The case's worktrees are names under its own scratch directory, absolute on every host. Nothing else changes: the
directories do not exist, as before, so git answers the same on both hosts.

## Proof

`python scripts/self_tests.py --only scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py`: on Windows GREEN in
29.6 s, also green with the clock moved forward 400 days. On Linux, in a WSL clone of the commit that holds the fix,
among every self-test of the tree: `self-test scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py: GREEN in
4.3s — also green with the clock moved forward 400 days`.

## What would show this on Windows

Nothing does today: the tracer places a git child by its directory, and on Windows a path outside the repository is
not a read of it. A git child started in a directory that is neither inside the repository nor under the run's scratch
root is the same hermeticity defect on every host; the tracer does not know the scratch root. That check belongs with
kb/Work PB7147, which is open on the tracer's other reading of a path; its addendum of this date states the rule.
