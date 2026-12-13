## The union rules: the READY stamp judges only what ran, asks the rule of evidence, and turns back as the fifth turn-back

The landing pipeline's two halves, the pins half (the train lane's READY stamp, kb/Work PB7078) and the jobs half (the
review lane's finisher jobs, the turn-backs, the rule of evidence), and the preflight's NOT RUN (PB7133) each held
alone; the integration that joins them had four defects none of them had. Branch `pb7079-union-rules` merges
`pb7133-preflight-unobserved` and `acct1-pipeline-all` (at e05db5fe32: the first integration, pull request 2770 and the
train of the jobs lane's findings) and fixes the four, each with cases that fail on the branch's head with the rule's
code change undone (kb/Work/PB7078/2026-12-13-union-rules.md has each failure).

Rule 13. The stamp read every check that did not print GREEN as RED, so a preflight that ended `NOT RUN
[host-exhausted]` (a host too busy to judge the head) turned a READY report SPLIT and started a finisher on it.
`ready.verdict` reads GREEN, RED or UNJUDGED through `gate_verdict.read_verdict`; UNJUDGED alone is a `Refused` the lane
starts again and then parks, and a RED beside it is `Red`, naming the unjudged check after the reds. Without it, the
recorded NOT RUN preflight's round leaves the report SPLIT under `## Ready stamp RED at <tip12>`.

Rule 14. The stamp's mark used `## Ready stamp RED at <tip12>`, which the jobs half's `train.turn_split` refused
(ValueError, a stamp fault each tick until FAULT_MAX parked the round), and a report so marked read DECISION, owned by
nobody, while the planner planned a finisher over it. `reports.is_turn_back` is the one reading of a turn-back heading:
the four of `TURN_BACKS` and the stamp's, whose constant and writer (`STAMP_RED`, `stamp_red_heading`) live beside
them. The report reads TURNED BACK, the review lane starts one finisher job from the section the stamp wrote, and its
close leaves the report READY for the stamp. That close writes READY at the tip even when the finisher pushed nothing,
so `stamp_next` answers a marked RED round listed again at its own head with the round's next try, then a park: a
round is never left RED beside a READY report with no stamp. The replay of the recorded member whose stamp found
`generate.py` refusing its tree reads DECISION without the rule and TURNED BACK with it.

Rule 15. The real `unstamped` effect did not pass through `train_lane.unheld`, so the lane stamped a branch the survey
reads HELD (without the rule, the held branch's stamp starts at the first tick). It passes through `unheld`, the hold
said once per tick. The skip-mark in `ensure_stamps` went with it: with held branches off the list it closed a held
branch's RED under "its report is not READY with no stamp at this head" and, once the hold was released, left the
report READY and unstamped.

Rule 16. The driver's stop on the health line counted a branch being stamped twice, its stamp and its survey row
("3 subject(s) ...: stamp b (try 1, 2 min), b READY, o1 WAITING FOR REVIEW"). Both are keyed by branch, and the stamp
stands for the row: "2 subject(s)", b named once.

Left: `train_lane.ensure_marked` skips a named red member the survey holds as "no longer READY" (it asks the list
`unheld` filters), and DESIGN-orchestrator-loop.md 17.7 still gives a member dropped under `## Train audits RED` to the
planner; both are the jobs half's own, outside these rules.
