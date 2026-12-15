# DESIGN — The pipeline: every change from commit to `main`, one path, proportional validation

Status: DESIGN, built on branch `pipeline-redesign` and switched over in ONE integration to `main` (owner decision:
"make all the changes in one branch, test, then integrate once to main to switch over"). Until that
integration, `main` runs the pipeline of `DESIGN-landing-pipeline.md` and `DESIGN-orchestrator-loop.md` unchanged, and its
lane code takes no change. At the switch-over this document replaces `DESIGN-landing-pipeline.md`,
`DESIGN-orchestrator-loop.md` and `DESIGN-test-build-ci.md` sections 3.13, 3.14 and 3.17, which are deleted in the same
change, and `docs/DOC_INDEX.md` names this document. The decision and its measurement are kb/Work PB7203.

## 1. Why this document exists

The pipeline it replaces was designed from one measurement, the gate-hours its trains wasted, and grew by one section per
incident. It never listed its duties, never ruled out a second path to `main`, and ran the whole population on every change.
This document starts from what the pipeline must do, gives every duty one owner, and makes every bypass impossible by
construction. A failure of the pipeline is answered here, in the design, never by a patch beside it (owner decision, kb/Work
PB7203, which carries the measurement and the incidents behind every section).

## 2. The requirements

The owner's words are the requirements; every mechanism below is derived from them, and each names the requirement it serves.

- **R1. One path.** "I don't see why/how code should ever bypass anything. We have a pipeline process for integrating and
  validating changes. We should be it." Every change, a compiler fix, lane code, a note or a document, enters the pipeline
  the same way and reaches `main` only through it. No agent, script or session gates, stamps, trains or lands anything by
  another door.
- **R2. Proportional validation.** "The pipeline should be designed to be so efficient, no extraneous and repeated work is
  done after finding a problem and fixing it, and submitting the fix. Not all, in fact, likely very few, fixes found during a
  build require a full end to end suite run." What runs is derived from what the change can affect. After a red, the fix is
  validated by what failed plus what the fix touches, never by the whole population again.
- **R3. Top down, one owner per duty.** Every duty the pipeline owes has exactly one owner, a trigger, a deadline and a check
  that reports it overdue. A duty with no owner or two owners cannot be declared (the registry refuses it).
- **R4. Correctness of the verdict.** The rules that made the gate's verdict trustworthy stand (section 4): a verdict needs an
  observation, a red names a member only against a control, and a carried result hides no red.
- **R5. The host is shared.** The owner works on the machine the pipeline runs on. Every process the pipeline or its agents
  start draws from one budget at a lowered priority; nothing saturates the host.
- **R6. Decade-supportable.** One mechanism per job, typed state, no shims, and a drift test for each structural rule
  (CLAUDE.md rules 4 and 5).

## 3. The measured basis

The measurement is kb/Work PB7203's (its addenda carry the inventory, the entry paths and the repeated work). What it found,
and what each finding asks of this design:

| Finding | Asks |
|---|---|
| 72 duties: 28 owned and checked, 7 owned with no check, 20 owned by nobody once the loop was retired, 17 done by hand, 13 with two owners | 5.3: a registry of duties that refuses one with no owner or two |
| 11 distinct paths to `main`; most merges by hand; most hand merges with no branch review | 5.1: one path |
| the state of a branch decided by 13 functions ("landed"), 13 ("carried"), 10 (READY), 9 ("finished") | 5.4: one fold |
| a worktree held by a lease, 13 other lock files, the agent harness's lock and the operator's hold | 5.5: one lease model |
| the host bounded for gates and checks only; agents' own commands and fleets unbounded | 5.6: one budget |
| about 42 private git runners; 80 files call git | 5.7: one door to git |
| a report's leads with no owner; a report's state with two writers | 5.1 after-landing, 5.8 |
| tens of gate-hours a fortnight re-running work a fix could not affect: bisection by whole-population subsets, whole Conformance runs after reds outside it, passed audits run again | 5.2: input keys and re-runs by impact |

## 4. What stands

These rules of the design in force are kept as written; they are about the verdict, not the path: a verdict needs an
observation (a non-observation is UNJUDGED, never red); the unit of re-observation is the case; a red names a member only
against a control at the base; the journal is the state and every effect is an `ensure`; the lane writes what the lane reads.
The gate's observers (the process-tree owner, the tracked-file list, the hang watchdog), the settlers, the preflight's cheap
reds first, the inert lane and the merge queue as the first run of the merged tree stand as mechanisms the stages below call.

## 5. The architecture

### 5.1 One path (R1)

A change has one life: **submit → validate → integrate → land → after-landing**. Each stage is a step of ONE process, the
pipeline, which owns every duty of section 6.

