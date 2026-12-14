## Entry 4757 — 2026-12-13 19:31 PST — The landing pipeline: the pins half, the review lane's jobs, the quota grant and the hand integration land as one branch

The rest of the landing pipeline's build that was written by 2026-12-13
(docs/rearchitecture/DESIGN-landing-pipeline.md) lands here as one branch, `acct1-pipeline-all`, with one local gate
and one merge-queue run. It follows the first integration (`acct1-pipeline-1`, DEVLOG 4750). The sections below are
the branches' own entries, oldest first.

**What it carries.** The pin settlers and the citation baseline as one file per source (`pb7083-settlers-left`,
PB7083); the drift stage before the population and the READY stamp, which the train lane writes for every unstamped
READY report (`w20262477c`, the lane's stamp, PB7078); the union rules the two halves needed once both were on one
branch, and the preflight's reading of a lost observation (`pb7079-union-rules`, PB7133); the worktree lease and its
takers: the gate, the landing, the probe, the train lane, the lane's stamp and the job runner (`pb7079-lease-takes`,
`pb7079-job-lease`, PB7079); the review lane's reviewer and its four finishers as jobs (`pb7080-review-jobs`, PB7080);
an operator's hold that stops a job's start and its resume (PB7138); the owner's quota grant as an expiring record
with one reader, which replaces every `--borrow-days` flag (`pb7135-quota-grant`, PB7135); the hand integration's
carry by name, `integration-<slug>` (`pb7139-integration-carrier`, PB7139); the supervisor self-test that left its
test drivers running (`pb7136-startup-test-driver`, PB7136); the two git hooks Linux git skipped for their file mode, and an audit over the index mode
(`pb7091-hook-mode`, PB7091); and a red member the landing survey holds, marked from the train's own record
(`pb7140-red-member-marked`, PB7140).

**What one review found, and what was done.** Two read-only reviewers read the branch before its gate and reported
eleven defects, three of them critical. All but one are fixed on this branch.

- A READY stamp that came back red turned its branch back whatever the red was. A red audit that reads a shared file
  (the work register's audit reads every note) is red in every worktree, so one such red would have turned back every
  READY branch at once and started a paid finisher for each. The stamp now turns a branch back only for a red that a
  finding line pins on a path the branch changes (`ready.attribute`, `train.audit_offenders`); any other red stamps
  nothing, marks nothing and parks the stamp with a notice.
- A job read dead once its heartbeat was thirty minutes old, though its runner and its agent still stood, was
  resumed: a second paid agent in the same worktree. This rule had reached `main` with the first integration for the
  roles it landed. A job the lane starts is now alive while its runner stands (`jobs.runner_stands`); the runner
  records its agent's process and ends that tree however its own loop ends; the recovery ends an agent that outlived
  its runner before it resumes or parks anything (`jobs.end_agent`).
- Every start and resume of a job is claimed under the record's lock (`jobs.claim`), so a finished job is not resumed
  and one job is not started twice. The review lane's free slots count starts, not candidates. A job registered and
  never started that the lane moved past is ended OVERTAKEN, never started.
- The dispatch guard and `worktree_lease.live_lock` read a lock's live holder through its stale layers. A train's
  build gives its lease back however it ends. A baseline entry of the citation audit keeps its own file's name. The
  lane offers a train or a stamp only to a branch whose row in the landing survey reads READY, so an abandoned branch
  is offered neither. The stamp reads a clean tree as git does, less the paths that are never work.

The one finding left: `review_lane.start_decided` starts a `decide` finisher for a branch with no worktree under no
lease and no hold check. It is fixed with the finisher job for a red `main`, whose worktree is born leased by the same
mechanism, on the next integration branch.

**How it was made.** The branches were merged in turn into one branch, true merges only. The last four merges and the
review fixes were made by hand in the integration worktree: three fix branches merged, two conflicts resolved, the
job fix applied from its builder's working tree, the fourteen self-test files those changes touch run once (twelve
green), the two red files repaired and each run again alone. Before that the fixes had each been given to a builder
agent whose test runs waited in a one-at-a-time queue, and nothing had reached `main` for three and a half hours; the
owner asked why the work was not done as a developer would do it, and it was then finished that way in under an hour.
Both red files were tests of one merged branch that met a rule of another: the red-member replay planted a survey
without the READY rows the real survey holds, and the stamp test's fixture named `README.md`, which the self-tests'
read tracer resolves against the repository's own directory whatever `-C` the fixture's git was given.

**What the gates showed.** The branch's first gate ended red in five minutes on one comment in the past tense: the
comment-history audit had been run by hand on a staged tree, and it reads the committed head. Its second ran the
preflight and every self-test and ended red on five tests. None was among the changed test files that had been run by
hand: each is a sweep of the whole tree that one branch's code met for the first time on this branch. The edges
ratchet's replace bounded its wait with a stopwatch reading, which no test code may compare
(`NoWallClockAssertionDriftTests`); it is bounded by a count of tries. The pin declaration listed a pin directory
recursively from the file system, a root the walk guard cannot follow (`TrackedTreeScopeDriftTests`); it reads the
committed tree through a declared scope, as the pin-growth audit does. The stamp test started a git of its own to read a
worktree's head (the sweep of `scratch_repo.py`); it reads it through the fixture. The review-lane jobs test spelled the
landing verdict's prefix in two literals (the sweep of `landing_rules.py`); it writes the line with
`verdict_line.render`, and the pinned paths carry the line's terminator. The implementer's dispatch spec had grown past
the bound its self-test holds by repeating the stamp's standing rule from the agent definition; it names the step and
leaves the rule there. Each was fixed in the integration worktree and run again alone before the gate was started again:
the one test project rebuilt in 49 seconds, its 27 tests of the five classes concerned green in 9, and the five
self-tests green.

Its third gate passed the preflight and ended red sixteen minutes in on one self-test, which had passed in both gates
before it: the landing driver's test waited for the record its stub driver writes and then read it with a plain read,
and the read was refused (`PermissionError`). The stub renames a temp file onto the name, and on Windows the rename's
handle holds the file for an instant after the name appears; Python opens a file without `FILE_SHARE_DELETE`, so an
open in that instant is a sharing violation. The gate ran beside two other self-test runs of the same session, and
under that load the reader ran in the gap. The test and its reader are on `main` (kb/Work PB7149). The repository's
shared-file rule already retried such a refusal for the coordination files; the self-tests' readers of a child's file
did not go through it, six of them in two files. `sharedfile.await_text` is now the one wait for a file another process
writes, the six readers use it, the two writers that wrote in place replace the file whole, and
`sharedfile.py --self-test` replays the refusal with a handle opened as a rename opens it (its control: a plain read
is refused) and fails on a plain read of a path the same function waited for (six findings on the tree before, none
after). DESIGN-test-build-ci.md states the rule beside the self-tests' others. `main` had met the other half of the
same race in another branch's gate, an empty read of a pid file its writer wrote in place, and had fixed that one
writer by hand (191931044f); the merge of `main` keeps the write through `sharedfile.replace_text`. That merge also met
the citation baseline, which `main` still edits as one file and this branch holds one file per source: the single file
was removed and the settler dropped the entries that no longer fail, 1,690 allowed on both sides.

