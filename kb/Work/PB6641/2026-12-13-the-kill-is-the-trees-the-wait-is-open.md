# PB6641: the killed build's tree is killed whole and waited for; why the build waits is still open (2026-12-13)

kb/Work PB7076 (branch pb7076-observer-tree, `docs/rearchitecture/DESIGN-landing-pipeline.md` section 3.3) removes the
part of this note that is the harness's. The note stays `open`.

**Removed.** The note's fix asked that "the harness should kill the whole process tree, so a hung attempt cannot
outlive its kill". The build now runs as the root of a tree of its own (a job it is put in before it runs, which nothing
may leave, on Windows; the process group it leads on Linux), so its MSBuild nodes and its `csc`, an orphan among them,
are measured, killed and waited for with it. A process of the tree still alive `KillWaitMs` after the kill makes the
attempt `SurvivedKill`, which carries the survivors held (on Windows the handle opened before the kill), and the retry
waits on those handles before it resets the run directory; one still alive after `SurvivorWaitMs` makes the retry a
non-observation that names it, never a reset over its held files. The timeout's detail names the tree's processor time
and its live processes, and the managed stacks of each of them go to a file beside the observation log, so the next
sighting says which node or compiler stood where.

**Still open, and why.** Why the build waits: about 11 s of processor time in 360 s, on hosts 95-98 % busy and, on
2026-12-08, 54-59 % busy. The `KILLED-TAIL` lead (2026-12-02) and the stacks this change captures are the evidence for
that; nothing in this change explains the wait. No witness of this change replays its mechanism either: none runs a
killed `dotnet build` whose node keeps a dll open across the retry's reset. The tree's kill and its wait are replayed
with python processes (Unit `ProcessObservationDriftTests`: `ATreeWhoseRootIsKilled_DiesWhole_AnOrphanedGrandchildWithIt`,
`AHeldProcess_IsSeenAliveWhileItRuns_AndEndedAfterItsTreesKill`,
`ATreesSurvivors_AreTheProcessesAliveWhenItsWaitEnds_NotOneThatEndedBefore`), and the retry's wait for its survivors with
an in-process stand-in (`ARetryWaitsForTheSurvivorToExit_ThenRestoresTheDirectoryAndRuns`,
`ARetryWhoseSurvivorNeverExits_RaisesNamingTheSurvivorAndDoesNotRetry`).
