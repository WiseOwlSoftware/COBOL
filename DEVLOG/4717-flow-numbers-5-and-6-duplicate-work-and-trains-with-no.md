## Entry 4717 — 2026-12-12 13:08 PST — Flow numbers 5 and 6: duplicate work and trains with no outcome

The 12-09 tooling review removed planner holds and judged it by conflict finishers per 100 landings alone, so duplicate
work and trains that ended neither green nor red went unseen (postmortem of 12-12, sections 3, 5 and 6). `flow_numbers.py`
now prints two more numbers, each from records that already exist (kb/Work PB7084).

**Duplicate work.** The first idea, the dispatch ledger, gives no branch and drops a group once its notes are terminal, so
the branch-per-note relation comes from the fix-lane reports (`Branch` field, lead, `## PB<id>` sections). Crediting every
report of a dispatch group with all the group's listed notes counted 43 notes on the live 7-day window (a ten-note
group re-dispatched nine times, one slice each); reading the sections gave 13, PB4683's pair among them. "Live earlier
branch" is defined by SPLIT, by a recorded merge (the landing measure, and through the train lane's history the members of
a train branch; ancestry of `origin/main` only as a fallback, since most heads are not ancestors after a train) and by the
ledger's `continues`. Full reading 7 days: 13 notes, 6.5 per 100 landed. It takes about half a minute of git, so it is kept
in `<coord>/flow-numbers-duplicates.json` and `--brief` (the probe's `flow :` line) reads that with its age.

**Trains with no outcome.** From `train-lane/<lane>/history.jsonl` of both lanes: built trains (a `built` event, or a lone
`build-failed`) with no `finished` green or red. The train in a lane's `cycle.json` younger than six hours is in flight and
left out of both counts; an older one counts as a wedge. 7 days: 7 of 70, 10.0 per 100, 5 of them "nothing to build".

**Tests.** `scripts/selftests/orchestrator/flow_numbers/` gains cases 080 to 091: the PB4683 pair replayed from two report
files, continuation by SPLIT, by a recorded merge and by `continues`, a note listed but not carried, a history holding a
nothing-to-build train, a train with no verdict and one in flight, an unreadable history, a missing directory, and the
train-member merge times. Each prints UNMEASURED with its reason where a record is unreadable, never a zero.

