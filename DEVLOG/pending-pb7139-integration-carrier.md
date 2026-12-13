## A hand integration is a carrier from the moment its branch exists, in every state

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
