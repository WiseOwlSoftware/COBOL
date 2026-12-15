# DESIGN — The pipeline: every change from commit to `main`, one path, proportional validation

Status: DESIGN, built on branch `pipeline-redesign` and switched over in ONE integration to `main` (owner decision: "make all
the changes in one branch, test, then integrate once to main to switch over"; section 9). Until that integration `main` runs
the pipeline of `DESIGN-landing-pipeline.md` and `DESIGN-orchestrator-loop.md` under the interim rule of section 8.1. At the
switch-over the sections of those documents and of `DESIGN-test-build-ci.md` that this design replaces are deleted or moved
here, section by section (section 10); every section that stays keeps its document. The decision, its measurement and the
owner's answers are kb/Work PB7203.

## 1. Why this document exists

The pipeline it replaces grew by one section per incident, never listed its duties, never ruled out a second path to `main`,
and ran the whole population on every change. This document starts from what the pipeline must do, gives every duty one
owner (section 6), states which doors remain and how each is seen (5.1), and answers a failure of the pipeline in the design,
never by a patch beside it.

## 2. The requirements

The owner's words are the requirements; every mechanism below names the requirement it serves.

- **R1. One path.** "I don't see why/how code should ever bypass anything. We have a pipeline process for integrating and
  validating changes. We should be it." Every change, a compiler fix, lane code, a note or a document, enters the pipeline
  the same way and reaches `main` only through it.
- **R2. Proportional validation.** "The pipeline should be designed to be so efficient, no extraneous and repeated work is
  done after finding a problem and fixing it, and submitting the fix. Not all, in fact, likely very few, fixes found during a
  build require a full end to end suite run." What runs is derived from what the change can affect; after a red, the fix is
  validated by what failed plus what the fix touches.
- **R3. Top down, one owner per duty.** Every duty has exactly one owner, a trigger, a deadline and a check that reports it
  overdue. A duty with no owner or two owners cannot be declared.
- **R4. Correctness of the verdict.** A verdict needs an observation, a red names a member only against a control, and a
  carried result hides no red (section 4).
- **R5. The host is shared.** The owner works on the machine the pipeline runs on. Every process the pipeline or its agents
  start draws from one budget at a lowered priority.
- **R6. Decade-supportable.** One mechanism per job, typed state, no shims, a drift test for each structural rule (CLAUDE.md
  rules 4 and 5).

**The owner's reserved territory binds every step** (CLAUDE.md Ownership; section 5.9): account 2 owns 1985 work and each
account runs its own branches start to finish; an account above the borrow-0 line of `budget.py` starts no worker, fleet or
landing unless the owner's grant record allows it; a Mythos or Fable dispatch needs the owner's explicit approval for that
dispatch; credentials and anything sent outside are the owner's.

## 3. The measured basis

The measurement is kb/Work PB7203's addenda under `kb/Work/PB7203/` (the duties, the entry paths, the repeated work) and the
inventory `scripts/pipeline/duties-before.json`.

| Finding | Asks |
|---|---|
| 72 duties: 28 owned and checked, 7 owned with no check, 20 owned by nobody, 17 done by hand, 13 with two owners | 5.3 and section 6: every duty mapped to one owner |
| 11 distinct paths to `main`; most merges by hand; most hand merges with no branch review | 5.1: one path, review as a stage, every other merge detected |
| the state of a branch decided by 13 functions ("landed"), 13 ("carried"), 10 (READY), 9 ("finished") | 5.4: one fold |
| a worktree held by a lease, 13 other lock files, the agent harness's lock and the operator's hold | 5.5: one lease model |
| the host bounded for gates and checks only; agents' own commands and fleets unbounded | 5.6: one budget |
| about 42 private git runners; 80 files call git | 5.7: one door to git |
| a report's leads with no owner; a report's state with two writers | 5.1 after-landing, 5.8 |
| about 34 gate-hours in a fortnight re-running work a fix could not affect: whole-population attribution subsets, whole Conformance runs after reds outside it, passed audits run again | 5.2: input keys, re-runs by impact |

## 4. What stands

These rules are about the verdict, not the path, and are kept with their text in the document named:

| Rule or mechanism | Where it is written |
|---|---|
| A verdict needs an observation; a non-observation is UNJUDGED; twice unjudged is a red; a case judged only the second time holds its subject until a kb/Work defect names it | `DESIGN-landing-pipeline.md` 2 (rules 1, 2), 3.1 |
| A red names a member only against a control at the base; MAIN RED stops the line | `DESIGN-landing-pipeline.md` 2 (rule 3), 4, 4.1 |
| The journal is the state; every effect is an `ensure`; every state has an owner; the lane writes what it reads; one lease per worktree; the pipeline measures itself | `DESIGN-landing-pipeline.md` 2 (rules 4 to 9), restated in 5.3 to 5.5 here |
| Build-spawning tests run in the exclusive stage | `DESIGN-landing-pipeline.md` 3.2; a governor class (5.6) |
| The observer owns the tree; the tracked-file list is handed down; the hang watchdog | `DESIGN-landing-pipeline.md` 3.3; `DESIGN-test-build-ci.md` 3.14.16 |
| The drift stage first; settlers; no scalar summary in a pin | `DESIGN-landing-pipeline.md` 5.1, 5.3, 5.4 |
| Two branches that carry one note: the rule of evidence | `DESIGN-landing-pipeline.md` 7.5 |
| The preflight's cheap reds first; the inert lane's audits; the self-test phase's reuse; the population check by name | `DESIGN-test-build-ci.md` 3.14.15, 3.18, 3.14.10, 3.14.4 |
| The compiled-program cache; the program differential; the store's transport and the merge group's plan | `DESIGN-test-build-ci.md` 3.12, 3.14.13, 3.14.14 |
| The merge queue as the first run of the merged tree; the ruleset (no direct push, no admin merge) | `DESIGN-test-build-ci.md` 3.17.6 |
| The replay harness | moved here, 5.11 |

## 5. The architecture

### 5.1 One path (R1, R4)

A change has one life, and each stage is a step of ONE process, the pipeline (5.10):

| Stage | Trigger | What it does | Output the fold reads | Deadline and overdue check |
|---|---|---|---|---|
| **submit** | `pipeline submit <branch> --report <file>` by an agent or a person; or the survey (below) | records branch, head, account (5.9), kind, priority, the report | SUBMITTED at H | the survey's: a branch with commits not on `main` and no subject is overdue at once |
| **validate** | SUBMITTED, or a commit past the validated head | computes impact (5.2), runs the impacted cases under the governor, reads the verdict | VALIDATED or RED at H, the per-case results at their keys | a validation with no verdict within its bound is UNJUDGED and re-observed once (rule 2) |
| **review** | VALIDATED at H | dispatches one reviewer per subject head (5.8), the review class by kind (below) | REVIEWED at H, findings, or TURNED BACK | the review job's deadline (5.8) |
| **integrate** | REVIEWED at H, same account (5.9) | plans a train of the ready subjects by priority, builds it, validates the train by its impact against the base | TRAIN GREEN at T, or RED attributed by probe | the lone wait bound; a red attributed within one probe round |
| **land** | TRAIN GREEN at T | merges `main` in, runs the settlers and the DEVLOG stamp, re-keys them (below), publishes the store, queues the pull request through the one enqueue module; watches the merge group | QUEUED, LANDED at T, or BOUNCED with its class | the merge group's bound; a bounce classified within one cycle |
| **after-landing** | LANDED | files the leads (one examiner per landed train with leads, deduplicated against kb/Work), closes the notes the report closes, collects the attempt, records the measurement, renders the ledger, prunes (H1 rule below), reads every merge to `main` for bypasses | DONE | each its own deadline; the train is not done until all are |

**The gate is the validate stage's, so it is a pipeline verb** (operator decision). `pipeline gate
[--worktree <path>]` runs build-local's gate inside the governor's `gate` class at BelowNormal (5.6); the run rule keeps
refusing `build-local.ps1` and `gate.py` at a tool call. Until the switch-over a builder of the pipeline's own branch
calls `pipeline gate` to verify its step; at the switch-over only the validate stage calls it (step 8 adds that
refusal: a `pipeline gate` from a session outside the pipeline process is refused as `pipeline run` refuses a direct
gate).

**Review is a stage and its class follows the kind, never a flag.** A code kind (any path a test target, an audit's code or
a script reads) gets the full branch review of the `review` skill's branch form. A notes kind (only `kb/`, `DEVLOG/` and `*.md`
no test reads, the inert lane's own rule) gets the mechanical check: `work.py check`, the comment-history scan, the DEVLOG
rule, and the citation check of every `§2023:` it adds. A finding opens a finisher job (5.8) on the subject's account.
Commits past the reviewed head re-enter validate and review for that head's diff. Whether a notes kind needs a reviewer at
all is measured (section 11); until then the mechanical check is its review.

**Priority is an input of integrate, set only two ways.** MAIN RED sets `main-fix` on the subject the probe names; the verb
`pipeline priority <subject> main-fix|urgent --why` sets it by hand, journaled. A `main-fix` subject trains alone and before
every other; MAIN RED holds every other train until it lands (`DESIGN-landing-pipeline.md` 4.1). There is no `--solo` and no
`--fix-first`.

**A red at validate goes back to the author while the author is live.** `pipeline submit --wait` returns the verdict to the
submitting session; the author fixes and resubmits, and its `pipeline run --cases` results are stored at their keys and carry
into validate. A finisher job is dispatched only when the author's job has ended or its deadline passed (5.8).

**Finishers have triggers.** A conflict at integrate or land, a landing check's refusal, review findings, a merge-group red
classified as the change's, and a turned-back review each open one finisher job on the subject's account; a bounce classified
as infrastructure is re-queued once, then held with a deadline and alerted (5.9).

**A merge-group red is classified before anything changes** (CLAUDE.md): the land step reads the failed job's log; a red that
names a case is attributed by probe against the base (rule 3); a case red at the base is MAIN RED; a runner or network
failure is INFRA (re-queue once); anything else holds the subject and alerts its account.

**Commits after validation are re-keyed (H4).** The land step's merge of `main`, the settlers' commits and the DEVLOG stamp
change the head from T to T'. The land step computes the impact of `T..T'` and runs the impacted cases at T' before it
queues; a train queues only a head every impacted case of which has a result. The DEVLOG rule for a train: its members'
`pending-*.md` entries fold into ONE stamped entry per landing (one landing, one entry), numbered by the land step (`devlog.py
stamp`). A notes subject rides a train like any member.

**A subject lands at the head the train carried (H1).** A commit pushed to a member's branch after its train was built is
not in the landing: the fold records LANDED at that head and opens a new submission for the commits past it. Prune removes a
branch or worktree only when its tip is contained in `main`, or an abandon record names that tip.

**Every branch is a subject, in work, or abandoned (H5).** The survey step reads every branch and worktree with commits not
on `main`: each is a subject, held by a live job under its lease, or named by an abandon record. Anything else is overdue on
the health line at once, and the survey submits it on its owning account with its report if one exists.

**The hand verbs are the pipeline's own commands**, journaled: `pipeline hold|release|abandon|re-arm|priority|claim
<subject> --why`. A person steers the pipeline; a person never performs a stage beside it. `enqueue.py`, `train.py` and
`land_lane.py` are deleted with their CLIs (section 10); the land step's queue function is the one enqueue module.

**Enforcement and its scope.** The ruleset already refuses a direct push and an admin merge; every merge to `main` passes
the merge queue and its CI. Which client may enqueue is enforced as follows:

| Layer | What it closes | Scope |
|---|---|---|
| One enqueue module, called only by the land step with a train's journal id; a drift test refuses a second caller | a script or agent of this repository queuing directly | tracked code |
| `scripts/hooks/forbidden_commands.py` refuses `gh pr merge`, `gh pr create` for a pipeline branch, the GraphQL `enqueuePullRequest`, and any call of the land module outside the pipeline process | a Claude tool call of this repository's sessions and agents | sessions that load this repository's hooks |
| **Detection**: the after-landing stage reads every merge to `main` (the merge queue's merged pull requests and the first-parent commits of `main`) and records each one whose head is not a journaled train as a BYPASS event, with the pull request, head, author and account; the health line shows every BYPASS, and the merge is imported as a subject so its after-landing duties still run | every door the layers above do not close | every merge, from anywhere |

**The server check (owner decision).** GitHub enforces the one path. The ruleset on `main` requires the status
`pipeline/admitted`, with its source pinned to the pipeline's own GitHub App, so no other credential can satisfy it. The
pipeline process alone holds the App's private key, in the coordination directory, readable only by the account that runs
the process. The App needs only the commit-statuses permission (read and write) on this repository.

| Who | Does |
|---|---|
| the enqueue module | posts `pipeline/admitted` on T' before it queues, naming the train's journal id in the status's description |
| the merge-queue watcher | posts `pipeline/admitted` on each merge-group commit whose pull requests are all admitted trains, so the queue's run of the required check passes; a group holding any other pull request gets none and fails |
| the ruleset | names the check with the App as its source (`DESIGN-test-build-ci.md` 3.17.6); `ruleset.py check` refuses a ruleset that lacks it or names another source |
| the detection above | stays: a merge to `main` without an admitted head then means the key was misused or the ruleset was changed, and it is a BYPASS that stops the line (5.10) |

The GitHub web UI, a cloud session, the other account's `gh` and a person's shell can still open and queue a pull request,
but GitHub refuses to merge it. The hook and the drift test stay as early warnings, so an agent learns before GitHub refuses.
Creating the App and installing it on the repository is the owner's act (CLAUDE.md Ownership, credentials), done once before
the switch-over (section 9); the pipeline reads the App's id and key path from its configuration and refuses to start the
land step without them.

### 5.2 Validation proportional to the change (R2, R4)

The unit of validation is the **case** (a test case, an audit, a self-test, a pin). Every case has an **input key**: a digest
of everything it reads. A case's result is stored at its key; a carryable result is not run again.

**The key.** Every key is built from these parts, and a case with no declared key RUNS, never carries:

| Part | What it is | Source |
|---|---|---|
| the floor | the case's target key as declared today: the target's declared inputs (`@build`, `@population-inputs`, every path pattern), the output digests of its dependencies, less its stated exclusions | `scripts/build_targets.json`, `buildgraph.keys` |
| facets | platform, configuration, toolchain (`toolchain.env`) | `build_targets.json` `facets` |
| environment | OS build, .NET runtime and SDK build, culture, every `WISEOWL_COBOL_*` variable; never the working directory (a train carries its member's validation from another worktree, and every checkout runs one tracked content) | `keys.environment` |
| harness and runner | the test host project, `tests/_shared/`, the runner and adapter versions | the `everything` class of 3.14.13 |
| expected outputs | the case's expected-output, data and manifest-entry files | the case digest of 3.14.13 |
| git inputs | for an audit that reads git state (the comment-history diff, the DEVLOG numbering): the base commit and the refs it reads | the audit's declaration |
| the key code | `scripts/pipeline/keys.py` `KEY_CODE`: `keys.py`, `impact.py`, `scripts/buildgraph.py`, `scripts/gate_differential.py`, the classification in `build_targets.json`, what a target reads (`lane_classification.py`, `source_reads.py`, `csharp_lexer.py`, `csharp_modifiers.py`, `selftest_layout.py`, `live_tools.py`), what a self-test reads (`self_test_inputs.py`, `self_test_clock.py`) and the door to git (`scripts/pipeline/git.py`); closed under import, every other module they import named in `NOT_KEY_CODE` with why it decides no key (the drift test `test_keys.py` case h) | always, in every key |

**A key narrows below its floor only by a declaration a drift test holds.** The program differential (3.14.13) is the shape:
a target classes its inputs (`program`, `case`, `uncarried`, `everything`), a carried family's case digest replaces the
`program` and `case` classes with the emitted program's bytes and the case's own files, and `buildgraph._differential`
refuses a class for code the test host compiles in. The same shape extends family by family: a unit-test class, a self-test
(its import closure and the files it opens, 3.14.10), an audit (its declared inputs plus its git inputs). A traced case keys
what it read by HOW it read it: a Python module it read only as code (imported, or run as a script) by its syntax tree
without positions or docstrings (`self_test_inputs.Tree.code`), so a comment, docstring or layout change to an imported
module moves no key; a file it opened as data, a declared read, and a module that does not parse by its bytes. This is the
owner's rule "a comment-only change need not run any tests" (kb/Work/PB7203/2026-12-15-comment-only-runs-nothing.md) as ONE
rule of the key, never a special case for a comment-only diff: a code input's key is its comment- and whitespace-free form,
and a file a case reads as DATA (every COBOL source a test compiles is data: its comments are listing text) keys by its
bytes. Its C# half is not built: every test target reads all of `src/` as data by the BUILD TARGETS audit's own scan (each
of the five spells a read of `src/` or a directory under it that covers every `.cs` there), so a C# source's
comment change still moves every test target's floor; it carries only once a target's source-reading tests are a family of
their own with a declared key, and the compile-only rest keys a `.cs` by its token stream. The key code (`KEY_CODE`)
stays keyed by bytes: a change to it runs uncarried and is compared (5.11). Until a family has
its declaration and drift test, its cases are keyed at the floor, so any change to the target's inputs runs the whole family.

**Carry.** The store keeps every observation at a key, not only the last. A key carries only when it holds a pass and no red
or UNJUDGED observation; a key with a red or UNJUDGED observation is not carryable until a kb/Work defect names it (rule 2
applied to the store). A change to the key code changes every key, so it runs uncarried and its validation compares its
decisions with its parent's on the same subjects (5.11).

**Impact is computed, never chosen.** From the subject's diff the pipeline recomputes the keys and runs exactly the cases
whose key has no carryable result. Computing a Conformance case's key needs its emitted program: the impact step compiles
every case of a carried family once (the capture of 3.14.13, served by the compiled-program cache and the warm compile
worker), and that capture is the cost of impact for a compiler change. A change that touches no `program` or `case` input
needs no capture.

**After a red, the fix runs what failed plus what it touches.** The failed cases have no carryable key and run; every case
whose key the fix does not change keeps its result. A re-validation after `main` moved runs only the cases whose keys the
movement changed. Attribution probes the failing cases at the base, then with each member (rule 3), then, when no
probe reproduces the red, once more at the train's head; it never re-runs the population (below).

**Every validation the store holds is a reference, not only the run before.** A key is content, so a case carries from
any observation at its key: the red run's finished cases, the subject's own validation at its head (a train whose tree is
its member's validated head carries every case), and `main`'s landing, whose passes the land step publishes at their keys.
A run stopped before it ended (an audit's red stopping the hosts, a host that died) leaves each case that ended as an
observation at its key, so only the cases running at the stop run again. Measured on the recorded gates (kb/Work PB7203's
keys-measured addendum): two train re-gates whose tree was the member's validated head carry everything (35 gate-minutes),
and two build-local re-gates whose branch read none of a target's inputs carry it from `main` (32 host-minutes).

**Why this does not repeat what made whole-population gating the rule.** The impact map it replaced guessed a test's reads
from recorded coverage, so a read the recording missed dropped a red; it missed five reds the population would have run, and
12 changes in a 48-verdict sample went red outside their own tests. Here a case's reads are its target's declared inputs,
which the BUILD TARGETS audit already holds (a test source naming a path outside its target's inputs fails; a generated
target that reads outside its inputs is refused), and only a declaration narrower than that floor can carry a case wrongly,
which the drift test, the sampling and the nightly below catch. The replay of section 9 must select every one of those
five reds and every red of the 48-verdict sample by its keys, or the key is fixed before the switch-over.

**The nets that check the keys.**

| Net | Who runs it, where | What it compares | On a disagreement |
|---|---|---|---|
| Sampling | every validation, on the host, under the governor | a seeded random 2 % of the carried cases (the rate measured, section 11) run uncarried | KEY DEFECT at once (below) |
| The nightly's uncarried run | the nightly workflow on GitHub's runners (`DESIGN-test-build-ci.md` 1.4a), never the shared host: Windows Debug (the local configuration), Linux Release, Windows Release | every case at `main`'s head, no carry, against the per-case results the store publishes to `refs/cobol-build-store/passes` (3.14.14) at the same keys | KEY DEFECT |
| The merge group | GitHub's merge queue (3.14.14), Linux and Release | target-level floor keys only; per-case carry is local until section 11's measurement of the capture cost on a runner and the Linux carry rate | a red is a merge-group red (5.1) |

**KEY DEFECT.** The pipeline's nightly-read step reads the nightly run each morning. A case whose uncarried result differs
from its carried result, at the same key, is a key defect: the step journals it, suspends the narrowing of that family (its
cases fall back to the floor key, so nothing more carries by the wrong declaration), files the kb/Work defect through
`alloc.py` and submits it as a notes subject on the pipeline's account (5.9). A case red uncarried on `main` is MAIN RED as
any red of `main` (rule 3). The narrowing resumes when the defect's fix lands.

This overturns `DESIGN-test-build-ci.md` 3.13 ("the population is the selection") and 3.17's "one whole-population gate at
the head" (owner decision R2, kb/Work PB7203); the floor, the nets and the key-defect rule keep the soundness those sections
bought.

**As built (step 6, first part).**

| Part | Mechanism |
|---|---|
| the key | `scripts/pipeline/keys.py` `Key`: the case, its family, floor or narrowed, and its parts (`Part`); `Keyer` is its one maker and puts the KEY_CODE digest (`key_code_digest` over `KEY_CODE`) and the host's ENVIRONMENT (`environment`) in every key, so no caller can leave either out. `Keyer.floor` keys a case at its target's key; `Keyer.narrowed` only by a family of `DECLARATIONS` (the Conformance carried families, the self-tests), each naming the drift test that holds it, with exactly the parts it declares, and at the floor while the family is suspended |
| the store | `keys.Store`, THE ONE STORE: every observation at a key (`PASS`, `RED`, `UNJUDGED`, and `NAMED`, a kb/Work defect naming the red and UNJUDGED observations before it), one JSON line each, appended under `<git common dir>/cobol-pipeline-keys/` through the one opener of a shared file; a file not written for `PRUNE_DAYS` (21) is pruned at most once a day on the file system's clock (`Store.prune`). It replaced buildgraph's target store and the program differential's case and capture stores (step 6 b4): their directories (`cobol-build-store/`, with `conformance-cases/` and `conformance-captures/`) are not migrated, since their records were filed under no key code or environment; `main`'s pipeline still writes them until the switch-over, whose import deletes them (section 9 step 6) |
| target records | `keys.target_key(target, floor)`: a target's record (a test target's pass, a generated target's output digest) is a PASS observation at the target's floor alone, the key `buildgraph.key` makes, because the merge group computes that key on another host (the nets below: target-level floor keys only); `Store.record_target`, `Store.target_record` (the one rule a target is up to date by, `keys.is_pass`) and `Store.target_records`, indexed per target (`TARGET_KEEP`, 200 keys) |
| the store ref | `scripts/pipeline/store_ref.py`: the target records travel to CI on `refs/cobol-build-store/passes` (`DESIGN-test-build-ci.md` 3.14.14), `publish` (the union with the ref's, pruned by age, leased) and `fetch_published`/`Published.target_record` (CI's plan, `scripts/ci_plan.py`); not key code, since it carries records and decides no key |
| the program differential's families | `gate_differential.CaseKeys`: a carried Conformance case is the `conformance-carried` family (facets, harness key, own inputs, case digest), a compile the `conformance-capture` family (facets; the compiler key with the case's own inputs); the gate records every case it ran from its host's trx, PASS or RED, whatever the host's verdict, while Conformance's key did not move (`Differ.record`, also when an audit stopped the hosts), so a red run's passed cases carry and a red keeps its case running at its key |
| the carry rule | `keys.carry`: a PASS and every RED or UNJUDGED observation named; `keys.decide` runs a case with no key and every case whose key does not carry, carries the rest, and runs a seeded `SAMPLE_RATE` (2 %) of the carried uncarried (`sample`, seeded by the validation's head) |
| the sampling in the gate | `gate_differential.select` is `keys.decide` over the Conformance carried families, seeded by the gate's head at the host's rate (`Host.sample_rate`, `SAMPLE_RATE`); a drawn case runs uncarried, and `Differ.record` asks `keys.key_defects` before it records each drawn case's observation |
| a key defect | `keys.key_defects`: an uncarried RED where the store carries the key; the gate says a sampled one at once (`KEY DEFECT`) and journals it in `keys.KeyDefects` (`<store>/key-defects.jsonl`, with the net that found it), the journal the key-defect step files from; `keys.Suspensions` journals a family's suspension by its defect and its resumption when that defect's fix lands |
| the git a traced run reads | `self_test_inputs.GIT_GRAMMAR`, `git_reads`: every subcommand a self-test or an audit runs on the real checkout is declared, with what it reads (`DESIGN-test-build-ci.md` 3.14.10): the working tree's content, the index's entries (`index`), a revision's object (`rev`) or one path (`file`, the `.gitignore` a `check-ignore` consults); `status`, `diff`, `cat-file` and `check-ignore` are the four the gate's audits run, so an audit that runs them is keyed, not UNKEYED; an index object (`cat-file blob :<path>`) is keyed by its index entry and rename detection (`diff -M`) by the two sides it compares. Still unkeyed, by design: a read from standard input (`cat-file --batch`, `check-ignore --stdin`), whose arguments name nothing, and a git child outside the repository (`rev-parse --local-env-vars` in the temp directory) |
| the key code's closure | `keys.KEY_CODE` holds every module whose code decides a key, and `keys.NOT_KEY_CODE` every other module a key-code module imports, with why it decides none; the drift test (`test_keys.py` case h) reads every import of every key-code module and fails on one in neither, and on a stale exemption |
| one test environment | `test_population.test_host_env` (`product_clear_env` in English) is the environment every `dotnet test` starts in: the gate's hosts (`gate_host.host_env` adds its channels over it), its settlers, and a `pipeline run` test case; a filtered case is held first to `filter_population.refusal`, the guard a settler's filter is held to, so a filter naming no test is RED before it runs |
| traced families | a family that knows its key only after a run: `Store.record(..., index=True)` indexes the key by case and `Store.history` lists a case's newest `HISTORY_KEEP` keys; `self_tests.Passes` reads them for the `selftest` family (each PASS, RED and HANG at the key of what its run read, the reads and clock proof its detail) and for the `audit` family (`gate_host.AuditCarry`: every gate audit that is a tracked Python script runs traced, its command in its case, and carries while its reads are unchanged; an audit that can read the clock carries only the day it ran; an UNKEYED read records nothing). The self-tests' old store (`cobol-self-test-passes`) is deleted and not migrated: its PASSes were observed under no key code or environment |
| impact | `scripts/pipeline/impact.py` `impact`: a key-code path moves every key; a path a target's inputs match moves its floor; a generated dependency moves its dependents when its output digest moves (the generation's record decides; with none, its changed inputs count as moved); a target with a differential runs `whole` on an `everything` path, through the `capture` on a `program` or `case` path, its `floor-family` on an `uncarried` path. `selftests` moves a self-test whose PASS read a changed path; `plan` is the rule after a red: the gate after a RED of its worktree computes it over the change between the two measured trees (`Gate._after_red`, `Host.changed_paths`), says it and records it (`after_red`); the carry rule runs it (a failed case's RED keeps it running, a moved key holds no observation) |

**What the measurement leaves** (kb/Work PB7203's keys-measured addendum, ranked by measured cost): the audits, the largest
residue (9,020 of the sample's 9,288 audit-seconds), now carry by the `audit` family above, and the stores are one. Still
owed by step 6: a host STOPPED before it wrote its trx leaves no per-case observation (vstest writes the trx at its end;
the console's per-case lines would carry them, at the price of a red leg's full log printing every passed case), and the
assemblies other than Conformance's carried families still carry their earlier runs' passes only within one worktree
(`gate_reuse.PassCarry.carry` over its run directories), not from the one store; and the nightly's uncarried run and
the key-defect step that files from the journal. Both wait on two facts this step found. Every key holds the host's
ENVIRONMENT, so a GitHub runner's uncarried result is observed at another key than the local carried one: the nightly
compares at the same keys only once it keys each case for the environment it ran in and the store ref publishes per-case
observations, where it now carries target records alone. And filing a key defect as a notes subject is the shape
`train_lane.file_flake` has for a flake; the key-defect step shares that filer, lifted out of the train lane, never a
second copy of it.
Then the floors of Unit and RepoDrift, which declare `conformance-suite/` whole (RepoDrift every population input), so a
points record or a suite case runs every Unit case.

**Attribution never re-runs the population.** A red train names a member only against a control at the base (rule 3 of
`DESIGN-landing-pipeline.md` section 2), by probe alone: the failing cases (F) at the base, then with each member
merged on the base (a member whose probe fails a case the base passes, or does not have, is named), each probe in the
governor's `probe` class (5.6). The retired bisection gated subsets of the train through the whole population: 51
subset gates, 23.6 gate-hours, in the fortnight kb/Work PB7203's repeated-work addendum measured, with 43 members named
and no control at the base; the keys-measured addendum's replay asks about 84 probes, 4.2 hours, for the same trains.
**The operator's decision: a red no probe reproduces is UNJUDGED and is observed once more at the train's head.**

- **Passing there, it is a flake.** The lane files a kb/Work defect for the case (never a retry that hides it), names
  nobody, and the train proceeds by the flake rule: its members ride the next train, and a later train failing only
  that case is searched again while an open defect names it.
- **Red there again, with no member reproducing it, the red belongs to the combination.** The train is split by the
  fold's rule (5.4): nobody is turned back, and each member lands individually through its own validated head, a train
  of one in turn.

A red naming no case (a host lost twice) has nothing a probe can ask: a train of one names its member, whose own
validation its gate is, and a longer train is split.

**As built (step 6, attribution).**

| Part | Mechanism |
|---|---|
| the search | `train.locate`, pure: step 0 (a red's finding line naming a path a member changes names it at once), the base (`train.BASE`), each member (`train.MEMBER`), the train's head (`train.HEAD`: its built head, every member merged); `located` carries `named`, `main`, `flake`, `split` and `why`. Twice unobserved at the base is MAIN RED, at the head a red again (rule 2) |
| the probe | `scripts/probe.py` under the governor's `probe` class; the lane launches it detached (`train_lane.launch_probe`) and journals each answer (`probe`) |
| the flake | `train_lane.file_flake`: one kb/Work defect per case (`flake_note`, an id from `alloc.py`) on the lane's branch `flake-<train>` with its DEVLOG entry and a READY report, an ensure; the `flake` event names the notes (`filed`); `flake_filed` reads the register and the lane's own filings |
| the split | `train_lane.split_next`: the next member alone on the current `origin/main`, the rest in the train's `split` (`train_state.State.split`), handed on by each train of the split, green or red |
| the measure | `lane_replay.py recorded` and the replay incidents of `DESIGN-landing-pipeline.md` section 11: whole-population attribution gates after the change, 0 |

What stays of the retired search: `lane_measure.py` and `flow_numbers.py` still read the retired `history.jsonl`'s
`bisect` records and `-b<k>` gate logs, as the measured basis of this decision; no lane writes them. A red whose finding
line names a member's path (step 0) names that member with no probe of the base: the line is itself the evidence, a
path only that member changes.

### 5.3 One owner per duty (R3)

The duties are a registry in data, `scripts/pipeline/duties.json` (section 6 is its table), read and held by
`scripts/pipeline/duties.py`. Each duty has an id, its trigger, its owner, the effect it leaves true, a deadline and the check
that reports it overdue. No two duties name one effect. An owner is one of four kinds:

| Kind | Meaning | What the drift test requires |
|---|---|---|
| step | a step of the pipeline process performs it | the step is an entry of `duties.STEPS`, and once its build step (section 8) sets the entry's code, that code names the duty; no other duty names its effect |
| person | a person performs it through a `pipeline` verb or a named tool | the verb or tool exists; the duty's overdue check is on the health line |
| outside | a component outside the pipeline owns it, with its own check | the owning document's section exists and names the duty |
| retired | no one performs it | the reason is stated |

The health line prints every overdue duty with its owner (`duties.overdue_report`), and every step or person duty whose
check it did not run as NOT CHECKED, never as on time. Retiring or replacing a component is a change to the registry first:
a duty that loses its owner fails the test in the same change.

### 5.4 One state of a subject

A subject (a submission, a train) has one journal and one fold that answers every question about it: submitted, validating,
validated at H, in review, reviewed at H, in a train, queued, landed at H, nothing to land, held, abandoned, carried by
another subject, bypass. Every reader calls the fold; a drift test refuses any other function that derives these states from
git, reports or files. "Nothing to land" is one rule there (git's merge of its head into `main` leaves `main`'s tree as it
is, or changes it only by DEVLOG entries `main` already carries or by deleting a stamped entry, which no landing may do). A
subject is landed at the head its train carried (5.1).

**As built.** `scripts/pipeline/subject.py` is the journal and the fold:

| Part | Mechanism |
|---|---|
| the states | `State`: SUBMITTED, VALIDATING, VALIDATED, RED, IN REVIEW, REVIEWED, TURNED BACK, IN TRAIN, CARRIED, QUEUED, BOUNCED, LANDED, NOTHING TO LAND, HELD, ABANDONED, BYPASS; LANDED, NOTHING TO LAND, ABANDONED and BYPASS are terminal |
| the facts | `Fact`, each an `Event` with the head it is about: submit (a train's with its members), validating, validated, red, reviewing, reviewed, turned-back, carried (by another subject), uncarried, queued, bounced, landed, nothing, held, released, abandoned, bypass |
| the fold | `fold(id, events, carriers)`: a subject a train carries is IN TRAIN (another subject: CARRIED) and follows its carrier, QUEUED while it is queued and LANDED at the head the carrier carried once it lands (H1; a commit past that head is a new submission, `submission_id(branch, head)`); a carrier that ends without landing (RED, BOUNCED, ABANDONED, TURNED BACK) gives the subject back in the state it had; a second live carrier, a fact after a terminal state and a carried subject's own progress are refused; a hold overlays any non-terminal state; `fold_all` folds every carrier before what it carries |
| the journal | `Journal`: one JSON line per fact under `<coord>/pipeline/subjects/`, appended through `detached.open_shared_text`; `record` folds strictly and writes nothing the fold refuses |
| the one rule | `nothing_to_land(rev, repo, main_tree, main)`, git's own merge (`git_merge.merged_tree`) and the DEVLOG rule (`devlog.carrier_of`); `landed(branch)` asks it of a local branch |
| the old lanes' carriage | `contains(carrier, rev, git)`, the one ancestry test (a carrier holds the commit itself); `landed_at(head, git)`, when main took a head; `shares_unlanded(base, a, b, git)`, two tips on one line main lacks; each reads through the reader's own git runner in the door's shape (`functools.partial(git.run, cwd=<repo>, check=False)`, 5.7), and `nothing_to_land` runs its git through the door |
| its batched form | `held(carrier, rev, graph)`: `contains` for many pairs over ONE ancestry graph (`git_batch.Ancestry.read`: one resolve and one `git log` of every tip beyond main, each pair then read from memory); a commit main holds is held by nothing. `carries((tip, kind), (tip, kind), graph)`, the carriage rule: a carrier carries what it holds, but two names for one commit carry nothing, save that a carrier by construction (a train, a hand integration, `Kind.INTEGRATION`) carries a subject of another kind at its very commit |

**The old lanes' state, through one adapter.** Until section 9 the old lanes keep a subject's state in their own files.
`scripts/pipeline/lane_import.py` is the one module that reads those files into facts for the fold; section 9's `pipeline
import` writes the same facts into the journals once and the adapter is deleted with the lanes:

| File | Facts, and the readings |
|---|---|
| a train report | the train SUBMIT with its members, VALIDATED once released, LANDED or ABANDONED by its branch; each member CARRIED by it (`trains`, `carried_by_trains`). A member two live train reports carry is named (`Import.refusals`), never answered with one of them |
| a fix-lane report | its branch's submission at its HEAD (`report_events`), of one of three lanes (`Subject.lane`): READY (SUBMIT; VALIDATED when its READY stamp is at its HEAD), its own gate (DONE, DISCHARGED with work, GATE-PENDING: VALIDATING, RED or VALIDATED by its handed gate, then REVIEWED or TURNED BACK by its review stamp), stopped short (SPLIT, NOT STARTED; TURNED BACK when a lane turned it back). `ready`, `unstamped`, `finished`, `findings` and `unfinished` are readings of that state |
| the reports with the branches | `readiness`: each branch's newest READY report folded with its train (CARRIED), its branch (ABANDONED when gone, NOTHING TO LAND by the one rule) and its tip; VALIDATED at the tip is READY, SUBMITTED is UNSTAMPED, every other READY report is refused with its reason. The train lane, `train.py plan` and the solo refusal's count read it |
| a survey row | `carried_by_survey`: an IN FLIGHT row naming a carrier is its branch CARRIED by that carrier (`landing_states.carried`); `survey_subject`: the facts the survey measured for a row (its content on main, its pull request queued or bounced at a head, the bounce's class from `prune_worktrees.pr_bounce`) folded, which `prune_worktrees.lifecycle` reads: on main outlasts any pull request state and a bounce at the queued head outranks the queue. The lifecycle's other words (a live lock, a dispatch ledger group, a fresh or detached worktree, a shelved train, DECISION, WAITING FOR REVIEW, WAITING TO LAND, NOT QUEUED) are the survey's display over the fold's state and the report index's fold readings, never a subject state of their own |
| the carriage by ancestry | `carried_by_ancestry(questions, graph)`: each question (a branch, its tip, its kind, its possible carriers in order) whose first carrier `subject.carries` answers is CARRIED by it (IN TRAIN by a train). The survey's `prune_worktrees.contained` asks it with its three arms in order (a reported carrier, a train for a READY member, a hand integration), the planner's `inflight.branch_carrier` with the finished branches over the local branches' graph, and the findings rule (`prune_worktrees.findings_answered_by`, through it `answered_by_carrier`) asks `subject.held` whether a carrier's CLEAN review holds the findings' head |

**The drift test** (`scripts/selftests/pipeline/subject/test_drift.py`) reads every tracked Python file under `scripts/`
that is no self-test. A function derives a state when its own body (a lambda in it included) holds the git argument `--is-ancestor` or `cherry`, or
`rev-list` beside a name of `main`, or when its name says it decides one (a word of landed, carried, carrier, contained,
ready, stamped, unstamped, finished, unfinished, lifecycle; `nothing_to_land`, `on_main`) and it reads no fold: it calls
neither `subject` nor `lane_import`, no function of its own file that does, and defines none (a factory of a reader reads
the fold). Every such function outside the fold and its adapter is a finding unless the test's `DERIVED` table names
it, with a reason of one of two forms: "other question" (a tip against its own pushed branch, an adoption, a gate's carried
result, a note's status in the work register; it stays) or "moves at step N" (a subject state still derived beside the
fold, which build step N moves to the fold and deletes). An entry that names no derivation is a finding too, so the table
shrinks as each step lands. Step 4 moved the landed family (`prune_worktrees.nothing_to_land`, `train.landed` and
`train.live_trains` are deleted; the survey, the close, the MAIN RED fix check and the landing read the fold), the READY
family (`Report.ready`, `stamped`, `unstamped`, `train.ready_branches`, `unstamped_branches` and `_readiness` are deleted;
the train lane, `plan`, the stamp and the solo refusal read `lane_import`), the finished family (`Report.finished` and
`reports.unfinished` are deleted; the planner, its `--finished` exit code, the review stamp, the in-flight claims and the
measurements read `lane_import`), the survey's carriage reader (`landing_states.carried`) and the ancestry readers
(`train.contained_in` and `train_lane.shares_unlanded` are deleted; they and the measurements' ancestry read
`subject.contains`, `landed_at`, `shares_unlanded`), and the survey's own state machine (its carriage by the ancestry
graph, `prune_worktrees.contained`, `answered_by_carrier` and the planner's `inflight.branch_carrier`, reads the fold's
batched form `subject.held` and `carries` through `lane_import.carried_by_ancestry`; its lifecycle rule,
`prune_worktrees.lifecycle`, reads the row's subject through `lane_import.survey_subject`). **Step 4 is done**: the table
holds no "moves at step 4" entry, and its reason form admits steps 5 to 10 only. The hand integration's words (`landing_states.carried_why`)
leave with step 8's one path, the replay harness's planted states with step 9, and the retired applier's carriage
(`prune_worktrees.carried`) with section 9's import. The inventory, the rules of every decider and where they disagreed
are kb/Work PB7203's fold inventory, its readers addendum and its carriage addendum.

### 5.5 One owner of a worktree

A worktree has one lock, the pipeline's lease (`DESIGN-landing-pipeline.md` 9.1, moved here at the switch-over), and the lease
model names every holder kind: the pipeline's own stages, an agent working there, and the operator's hold. An agent harness's
lock is read as that agent's by the lock's own record. That record is the agent's id and its session's process id, and
nothing else (measured: kb/Work PB7203's leases addendum), so the holder's start is bounded by when the lock was written: a
process on that id that started after the lock was written holds a reused id, and the lock is a dead holder's, never a live
one, since Windows reuses process ids. A taker knows its own harness lock by its session's process id, which the harness
sets in every process of the session, never by process ancestry. A self-test writes locks only under its scratch
directory. A read takes no lock (5.7).

**As built.** `scripts/pipeline/worktree_lease.py` is the lease (moved from `scripts/`; every importer moved):

| Part | Mechanism |
|---|---|
| the holder kinds | `HOLDER_KINDS`: a **stage**'s lease (`KINDS`: `job`, `implementer`, `train`, `gate`, `land`, `probe`, and `hand`, the operator's take by the command), written and given back here (`take`, `own`, `born`, `release`, `surrender`, `unlock_for_removal`); an **agent**'s harness lock (`HarnessLock`), written by the harness and read here; the operator's **hold** (`Hold`, `hold_of`, moved here from `prune_worktrees`), written by the operator and read here; a **hand** lock, any other reason, honoured and never taken over. Every layer of a worktree's lock is one of the four (`lock_kind`), the stack is `layers`, and the live holder is `live_holder` (`worktree_holder` reads it from the lock file) |
| an agent's harness lock | Claude Code locks a worktree it makes for an agent `claude agent <agent id> (pid N)`: the agent's id, which names the worktree, and the session's pid. `HarnessLock.alive`: the pid is a running claude process that started no later than the lock's write bound (`coord.lock_held`'s rule): the lock file's modification time while it is the top layer (`read_lock`), the `taken` of the lease nested over it below one. A release, a stale layer set aside and a lock put back each write the harness lock back with that bound as its file time (`_write_back`), never their own |
| the taker's own harness lock | `own_harness_lock`: the lock is live, its agent id is the worktree's git directory name, its pid is the taker's `CLAUDE_PID` (`SESSION_PID_ENV`), and the taker works inside the worktree; the working directory tells a sibling subagent of the same session from the agent |
| born leased | `born(lease, worktree)`: the `git worktree add` arguments that create a worktree locked with a minted lease; `train.add_worktree` (a train's, a job's) and the train lane's control worktree call it |
| the after-landing prune | `unlock_for_removal`: the lock re-read at removal, cleared only when no layer is live (a hand lock too under `--include-locked`); `prune_worktrees.apply` calls it in place of `git worktree unlock` |
| scratch only | `SCRATCH_ONLY_ENV`, set by the self-tests' runner in every self-test it runs (`self_tests.Runner.run_one`) and by `selftest_cases.run`: every lock write (`_create`, `_replace`, `_set_aside`, `release`, `born`, `unlock_for_removal`) outside the temporary directory raises `ScratchOnly` |

**The other locks of a worktree are no owner of it.** Measured (kb/Work PB7203's leases addendum): `cobol-gate.lock` in a
worktree's git directory is a gate run's lock: it names the run a live gate writes (`gate_runs.live_gate`) and orders
the gates of the main checkout, which has no lease; a gate's ownership of a linked worktree is its `gate` lease. The
land lock (`cobol-land.lock`) duplicated the `land` lease's exclusion and is deleted: `enqueue.py land` holds the lease
alone, refuses a path that is no linked worktree, and the landing lane's exit-13 wait reads the lease
(`land_lane.land_lease_free`). Every other lock file of the tools is a coordination file's mutex, a process's singleton,
the governor's slots or git's own `index.lock`.

**The drift test** (`scripts/selftests/pipeline/worktree_lease/test_drift.py`) reads every tracked live tool under
`scripts/` that is no self-test (Python by function, PowerShell and shell by line) and refuses a write of a worktree lock
outside the lease: git's `worktree lock`, `unlock` or `add --lock`, a write of a worktree's `locked` file, or a lock file
named beside a worktree's own git directory. Its `OTHER_LOCKS` table names the one exception, the gate run's lock, with
its reason. The replays are `test_lease.py`: case_m, an agent nesting over its own harness lock by its session's pid;
case_n, a reused pid read as a dead agent by its start time, taken over, and a written-back lock
keeping its bound; case_o, a fixture naming a worktree outside the scratch refused at every write.

### 5.6 One budget for the host (R5)

Every process the pipeline starts, and every agent it dispatches with all of that agent's children, runs at BelowNormal
priority inside a Windows Job Object with a CPU cap; children inherit both. The governor (`scripts/pipeline/capacity.py`)
grants capacity by class:

| Class | Holds |
|---|---|
| gate | a validation's population run (the gate slots of `DESIGN-test-build-ci.md` 3.14.6, moved here) |
| check | audits and self-tests (the check pool) |
| exclusive | build-spawning tests: they run alone, holding every gate slot (`DESIGN-landing-pipeline.md` 3.2) |
| probe | attribution probes and sampling |
| agent | each dispatched agent's job object |
| run | `pipeline run --cases`, the one way an agent runs tests, a reproduction or a stress run |

A PreToolUse rule refuses `dotnet build`, `dotnet test`, `build-local.ps1` and the suite runners outside `pipeline run`, in
both accounts' sessions. The cap is the host's cores less the owner's reserve, measured (below); the health line prints its
use.

**As built.** `scripts/pipeline/capacity.py` is the governor; it replaced `scripts/gate_slot.py` (its gate and check pools
and the host-wide child budget of `DESIGN-test-build-ci.md` 3.11.3 are the governor's pools now) and
`process_job.below_normal`. Its parts:

| Part | Mechanism |
|---|---|
| the governed job | `capacity.govern()`, the first act of every entry point of governed work (the gate, `hold_check`, the probe, the self-tests' runner, `pipeline run`, `hold`): a named Windows Job object (`process_job.bind_governed`) whose PRIORITY_CLASS limit holds every member at BelowNormal (a member that asks for Normal stays BelowNormal) under a CPU hard cap of the budget's share of the host; POSIX, niceness 10. The job grants breakaway, so `detached.py` still starts a process outside it; such a process is not in the job its environment names (`process_job.in_job_named`) and governs itself again |
| the classes | `capacity.CLASSES`, one table: `gate`, `probe` and `exclusive` hold the gate pool (one slot; one slot served first; every slot), `check` the check pool, `run` the run pool, `agent` the agent pool. `capacity.hold(class, label)` governs the process and waits in the class's pool; under every class each leaf child holds a slot of the child budget |
| the caps | gate 2 and check 2 (the recorded decisions of `DESIGN-test-build-ci.md` 3.14.6); run 2 (a targeted run is a build and its hosts, the check pool's measured shape); agent 4 (two for each gate slot, so one agent codes while another's work is validated); the child budget the host's budget. Each is a pool setting (`capacity.py set-<pool>-cap`, `clear`) with its coded default |
| the child budget's cap | the slot directory's `cap` file, which `govern` writes as the host's budget when it has none, so the Python and C# holders read one cap (`capacity.ensure_child_cap`, `tests/_shared/ChildSlotPool.cs`) |
| `pipeline run` | `python scripts/pipeline/cli.py run` with `--cases` (each `<target>[:<filter>]` or `selftest:<path>`), `--build`, `-- <command>` and `--repeat N`: governs, holds a run slot, runs each step in it, and prints `=== PIPELINE RUN: GREEN` or `RED`. A test case runs in the environment every test host starts in (`test_population.test_host_env`, the gate's), and a filtered one is first held to the population guard a settler's filter is held to (`filter_population.refusal`): a term that names no test of the project is RED before any step runs |
| `pipeline gate` | `python scripts/pipeline/cli.py gate [--worktree <path>] [--base <sha>]`: governs, runs the worktree's own `scripts/gate.py` in it (detached and followed to its verdict, as `build-local` did), and returns the gate's exit code; the gate's build and test hosts hold a slot of the `gate` class (`gate_host.Host.take_slot` is `capacity.hold("gate", …)`). The verb is the gate's one door for a session: the rule below keeps refusing `build-local.ps1` and `gate.py` at a tool call |
| the PreToolUse rule | `scripts/hooks/forbidden_commands.py` rule 4 refuses what `scripts/pipeline/run_rule.py` `refused` names (`dotnet` with `build`, `test`, `msbuild`, `run`, `publish`, `pack`, `vstest` or `watch`, MSBuild, the VSTest console, `build-local.ps1`, `gate.py`, `linux-gate.sh`, `harness/run.py`, `self_tests.py`), at the command position only; `pipeline run` refuses the same after `--` |

**Measured: the host and the owner's reserve.** This host has 32 logical processors (an i9-13900K: 8 performance cores
with two threads each and 16 efficiency cores, 24 cores) and 127.7 GB of RAM. Sampled over 2 s five times with two gates
and their test hosts running, the host read 99.8 % busy on average; over 5 s the pipeline's own processes at BelowNormal
(four test hosts 11.7 processors, eleven Python processes 5.9, ten `dotnet` 0.7) took about 18 processors, the processes
at Normal about 2.2 (the owner's interactive programs about 1.2 of them). A gate alone saturates the host (3.11.3: 32
processors at 100 %), so the reserve cannot come from what the pipeline leaves idle. The reserve is **8 logical
processors** (`capacity.OWNER_RESERVE_PROCESSORS`): four times the owner's measured interactive use, a quarter of the
host, which keeps the reserve's worth of processors out of every governed job (its hard cap is 24 of 32, 75 %) and of the
child budget (24 slots), and sizes the self-tests' runner's places (`self_tests.BUDGET_CAP`). A CI runner keeps no
reserve (`capacity.owner_reserve`: no owner works at a GitHub Actions runner, `GITHUB_ACTIONS=true`), so a 4-processor
runner's budget is its 4. BelowNormal keeps the owner's Normal work ahead of the pipeline's within the budget besides. A
CPU hard cap bounds each governed job, not their sum: two governed trees can together use the whole host, and the child
budget and the class caps are what bound the sum.

### 5.7 One door to git

Every git command of the live tools goes through `scripts/pipeline/git.py`: one runner (`git.run`, with `git.answer` for a
question whose "no" is git's non-zero exit and `git.popen` for a long-lived batch process), its flags, its timeout
(`TIMEOUT_S` unless the caller bounds the command; past it git and every process it started are killed), its typed error
(`GitError`: the argv, the directory, the exit code, both streams, `timed_out`) and its lock rule. A PowerShell or shell
script reaches it as `python scripts/pipeline/git.py <git arguments>`, which keeps git's streams and exit code. A writer
that may meet another process's `index.lock` names its `lock_waits`, and the door re-runs it after each. The directory a
caller names (`cwd`) reaches git as `-C <cwd>`, never as the child's working directory: a worktree removed under a
reader is git's own exit 128 in the answer, never a process that could not start, so a reader of a vanishing worktree
needs no runner of its own. `git.popen`'s stderr is this process's: a batch reader's git errors reach its console.
A seam a self-test replaces is the door with its arguments bound (`functools.partial(git.run, cwd=..., check=False)`),
and a module that reads git's answer in its own shape reads the finished process (`train.said`), never forwards its
arguments.

**A read takes no lock.** Every command runs with `--no-optional-locks` (`GIT_OPTIONAL_LOCKS=0`), which keeps `status` off
the index. The flag is not enough for a diff (measured on git 2.56.1): a work-tree `git diff` with stale stat information,
and `describe --dirty` on every run, rewrite the index with or without it, and `-c diff.autoRefreshIndex=false` keeps diff
off the index only by answering wrong (`--name-only` then lists every stat-stale file). So the door runs a work-tree diff
and `describe --dirty` against a private copy of the index (`GIT_INDEX_FILE`; the copy keeps the index's own time, git's
racy-git reference): git's refresh writes only the copy, the answer is git's own, and the repository's `index.lock` is
neither created nor waited on. A diff that reads no work tree (two revisions, `--cached`, `--no-index`) runs with
`diff.autoRefreshIndex=false`. `scripts/selftests/pipeline/git/test_lock_rule.py` holds it against a real repository:
with another process's `index.lock` held every read verb succeeds, answers as git does and leaves the lock; with every
entry's stat information stale every read leaves the index file as it was; a control shows git itself writing the index
in those states.

**The door is held.** `scripts/selftests/pipeline/git/test_door.py` reads every live tool (`live_tools.tracked`) and refuses
a git process started outside the door in Python (a git argv or command string handed to a spawn call, `which("git")`, a
function forwarding its arguments to the door as a private runner), shell (git at a command position) and PowerShell,
outside its allow-list, each entry with its reason; an entry whose file starts no git process is refused too. The C# test
helpers (`tests/_shared/`) call git only through their language's one named runner, held the same way. Not yet built:
the seven test files that start git directly (`TrackedTree.cs`, `StagedRepository.cs`,
`ChildSlotCrossLanguageTests.cs`, `RotatingRealRuns.cs`, `StreamPumpDriftTests.cs`, `TrackedTreeHandedListDriftTests.cs`,
`LiveProcessTests.cs`) still construct `ProcessStartInfo("git")`; the runner and its RepoDrift test are the remaining
item of this section.

### 5.8 Agents

An agent (implementer, finisher, reviewer, examiner) is dispatched for a subject as a job: it runs as the subject's account
(5.9), in that subject's worktree under its lease, inside its job object (5.6), with the model tier of `model_rules.json`, and
returns a commit and a report. The report is prose and a result file; every field the pipeline decides by (head, verdict,
review stamp) the pipeline derives itself (rule 7). The job step supervises jobs as `DESIGN-landing-pipeline.md` 8 has it
(moved here): a job has a deadline and a context cap; a job past its deadline is ended; a dead job's worktree keeps its commits
and its subject re-enters the stage that dispatched it, which resumes from the job's last commit with a fresh agent. A job
started by a session outside the pipeline is not supervised by it; its branch reaches the survey (5.1).

### 5.9 Accounts, quota and models

| Rule | Mechanism |
|---|---|
| A subject has one owning account | `owner.py` reads it (the report's `**account:**`, or the claim record); a subject it cannot read is OWNER UNKNOWN and held |
| Account 2 owns 1985 work | a subject whose branch is `suite85-*` or whose closed note carries `editions: [1985]` is account 2's; the `claim` verb refuses to move it to account 1 |
| Each account runs its own subjects start to finish | every job of a subject runs with the owning account's environment (`account_env`, `CLAUDE_CONFIG_DIR`); a train holds one account's members, so its attribution, finishers and reviews spend that account's quota |
| An account above the borrow-0 line starts no worker, fleet or landing | before every dispatch and every land step, the quota decision of `budget.py` at borrow 0, with the owner's grant record (`budget.GRANTS`; `DESIGN-landing-pipeline.md` 9.5, moved here); above the line the account's subjects are held as QUOTA, journaled, shown on the health line; validation, which spends no quota, continues |
| A Mythos or Fable dispatch needs the owner's approval for that dispatch | the dispatch step refuses a Mythos or Fable tier unless `<coord>/model-approvals.jsonl` holds an approval naming that job, quoting the owner's words; an approval is consumed by the one dispatch it names |
| An alert goes to the account that owns the subject | `owner.alert_lane` is the one writer of every alert |

The pipeline's own subjects (a key-defect note, a bypass import) are owned by the account whose process runs the pipeline.

### 5.10 The process

| Duty | Mechanism |
|---|---|
| one process per coordination directory | the process lock in the coordination directory; a second process refuses to start and names the holder; a process on another host or a cloud session has no coordination directory and runs none |
| start and restart | ONE starter, `pipeline ensure`, called by the session-start hook, the logon task and the host's scheduled task (`DESIGN-orchestrator-loop.md` 10a, moved here); it starts the process when none holds the lock |
| stop | `pipeline stop [--account A] --why` writes the stop record; the process then observes and acts on nothing in that scope, and the health line shows it |
| a lane failure stops the line | the breaker: a step that raises the same typed error on three cycles, or any BYPASS, stops the step, journals FAULT and alerts the operator's account; compiler subjects wait, pipeline-kind subjects continue in safe mode (5.11) |
| the journal | every step's start, end and effect is a journal event; the health line prints faults, holds, overdue duties, BYPASS events, the governor's use and the per-validation record (cases run, carried and sampled, minutes), kept in the coordination directory without a retention limit |

### 5.11 Changes to the pipeline itself

The pipeline lands its own changes by the one path; nothing lands beside it.

- **The process runs from an adopted copy**, never from a working tree: a checkout of a `main` commit under
  `<coord>/pipeline/run/<sha>` (the adoption of `DESIGN-orchestrator-loop.md` 4.10, moved here). Adoption is a journaled step:
  after a landing that changes pipeline code, the process checks out the new copy, runs its health check (fold every journal,
  plan one cycle without acting, its self-tests) and switches only when it passes; it keeps the previous copy as last-good.
- **A pipeline-kind subject** (a diff under `scripts/pipeline/`, the hooks, the key code) is validated uncarried: its
  self-tests, the replay harness (`DESIGN-landing-pipeline.md` 11, moved here) and a comparison of its decisions with the
  running copy's on the journals of the last day.
- **Safe mode** is the one path with its optimizations off: no train (the subject lands alone), no carry (the floor keys run
  whole), review as usual, the same enqueue module. The breaker puts the process in safe mode; in safe mode only pipeline-kind
  and `main-fix` subjects move. A fault that began at an adoption falls back to the last-good copy first.
- **The wedge procedure.** When safe mode itself cannot land, the line is stopped and the operator's account receives one
  alert naming the fault. The fix is a pipeline-kind subject; the operator runs `pipeline ensure --copy <sha>` to start the
  process from the last copy whose safe mode works, and that copy lands the fix. A merge made any other way is a BYPASS and is
  shown as one.

## 6. The duty registry

Each duty of `scripts/pipeline/duties-before.json` and its owner in this design. A step owner begins with its identifier, an
entry of `STEPS` in `scripts/pipeline/duties.py` (the stages and steps of 5.1 to 5.11, each with the build step of section 8
that builds it); "retired" gives the reason. An effect has one owner: S15 is retired because a stalled pipeline job is a job
past its deadline (S06), and L18's commits past a landed head are the survey's (L01), leaving L18 the dead job.

| Id | Duty | Owner kind | Owner |
|---|---|---|---|
| S01 | one supervisor per coordination directory | step | `process-lock`: process lock (5.10) |
| S02 | honour the stop files | step | `stop` record (5.10) |
| S03 | circuit breaker | step | `breaker` (5.10) |
| S04 | quota hold | step | `quota` decision before every dispatch and land (5.9) |
| S05 | checkpoint the running unit | retired | no units; a job's state is its commits and journal (5.8) |
| S06 | context and time caps | step | `job` step: deadline and context cap (5.8) |
| S07 | the unit handoff | retired | no units; the report is the job's output (5.8) |
| S08 | record each step | step | `journal` (5.10) |
| S09 | follow `main`, adopt the merged scripts | step | `adoption` (5.11) |
| S10 | keep the process running | step | `ensure`: `pipeline ensure`, one starter (5.10) |
| S11 | apply the operator steer | retired | the hand verbs replace the steer file (5.1) |
| S12 | publish an owner question | outside | the mailbox (`DESIGN-orchestrator-loop.md` 15); the alert step writes it |
| S13 | ask about held branches | step | `alert`: the hold verb's deadline: an overdue hold alerts its account (5.1, 5.9) |
| S14 | progress line and group sizes | step | `health` line and the per-validation record (5.10) |
| S15 | detect a stalled fleet | retired | a stalled pipeline job is a job past its deadline, ended by S06; a session's fleet is not the pipeline's, and its branches reach the survey (L01) |
| S16 | remove landed and shelved worktrees and branches | step | `after-landing` prune, by containment (5.1) |
| S17 | announce LEDGER PUBLISH OWED | step | `health` line overdue check of S19 |
| S18 | render the ledger | step | `after-landing` |
| S19 | publish the ledger artifact | person | the operator, `pipeline ledger publish`; overdue on the health line |
| S20 | reap a dry run, synthesize a leftover checkpoint | retired | no units |
| S21 | campaign alternation | outside | the wave planner (`DESIGN-orchestrator-loop.md` 9.1) |
| S22 | keep the test shard weights current | step | `after-landing`: a shard report reading STALE regenerates the weights from that run's timings and submits them as a pipeline-kind subject |
| W01 | plan the next wave | outside | the wave planner (`DESIGN-orchestrator-loop.md` 9), run by the session |
| W02 | dispatch the wave and its stall watch | outside | the session's workflow; its branches reach the survey (5.1) |
| W03 | record each non-DONE reason | outside | the session (`DESIGN-orchestrator-loop.md` 9); a pipeline job's end is journaled by the job step |
| W04 | hand finished work on | step | `submit`; the survey (5.1) |
| W05 | decide PARKED and DECISION rows | person | the operator through `hold`, `release`, `abandon`; the hold's deadline is overdue on the health line |
| W06 | inventory ratchet | step | `validate`: `inventory_ratchet.py` is an audit case keyed on the inventory |
| L01 | survey every branch | step | `survey` (5.1) |
| L02 | stamp READY at the head | step | `validate`: the verdict at H is the record (5.4) |
| L03 | plan and build trains | step | `integrate` |
| L04 | gate a train and read its verdict | step | `integrate` |
| L05 | attribute a red train | step | `integrate`: probe against the base (rule 3) |
| L06 | re-observe a gate with no verdict | step | `validate` (rule 2) |
| L07 | release a train hold | person | `pipeline release`; overdue at the hold's deadline |
| L08 | MAIN RED | step | `integrate`: `main-fix` priority, every other train held (5.1) |
| L09 | launch a landing | step | `land` |
| L10 | watch the queue, re-queue INFRA once | step | `land`: merge-group watch (5.1) |
| L11 | journal bounces, close shelved trains | step | `land` |
| L12 | reap dead attempts | step | `land`: an attempt is a journal event, never a process to reap |
| L13 | review a branch | step | `review` (5.1) |
| L14 | conflict and refusal finishers | step | `finisher`: the finisher triggers (5.1): a conflict at integrate or land, a landing check's refusal |
| L15 | findings finisher | step | `finisher`: the finisher triggers (5.1): review findings |
| L16 | bounce finisher | step | `finisher`: the finisher triggers (5.1): a merge-group red classified as the change's |
| L17 | turned-back finisher | step | `finisher`: the finisher triggers (5.1): a turned-back review |
| L18 | resume a dead job | step | `job`: a dead job's subject re-enters the stage that dispatched it (5.8); commits past a landed head are a branch the survey submits (5.1) |
| L19 | hold, release, abandon | person | the hand verbs (5.1) |
| L20 | finishers for STOPPED exits 3, 5, 11, 14 | retired | those exits exist only for a hand `enqueue.py land`; each land failure is a typed error with its finisher or hold (5.1) |
| L21 | hand-dispatch a reviewer | retired | review is a stage (5.1) |
| L22 | collect review-lane holds | retired | review is a stage; a hold is a fold state (5.4) |
| L23 | collect attempts | step | `after-landing` |
| L24 | file the leads of landed reports | step | `after-landing`: one examiner per landed train with leads |
| L25 | re-arm a branch | person | `pipeline re-arm` |
| L26 | clear a halt | person | `pipeline release` on the fault record; the breaker's fault is overdue on the health line |
| L27 | abandon with a record | person | `pipeline abandon` |
| L28 | BOUNCED with no red | step | `land`: classify, re-queue once, then hold and alert (5.1) |
| L29 | complete the landing measurement | step | `after-landing` |
| L30 | record every hand command | step | `verbs`: every verb is a journal event (5.1) |
| L31 | the lone wait | step | `integrate`: the lone wait bound (`DESIGN-orchestrator-loop.md` 17, moved here) |
| L32 | read a subject's account | step | `owner`: `owner.py` (5.9) |
| L33 | claim for an account | person | `pipeline claim` (5.9) |
| L34 | alert the owning account | step | `alert`: `owner.alert_lane` (5.9) |
| L35 | grant quota | person | the owner's words, recorded by `budget.record_grant` (5.9) |
| L36 | one lease per worktree | step | `lease`: the lease (5.5) |
| E01 | run the session probe at start | outside | the SessionStart hook and `session-start` skill |
| E02 | read `work.py next` and pick the work | outside | the session (CLAUDE.md, Start here) |
| E03 | before a session ends, update notes, plan section 0, DEVLOG | outside | the session (CLAUDE.md, Start here) |
| E04 | read each unit's handoff | retired | no units |
| E05 | the comprehensive battery per landing batch | step | `nightly-read`: the nightly (5.2) runs the battery's jobs every day; the pipeline's nightly-read step reads it |
| E06 | act on the probe's remedies | outside | the session |
| E07 | arm the mailbox watcher, read the inbox | outside | the session (`DESIGN-orchestrator-loop.md` 15) |
| E08 | allocate ids from `alloc.py` | outside | `alloc.py` (`DESIGN-orchestrator-loop.md` 6), its drift test |
| E09 | number the DEVLOG entry at landing | step | `land`: one stamped entry per landing (5.1) |

Counts: 44 step, 9 person, 11 outside, 9 retired. `scripts/pipeline/duties.json` is this table in data, with each duty's
trigger, effect, deadline and overdue check. `duties-before.json` stays: it is the measured inventory section 3 cites, and
the registry's rules refuse any id of it the registry neither maps nor retires. `python scripts/pipeline/duties.py check`
holds the data to this table (every id, kind, step identifier and the counts) and to each outside owner's section; the
registry's self-test holds every rule of 5.3 over `duties.json` and refuses each break of them.

## 7. The failure classes this design excludes

| Failure class | The mechanism that excludes it |
|---|---|
| a read of a worktree takes `index.lock` beside a writer | 5.7 |
| one member landed by two trains; a landed branch gated again; a branch with nothing to land gated | 5.4 one fold; 5.1 only the pipeline builds trains |
| an agent refused by its own harness lock; a fixture leaving a lease on a real worktree; a dead holder read as alive | 5.5 |
| work at Normal priority outside every bound; a repro saturating the host; a build beside the exclusive stage | 5.6 |
| a duty dropped when a component is replaced | 5.3, section 6 |
| a change landed with no review or no validation | 5.1 stages; a merge by another door is a seen BYPASS |
| validation re-run on work a fix could not affect | 5.2 |
| a wrong key carrying a red | 5.2 floor, carry rule, sampling, nightly, KEY DEFECT |
| commits lost by a prune after a landing | 5.1 landed at the carried head; prune by containment |
| committed work never submitted | 5.1 survey |
| a wedged pipeline that cannot land its own fix | 5.11 |
| an account's quota spent on another account's work; a Mythos dispatch without approval | 5.9 |

## 8. The build on the branch, in order

Each step lands on `pipeline-redesign` with its tests; nothing reaches `main` before section 9.

1. The registry: `duties.json` from section 6, `scripts/pipeline/duties.py`, its test.
2. The git door (5.7): the runner, `--no-optional-locks` reads and their self-test, the drift test over every language; every
   caller moved.
3. The governor (5.6): the classes, job objects, `pipeline run`, the PreToolUse rule.
4. The subject journal and its one fold (5.4); every reader moved; the drift test.
5. The lease model (5.5), the holder record.
6. Input keys and impact (5.2): the key parts, the per-observation store and its carry rule, impact from a diff, the
   Conformance capture, attribution by probe, sampling, the nightly's uncarried job and the nightly-read step, KEY DEFECT.
   Measured on the recorded gates of kb/Work PB7203's repeated-work addendum and the replay of section 9 before it is
   trusted.
7. Accounts, quota and models (5.9); the job step (5.8).
8. The one path (5.1): `pipeline submit`, the stages, review classes, priority, finisher triggers, the land step's re-keying,
   the after-landing stage, the survey, detection, the hand verbs; the guard hook's new refusals (a `pipeline gate` outside
   the validate stage among them); the agents' instructions and
   templates rewritten to end at a commit and a report.
9. The process (5.10) and self-landing (5.11): one process per coordination directory, `pipeline ensure`, stop, breaker,
   adoption, safe mode.
10. The import of in-flight state and the cutover (section 9).

### 8.1 Until the switch-over

`main` keeps its pipeline. A lane fault on `main` that blocks landing is fixed on `main` through that pipeline (its land lane,
never a hand `enqueue.py land`) and the same fix is mirrored on the branch; any other lane fault is filed naming the section
here that excludes it and fixed only on the branch. The duties the old pipeline leaves unowned are held by hand by the
operator once a day until the switch-over: L23 collect attempts, L24 file leads, S16 prune, S18 and S19 the ledger. The
observe mode of section 9 runs no gate of its own.

## 9. The switch-over

**Observe mode.** The new process runs beside the live lanes in its `observe` class: it imports their state every cycle,
computes keys, impact and every decision, and reads the old gates' per-case results; it runs no gate and dispatches no agent.
It runs at least one full day and at least 10 trains and 20 submissions. **Go** needs all of:

| Figure | Go |
|---|---|
| reds of the old gates the new impact would not have run | 0 |
| carried cases whose old observed result at that head differs from the carried result | 0 |
| replay harness over kb/Work PB7203's incidents, the lane-replay history, the five reds 3.13 cites and the 48-verdict sample | GREEN, every red selected |
| subjects whose fold state disagrees with the old lanes' state, less the disagreements the incidents explain | 0 |
| overdue duties on the new health line not also overdue in the old | 0 |
| MAIN RED standing, a train in the merge queue, a held fault | none |

**The cutover, in order.**
1. The cutover branch is submitted to the old pipeline like any branch. It carries the deletions and moves of section 10, the
   updated citers, and the retargeted entry points (the session-start hook, `autostart.ps1`, the scheduled task call
   `pipeline ensure`).
2. Drain: the old pipeline plans no new train; trains in flight finish (land or go red); jobs in flight finish or reach
   their deadline; their worktrees and commits stay.
3. The owner is told, and `main` is tagged `pipeline-cutover-base`. The pipeline's GitHub App (5.1) is installed on the
   repository, and its id and key are in the new process's configuration; the cutover does not start without them.
4. The old land lane queues the cutover pull request. Once it is in the merge queue, the operator writes the old pipeline's
   STOP and stops `landing_driver.py`, so it never adopts the new `main`.
5. The merge group lands it. A bounce leaves `main` unchanged: the operator restarts the old driver, which handles it as any
   bounce, and the cutover resumes at step 4.
6. `pipeline ensure` starts the new process from the new `main`. Its first step is `pipeline import`: every branch with
   commits not on `main`, every READY report (a submission, validated anew by keys), every hold and abandon record, every
   live job and its lease, the grant record and the claims become journal entries. The import has a self-test over a copy of
   the coordination directory. Once the import has run, it deletes the old stores the one store replaced
   (`<git common dir>/cobol-build-store/`, with its `conformance-cases/` and `conformance-captures/`), which only the old
   pipeline wrote; the store ref stays, written now from the one store (5.2).
7. Once the new process has posted `pipeline/admitted` on one queued head, `ruleset.py apply --owner-go`, quoting the
   owner's decision, adds the check to the ruleset with the App as its source, and `ruleset.py check` confirms it. Before this step the old lanes' pull requests
   would have no way to pass it.

**Rollback.** The revert of the cutover merge is a pipeline-kind subject, and the ruleset's check is removed first when
the old driver must land it; the new pipeline lands it in safe mode. When it
cannot, a recorded decision runs the old driver from an adopted copy at `pipeline-cutover-base`, which lands the revert as its
first act; the merges in between stay on `main`, and the old survey reads them from git.

## 10. The documents at the switch-over

Each section of the three documents the pipeline touches: **stays** in its document, **moves** here (its standing text is
written into the section named, and the old section is deleted), or is **deleted** (superseded here, or history). Neither
document is renamed: each gets a scope line naming what it covers.

**`DESIGN-landing-pipeline.md`** (the verdict mechanisms):

| Section | Disposition |
|---|---|
| 0, 0.1 what is built, what is left | deleted (status; the work register is kb/Work) |
| 1 measured basis | deleted (kb/Work PB7203 and the DEVLOG carry it) |
| 2 rules | stays |
| 3, 3.1, 3.2, 3.3 the gate's observation and verdict | stays |
| 4, 4.1 attribution, MAIN RED | stays |
| 5, 5.1 to 5.4 drift stage, READY, settlers, no scalar in a pin | stays, except 5.2 READY: deleted (the verdict at H, 5.4) |
| 6, 6.1 train shape, lone wait | moves to 5.1 integrate |
| 6.2 hand integration | deleted (no hand door) |
| 7.1 to 7.4 the train lane's state machine | deleted (the fold, 5.4) |
| 7.5 the rule of evidence | stays |
| 8, 8.1 to 8.4 jobs | moves to 5.8; 8.4 retired store deleted |
| 9.1 lease | moves to 5.5 |
| 9.2 observe while unable to act; 9.3 tick lock | deleted (5.9 holds, 5.10 stop) |
| 9.4 one driver every account | moves to 5.9, 5.10 |
| 9.5 quota grant | moves to 5.9 |
| 9.6 a read takes no lock | moves to 5.7 |
| 10, 10.1 observability | moves to 5.10 |
| 11 replay harness | moves to 5.11 |
| 12 workstreams | deleted (history) |

**`DESIGN-orchestrator-loop.md`** (the planner, allocator, accounts, mailbox, the scripts' structure):

| Section | Disposition |
|---|---|
| 1 why this shape; 3, 3.1, 3.2 units; 4, 4.1 to 4.3, 4.5, 4.8 supervisor | deleted (the loop is retired) |
| 2 components | stays, trimmed to the components that remain |
| 2.1 two accounts | stays (this design's 5.9 cites it) |
| 4.4 waiting out a quota hold | moves to 5.9 |
| 4.6 scoped stop files | moves to 5.10 |
| 4.7 the merge queue orders `main` | moves to 5.1 land |
| 4.9, 4.9.1, 4.9.2 the lanes and the driver | deleted (5.1, 5.10) |
| 4.10 adoption | moves to 5.11 |
| 5, 5.1 handoff | deleted (no units) |
| 6 allocator; 7 ratchet; 8 budget estimator; 9, 9.1, 9.2 wave planner | stays |
| 10 built and not built | deleted (status) |
| 10a starting at logon | moves to 5.10 |
| 10b starting an attended session | stays |
| 11 open decisions | each pipeline question moves to section 11 here or is deleted; the rest stay |
| 12 tests and CI; 13, 13.1, 13.2 watching agents; 15 mailbox; 18 flow numbers | stays |
| 14 publishing the ledger | moves to 5.1 after-landing |
| 16, 16.1 to 16.5, 16.8 to 16.11, 16.13 scripts' structure | stays |
| 16.6 `enqueue.py`, 16.7 `land_lane.py`, 16.12 `inert_lane.py` modules | deleted (the modules are replaced by `scripts/pipeline/`) |
| 17 trains, grouping by cost | moves to 5.1 integrate |

**`DESIGN-test-build-ci.md`**:

| Section | Disposition |
|---|---|
| 1.4a the nightly | stays, with the uncarried job of 5.2 added |
| 3.12 compiled-program cache | stays |
| 3.13 the population is the selection | deleted (overturned by 5.2) |
| 3.14.1 the whole-population contract | deleted (5.2) |
| 3.14.2 to 3.14.5, 3.14.10 to 3.14.12, 3.14.15 to 3.14.17 | stays |
| 3.14.6 the gate cap | moves to 5.6 |
| 3.14.13 the growth trigger | the trigger is deleted; the program differential stays as the Conformance family's key |
| 3.14.14 the store's transport and the merge group's plan | stays (the floor net of 5.2), with the per-case records added |
| 3.17.1 to 3.17.3, 3.17.5 the landing contract, the gate driver's one mode, the loop's units | deleted (5.1) |
| 3.17.4 conflict-free landing files; 3.17.6 CI and repository settings | stays (3.17.6 records the server-check answer) |
| 3.17.8 drift tests that pin the design | moves here with the drift tests of 5.1 to 5.7 |
| 3.18 inert lane | stays (the notes kind's validation and review class) |

**The citers.** `git grep -l` counts the files outside `kb/` and `DEVLOG/` that cite the documents: 121 cite
`DESIGN-landing-pipeline`, 109 `DESIGN-orchestrator-loop`, 150 `DESIGN-test-build-ci` (77 of them 3.13, 3.14 or 3.17). The
switch-over change updates every citation of a deleted or moved section in those files (scripts, self-tests, drift tests,
`tests/_shared`, skills, agents, the docs) to its new home, and `docs/DOC_INDEX.md` names this document. Open kb/Work notes
that cite a moved section as a current mechanism are updated; closed notes and the DEVLOG are history and keep their text.

## 11. What is measured before it is decided

- The agent pool's cap against the agents' measured use, once the job step (5.8) dispatches agents through it; the
  owner's reserve is measured in 5.6.
- The carry rate each family's key reaches, the sampling rate that finds a seeded key defect within one day, and the keys the
  nightly finds wrong.
- The per-case capture's cost on a GitHub runner and the Linux carry rate, before the merge group carries per case.
- Whether a notes kind needs a reviewer beyond the mechanical check: from the review record of findings on notes changes.
