## Entry 4772 — 2026-12-14 17:33 PST — A lane's read of a worktree takes no index lock, and the Windows self-test shards' limit fits the runner it met

**PB7179.** A landing's merge of main stopped with `Unable to create '.../index.lock': File exists` while nothing else
wrote that worktree. The cause: `git status` refreshes the index and writes it back when it can, holding `index.lock`
on every run, and the lanes read every worktree with it (the survey's `uncommitted`, checkpoint, ready, settle, jobs,
adopt_main, enqueue's state read, the session probe, lineage_reads, and the arch tools). That is 14 call sites. Each
now passes git's global `--no-optional-locks`, which keeps the refresh in memory and gives the same answer. The new
check `git_batch.locking_reads` reads every live Python, shell and PowerShell file and refuses a `status` without the
flag before the subcommand, outside self-test code (`scratch_repo.self_test_scopes`, now public). `git_batch.py
--self-test` runs that check over the tree and over planted cases; the survey's own self-test replays the race: with one entry stat-stale,
the bare status rewrites the index (the control) and the survey's read leaves it byte-identical; with a writer's
`index.lock` in place, the read answers the same and leaves that lock. With the survey's flag taken out, the replay and
the check both went RED. Measured on git 2.56: the flag does not stop a work-tree `git diff` or `describe --dirty` from
writing the index. The work-tree diffs are filed as PB7183. The landing keeps a held lock under `[merge-blocked]`,
whose line already carries git's words naming the lock (DESIGN-landing-pipeline.md §9.6).

**PB7180.** The nightly's `ci_bounds.py --durations` was RED: `windows-self-tests` had one run of 10.2 minutes
against a 20-minute limit. That run was merge group 49391406119's shard 4/6 (pull request 2787 re-queued). The same
shard of the same pull request's first group ran 8.2 minutes, and all 41 other shard runs of the last 20 workflow runs
were at most 8.2. On that runner the self-tests step took 454 s against 351 s at 47% processor use against 87%, with
every process-heavy self-test 1.5 to 3.2 times slower (`test_landing_driver.py` 235.9 s against its usual 45 to 75).
The runner was slow; no self-test and no deal caused it. The limit is now the rule's 21 minutes (2 x 10.2, rounded
up), with the arithmetic in its comment. DESIGN-test-build-ci.md's measured list now names the current shard counts and
limits. `toolchain.py latest` is LATEST on main (uv 0.13.15, PB7155).

