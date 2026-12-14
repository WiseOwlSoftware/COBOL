## The union rules: the READY stamp judges only what ran, turns back only the branch's own red, and starts only on a READY row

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