Its fourth gate ran every test host green (Conformance 31,108, Unit 46,173, RepoDrift 351, Characterization 39) and
155 of 156 self-tests, and ended red on the lease's own test. A gate holds its worktree's lease and presents it to its
children in an environment variable; a hold's release puts that variable back as it found it; the case asserted the
variable absent after a release, which holds only for a process that presented no lease when it started. The gates
before had reused a hand run's PASS of that file, so this was its first run as a gate's child. The test now drops the
variable at the start of each world, as its sibling `test_job_lease.py` does, and holds both ends of the rule: no lease
presented leaves none, and the child of a run that presents one gives that one back (kb/Work PB7079's addendum).
Reproduced before the fix by running the file with the variable set; green both ways after.

**What it does not carry.** A finisher job for a red `main` (PB7134); the hand verbs as takers of the tick lock
(PB7121); one opener for every shared appender (PB7126); the semgrep baseline as identities (PB7124); the three
single-file records of the 1985 slices as one file per test (PB7125); the help texts (PB7129); a torn ReadyToRun
image left by an interrupted gate (PB7145); the stamp's base control; and the retention of a closed job's record
(PB7137). Each is built or in work on its own branch and lands on the next integration branch.

### The worktree lease, the pin settlers and the drift stage (PB7079, PB7083, PB7078)

Wave 20262477 group C, three landing-pipeline notes from DESIGN-landing-pipeline.md, each partial with an addendum.

**PB7079, the worktree lease (section 9.1).** `scripts/worktree_lease.py` keeps one lease per worktree in git's own
worktree lock file, its reason `lease ` and percent-encoded fields (JSON was tried first: git's porcelain C-quotes a
reason holding `"`). A take is an atomic exclusive create; a nested take (gate, land inside an implementer's lease)
keeps the outer reason under `under`; a stale lease (its pid dead, its heartbeat files quiet past their window, or taken
before the last boot) is renamed aside and taken over. The gate (`Gate.run`) and the landing (`enqueue.land`) hold one,
`review_lane` jobs take one, a write-capable Agent call naming a leased worktree without the lease is refused by
`dispatch_guard`, and the new `.githooks/pre-commit` and `pre-merge-commit` refuse a commit under a gate or land lease
not presented. `prune_worktrees` reads the lease through the module (its lock constants moved there). Left: the train
lane's own take, group A's rewrite.

**PB7083, settlers (sections 5.3, 5.4).** `scripts/settle.py` runs after every clean merge in `train.build` and
`enqueue.land`: a table of settlers, each a command, the files it may write and why it only shrinks; writes outside its
files or a failed settler are put back, and the rest is one `settle:` commit `prune_worktrees.mechanical` excuses from
review. The branch review (R1-1) found the first excuse read paths alone, so a baseline grown by hand under any subject
passed as settled; `settle.settled_commit` now also requires the `settle:` subject and proves from the commit's blobs that
no file gained an entry (each settler names its entry identity), and a grown `settle:` commit waits for review. The citation baseline is now one file per source (669 files, the same 1705 entries, the migration checked as a
multiset; `--write-baseline` then refreshed 25 sources' lines), so two branches touching different sources never
conflict on it. `RegistryShapeDriftTests.EveryPinAndBaseline_HoldsEntriesOnly` forbids a top-level count, total or ceiling
in any pin (a planted `walkUsesCount` turned it red), and NameTableOwnershipDriftTests lost its two ceilings. The first
migration let the baseline grow to 2456 because the old file was still scanned and the growth guard tested `is_file` on
what is now a directory: both fixed. Left: the edges ratchet's settler (it needs the built tree) and the base-scoped
growth audit.

**PB7078, the drift stage and the READY stamp (sections 5.1, 5.2).** `buildgraph.Graph.drift_stage` takes every listed
`*DriftTests` and `*RatchetTests` class, plus `preflight.drift_stage` additions, by rule. The gate's preflight hosts run
it before the population (`Legs.preflight` joins the listings first), and `preflight.py` runs it in place of the governed
query it removes. `scripts/orchestrator/ready.py stamp` runs the audits and the preflight at a clean report HEAD and
writes the report's `ready-check` line; `Report.stamped` reads it. Left: `Report.ready` requiring the stamp, with the
lane's detached stamp, so no READY branch is stranded. The first preflight with the stage ran 657 classes
GREEN but its Conformance host took 952 s: BothRunnersVerdictDriftTests (the suite's in-process judgement, 1,107 s of
the layer's measured 2,786 s, no pinned file) is now excluded with that reason, beside the build-spawning class.
The gate's audits caught defect-note ids in new comments, tooling-lane reads in the entries-only test, `__main__`
blocks without `ensure_utf8()` and one kb/Work id over the orchestrator's ratchet; each fixed at its line.

**Tests.** Self-tests GREEN: worktree_lease, lease_commit_guard (a real git hook run), dispatch_guard 21/21, gate (all 14
files), enqueue, review_lane, prune_worktrees, settle, train, audit_code_citations, buildgraph, preflight, ready.
`RegistryShapeDriftTests` 3/3, `NameTableOwnershipDriftTests` 9/9. `audit_code_citations.py --check`: 0 findings over the
per-source baseline.

### Hooks tracked 100644 are skipped by Linux git: the two hooks fixed and an audit over the index mode

Pull request #2746 (train 20261213T002418Z: PB7079, PB7083, PB7078) bounced from the merge queue twice. Both merge-group runs
(49055416390, 49056857341) failed one self-test, `scripts/selftests/hooks/lease_commit_guard/test_guard.py`: "git's pre-commit
hook refuses the mid-gate commit: hint: The '.githooks/pre-commit' hook was ignored because it's not set as executable."
`git ls-tree HEAD .githooks/` showed `.githooks/pre-commit` and `.githooks/pre-merge-commit` at 100644 and `.githooks/pre-push`
at 100755. Windows ignores the mode, so the local gate was green; Linux git refuses to run a hook that is not executable.

The fix is `git update-index --chmod=+x` on both hooks. The root is a new audit, `scripts/hook_modes.py --check`
(`HOOK MODES`, in the gate's `tree` group, CI's `audits` job and `battery.sh`), which reads the index with `git ls-files -s --
.githooks` (Windows reports it correctly) and is RED for any tracked hook whose mode is not 100755 and for an enumeration that
finds no hook. Its self-test `scripts/selftests/hook_modes/test_rules.py` plants a 100644 hook in a scratch index and expects the
refusal, a 100755 set GREEN, and no hook or no git RED. No broader "run by shebang" set exists in the repository, so none was
invented. Kb/Work PB7091.

Verdicts: hook_modes self-test GREEN and lease_commit_guard self-test GREEN (self_tests.py --only); `hook_modes.py --check`
GREEN on the fixed index.

### The train lane stamps every READY report that has no stamp; a train carries only a stamped one

kb/Work PB7078, built from docs/rearchitecture/DESIGN-landing-pipeline.md section 5.2 and the drift stage's wall time of
section 5.1.

**Before.** `ready.py stamp` existed, but nothing required it. `Report.ready` read the status word, so a member whose
own tree failed the gate's audits rode a train. The train's gate went red, and the lane bisected to find the member.
Two members whose trees `generate.py` refused cost trains 20261213T013219Z and 20261213T035157Z five bisection gates.
On 2026-12-13 the live reports held 307 READY reports, and not one was stamped.

**The predicate.** `Report.ready` is READY with a stamp at the HEAD, and `Report.unstamped` is READY with none.
`train._readiness` is the only reader of the two. A train never carries an unstamped report: `ready_branches` refuses
it (`train.UNSTAMPED`), and `unstamped_branches` lists it for the lane.

**The lane's stamp.** Each tick runs `read_stamps` and `ensure_stamps` before the train steps. Each branch has one journal
(`<lane>/stamps/<branch>.jsonl`) and one round per HEAD:
- The lane starts `ready.py stamp` detached (`ready.launch`, an ensure on its answer file) and journals `stamping`.
- It reads the stamp back on a later tick:
  - GREEN gives `stamped-by-lane`, and the branch is planned in the same tick.
  - RED gives `stamp-red`, and the report turns SPLIT under `## Ready stamp RED at <head12>` with the reds and the red
    audits' findings.
  - A death or an answer that stamped nothing starts the stamp again once. The second failure parks the round and tells
    the account.

`read_stamps` starts nothing, so an observing tick can read stamps back.

**Where it runs.** `ready.py stamp <report> --answer --fallback` takes the branch's worktree under a `train` lease and
waits for an implementer's live lease. It proves the HEAD before it takes a `landing` gate slot. When the branch's
worktree is held by an agent, gone, dirty, at another head or moved, the stamp runs in the account's stamp worktree
(`lane-stamp-<account>`). It does not use the probe's worktree, because the probe takes no lease. The gate slots bound
how many stamps run at once.

**Seen.**
- In the survey, a branch being stamped is READY. It reads DECISION only once its stamp is PARKED.
- The lane's probe and stamp worktrees (`train_lane.lane_worktree`) read IN FLIGHT, so no `decide` unit is spent on an
  idle one.
- `lane_health` prints `N stamping` and never counts a stamp as a stall. It prints ⛔ for a stamp parked in the window
  and for a stopped driver while a stamp runs.

**The drift stage's wall time (section 5.1).** Before, no record said how long the drift stage ran: it shares the
preflight's hosts, and the record's `preflight_s` covers both. The gate writes `drift_stage_s` beside its other stage times
(`Legs.preflight`), and only when the stage ran: the finish of the last of the stage's hosts. The train lane's
`gate-read` carries it (`gate_checks`). `lane_health` prints the median over each account's 7 days (`drift_stage`), with
⛔ past `drift_stage_min` (6 minutes) naming the gates past it, slowest first. A window with no gate that recorded the
stage prints UNMEASURED and the reason.

**The replay.** `lane_replay` stamps planted unstamped reports, and its crash sweep covers both stamp rows. Six
incidents hold:
- **The refusals of 20261213T013219Z, from their recorded audit blocks.** Both stamps are RED and both reports SPLIT.
  The train carries the other two members, with 0 attribution gates where the recorded trains spent five.
- **The seven READY-at-tip branches.** Each is stamped, then carried.
- **A dying stamp.** A stamp that dies once is started again; one that dies twice is parked.
- **A moving tree.** A tree that moves during the stamp is stamped on the second try.
- **Two kills.** One comes after a stamp's start, and one before its read-back. Each ends with one stamp and the same
  end as with no kill.

A mutated copy of each incident fails it.

**Evidence.** These self-tests are GREEN: `test_ready`, `test_train`, `test_owner`, `test_train_lane`,
`test_lane_health`, `test_lane_replay` and `test_preflight`. So are the survey's readers: `test_stranded_branches`,
`test_tick`, `test_triage`, `test_planner` and `test_settle`. The drift stage's three cases (`test_preflight`
`case_01c`, `test_train_lane` `case_055`, `test_lane_health` `case_028`) each fail on the code before them.

### PB7083 W8: the edges settler runs in the gate, PIN GROWTH reads every pin's growth, and each points record carries its own inputs

The rest of W8 (DESIGN-landing-pipeline.md sections 5.3 and 5.4) and the registries behind the landing conflicts of
the 72 hours measured.

**The built settler.** `scripts/settle.py`'s table gains the edges ratchet's row: `ArchitectureEdgesDriftTests`'
`RatchetCommand` word for word, over the RepoDrift build, its entries every row, plan, remover, pair and counted use.
The settlers that read the tree alone stay where they ran (`train.build`, `enqueue.land`); a built one runs in the gate
(`Gate._settle`), right after the build and before the tracked-file list and the exclusive stage, when its target is
not up to date. The gate settles before it fixes the head
it measures: when the settler changed something it waits for the audits begun at the first head (a RED one puts the
writes back and ends the gate RED at the tree as merged), commits `settle: architecture-edges`, fixes the head, the
trees and every key again at the settle commit, tests a target whose key moved, runs the audits again, and records
`head` (the settle commit) and `settled_from`. `train_lane.launch_record` and `Report.gate_state` find a launch's
record by one rule (`reports.answers_for`): a record of the head, one whose `settled_from` is the head, or one of a
commit the head reaches through settle commits alone (`settle.settled_over`), which is what the next try records when
a try settled and ended with no verdict. The ratchet writes its file only when the text changes, whole, and waits for
a reader that holds the file open (a refused replace on Windows): the replace is tried again up to a count of tries,
about 60 seconds of pauses, then throws.
`settle.run` starts every settler from `test_population.scrubbed_env`, so no caller's VSTest or gate-channel variable
narrows it, and a settler whose command is a filtered `dotnet test` first asks the population guard
(`filter_population.check`) whether its filter names a test: vstest answers a dead filter with a passing run of no
test, which would read as nothing to settle. The gate's own audits found both holes (`test_population.py`, RED at
9caebdadbd). The real settler over this tree, guard included: "settle: nothing to settle (architecture-edges)", 6.2 s.

**The review excuse of a settle commit.** The branch review (R1-1) found that `prune_worktrees.mechanical` excused a
settle commit by its paths alone, so a baseline grown by hand under any subject passed as settled.
`settle.settled_commit` also requires the `settle:` subject and proves from the commit's own blobs that no file gained
an entry (each settler names its entry identity); a grown `settle:` commit waits for review.

**What a settle touches.** A settle commit holds the settlers' own writes and nothing else. A path outside the running
settler's files that changes while it runs ends the settle and is left as it is (a person's edit and a stray write
look alike), and only the settlers' writes are put back; a put-back git refuses raises, where it once let a grown entry
ride a later `settle:` commit. The harness's tracked settings file (`coord.NEVER_WORK`) is no uncommitted path, so it
no longer skips every agent's settle, and the gate's record and verdict line say why a due settler did not settle.
The table refuses a settler that may write a classification (`pin_growth.CLASSIFICATIONS`).

**PIN GROWTH.** "The file only shrinks" is a gate audit (`scripts/pin_growth.py`, base-scoped) over the one
declaration `tests/WiseOwl.Cobol.Tests.RepoDrift/pins.json`, which `RegistryShapeDriftTests` also reads: each declared
file the change touches is read at the merge base and at the head, and each entry the change adds must carry its
decision. At this branch: 1705 entries added in 669 pin files, each with its decision. A change that touches no pin
reads none: `git_batch.path_ids` names no file for no path (`git ls-tree` with no path lists the root tree).

**The points record.** `conformance-suite/wiseowl/points-inputs.json`, named in 4 of the 22 landing conflicts, held
every test's text digest beside the catalog's and the reading's. In all four the two sides touched disjoint tests under
one catalog. Each `wiseowl/points/<test>.json` now carries its own inputs, `{"85": {"points", "text", "catalog",
"reading"}}`, so two slices recording different tests write different files, and a test recorded under an older
catalog is refused by name however it merged. The 2839 records moved mechanically; `--record` on the build then wrote
the same 2839 files byte for byte; `--check` and `--verify` read CURRENT.

**The crosswalk's step log.** DESIGN-conformance-suite.md, named in 3 of the 22, held a Stage 4 log whose steps two
branches numbered alike and closed on counts from one base. Each step is named by what it adjudicated; the counts are
`crosswalk.py`'s and `suite_status.py --edition 85`'s, and the status line's snapshot is the command that prints it.

The inventory row `GR-13.18.24.4-2.json` (2 of the 22) is a planning matter: the facility field's seed met a branch
rewriting the row's notes. Siblings filed: kb/Work PB7124 (the semgrep baseline's count per rule) and PB7125 (three
single-file records every 1985 slice writes), and the open notes that named `points-inputs.json` each carry a dated
file saying where the inputs live. Kb/Work PB7083.

