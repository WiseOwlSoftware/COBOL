# PB7080 — every part is built: the finisher job for a red `main` was the last

The note stayed `half` for the finisher job of a red `main` (the addendum on the review of the second integration,
item E, and DESIGN-landing-pipeline.md section 0.1). That job is built (kb/Work PB7134, branch `pb7077-main-finisher`):
the review lane starts it from the train lane's record, in a worktree born leased to it, which is also the mechanism a
`decide` finisher of a branch with no worktree starts under. The status is `landed`.

What each earlier addendum listed as left, and where it stands on the tree that lands this:

| Left | Stands |
|---|---|
| The review lane's runs are not jobs | built: the reviewer and the conflict, refusal, findings and bounce finishers are jobs (`review_lane.tick`, `jobs.start_registered`) |
| The held loser of section 7.5 | built: HELD is a state with an owner step (`landing_states.held`, `land_lane.step_held`) |
| The finisher brief tells the agent to write the report's head | built: the brief returns a result through `jobs.py finish`; the lane writes the head |
| The `decide` unit chooses between finished branches | built: it keeps PARKED subjects and starts a finisher through `jobs.py decide` |
| `units/enqueue.md` step 4 dispatches a finisher by hand | built: it registers, briefs and starts a job, in that order |
| `orchestrate.ps1`'s mailbox text for a held row | built: it names `jobs.py decide` |
| The worktree lease | built (section 9.1) |
| A `decide` finisher for a branch with no worktree starts under no lease | built with the finisher for `main` |
| A closed job's record is never retired | not built: kb/Work PB7137 |
| An old runner's end between the adoption and the recovery | not built, and it ends by itself: it exists only while runners started before the adoption still run |
