UNIT: enqueue.

The landing pipeline has work only an agent can do. Landing itself is a SCRIPT, `python scripts/orchestrator/enqueue.py
land <branch>` (kb/Work PB3023; DESIGN-test-build-ci.md section 3.17.2 step 3): it merges origin/main into the branch,
runs the gate on both hosts under the shared gate slot (a landing's gate is served first), merges main
in again if it moved meanwhile (no second gate: the merge group runs the whole population), stamps the branch's DEVLOG
entry, runs the landing checks and hands the branch to GitHub's merge queue as one pull request. Main takes only queued
pull requests, so while `ruleset.py check` does not report the queue ACTIVE the script refuses before it merges or
gates anything (exit 8). THE LANDING LANE runs it, not this unit (DESIGN-orchestrator-loop.md section
4.9): the landing driver (`landing_driver.py`, which the supervisor keeps running beside every unit)
ticks `python scripts/orchestrator/land_lane.py tick`, which starts `enqueue.py land` for every branch WAITING TO LAND the
moment it is ready and retries what a script can see end. THE REVIEW LANE reviews and finishes beside it
(design section 4.9.1): right after each of those ticks the driver ticks `python scripts/orchestrator/review_lane.py tick`,
which starts ONE read-only `cobol-reviewer` for every branch WAITING FOR REVIEW and ONE `cobol-finisher` for every
CONFLICT stop (exit 4), REFUSAL stop (exit 6), BOUNCE stop (a merge-group red that ended the pull request's queue
watch) and review FINDINGS verdict, each its own headless session.
This unit keeps the judgment the lanes cannot make: the review lane's holds, the finishers of every other stop, the
leads, the records and the ledger.
1. Load the `workstream` skill; read
   .claude/skills/workstream/references/landing.md.
2. THE REVIEW LANE'S RESULTS (MANDATORY-PRACTICES I10; kb/Work PB3027). This step starts no reviewer: the lane
   reviews every row `python scripts/prune_worktrees.py --brief` lists WAITING FOR REVIEW (a DONE branch whose report
   carries no `Review: CLEAN` stamp at its tip: a rolling wave's DONE branch, which the wave hands to the landing driver
   and never reviews itself, a branch finished outside a wave, or a finisher's new tip) and restarts a
   reviewer that was killed. Read `python
   scripts/orchestrator/review_lane.py status`: one line per reviewer and finisher, and a `HOLD` line per branch only
   you or the operator can resolve. When its header says the lane has never ticked or is STALE (the supervisor's lane is
   off or failing, or `-LandLaneSeconds 0` leaves it no landing tick to follow), first make the survey fresh: when
   `python scripts/orchestrator/land_lane.py status` says its survey is STALE or the lane never ticked, run
   `land_lane.py tick` ONCE (step 3's tick, taking the survey the review lane reads). Then run `python
   scripts/orchestrator/review_lane.py tick` ONCE (the same deterministic lane: it starts exactly what a supervisor tick
   would; on a survey older than `land_lane.SURVEY_MAX_AGE_MIN` it starts nothing and says so) and read `status` again. A CLEAN stamp makes the row WAITING TO LAND for step
   3; a FINDINGS stamp makes it a DECISION row whose finisher the review lane starts at once (review_lane.py), or the next wave plans (plan_wave.py) for the capped round. Never fix a finding
   here. By hold: reviewers that ended with no verdict at one head (STALLED at their deadline, killed, a stalled model),
   a reviewer job its recovery PARKED (its agent died three times; the HOLD line names its logs), or a findings
   file torn other than by a cut-off append: dispatch ONE read-only `cobol-reviewer` yourself (Agent
   tool, model opus) whose prompt gives the branch, its worktree, its tip, its report, the findings file (the
   hold's own, which `status` prints on its HOLD line; for an UNREVIEWED branch, which has no hold, the lane's own name for
   it, `<coord>/scratch/review-<branch>.jsonl` with every run of characters outside A-Z a-z 0-9 . _ - in the branch name
   replaced by one `-`; a torn one is mended first, by the remedy the hold names), the reviewer's own scratch directory (the findings file's name without `.jsonl`, `<coord>/scratch/review-<branch>/`: it creates it and keeps every probe and log it writes outside the worktree there, never in the session scratchpad, MANDATORY-PRACTICES P16), the reviewer label `enqueue-review-<branch>-r1`, the round, both stop files, and says: follow "The branch
   form" of `.claude/skills/review/SKILL.md`; a conflict finisher that ended with the head unchanged: read its report
   (`review_lane.py status` names its log), and either re-arm the branch (step 3, a stop resolved with no commit) or
   send a finisher (step 4); refusal finishers that ended twice with the head unchanged (exit 6: the stop's recovery is
   exhausted): read their reports; a released train's branch is PARKED with the hold (its report shelved under
   `## Parked`, so the next train carries its members): dispatch nothing for it; any other branch: send it a finisher
   (step 4) with the refusing check's lines its HOLD line's log names, or name it in the handoff; bounce finishers that
   ended twice with the head unchanged (a BOUNCE hold: the stop's recovery is exhausted): read their reports; the hold
   parks nothing (a train stays a train); re-arm the branch (step 3) once the cause their reports name is gone (the
   runner's, or a red main has since fixed), or name it in the handoff; review FINDINGS finishers that ended twice with the head unchanged (the HOLD line says
   "handed back"): dispatch nothing, since the next wave's planner plans that branch's finisher with the findings file the
   HOLD line names (`prune_worktrees.findings_handed_back`); read the two finishers' reports (`status` names their logs)
   and file what blocked them. Then `python scripts/orchestrator/review_lane.py collect <branch> ...` (until you collect, the
   lane starts no review of a held branch, so your reviewer is the only one of its round, even in the lane's own file once
   the operator has mended it). A branch whose
   lane attempt stopped `UNREVIEWED` (exit 11) reads STOPPED, not WAITING FOR REVIEW, so the lane does not review it:
   dispatch the reviewer as above for it too. A CLEAN stamp on a branch whose lane attempt stopped `UNREVIEWED` at the
   same tip changes no commit, so the landing lane would never land it again by itself: re-arm it,
   `python scripts/orchestrator/land_lane.py rearm <branch> --why "reviewed CLEAN at <tip>"`.
3. THE LANDING LANE'S RESULTS. This step starts no landing of its own: the lane lands every WAITING TO LAND branch.
  Read `python scripts/orchestrator/land_lane.py status`: one line per branch, its latest attempt
   (the `=== ENQUEUE: ` verdict, the log) and who acts next. When its header says the survey is STALE or that the lane
   has not ticked (the supervisor's lane is off or failing), run `python scripts/orchestrator/land_lane.py tick` ONCE
   (the same deterministic lane: it starts exactly what a supervisor tick would) and read `status` again. An operator
   steer that names branches (`handoff.last.json`) is the lane's order too: name it in the handoff if the lane did not
   take them. By class:
   - `RUNNING`: being landed; nothing to do (do not wait on it: a later tick reaps it).
   - `DONE` (`ENQUEUED`, or `NOTHING TO LAND`): the pull request was handed to the queue (auto-merge on); GitHub
     queues it once its required checks pass, tests it in a merge group and merges it. The branch is ON MAIN only once
     the PR has merged (`gh pr view <n> --json state,mergedAt`); until then it reads ENQUEUED (in the queue) or NOT
     QUEUED (not yet in it). The lane's QUEUE WATCH follows it in: its line says the watch's state;
     past the grace it re-runs a stuck check, then closes, reopens and re-queues the pull request, then sends the
     running account's lane a mailbox question and stops (`ALERTED`) — never a finisher's, and nothing to do here but name an
     ALERTED one in the handoff. A merge-group red ends the watch BOUNCED: one the lane re-queues once
     (`landing_measure.PIPELINE_CLASSES`) is still the lane's; any other is a BOUNCE stop (`land_lane.bounce_stop`), whose
     ONE finisher the review lane starts from the watch's own record (a train's branch as any other's; the attempt stays
     uncollected for steps 5 and 6b), or, HELD for its cause's fix, the operator's alert: neither is yours (step 4). Its
     leads go to step 5 and its record to step 6b.
   - `STOPPED`: `CONFLICT` (exit 4, bringing main in) and a landing check's refusal or `NO ENTRY` (exit 6: DEVLOG,
     register, diagnostic prefix, retired names, code reads, edges, comment history, the conformance suite): the review
     lane already started its finisher, briefed by the attempt (the conflict brief; the refusing check's own lines), and
     collected the attempt, a train's branch as any other's (a refusal leaves the train, its members' reports, its gate and
     its review as they are); read it in `review_lane.py status`, step 2. `UNTESTED` (exit 14: no recorded GREEN local gate covers the tip, kb/Work PB3612; a finisher gates it), `UNTESTED ON LINUX` (exit 14 too: the change touches `scripts/` and its Linux run, which the lane made before the landing, is RED, or the branch's own tool could not run; the report's line names the legs' logs, a finisher's), `MERGE NOT COMPLETED, BRANCH-CARRIED` (exit 5:
     bringing main in was clean but the merged tree's own ABI pin, build or measuring test failed; the
     landing runs no gate), the landing check's STOP (exit 3: a never-carried path such as
     `.claude/settings.local.json`, or a public-API baseline listing a symbol twice; an edit meeting another branch's
     only warns; a finisher's new commit clears it): the
     reason is in the log and in the branch's report (`BLOCKED: enqueue …`); the branch survey reads the branch
     STOPPED too, never WAITING TO LAND, until a new tip or a re-arm:
     step 4. `UNREVIEWED` (exit 11): the branch's tip is not covered by its CLEAN review stamp (MANDATORY-PRACTICES
     I10): it goes back to step 2's reviewer (dispatched by hand, as the review lane does not review a STOPPED row),
     never to a finisher and never landed another way. A repeated exit 2 or
     9 (main kept moving, GitHub refused twice at one head, a gate NOT RUN twice for a cause in the environment or
     one main fails the same way, or `LINUX NOT RUN` twice: the Linux run a landing of a script change asks for began,
     the Linux tool's question having answered READY, and left neither a record nor a verdict; its lines are in the
     log, and no finisher fixes a host): name it in the handoff with its log.
   - `RETRY-WHEN-FREE` (exit 12, `GATE BUSY`:
     another gate held the worktree's gate lock, the branch's own gate has not written its verdict yet, nothing ran and
     nothing is red; or exit 13: another
     `land` of the branch holds the worktree's land lock, nothing ran and nothing is red; or exit 15,
     `PREDECESSOR QUEUED`: the branch merged a predecessor whose pull request is still open and carries its stamped DEVLOG
     entry beside its own, nothing queued and nothing red; or exit 18, `TRAIN WAITING`: READY branches wait for a train and the branch is no train, nothing ran,
     kb/Work PB6357; or exit 19, `LINUX WAIT`, the lane's runner's own: the Linux host cannot make the run a landing of
     a script change asks for, in the Linux tool's own words, nothing ran and nothing is red) and
     `RETRY-ONCE` (a first exit 2 or 9, or a runner that DIED): the lane's own; it retries them (exit 12 once the gate lock is free, exit 13 once the land lock is free, exit 15 once no
     open pull request owns a DEVLOG entry the branch carries, exit 18 once no READY branch waits, exit 19 once the Linux
     tool's question answers READY: the lane told the account once, `lane_health.py` names the cause, and no re-arm is
     needed). Nothing to do here.
   - `HALT` (exit 8, `QUEUE NOT ACTIVE`): the lane starts no landing until the operator runs `land_lane.py clear-halt`
     once `ruleset.py check` reports ACTIVE; it already named it in the running account's mailbox. Land nothing another way:
     name it in the handoff.
   When steps 4 and 5 have handled them, `python scripts/orchestrator/land_lane.py collect <branch> ...` for every
   STOPPED and DONE branch this unit handled, so the next choice of unit does not count them again (next_unit.py rule
   6). The DONE attempts that were queued when this unit was chosen are collected by next_unit.py once you end
   `done`, so step 5 must have read each of them for leads before you do. A finisher's new tip is landed by the lane once it is reviewed CLEAN (a new head). A stop resolved with NO new
   commit is landed again only on this unit's word: `python scripts/orchestrator/land_lane.py rearm <branch> --why
   "<what resolved it>"` (the lane lands it once more at the same head, on its next tick; steps 2 and 4 say when).
4. FINISHERS. For each branch that stopped in step 3, and each BOUNCED branch `land_lane.py status --json` names in its
   `agent_work` (`bounced: ...`: a pull request a required check failed on before the queue took it, or one the lane did
   not queue at that head; GitHub's reason named), start ONE finisher JOB, never an Agent-tool dispatch (a job is what
   the lanes supervise, resume and close: DESIGN-landing-pipeline.md section 8): REGISTER it, then WRITE its brief, then
   START it, in that order, so that a session that dies part-way leaves a registered job the lanes read (`jobs.py list`;
   the review lane starts a registered job nobody started once its brief exists: `jobs.due`) and never a brief no job
   owns. The job's id is its brief's name, `<role>-<branch>-<tip>` (role `stop` here, `conflict` for the finisher
   below): each character of the branch name outside A-Z a-z 0-9 . _ - becomes `-`, and the tip is its first 12
   characters. `register` returns a job already registered under an id as it stands, so a unit that finds its own
   earlier job registered and never started (`jobs.py list`) goes on with it, and a finisher for a tip whose earlier
   finisher ended takes `-2`, `-3` ... after the tip. First `python
   scripts/orchestrator/jobs.py register --id <id> --subject <branch> --role stop --agent cobol-finisher --model opus
   --worktree <worktree> --branch <branch> --head <tip> --brief '{SCRATCH}\<id>-brief.md' --why "<the stop line>"`. Then
   write the brief to that file from `.claude/skills/workstream/templates/finisher-brief.md`, naming the branch, its
   worktree, its report, the stop line verbatim (or the PR number and the bounce reason, with the merge group's failed
   run from `gh run list --event merge_group --limit 20`) and both stop files. Then `python
   scripts/orchestrator/jobs.py start <id>`. NOT a `CONFLICT` (exit 4) or a
   refusal (exit 6, its finisher briefed by the refusing check's own lines), not a BOUNCE stop (the review lane's
   bounce finisher, briefed by the queue watch's record) or a bounce HELD for its cause's fix, and not
   a BOUNCED pull request that conflicts with main (merge state DIRTY), or a queued one whose head the survey FORESEES
   conflicting with an entry queued ahead of it (the brief is against that entry's head): the review lane's
   conflict, refusal and bounce finishers took those
   the moment they stopped, a conflict's with `python scripts/orchestrator/land_lane.py conflict-brief <branch>` verbatim (the conflicted files, the commits main gained on them since the branch's merge base, the notes on both sides
   and each one's newest report). Only when its hold says it could not resolve one (step 2) do you
   start the conflict finisher's job yourself (as above, `--role conflict`), with that brief in its file. The finisher fixes the branch at
   its root, gates it and returns DONE; it never lands: its commits are unreviewed, so the branch reads WAITING FOR
   REVIEW and the review lane reviews the new tip before the landing lane lands it (`enqueue.py land`
   refuses an unreviewed tip with exit 11, UNREVIEWED: never a finisher's case to work around). Stay until every
   finisher's job returns (`jobs.py list`: DONE or BLOCKED, its prose in its record); the landing lane closes a DONE
   (section 8.3). A finisher that resolved its stop with NO commit of its own (a bounce it attributes to
   infrastructure or load timing; a red already on main) leaves the head unchanged, so the lane would never land it
   again by itself: re-arm it (`land_lane.py rearm <branch> --why "<the finisher's finding>"`) when the cause is gone,
   and for a red still on main name it in the handoff and re-arm it once main carries the fix.
5. LEADS. The reports of the branches the lane queued (step 3's DONE lines, not yet collected) carry new defects as
   note-ready paragraphs (their "New defects" section, the implementers' `leads`) and the branch review's non-blocking
   findings as `LEAD` lines under `## Review findings` (`review_findings.py verdict --blocking`: a low
   finding, or a medium one at the capped round, is recorded and filed, never blocking; a LEAD the same section answers
   as fixed is not filed). Dispatch ONE `cobol-clerk` with ids from `python scripts/orchestrator/alloc.py pb <n>`
   (one note per MECHANISM, grepped against kb/Work first, MANDATORY-PRACTICES R1-R3), in a worktree cut from
   origin/main, which commits the notes with a `DEVLOG/pending-<slug>.md` entry, gates its tip (`pwsh
   scripts/build-local.ps1 -Priority BelowNormal`: notes and a DEVLOG entry take the inert lane, the audits alone; the
   landing gates nothing and refuses a tip with no GREEN record, exit 14) and lands its own branch with
   `enqueue.py land <branch> --lane clerk` (a lane MANDATORY-PRACTICES I10 does not review). Skip it when no report carries a lead.
6. `python scripts/prune_worktrees.py --apply` removes the branches that landed (O10).
6b. Complete the landing records (kb/Work PB3028): `enqueue.py` wrote each queued pull request's record;
   `python scripts/orchestrator/landing_measure.py complete` reads the merge time, the failed merge-group runs (bounces)
   and the CI wall from GitHub for every queued pull request that has no merge time yet; name a bounce's cause when its
   finisher knows it (`landing_measure.py record --pr <n> --bounces <k> --bounce-causes
   cluster-defect|load-timing|conflict|infrastructure`).
7. Render the ledger in the same turn: `python scripts/spec/gen_ledger.py --out '{COORD}\ledger.html'` (every figure on it
   is computed, per edition, from `edition_status.py`: kb/Work PB5994; the render writes only the page, so the checkout
   stays clean). You cannot PUBLISH it (a headless
   session has no Artifact tool): the supervisor announces the owed publish after you end, and the attended session
   publishes `{COORD}\ledger.html` to the owner's artifact. Do not look for a way around that.
8. Write the handoff (`landed` is an object, `commits`, `gap_before`, `gap_after` and `devlog_entry`, and is omitted when
   nothing landed; the branches still pending, an ENQUEUED one with its PR number; `next_unit` null unless
   you know better). ⛔ NEVER name `enqueue` as `next_unit` to wait for a pull request to merge, for the lane to land a
   branch, or for a review to finish: the landing lane and the review lane own all of that beside every
   unit, so an enqueue unit spent waiting is a whole session that produces nothing while the waves and campaigns
   wait behind it (an enqueue unit that waits produces nothing). Name a successor only for work no
   lane owns: a STOPPED or BOUNCED row a finisher must resolve, an uncollected lane attempt,
   or leads still to file (a DECISION row is no handoff's: `next_unit.py` reads it from the survey). Write what the lanes are waiting on in the `summary` and the pending branches, with
   `next_unit` null. `next_unit.py` runs a handoff's `enqueue` only while it finds that agent work (rule 4), so a
   named `enqueue` with none is not run: the next unit is a decide, a wave or a campaign.