Verdicts: 33 self-tests in one run GREEN (settle, the gate's 14, train_lane, plan_wave, train, lane_replay,
pin_growth, git_batch, the inventory schema, store, view and code reads, test_population, prune_worktrees, enqueue,
inert-lane classification and static reads, coverage, suite_slices, suite_status); RepoDrift `ArchitectureEdgesDriftTests`
10 of 10; the real edges settler over this tree "settle: nothing to settle (architecture-edges)", 7.9 s; `work.py
check` all well-formed. Each review finding's case fails under the code before its fix.

### The train lane takes the worktree lease (PB7079)

The worktree lease had five holders: a gate, a landing, the review lane's finishers, an implementer and a hand. The train
lane, which builds, gates and probes in its own worktrees, held none, so a finisher or a hand dispatch could start in a
train's worktree while its gate ran there. This change makes the lease an effect of the train lane's state machine
(DESIGN-landing-pipeline.md sections 7.2, 7.3 and 9.1).

**The holder outlives its processes.** Every other holder is a process, or a runner beating a heartbeat. The train lane's
state is its journal, so its lease is kind `train` with no heartbeat, held by the subject the lane acts for (the train,
a bisection subset, the base's control), and the account's probe worktree, which every train probes in, is held by the
lane itself (`train-lane <account>`). The build creates the worktree born leased (`worktree_lease.mint`, then `git
worktree add --lock --reason`), so it is never unlocked for a moment; the gate and the probe take theirs first; every take
is journaled `leased`; the gate presents the lease and nests its own over it, and the probe gets it as `--lease`.

**Resuming found two holes in the lease itself.** A lane killed after it launched its gate, before it journaled the
launch, would take again and find its gate's lease on top: `own` read only the top lease, so the lane's own gate was
"another holder". `own` now walks down `under` to the holder's own live lease. And a host restart leaves a stack (a
gate's lease over the train's), all of another boot: the take wrote the old stale layer back instead of taking the stack
over. A stale layer over a live lock is now set aside and the live lock read beneath; a stack with nothing live under it
is taken over whole, one `lease-stolen` naming each layer.

