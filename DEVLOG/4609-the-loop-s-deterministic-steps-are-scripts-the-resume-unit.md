## Entry 4609 — 2026-12-10 00:16 PST — The loop's deterministic steps are scripts; the resume unit is deleted (PB6990)

Change 5 of the 2026-12-09 tooling review. The `resume` unit was an LLM session that rebuilt the loop's state from disk.
Measured over its 566 runs since 2026-10-04 (70.5 session-hours, $487; `units.jsonl` and every resume transcript, the
scripts in `E:/COBOL-coord/scratch/fable-5-scripted-loop/`): 418 were started because a branch had been committed since
the last unit began, 99 because a handoff named it, 41 by a dirty or unpushed main checkout, 2 by a failed or split unit.
Of 571 transcripts, 202 only read and handed off `wave` or `enqueue`, 59 only ran `prune_worktrees.py --apply`, 192
abandoned a DECISION branch, 116 wrote decision records, 2 dispatched an agent and 2 asked the owner.

**The mechanism.** `next_unit.triage` reads this account's landing-lane survey (`land_lane.view`) and puts each DECISION
row in exactly one class: recorded ABANDONED in kb/Work, answered by a finisher (`prune_worktrees.finisher_answers`: review
FINDINGS at its tip, or a SPLIT or NOT STARTED report whose lead is open), already given at this tip to a `decide` unit that
ended `done` (`units.jsonl` `decision_rows`), or asked. Rule 2 of the chooser starts a `decide` unit (sonnet,
`units/decide.md`) for the asked rows, ahead of a handoff's named unit. Every choice carries `housekeeping`, the survey's
LANDED count and recorded-ABANDONED branches, which `orchestrate.ps1 Invoke-Housekeeping` runs as `prune_worktrees.py
--apply --brief --no-fetch [--abandon B ...]` before the unit. The repository-state, last-failed and fresh-UNLANDED
triggers are gone with `--repo`, `--last-failed`, `--last-started` and `-CarryLastStarted`. `checkpoint.py synthesize`
names no next unit; `handoff.schema.json` lets no unit name `resume` or `decide` (the operator may steer `decide`).

**Tests.** `scripts/selftests/orchestrator/next_unit/test_triage.py`: properties over 300 seeded generated surveys (the
classes partition this account's DECISION rows, no foreign row is classed, the precedence of the classes, a moved tip is a
new question, only a done decide unit answers) and the choice and housekeeping built on them. `test_next_unit.py`: rule 2
and the housekeeping end to end through a survey file. `test_orchestrate_campaign.ps1`: a DECISION row outranks the
campaign and a named wave, a decide unit runs on sonnet with its rows in `units.jsonl`, a housekeeping that cannot run is
said and the unit still starts, a dry run says what it would run. The resume expectations of the core, handoff, steer,
stop and wind-down tests now read the decide unit or the survey.

**Self-review.** One reader of the survey for the chooser (triage), one predicate for the finisher's rows
(finisher_answers, beside finisher_due in the survey); the housekeeping reuses prune's own `--apply` and its refusals
rather than a second remover.

**Round 1 review fixes.** R1-1: a row a done decide unit answered could sit DECISION for ever (a DONE branch stale by age
answered LAND, which no lane takes). Every decide answer now changes the row's state (LAND runs `enqueue.py land`, FINISH
dispatches one finisher, ABANDON lands the record), and a row still DECISION at the answered tip is `held`: said at every
choice and put to the operator through the mailbox once per row. R1-2: the planner-continues rule had a second copy in
`finisher_answers` that missed a GATE-PENDING report whose gate ended and a report-less branch whose commits name an open
note. `reports.unfinished` is now the one rule (plan_wave imports it), `IndexedReport.unfinished` carries it into the
survey, `reports.planner_continues` adds the report-less arm over the survey's new `Row.named`, and `finisher_answers` and
the replay arm of `contained()` read it.

