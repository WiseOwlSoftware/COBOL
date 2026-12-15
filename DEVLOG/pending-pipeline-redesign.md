## The pipeline, redesigned top down and switched over in one integration

The pipeline is redesigned from the owner's requirements (kb/Work PB7203, `docs/rearchitecture/DESIGN-pipeline.md`): every
change enters by one door and reaches `main` only through the pipeline; validation is proportional to the change, by input
keys, so a fix re-runs only what failed and what it touches; every duty has one owner in a registry that refuses an ownerless
duty; one state per subject, one owner per worktree, one host budget and one door to git. The measurement behind it
(`docs/rearchitecture/pipeline/`): 72 duties, of which 20 had no owner and 17 were done by hand after the landing driver
replaced the loop; 580 merges in 14 days by 11 paths; at least 34 gate-hours of repeated work after reds.

Step 1, the duty registry: `scripts/pipeline/duties.json` holds every duty with one owner (43 step, 9 person, 11 outside, 9
retired) and `duties.py` refuses an ownerless duty, a duty with two owners, two duties naming one effect, a step no duty
names and an inventory id neither mapped nor retired. Building it found two duties with one effect: S15 (a stalled fleet)
is retired as S06's job deadline, and L18 keeps only the dead job, its commits past a landed head being the survey's (L01).

Step 2, the one door to git: `scripts/pipeline/git.py` runs every git command of the live tools. It provides
`git.run`, `git.answer` and `git.popen`, a bound that kills git's whole tree, the typed `GitError`, and `lock_waits` for
writers. A shell or PowerShell script reaches it as `python scripts/pipeline/git.py <args>`. The lock rule was measured on
git 2.56.1: `--no-optional-locks` keeps `status` off the index, but not a work-tree `diff` or `describe --dirty`, so those
run against a private copy of the index (kb/Work PB7183). The door hands a caller's directory to git as `-C`, so a
worktree removed under a reader comes back as git's own exit 128. Every private runner and forwarder is gone, among
them checkpoint, prune_worktrees, train, jobs, enqueue, adopt_main, settle, git_merge, session_probe,
`docchecks/common.tracked`, `rendered_views._ls_files`, `inventory_schema.Tree.git` and others. A seam a self-test
replaces is the door with bound arguments. flow_numbers' one seam, which carried both git's argv and the planner's, is now
two. Moving callers fixed three latent bugs. inflight and landing_check passed `git=` to git_batch functions that take
`runner=`. line_endings and land_lane caught `CalledProcessError` around calls that raise `GitError`.
`scripts/selftests/pipeline/git/test_door.py` is GREEN at 0 sites outside the door. Its allow-list adds two entries:
toolchain.py's `--version` census, and orchestrate.ps1's load-time HEAD read, which has no Python of its own. The C#
test helpers' own runner is the remaining item of 5.7 (kb/Work PB7206).

Step 3, the governor: `scripts/pipeline/capacity.py` replaces `scripts/gate_slot.py` and `process_job.below_normal` as one
budget for the host. Its classes (gate, check, exclusive, probe, agent, run) each name a pool; `govern()` puts every entry
point of governed work and its whole tree, grandchildren included, into a named Job object at BelowNormal (a member that
asks for Normal stays BelowNormal) under a CPU hard cap of the host's budget, 24 of this host's 32 logical processors after
the owner's reserve of 8, measured with two gates running (the host at 99.8 %, the owner's own programs about 1.2
processors); the child budget's cap file and the self-tests' places follow the same budget. `pipeline run`
(`scripts/pipeline/cli.py`) is the one way to build and test at a tool call, and the PreToolUse hook refuses `dotnet
build|test`, MSBuild, the gate and the suite runners outside it (`scripts/pipeline/run_rule.py`).