**Refused, never stolen.** Another holder's live lease stops the tick (`LeaseWait`) with no fault: the train waits in
its phase, the refusal journaled `lease-refused` once, however many ticks it waits. The release hands the worktree to
the review and landing lanes (`unleased`); every lease an ended train still holds is given back by the planner the step
after, before it reads MAIN RED, so MAIN RED's own probe finds the probe worktree free. The replay sweep found the first
shape wrong: a crash in the give-back at the end of a train left the lease held for good, so the give-back became an
ensure the planner repeats, and the world now ticks on while the lane holds any lease.

**The finisher.** The review lane's finisher on a train's branch works in the train's worktree. The lane holds it from
the build to the release, so a finisher's take before the release is refused; after it, the finisher's `job` lease
holds the worktree and the lane never acts there again. The 12-12 records hold no train-lane gate overlapping a
finisher in time (the TreeMoved red was a commit under a gate running in a finisher's worktree), so the incident
`gate-beside-a-finisher-20261212T220115Z.json` plants a host restart and a finisher onto that train's real timeline: the
regate is refused, journaled once, and run under a new lease once the finisher's ends. `two-takers-of-one-worktree.json`
is the incident section 11 named from the start.

**Seen.** `lane_health` prints each stolen lease of the last 24 hours with its holder and its taker. Its first live
reading shows the steal of 2026-12-13 06:35Z: a gate took over the lease of the gate before it, in the worktree of train
20261213T002418Z, after the earlier gate's process died holding it. The hand takes the lease command journals carried
their time in `at` alone, and `hand_count` read only `t`, so none had ever been counted.

**With the observing tick.** A tick in which the driver does not act (PB7081) takes no lease, hands none over and gives
none back. A lease the train holds when the driver turns to OBSERVE stays the train's, its gate running on under it, and
the first acting tick resumes it. For a train that will be gated again, that tick's words name the take before the
second gate and the wait a refused take makes. In the replay world the host and the second starters move at every
tick, acting or observing.

**With the lane's READY stamp.** The stamp (PB7078) is a second `train` holder of the same lease. It holds the
worktree it stamps in under the branch's name, its process the heartbeat; the lane holds the worktrees it builds and its
probe worktree. Neither asks for a worktree of the other's. The observing tick reads each stamp in flight back and
starts none. The union had left the stamp's fallback worktree uncreated: the lease made the probe's checkout create
nothing, and the stamp created through it. It creates through `probe.create`.

Left: the job runner's take (`jobs.py`, PB7080), built with the job record on another branch.

### The preflight reads its failed cases by the population's table: a starved or unobserved preflight is NOT RUN, not RED

Gate run 000002-20261213T180817Z of `w20262477c-pins` at 520392e883 ended `RED — PREFLIGHT RED: RepoDrift … a derived or
pinned file is stale; the whole population did NOT run` after a 1,670.6 s preflight. Its four failed cases were harness
non-observations of the drift stage (`ArchReviewFleetDriftTests`, `TrackedTreeScopeDriftTests`): each child killed at its
120 s limit in both attempts, the host 100 % busy across each. No test judged the tree; the population's verdict reads the
same four as UNJUDGED (host), `NOT RUN [host-exhausted]`. `gate_legs.read_preflight` was a classifier of its own that
called every failed case red (kb/Work PB7133).

The table of DESIGN-landing-pipeline.md section 3.1 now has one implementation, `gate_verdict.classed`, over the run's one
judgement of its red hosts (`gate_legs.host_judgement`, moved out of `gate.py`); the population's verdict and the
preflight's reader both go through it, and `UNOBSERVED_MARK` lives beside it. A preflight with no FAILED case and an
unjudged one ends the gate at the preflight through `Gate._lost`, `NOT RUN [host-exhausted]` or `NOT RUN [unobserved]`
(exit 2), its cases recorded so the next gate of the tree runs only what this one did not pass, and `RED — UNJUDGED
TWICE` when one is unobserved again. `Gate._lost` reads the red hosts through `Gate._judged_reds`, the verdict's own
reader, so a red beside the loss (an exclusive stage's test red, an audit's or the corpus's reason) is RED rather than
dropped. `scripts/preflight.py` prints the gate's verdicts and words, exit 2: run it again.

The recorded four carry the `starved-child` signature, so the table answers them with its UNJUDGED (host) row; the
replay (`scripts/testdata/gate/000002-20261213T180817Z/`, cut from the recorded trx and log) ends `NOT RUN
[host-exhausted]`, and the same texts at 58 % busy show the UNOBSERVED row. On the code at 520392e883 every new gate case
fails (case_11 raises, having no judgement to call; case_12 fails 2 of 3 expectations, case_13 5 of 5, case_14 4 of 4)
and `preflight.py`'s new case fails 3 of 3; the train lane needed no change (it reads any NOT RUN as no verdict and gates
the same worktree again), which its new case confirms.

### The review lane's reviewer and finishers are jobs: one record, one runner, one recovery, one reader (PB7080)

The landing pipeline's W9 (DESIGN-landing-pipeline.md sections 8.1 to 8.3) left one registry outside the jobs: the
review lane kept its agents as run records (`review-lane/runs/<id>.json`) with a runner of their own, ceilings of
their own, a reaper that read a dead runner DIED, and a restart from nothing. When the host restarted on 2026-12-12,
conflict finishers 000781 and 000782 had each committed a merge of main; the lane read both DIED, pushed the head as
it stood and started nothing at it again. Every reader (the driver's paths, the stall detector, `agent_work`, `status`,
the close) read two registries.

**One record.** `review_lane.launch` registers a job (roles `reviewer`, `conflict`, `refusal`, `bounce`, `findings`;
`jobs.ROLES` gains `refusal`) and starts it through the job runner, `jobs.py run`. A fact a rule reads after the start
is a job field: the review's `round` and `findings` file, and for a job whose exit is its result (`ends_at_exit`) its
end (`rc`, `end_head`, `verdict`, `end`: STALLED, STOPPED or DIED) and the lane's marks (`published`, `judged`). Such
a job ends ENDED, never DONE. `jobs.update` is the one writer after the registration.

**One runner and one ceiling.** `jobs.run_job` runs every job's agent with the loop-session mark (`jobs.LANE_UNIT`, now
for every job's agent: the close's finishers ran unmarked), ends it past its deadline (an `ends_at_exit` job ENDED
STALLED, any other left for its recovery) and, for an `ends_at_exit` job, on a loop stop (STOPPED). A lane job's
deadline is its state's row of `landing_states.STATES` (`review_lane.deadline_min`); REVIEWER_CEILING_MIN,
FINISHER_CEILING_MIN, `run_agent`, `reap`, `runs` and the `run` verb are gone.

