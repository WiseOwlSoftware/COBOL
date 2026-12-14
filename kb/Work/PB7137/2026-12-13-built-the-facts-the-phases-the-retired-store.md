# PB7137 — built: the facts of a job, the phases, the retired store, and what is told of a job that waits

## What stood before

The jobs directory was counted again at 07:36Z on 2026-12-14 (`E:/COBOL-coord/jobs`, read only): 877 records and 20
brief and prompt files in one flat directory, registered from 2026-10-29 on; roles reviewer 624, conflict 169, findings
75, turn-back 8, bounce 1; outcomes ENDED 869, DONE 7, BLOCKED 1; 459 with their last act over seven days before; and
not one fact in any record. The count is the incident `jobs-directory-20261214` of
`scripts/selftests/orchestrator/jobs/fixtures.py`.

## What is built

**The facts (DESIGN-landing-pipeline.md section 10.1).** `Job.facts` holds each fact with its time, written at its
source: `registered` (`jobs.register`), `start` (`jobs.start_completed`), `finish` (`jobs.finish`), `end`
(`jobs.end_start`), `close` (`jobs.close_job`), and what a start did in its worktree, read by its runner as its agent
exits (`jobs.worktree_acts`): the first merge commit the branch gained over the job's head, each gate run of the run
store since the start, each push of the branch in the reflog of its remote-tracking ref.

**The phases.** `lane_measure.phases` names each gap between consecutive facts; `lane_measure.py` prints per role, the
conflict finisher first, each phase's jobs, median, 90th percentile and share of the wall time; a job with no facts is
counted apart. `lane_health.finisher_line` names a finisher in flight past the 90th percentile of its present phase.

**The retired store (section 8.4).** The jobs step retires, after its close, each job with an outcome whose subject
and branch nothing lists and whose last fact is over seven days old, to `<coord>/jobs/retired/<yyyy-mm>/`.

**What is told of a job that waits (section 8.2).** `jobs.narration` and `review_lane.at_work`.

## Decisions taken while building

1. **`jobs.standing` keeps its words; `jobs.narration` is added beside it.** The note asked for the waiting job's words
   "through the one reader `jobs.py list` uses (`jobs.standing`)". Two steps that act compare `standing` with `DEAD`
   (the recovery and the close's wait), and a refused start must stay DEAD to them, since DEAD is what makes the jobs
   step start it. So the lines for a person read `narration`, which is `standing` and, for DEAD, what the job waits
   for; `jobs.py list` prints `narration`.
2. **A gate run's start is the run store's own reading** (`gate_runs.run_started`, the pid file's time), not the run
   directory's name: the name is the driver's clock, and the other facts are the filesystem's and git's.
3. **The reading of a start's acts never costs the end.** `run_job` catches whatever `worktree_acts` raises, says it,
   and records the end without the acts: a job with no end recorded is dead, and the lane would resume it.
4. **The jobs step takes its clock from its caller.** The retirement compares ages, and a step that read the wall
   clock retired the planted job of an existing replay when the self-test runner moved the clock 400 days
   (`test_review_lane_jobs.py` case 050 went red on it); `real_step(..., now=None)` and the replay passes the
   incident's time.
5. **One door back.** The note said a retired job's id is still an ensure for `register`. Built as `jobs.revive`: the
   retired job is moved back beside the live ones and returned, so no reader other than the ensure has to know the
   store. A starter that asks before it writes a brief asks `jobs.known`.
6. **A standing MAIN RED record keeps its job live.** Found while building: `jobs.main_red` reads the job a
   `main-red.json` names for as long as the record stands, and the survey lists no row for it once its branch is gone.
   Retired, the job would read as never registered and the lane would start a second one. `jobs.red_subjects` adds
   those subjects to what the survey lists.
7. **An empty survey retires nothing.** A survey with no row is one that failed or has not run.
8. **The finishers' line reads the present start's acts from the worktree.** A start's acts reach the record only when
   the start ends, so the record of a finisher in its gate holds its registration and its start and nothing more. Read
   from the record alone, the line would have named every finisher past the window's first minutes of work: the first
   shape of it did, and was caught on re-reading the design before it ran on the host. `lane_health.seen_now` asks the
   job's worktree by the runner's own reader, only while a finisher is in flight; a worktree that cannot be read is a
   job the line says nothing of.

## Proof

- `python scripts/self_tests.py --only scripts/selftests/orchestrator/jobs/test_facts.py`: `=== SELF-TESTS: GREEN — 1
  ran in 4s`, seven cases, also green with the clock moved forward 400 days. Case 010 reads a real repository through
  the fixture: a merge, three gate runs, two pushes and a fetch that moved the same ref.
- Ten mutations of `jobs.py`, each taking one rule out, each caught by the file, which then read GREEN again: a job of
  a listed subject retired; a job with no outcome retired; the MAIN RED subjects not kept; an empty survey retiring; a
  retired id registered as a new job; a push from before the start counted; a fetch read as a push; a reading that
  raises losing the end; a waiting job told as DEAD; the retirement journaled every tick.

## What follows it

The conflict finisher's redesign is decided from the phase table once a window of jobs carries facts: kb/Work PB7158.