- **Submit** is the only door: `pipeline submit <branch> --report <file>` (an agent or a person). It records a submission
  (branch, head, author account, kind, the report) in the pipeline's journal. Nothing else starts work on a branch: no
  `enqueue.py land` by hand or by an agent, no `--lane registrar|clerk|golden`, no `--solo`, no hand `train.py`, no hand
  gate whose record a landing reads. An agent's job ends at a commit and a report; it never gates, stamps, trains, reviews
  its own work or lands.
- **Kind decides scope, never path.** A notes-only change (kb/, DEVLOG/, *.md no test reads) is the inert kind: its
  validation is the audits its paths reach, and it travels the same stages (it may share a train; it needs no review when
  the design's review rule says so, recorded, not by a flag). A tooling change and a compiler change differ only in the
  impact their diff computes (section 5.2).
- **Integrate** batches submissions into a train of the members that are ready, validates the train by its impact, and
  queues it in GitHub's merge queue. A train that is red is attributed by probe against the base control (rule kept); the
  members it does not name ride the next train without re-validating what they already passed at the same keys.
- **After-landing** is a stage, not a courtesy: file the landed report's leads, close the note it closes, collect the
  attempt, prune the branch and its worktree, render the ledger, record the measurement. Each is a duty with an owner and a
  deadline (section 6); the train is not "done" until they are.
- **The hand verbs are the pipeline's own commands**, journaled: `pipeline hold|release|abandon|re-arm <subject> --why`. A
  person steers the pipeline; a person never performs a stage beside it. `enqueue.py`, `train.py` and `land_lane.py` keep
  no command a person can call that performs a stage.

The bypass is impossible by construction: the merge-queue enqueue is called by one module, which takes a train's journal
id; `scripts/hooks/forbidden_commands.py` refuses `gh pr merge`, `gh pr create` for a pipeline branch and any call of the
landing module outside the pipeline process; a drift test refuses a second caller of the enqueue function.

### 5.2 Validation proportional to the change (R2)

The unit of validation is the **case** (a test case, an audit, a self-test, a pin), and every case has an **input key**: the
digest of everything it reads. A case's result is stored at its key; a case whose key has a pass is carried, never run.
This is the program differential of `DESIGN-test-build-ci.md` 3.14.13 made the rule for every family instead of one theory
of the suite:

- **The key is what the case reads, not where the tree is.** A Conformance case reads its source, the compiler's emitted
  program for that source and the runtime it runs on: its key is the digest of the emitted program (IL and the runtime's
  identity), so a compiler change that emits the same program for a case carries it. A self-test reads its script's import
  closure and the files it opens (the self-test phase's reuse, 3.14.10, already keys this way). An audit reads its declared
  inputs. A unit test reads the assemblies of its project's closure; where that is too coarse, the test class declares
  the narrower inputs and a drift test holds the declaration to the code.
- **Impact is computed, never chosen.** From a diff the pipeline computes the changed keys and runs exactly the cases whose
  key changed or has no pass. Nobody picks a lane, a filter or a subset by hand.
- **After a red, the fix runs what failed plus what it touches.** The failed cases are re-run at the fix's keys; every case
  the fix's diff does not reach keeps its result. A re-gate is never a new whole run, and a train re-formed on a newer `main`
  re-runs only the cases whose keys `main`'s movement changed.
- **Attribution never re-runs the population.** A red is located by probing its failing cases at the base, then with each
  member (rule kept). Bisection by whole-population subsets is removed.
- **The whole population runs where a key could be wrong.** The keys are only as good as what they declare, so the nightly
  runs every case with no carry and compares: a case whose result differs from its carried result is a defect of the key
  (an input the key misses), filed and fixed in the key. The merge queue runs the impacted cases on Linux and Release, the
  configurations no local run covers, by the same keys.

This overturns `DESIGN-test-build-ci.md` 3.13 ("the population is the selection — the gate runs every case") and 3.17's
"one whole-population gate at the head" (owner decision, R2, kb/Work PB7203). The soundness those sections bought is kept by
the nightly's uncarried run and the key-defect rule, not by running everything on every change.

### 5.3 One owner per duty (R3)

The pipeline's duties are a registry in code (`scripts/pipeline/duties.py`): each duty has an id, its trigger, the one step
that performs it, a deadline and the check that reports it overdue. The process runs the steps; the health line prints every
overdue duty with its owner. The registry's drift test refuses a duty with no step, a step no duty names, and two duties
naming one effect. Retiring or replacing a component is a change to the registry first: a duty that loses its owner fails
the test in the same change.

### 5.4 One state of a subject

A subject (a submission, a train) has one journal and one fold that answers every question about it: submitted, validating,
validated at head H, in a train, queued, landed, nothing to land, held, abandoned, carried by another subject. Every reader
calls the fold; a drift test refuses any other function that derives these states from git, reports or files. "Nothing to
land" is one rule there (its diff against `main` is empty, or holds only entries `main` already carries), and a subject in a
landed train is landed whatever later merges did to its branch.

### 5.5 One owner of a worktree

A worktree has one lock, the pipeline's lease, and the lease model names every holder kind: the pipeline's own stages, an
agent working there (its harness's lock is read as that agent's, by worktree identity and process ancestry), and the
operator's hold. A self-test writes locks only under its scratch directory. A read takes no lock (section 5.7).

### 5.6 One budget for the host (R5)

Every process the pipeline starts, and every command an agent runs through the pipeline's tools, takes capacity from one
governor (`scripts/pipeline/capacity.py`) and starts at BelowNormal priority: gates, checks, probes, the agents' own
targeted tests and any reproduction or stress run (an agent runs those only through `pipeline run --cases ...`, which the
governor bounds). The governor's cap is the host's cores less the owner's reserve, measured, and the health line prints its
use. The gate slots and the check pool become classes of the one governor.

### 5.7 One door to git

Every git command of the scripts goes through `scripts/pipeline/git.py` (one runner: its flags, its timeout, its error type,
its lock rules: a read never takes the index lock, including a work-tree diff, which reads through a temporary index or
`--no-index` comparisons, whichever the measurement shows writes nothing). A drift test refuses `subprocess` git anywhere else under `scripts/`.

### 5.8 Agents

An agent (implementer, finisher, reviewer, examiner) is dispatched by the pipeline for a subject, works in that subject's
worktree under its lease, and returns a commit and a report. The report is prose and a result file; every field the pipeline
decides by (head, gate line, review stamp, READY) the pipeline derives itself (rule kept). A report's leads are filed by the
after-landing stage (5.1), by one examiner agent per landed train with leads, deduplicated against kb/Work.

## 6. The duty registry at the switch-over

Every duty of the inventory (`scripts/pipeline/duties-before.json`, kb/Work PB7203's measurement, read only by step 1 and deleted when the registry replaces it) is mapped in `scripts/pipeline/duties.json` to its
owner in this design, or retired with the reason (a duty that existed only for a side door, such as the finishers of the exits
only a hand `enqueue.py land` produced, retires with the door). The mapping is built in step 1 of section 8 and is the
registry's seed; the registry's test holds the code to it.

## 7. The failure classes this design excludes

| Failure class | The mechanism that excludes it |
|---|---|
| a read of a worktree takes `index.lock` beside a writer | 5.7 |
| one member landed by two trains; a landed branch gated again; a branch with nothing to land gated | 5.4 one fold; 5.1 only the pipeline builds trains |
| an agent refused by its own harness lock; a test fixture leaving a lease on a real worktree | 5.5 |
| work at Normal priority outside every bound; a repro saturating the host | 5.6 |
| a duty dropped when a component is replaced | 5.3 |
| a change landed by a side door with no review or no validation | 5.1 |
| validation re-run on work a fix could not affect | 5.2 |

## 8. The build on the branch, in order

Each step lands on `pipeline-redesign` with its tests; nothing reaches `main` before step 9.

1. The registry: `duties.json` mapping all 72 duties (owner, retired with reason), `scripts/pipeline/duties.py`, its test.
2. The git door (5.7) and its drift test; every caller moved.
3. The governor (5.6); gate slots and the check pool as its classes; `pipeline run`.
4. The subject journal and its one fold (5.4); every reader moved; the drift test.
5. The lease model (5.5).
6. Input keys and impact (5.2): the key of each family, the result store, impact from a diff, re-run after red by keys,
   attribution by probe only; the nightly's uncarried run and the key-defect rule. Measured on the recorded gates of
   `pipeline/repeated_work.md` before it is trusted.
7. The one path (5.1): `pipeline submit`, the stages, the after-landing stage, the hand verbs; the removal of every side
   door with its guard; the agents' instructions and templates rewritten to end at a commit and a report.
8. The process: one pipeline process per host running the registry's steps (the driver's successor), its health line.
9. **Validation, then the switch-over:** the replay harness runs the incidents of kb/Work PB7203 and the lane-replay history through
   the new pipeline; then the pipeline runs in observe mode beside the live lanes on real submissions for at least one full
   day, its decisions compared with theirs; then ONE integration to `main`, the owner told before it is queued. The old
   documents and every retired script are deleted in that integration.

## 9. What is measured before it is decided

- The governor's cap and the owner's reserve: the host's cores against the gates' and agents' measured use.
- The carry rate the Conformance key reaches against the program differential's, and the keys the nightly's comparison
  finds wrong.
- Whether a notes-only change needs a review at all: from the review lane's record of findings on such changes.