**One recovery.** A dead lane job is `jobs.recover`'s: its own session resumed under the lane's preamble, at most twice,
then PARKED; a job PARKED at its head is the hold of its kind, and no third agent starts. What is not recovery stays the
lane's, read from the jobs alone: a review ENDED with no verdict is started again and two at one head are a hold, a
finisher that ended with the head unchanged, the round cap, STOPPED, the stamp grace.

**One reader, and the adoption.** The driver's paths, the stall detector, `agent_work`, `status` and the close
(`RealClose.live`, any job of the subject with no result) read the jobs. `review_lane.adopt_runs`, in each review tick
and in the jobs step, turns each run record of the live directory into its job once: a live run stays alive under its
own runner (beaten while `coord.runs_python` reads that runner), the end that runner writes into its record later is
folded onto the job, a runner gone with no end is resumed, and the directory goes once empty.

**Replays** (`scripts/selftests/orchestrator/jobs/test_review_lane_jobs.py`, from the recorded runs in
`fixtures.REVIEW_LANE`): the conflict finisher dead after its merge is resumed at that commit within one tick; a dead
reviewer is resumed, never restarted, and held after its last resume with no third agent; two reviews ended with no
verdict at one head are held from the jobs alone; the live directory's records are adopted (no record left, no second
agent for a live run, an end written after the adoption recorded, a runner gone resumed); and the driver's paths,
`agent_work`, the stall line and `status` give over the adopted directory the answers the run-record readers gave
(pinned from that code).

### The union rules: the READY stamp judges only what ran, turns back only the branch's own red, and starts only on a READY row

