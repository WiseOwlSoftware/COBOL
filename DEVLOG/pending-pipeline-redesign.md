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

Step 4, one state of a subject (first part): `scripts/pipeline/subject.py` holds the subject's typed states and facts, its
journal and the one fold, in which a member lands at the head its train carried and no member rides two live trains, and
the one rule of nothing to land. `scripts/pipeline/lane_import.py` is the one adapter from the old lanes' train reports to
the fold. `prune_worktrees.nothing_to_land`, `train.landed` and `train.live_trains` are deleted; the landing, the MAIN RED
fix check, the train readiness, the close and the survey read the fold. Two of those readers had tested ancestry alone,
so a branch whose merge leaves main's tree as it is read as work to land. The drift test refuses any other function that
derives a subject state and names the 73 that remained, each with its reason.

Step 4, second part: the adapter reads the fix-lane reports into facts, so a report is its branch's submission at its HEAD
in one of three lanes (READY, its own gate, stopped short), and READY, unstamped, finished, findings and unfinished are
readings of the fold's state. `Report.ready`, `stamped`, `unstamped` and `finished`, `reports.unfinished`,
`train.ready_branches`, `unstamped_branches`, `_readiness`, `train.contained_in` and `train_lane.shares_unlanded` are
deleted; the train lane, `train.py plan`, the solo refusal's count, the planner, the review stamp and the measurements read
`lane_import` (`readiness` folds each branch's newest READY report with its train, its branch and its tip) or the fold's
ancestry (`subject.contains`, `landed_at`, `shares_unlanded`), and the survey's carriage reader folds the survey's rows.
The drift table holds 53 entries; four, the survey's own lifecycle rule and its carriage by the ancestry graph, are the
rest of the step. The measurements read a head on main by the commit itself while the survey reads the one rule of nothing
to land; their docs now say so, and the LANDED event will carry the time for both.

Step 4, last part, and step 4 is done: the fold offers its ancestry in a batched form, `subject.held` and the carriage rule
`subject.carries`, over one ancestry graph for every pair (one resolve and one `git log`, never a git process per pair),
and `lane_import.carried_by_ancestry` folds each carriage as CARRIED. The survey's carriage (`prune_worktrees.contained`),
the findings rule (`answered_by_carrier`) and the planner's carrier (`inflight.branch_carrier`, which takes the graph
now) ask it, and the survey's state rule (`prune_worktrees.lifecycle`) reads a row's subject folded from what it measured
(`lane_import.survey_subject`: on main, queued, bounced). The drift table holds 49 entries and none "moves at step 4".
The planner had read a commit as its own ancestor, so two finished branches at one commit each carried the other while the
survey said neither did; one rule now, replayed in `test_import.py` case_g (kb/Work PB7203's carriage addendum).

Step 5, the lease model: the worktree lease moves to `scripts/pipeline/worktree_lease.py`, and its model names the four
holders of a worktree's lock: a stage's lease, an agent's harness lock, the operator's hold (its reader moves there from
`prune_worktrees`) and a hand lock. The harness lock records only the agent's id and its session's pid, so the lease
reads it by when it was written: a pid whose process started later is a reused pid and the lock a dead agent's, taken
over. A taker knows its own harness lock by `CLAUDE_PID`, never by process ancestry. The land lock duplicated the
landing's lease and is deleted; the gate run's lock stays as a run's. Worktrees born leased and the prune's unlock go
through the lease, the self-tests' runner sets the scratch-only guard in every self-test, and a drift test refuses a
worktree lock written anywhere else (kb/Work PB7203's leases addendum).

Step 6, input keys and impact (first part): `scripts/pipeline/keys.py` is the key of a case, the store of every
observation at a key and the carry rule: every key holds the key code and the host's environment, which no caller can
leave out; a key narrows below its target's floor only by a declared family, and falls back to the floor while a key
defect suspends that family; a key carries only with a PASS and every red or UNJUDGED observation named by a kb/Work
defect; a seeded 2 % of the carried cases runs uncarried, and an uncarried red where the store carries the key is a key
defect. `scripts/pipeline/impact.py` computes which keys a diff moves from the targets' declared inputs, the generated
outputs and the program differential's classes. Replayed on the recorded gates (kb/Work PB7203's keys-measured addendum),
the rule selects all five reds that ended impact selection in October (I14, I17, I25, I29, I31: each touched an input
every case of its target reads); it carries everything in two train re-gates whose tree was the member's validated head
(35 gate-minutes) and two branches' untouched targets from main (32 host-minutes), and replaces the 23.6 gate-hours of
bisection subsets by about 4.2 hours of probes. It leaves the audits, which have no key yet (9,020 of 9,288
audit-seconds in the sample), and the coarse floors of Unit and RepoDrift, which read the suite tree whole.

Step 6, attribution by probe only: the train lane no longer gates subsets of a red train through the whole population.
The bisection is gone (`train.bisect_next`, the `bisect` verb, `record --bisect-gates`, the base's whole-population
control `<id>-c` and its cache, the subset phases and events, `build_control`). `train.locate` probes the failing
checks at the base, then with each member; a check no probe reproduces is UNJUDGED and observed once more at the train's
own head (the operator's decision, DESIGN-pipeline.md 5.2). Passing there it is a flake: the lane files a kb/Work
defect per case on its own branch `flake-<train>` (`train_lane.file_flake`), never a retry, and the members ride the
next train. Red there again it belongs to the combination: the train is split, and each member lands alone through its
own validated head (`train_lane.split_next`). A red naming no check names the member of a train of one and splits a
longer one. Replayed: the recorded bisection of 20261204T045640Z (two subset gates, 79 minutes, a member named with no
control) is five probes and no gate; a red already on the base is MAIN RED from one probe, naming nobody; a flake is
filed and its members land on the next train; a combination's red splits its train with nobody turned back.

Step 7, accounts, quota, models and the job step: `owner.py` moved to `scripts/pipeline/` and became the one home of an
account's environment (`account_env`, `step_env`, `lane_account`, moved from the landing driver) and the one writer of
every alert (`alert_lane`; `land_lane.notify_account` and nine direct `mailbox.send` calls deleted, the supervisor's
through `owner.py --alert`). The 1985 rule is code now: a `suite85-*` branch or a note declaring `editions: [1985]` is
account 2's, a report naming account 1 for it is OWNER UNKNOWN, and neither claim moves it (`owner.claim` for notes,
the new `pipeline claim` for a journaled subject, which records CLAIMED and releases the OWNER UNKNOWN hold). The fold
keeps one hold per cause (hand, OWNER UNKNOWN, QUOTA). `quota.py` took the driver's quota reading and the review lane's
second one; each driver cycle holds an above-the-line account's live subjects QUOTA and journals the account's
transition. `models.py` records the owner's approval of one frontier-model dispatch and the job step consumes it. The
job step's rules are `job_step.py`: the agent's one command (moved from the review lane), the admission in
`jobs.launch` (OWNER UNKNOWN, another account's job, an unapproved frontier tier), the account's environment checked by
the runner, the governor's agent slot held for the agent's life (`capacity.hold("agent")`, defined and never called
until now), the context cap beside the deadline, and a resume that is a fresh agent at the last commit, never
`--resume`. The design was corrected in two places: the quota is read once per account per cycle (budget.py reads the
whole telemetry sink), not before each start, and section 6 had no duty for the model approval (L37, L38 added). The
inventory of what each mechanism replaced is PB7203's accounts addendum.

The duty registry gains S22, keeping the test shard weights current: the nightly of 2026-12-15 went red on a weights file 30 classes stale (1.73x spread), a duty nobody owned. The lane-health self-test compares the not-terminal subject list whole, since a substring check against the line also matched the random scratch directory name (x1llo19q).

The owner chose the server check: a required status `pipeline/admitted` that only the pipeline's own GitHub App can post, added to the ruleset at cutover step 7.