The landing pipeline's two halves, the pins half (the train lane's READY stamp, kb/Work PB7078) and the jobs half (the
review lane's finisher jobs, the turn-backs, the rule of evidence), and the preflight's NOT RUN (PB7133) each held
alone; the integration that joins them had four defects none of them had. Branch `pb7079-union-rules` merges
`pb7133-preflight-unobserved` and `acct1-pipeline-all` (at e05db5fe32: the first integration, pull request 2770 and the
train of the jobs lane's findings) and fixes the four, each with cases that fail on the branch's head with the rule's
code change undone (kb/Work/PB7078/2026-12-13-union-rules.md has each failure). A review of the integration's next head
(`fde9719655`, to which the branch fast-forwards) found three more in the stamp, fixed here with cases that fail on that
head (kb/Work/PB7078/2026-12-13-stamp-followup.md).

Rule 13. The stamp read every check that did not print GREEN as RED, so a preflight that ended `NOT RUN
[host-exhausted]` (a host too busy to judge the head) turned a READY report SPLIT and started a finisher on it.
`ready.verdict` reads GREEN, RED or UNJUDGED through `gate_verdict.read_verdict`; UNJUDGED alone is a `Refused` the lane
starts again and then parks, and a red beside it names the unjudged check after the reds. Without it, the recorded NOT
RUN preflight's round leaves the report SPLIT under `## Ready stamp RED at <tip12>`.

Rule 14. The stamp's mark used `## Ready stamp RED at <tip12>`, which the jobs half's `train.turn_split` refused
(ValueError, a stamp fault each tick until FAULT_MAX parked the round), and a report so marked read DECISION, owned by
nobody, while the planner planned a finisher over it. `reports.is_turn_back` is the one reading of a turn-back heading:
the four of `TURN_BACKS` and the stamp's, whose constant and writer (`STAMP_RED`, `stamp_red_heading`) live beside
them. The report reads TURNED BACK, the review lane starts one finisher job from the section the stamp wrote, and its
close leaves the report READY for the stamp. That close writes READY at the tip even when the finisher pushed nothing,
so `stamp_next` answers a marked RED round listed again at its own head with the round's next try, then a park: a
round is never left RED beside a READY report with no stamp. A report planted under the stamp's heading with the
recorded reds of a member whose tree `generate.py` refuses reads DECISION without the rule and TURNED BACK with it.

Rule 15. The real `unstamped` effect did not ask the rule of evidence, so the lane stamped a branch the survey reads
HELD (without the rule, the held branch's stamp starts at the first tick). Both lists the lane starts work from pass
the one test below, the branch kept off said once per tick. The skip-mark in `ensure_stamps` went with it: with held
branches off the list it closed a held branch's RED under "its report is not READY with no stamp at this head" and,
once the hold was released, left the report READY and unstamped.

Rule 16. The driver's stop on the health line counted a branch being stamped twice, its stamp and its survey row
("3 subject(s) ...: stamp b (try 1, 2 min), b READY, o1 WAITING FOR REVIEW"). Both are keyed by branch, and the stamp
stands for the row: "2 subject(s)", b named once.

The stamp's red is the branch's only on evidence. Any red check turned the report back, so one red every tree shares
(the WORK REGISTER audit reads the shared train journals; main red on an audit) turned back every READY branch at once,
a paid finisher each. `ready.attribute` reads a red as a train's audit pre-check reads its members'
(`train.audit_offenders` over the paths the head changes against its merge base with `origin/main`): a finding line
naming one of them is the branch's red (`Red`, answered RED, turned back as before); any other red, a red self-test or
a red preflight included, is `Unattributed` (answered UNATTRIBUTED, journaled `stamp-unattributed` with the merge
base), and the lane parks the round once and tells its account, naming the red and saying it is not shown to be the
branch's: nothing is marked and no stamp starts again at that head. Seven READY branches under one shared red read 7
marked and 7 turned back on `fde9719655`, and 0 and 0 here, with 7 parked rounds and 7 notices; an eighth whose own
path a finding names is turned back. The recorded refusal blocks of train 20261213T013219Z name no path, so that lane
replay now parks both refusing members and turns neither back.

One test offers a train or a stamp. `train_lane.unheld` dropped only HELD and carried rows, and `train._readiness` reads
no abandon record, so a READY branch the landing lane abandoned was stamped and, once GREEN, planned onto a train.
`train_lane.offered` offers both lists only a branch whose survey row reads READY (stamped or not: the lists themselves
split the two); every other reading (HELD, carried, DECISION for an abandon record or a parked stamp, LANDED, no row)
keeps it off, said with the row's own why. On `fde9719655` an abandoned branch READY at its tip is in both lists.

A worktree is clean of work when only the harness's files changed. The stamp read `git status` without
`coord.NEVER_WORK_PATHSPECS`, so the harness's own `.claude/settings.local.json` made every implementer's tree "not
clean": every hand stamp was refused, and every lane stamp fell back to the lane's stamp worktree. `ready.dirt` is the
one reading of both checks; such a tree is stamped in place.

Left: the base control (the same checks at the branch's merge base, deciding an unattributed red instead of parking
it) comes next. The POINTS RECORD audit prints no path for a `generate.py` refusal and the WORK REGISTER audit names
notes relative to `kb/Work`, so a red either brought stays unattributed until they print the path. An abandoned branch
a job still holds keeps its own state in the survey until the job closes. `train_lane.ensure_marked` asks the offered
list whether a named red member is still READY, so one the survey does not read READY is journaled `marked` with a
false reason and not turned back; DESIGN-orchestrator-loop.md 17.7 still gives a member dropped under
`## Train audits RED` to the planner. These are the jobs half's own or need an effect of their own, outside these rules.

### The owner's quota grant is a record with an expiry, and the one statement of borrowed days

kb/Work PB7135, built from docs/rearchitecture/DESIGN-landing-pipeline.md section 9.5, which is new.

**Before.** Borrowed days were an argument passed down through the processes: the supervisor's `-BorrowDays`, `ensure
--borrow-days`, the review tick's, the planner's, budget.py's and the R2 tools' `--borrow-days`. The landing driver
honoured a supervisor's days only while that supervisor held the loop's lock. On 2026-12-13 the run record at
21:53:26Z showed the mythos lane in OBSERVE, `account1's quota is above the line (hold-day)`: account 1 was at about
30 % of its week on day 1, against a line of 14.3 %. The owner had said "You are allowed to exceed quota to complete all
this work", but account 1 runs no supervisor, so no process carried that allowance. A hand loop passing
`--borrow-days 3` to each tick kept the lane acting.

**The record.** `<coord>/quota-grants.json` is append-only. A GRANT is `{account, days 1-6, expires_at, set_at, set_by,
owner_words}`, and an END is `{account, days 0, set_at, set_by, why}`. For an account at a given time, the newest of its
entries already set decides alone. A grant is in force until its expiry, and an older grant never revives.

**One reader.** `budget.grant_in_force` reads the record. A missing file means no grant, said nowhere. A file it cannot
read, or a malformed entry, means no grant, and the output says what is wrong. `budget.current` reads the grant of the
account it estimates, so every reader of the quota sees the same line: the driver, each lane's own tick, the
supervisor's gate, `plan_wave.py --from-budget` and the R2 tools. A grant moves the day line only; the weekly cap and the
session stops stand. budget.py's line names the grant, who set it, the owner's words and the plan's line beside it.

**The verb.** `landing_driver.py grant --account NAME --days N --expires ISO --by WHO --owner-words TEXT` records a
grant, and `grant --account NAME --end --by WHO [--why TEXT]` ends one. It refuses an unknown account, days outside 1
to 6, an expiry with no zone or not after now, an empty `--by`, and a grant with no owner's words. Each refusal exits 2
with one line and writes nothing. A recorded entry prints budget.py's line and wakes the driver.

**What the lanes say.** A lane that ACTs by a grant says so in the cycle's line and its run record. An OBSERVE for the
quota says which case holds:
- no owner's grant is in force;
- the grant expired, and when;
- the grants file has a problem;
- the grant is in force and its line is still passed.

`landing_driver.py status` and the health line print each lane's grant from the record, so they are right with no
driver running. A grants file problem stops the health line.

**Deleted.** `-BorrowDays`, every `--borrow-days`, `Settings.borrow_days` and the `{BORROW_DAYS}` placeholder of the
wave unit. A supervisor started with `-BorrowDays` now fails as an unknown parameter.

**The supervisor's restart.** A supervisor started with `-BorrowDays` restarts in place when it adopts this change,
into a script that no longer declares the parameter. An advanced script refuses an unknown parameter and never
starts, and the predecessor has already released the lock, so the loop would end. `Restart-Supervisor` now hands the
successor only the arguments its param block declares and says the rest, so deleting a parameter ends no loop.

**Witnesses.** These fail on the base:
- test_budget.py section 9 replays the incident's figures.
- test_landing_driver.py cases 300 to 320:
  - the lane above its line acts by a planted grant through the real `quota_decision`, and observes once it expires;
  - the verb's refusals;
  - `ensure` without the flag.
- test_lane_health.py case 090.
- test_orchestrate_prompt.ps1 4c: a planted grant reaches the wave unit's own budget reading.
- test_orchestrate_adopt.ps1 case 7: the successor starts without the argument it declares no parameter for.

### A hand integration is a carrier from the moment its branch exists, in every state

kb/Work PB7139, built from docs/rearchitecture/DESIGN-landing-pipeline.md section 6.2 (new) and section 7.4.

**The incident.** An operator's agent built a hand integration, `acct1-pipeline-all`: one branch that merges several
finished branches so that they land as one pull request after one gate. It was pushed at about 18:40Z with the READY
branch `w20262477c-pins` merged into it. The survey carried a branch only through a carrier a report names, and no
report named the integration for 2.7 hours. At 21:27Z the train lane took the READY pins branch into a train of its own.
That train's merge with main conflicted, and the lane started a turn-back finisher job on the pins branch: a second pins
half, which the operator ended by hand. Once a report did name the integration, a survey with every branch idle past
`--min-age` read the integration DECISION, which carries nothing, so the held train `train-20261213T182238Z`, whose
head the integration had merged, read WAITING FOR REVIEW and would have drawn a reviewer.

**The declaration is the name.** A branch named `integration-<slug>` is a hand integration
(`landing_states.INTEGRATION_PREFIX`). Nothing else declares one, so there is no second act to forget, and the lanes
read it at the first survey after the branch exists, as they read `train-<id>` for their own trains.

**What the survey reads.** `prune_worktrees.contained` reads an integration's row (a tip, content not on main, no
abandon record) as the carrier of every branch the survey can read as carried whose tip its tip contains, whatever the
integration's own state: IN FLIGHT while it changes, DECISION once idle. The carried row reads IN FLIGHT with the line
`contained in integration-<slug> (a hand integration, <its state>), which lands it`. A carrier a report names comes
first, then a train that lists the READY branch, then an integration, then the replay arm. A report-less branch of any
other name still carries nothing, so a successor in flight never holds its READY predecessor.

**What the train lane reads.** The train lane reads READY branches from the reports, so the survey alone does not stop
it. `train_lane.unheld`, the one filter of both lists the lane starts work from, also drops a READY branch the landing
tick's survey reads as carried by an integration (`landing_states.integration_carried`), and says so once per tick. The
branch rides no train and gets no stamp: a stamp of a branch that rides no train is a heavy run for nothing. A stamp
already running when the branch became carried is read back as a held branch's is: a RED round stays unmarked until the
branch is listed again, then turns its report back.

**What the planner reads.** One owner per subject: what a carried branch owes is its carrier's. The integration answers
what its parts owe before it lands: unfinished work, open review findings, commits past a report's head. So one test in
`plan_wave.plan_held`, before every arm, keeps a carried branch off them all, read as `unheld` reads it: each note it
holds waits with one line, `<branch>: contained in integration-<slug> (a hand integration), which lands it and
answers what it owes`, and no finisher, rider, awaiting entry or judgment row comes from it. Before the test, the
planner planned a SPLIT part's finisher and the finisher of a note named past a finished part's head. A TURNED BACK,
STOPPED or BOUNCED part keeps its own finisher: once that finisher moves it, it is no longer the commit the integration
merged. An operator who keeps an idle integration holds its worktree with the operator's hold, which reads IN FLIGHT.

**The release.** Once the integration's content is on main, what it carried reads LANDED by content. Once a record
abandons it (the landing lane's record or a kb/Work note's line), what it carried returns to its own lifecycle: the
READY branch rides a train again and the held train waits for its reviewer.

**The replays.** `scripts/prune_worktrees.py --self-test` builds the incident's graph: a READY branch, a held train with a
FINDINGS stamp at an older head and its finisher's commit past it, and `integration-all` merging both. Each arm has a
control that reads the same graph with no name declaring an integration, which is the reading before this change:
- THE TAKE: the fresh, report-less integration carries the READY branch, and the train lane offers no train a READY
  branch. Control: READY, and the train lane offers it.
- THE IDLE CARRIER: idle, with no report and with a status-less report naming it, the integration reads DECISION and
  still carries both. Control: the held train reads WAITING FOR REVIEW.
- THE CONTROL: the same graph under the name `acct1-pipeline-all` carries nothing.
- THE RELEASE: abandoned by either record, both return to READY and WAITING FOR REVIEW; landed, all four read LANDED.

`test_train_lane.py` case_252 replays the stamp: carried, no stamp and the line said once; abandoned, the stamp starts;
a RED answered while carried turns the report back once it is abandoned. `test_planner.py` case_030b and case_030c
replay the planner: a FINDINGS part, a SPLIT part and a part past its report's head, each carried, get nothing planned
and wait with the one line; their controls plan each, and the abandon plans each again.

**Left.** The idle integration's own DECISION is read as any DECISION. The landing lane's `close_tip` reads no
integration: a carried part whose tip is past its finished report's head is still published and gated. The live
integration `acct1-pipeline-all` is not named `integration-<slug>`, so this rule does not read it until the operator
names an integration so.

### The job runner holds a writing job's worktree lease, and the review lane's own take is gone (PB7079)

Section 9.1 of DESIGN-landing-pipeline.md gave every starter of work in a worktree one lease. The train lane, the gate,
the landing, the probe and the implementer took it; the landing pipeline's jobs did not. A red gate's finisher, a
turned-back branch's, a stop's and a `decide` job started and resumed with no lease, so nothing kept an operator's
agent or another lane out of the worktree while one ran, and the review lane's finishers took a lease of their own
beside the job runner.

**One holder.** `jobs.launch` takes the lease at every start of a job whose role writes its worktree (`jobs.WRITES`,
beside `ROLES`, a drift case holding them to one answer per role): a `job` lease held by the job's id, whose id the job
record keeps (`lease`) and the agent's prompt ends with, so the agent's own dispatches into the worktree pass the
dispatch guard. `jobs.run_job` hands the agent the job's lease (never an inherited one), beats it each poll wherever it
stands in the lock (`worktree_lease.beat` walks the stack, so the lease under the agent's own gate stays alive) and
gives it back when the agent exits, whatever the end. The review lane's take, release and `run_agent` are deleted.

**A refusal starts nothing.** Another holder's live lease leaves the job registered and not started, nothing written,
its refusal recorded (`refused`) and said once per holder; the lane asks again each tick and gives it no agent slot.
A dead job resumes under its own live lease; its own stale lease (another boot's, or quiet past 15 minutes) is taken
over and journaled `lease-stolen`, which the lanes' health line prints naming the job; another holder's live lease
makes the resume wait, unparked, with no resume counted. The take itself counts as a lease's newest sign of life
(`worktree_lease.alive`): a job's heartbeat file outlives its start, and without that the lease a resume took over read
stale until the runner's first beat.

**The close.** `RealClose.live` names another holder's live lease or lock (`jobs.lock_holder`); a stale one holds
nothing; a BUSY gate at the tip reads no verdict, so the close gates again.

**Replays** (`scripts/selftests/orchestrator/jobs/test_job_lease.py`, run on the code before as well): the two-takers
class, a hand lease beside a finisher's start; the TreeMoved red of incident
`gate-beside-a-finisher-20261212T220115Z`, a gate beside a running finisher job (BUSY, naming the job); a dead job
resumed under its own lease; its own stale lease taken over; another holder's lease making a resume wait; the runner's
lease for a result, a failure, STALLED, STOPPED and an agent that never started; a red gate's finisher and a `decide`
job under a lease their prompt names; the close at a leased tip. `test_lease.py` case_j (the beat under a gate) and
case_k (the take is alive).

On the code before, the case file fails all eleven cases (no job takes a lease, and the close waits on a stale lease
naming no holder), and `test_lease.py` fails case_j and case_k.

**The lock's live holder.** A read-only review of the integration's head found the dispatch guard reading only the top
layer of a nested lock: a gate killed over an implementer's live lease left a stale layer on top, the guard read a dead
lease, and a second agent was let into the worktree. The survey's IN FLIGHT rule and its `locked` map, the commit
guard, the close's lock reading, `train.unlease_own`, `show` and the hold listing read the same top layer; only the
take walked down. `worktree_lease.layers` is now the lock's one stack and `worktree_lease.live_holder` the one reading
of who holds a worktree, the stack read through its stale layers to the first live one; every reader goes through
them, and `live_lock`, `_stale_layers` and `_beneath` are deleted. Replays: `test_lease.py` case_l, the dispatch guard's
layered cases, `test_guard.py` case_c, `test_job_lease.py` case_120, `test_train.py` case_026 and the survey's inline
cases; on `fde9719655` each fails (the guard passes the second agent, exit 0; the survey reads the worktree free).

**A train's lease, however its build ends.** `train_lane.real_effects`' `build` and `build_control` gave the lease
back only on `TrainError`; anything else they raised was a fault, and three of them parked the train with `train-<id>`
locked and no `leased` event to give it back from. Both now give it back in a `finally` whenever the build did not end
built, and `ensure_built` journals `leased` before `record_built`. Replays: `test_train_lane.py` case_168 and
case_169.

**A baseline entry's source is its file.** `audit_code_citations.read_baseline` let an entry's own `file` key override
the baseline file it sits in, and the settled-commit test keyed entries by citation and kind alone, so a hand-made
`settle:` commit could move a toleration to another file unreviewed. `audit_code_citations.baseline_entries` is the one
reader of a baseline file's entries: it refuses a key the format does not have, `read_baseline` sets `file` from the
file's own name, and `settle.citation_entries` reads through it. Replays: the audit's inline case and `test_settle.py`
case_g.

**Line endings.** Four Python text-mode writers in the self-tests this branch brought stated no `newline=`
(`line_endings.py --fix-writers`).

### A worktree the operator holds starts and resumes no job (PB7138)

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

### A red member the survey holds is marked from the train's record, and its finisher job starts when the hold ends

A red train's search names the member whose merge fails a check, and the train lane's LOCATED step turns that member's
report SPLIT under `## Train gate RED` so the review lane's finisher job starts for the branch (kb/Work PB7140). The step
(`train_lane.ensure_marked`) asked the list the lane starts work from, which the rule of evidence filters
(`train_lane.offered`, DESIGN-landing-pipeline.md 5.2 and 7.5), whether the member was still a READY branch. A member the landing
survey read HELD at that tick was passed over: its report stayed READY, no turn-back stood for a job to answer, the
journal said `marked ... skipped="no longer READY: its newer tip rides a later train"` (false for it), and the branch
rode the next train again at the same red tip once its hold ended.

One list answered two questions. `ready` says which branches the lane may start work on, and HELD means no agent, no
gate and no train. The mark asks whether this is the report the train gated, a fact of the train's own record: a mark
starts nothing, so the hold has no say in it. The new effect `Effects.markable(branch, tip)` asks `train.ready_branches`'
own reading of the reports, before the survey's hold weighs any branch, whether `branch` is a READY branch at the tip the
train merged (`State.members`), and `ensure_marked` marks every named member it answers yes for, a held one included. The
review lane starts no job for a HELD row, and the job starts when the hold ends and the survey reads the branch TURNED
BACK. A member READY at another tip than the one the train merged is passed over too (a newer report covers a new tip that
no gate saw), where the old test marked it. The journaled skip names its reasons. `PHASE_EFFECTS[LOCATED]` names
`markable` where it named `ready`; `lane_replay`'s planted world answers it.

A hand integration's carry (section 6.2) is the one reading of the survey that stops a mark. The carry takes only DECISION,
READY and WAITING FOR REVIEW rows, so a mark would turn the carried branch into a TURNED BACK one, which no integration
carries, and the review lane would start a finisher job for a branch the operator's integration lands. `markable` asks the
survey's one reader of the carry (`landing_states.integration_carried`), the member is journaled as skipped, and it rides
again as a READY branch should the integration be abandoned.

DESIGN-landing-pipeline.md writes the rule in section 4 (after the search), 6.2 (the carry), the LOCATED row of 7.2 and the
hold's starters in 7.5. DESIGN-orchestrator-loop.md 17.7 gave a member dropped under `## Train audits RED` to the planner
(the planner schedules its finisher); the lane's turn-back finisher job answers it, as it answers each of
`reports.TURN_BACKS` (7.4), and 17.6's sentence on the mark says what the code does.

Replay: `test_train_lane.py` `case_0900` (planted effects) and `case_0901` (the real `ready`, `markable` and mark over a
scratch repository, its reports and a planted survey holding the member) turn the held red member back once, and pass over
a member READY at a newer tip, one that landed and one a hand integration carries. On the base code (`38b298783a`) with
these case files the held member is skipped: `case_0900` wants it marked and reads it skipped, and `case_0901` reads its
report still READY and the `marked` event a skip (4 of its expectations fail, the newer-tip control's newer report turned
SPLIT among them). `test_held.py` `case_025` pins the other half and passes on the base as on the branch: the held
turned-back branch starts no finisher job, and the winner parked, the survey reads it TURNED BACK and the review lane
starts its one job.

Left (kb/Work PB7140): the halves' subset (`next_subset`) still reads the starters' list, so a held member ends the search
naming nobody under a reason that omits the hold; the stamp's red mark of a held branch still waits for the hold's end
(5.2).

### The supervisor's self-tests take their command line from one place and end any landing driver they leave (PB7136)

The host held 52 landing drivers left by self-test runs. Twelve came from the startup part's `bigstart` case, which starts the
supervisor with an argument list of its own and so missed the rule PB7105 put in `Run-Orch` (no real landing driver unless a case
asks for one): that fix lived in one caller instead of the one place every launch goes through. `testdata/orchestrate_test_lib.ps1`
now configures a supervisor under test in one place, `Get-OrchArgs` for its arguments and `Invoke-OrchEnv` for its environment.
`Run-Orch`, `bigstart` and the lane part's `Run-Lane` take both from it, and the new `test_orchestrate_harness.ps1` fails any part
that builds a supervisor command line of its own or does not end through `Complete-OrchTest`. Every part ends through
`Complete-OrchTest`, which ends a `landing_driver.py` process still running on a coordination directory under the part's root, by pid
with its command line read again, and fails the part with a line naming the case directory and the pid. A driver a case leaves is
a failed self-test and never a quiet process. No Python self-test starts a real driver.

On the base the process itself no longer survives: `ensure` starts the main checkout's `landing_driver.py`, which the self-test's
scratch repository lacks, so each driver the big-start case starts dies at once (the twelve ran on worktrees with the older
`ensure`, which started its own file). The case still made two real `ensure` calls, and with a stand-in script in the scratch
repository the base leaves the driver alive. The first version of the end function read Win32_Process and `Wait-Process` right after
`Stop-Process` and, on a host 100 % busy, said "could not end it" for a driver it had ended; it reads the process handle now.

Witnesses: the base's startup part GREEN in 66.5s with nothing left; the big-start launch with the stand-in on the base leaves
`landing_driver.py --coord <root>\bigstart drive` alive (ended by pid), on the fixed harness leaves no process and no
`landing-driver` directory (`orchestrate self-test (bigstart-replay): 1/1 checks OK`), and the old launch on the fixed harness is
RED (`FAIL: a landing_driver.py process was still running when the part ended: pid 204032, case directory <root>\bigstart (the
harness ended it)`, `0/1 checks OK`); `self_tests.py --only` the startup, lane and harness parts: `SELF-TESTS: GREEN - 3 ran in 55s`,
and the harness part alone once more after its planted leftover took the case name `bigstart`: `GREEN in 18.0s`.

