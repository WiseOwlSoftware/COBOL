## The union rules: four defects only the union of the landing pipeline's two halves has

The pins half (the READY stamp, this note), the jobs half (the review lane's finisher jobs, the turn-backs, the rule of
evidence) and the preflight's NOT RUN (kb/Work PB7133) each hold alone; their union, `acct1-pipeline-all` with
`pb7133-preflight-unobserved` merged, has four defects none of them has. Branch `pb7079-union-rules` fixes each with
its cases (DESIGN-landing-pipeline.md sections 5.2, 7.4, 7.5 and 10). Each case below was run on the branch's head
`ddc775b143` with its rule's code change undone (`git apply -R` of the rule's commit, its code files only), and fails
as said.

**Rule 13: a check that did not judge the head is UNJUDGED, never RED.** `preflight.py` ends a starved or unobserved
run `NOT RUN [host-exhausted]` or `[unobserved]` (PB7133), and the stamp read every line that was not GREEN as RED, so
a host too busy to judge the head turned a READY report SPLIT and started a finisher on it. Sites:
`scripts/orchestrator/ready.py` (`Verdict`, `verdict`, `stamp`): a check reads GREEN, RED or UNJUDGED through
`gate_verdict.read_verdict`; any RED raises `Red` with the unjudged checks named after the reds (`not judged: <line>`);
UNJUDGED alone raises `Refused`, which the lane starts again and then parks. Cases,
`scripts/selftests/orchestrator/ready/test_ready.py`: `case_m` (the recorded preflight's `NOT RUN [host-exhausted]`,
`scripts/testdata/gate/000002-20261213T180817Z`), `case_n` (audits that printed no verdict line), `case_o` (a RED
preflight beside audits that died). Without the rule: `case_m` raises `Red` ("not stamped: === PREFLIGHT: NOT RUN
[host-exhausted] ..."), and the lane's round answers RED, journals `stamping, stamp-red, marked` and leaves the report
SPLIT under `## Ready stamp RED at b6381d211356`; `case_n` the same for the audits that died (`Red`, "not stamped: ===
GATE AUDITS: printed no verdict line (the run died)", the report SPLIT); `case_o` is `Red` with the audits' line first
and not named as not judged (`['=== GATE AUDITS: printed no verdict line (the run died)', '=== PREFLIGHT: RED - 1 of 9
class(es) red: X ===']`), in the hand form and in the lane's.

**Rule 14: the stamp's RED is the fifth turn-back.** The stamp turned a report SPLIT under
`## Ready stamp RED at <tip12>`, a heading outside `reports.TURN_BACKS`: the real mark (`train.mark_red`, the jobs
half's `turn_split`) raised ValueError on it, a stamp fault each tick until FAULT_MAX parked the round, and a report so
marked read DECISION, owned by nobody, while the planner planned a finisher over it. Sites:
`scripts/orchestrator/reports.py` (`STAMP_RED`, `STAMP_RED_LINE`, `stamp_red_heading`, `is_turn_back`, `turn_backs`,
`parked_train`), `scripts/orchestrator/train.py` (`turn_split`, `mark_red`; the stamp's heading constant lives beside
the other four), `scripts/orchestrator/train_lane.py` (`ensure_stamp`, `stamp_next`). The turn-back's job closes READY
at the tip even when the finisher pushed nothing, so a marked RED round listed again at its own head is the round's
next try (`stamp_next`: AGAIN, then TRIES), never a round left RED beside a READY report with no stamp.
`review_lane.py` is unchanged: the turn-back's brief carries the section verbatim. Cases:
`scripts/selftests/orchestrator/jobs/test_turn_back.py` `case_025` (the replay of the member the stamp found red,
`fixtures.TURN_BACKS['stamp-red-20261213T013219Z']`, its section the one `ensure_stamp` writes from the stamp answer
`lane_replay` records: the survey reads TURNED BACK, the tick starts one finisher job whose brief carries the reds and
the findings, a second tick none, the close leaves it READY for the stamp);
`scripts/selftests/orchestrator/plan_wave/test_planner.py` `case_009bb` (the planner plans no finisher);
`scripts/selftests/orchestrator/train_lane/test_train_lane.py` `case_255` (READY again at the red head: stamped again,
then parked) and `case_260` (the real mark writes the section and raises nothing); and rule 13's `case_m`, whose report
is never turned back. Without the rule: `case_025` reads `('DECISION', False)` for `('TURNED BACK', True)`, the row
carries no heading (`(None, 0)`) and the tick registers no job; `case_009bb` plans a finisher (`('finisher', False,
False)`); `case_255`, READY again at the red head, starts nothing (journal `stamping, stamp-red, marked`, one stamp, no
notice): the report READY with no stamp, owed by nobody; `case_260` raises `ValueError: '## Ready stamp RED at
555555555555' is no turn-back heading (## Train merge CONFLICT, ## Train gate RED, ## Train audits RED, ## Train
PARKED)` in `train.py`.

**Rule 15: the stamp is a starter, so it asks the rule of evidence.** The jobs half filters the train lane's real
`ready` effect through `train_lane.unheld`; the pins half's real `unstamped` effect did not ask, so the lane stamped a
branch the survey reads HELD. Sites: `scripts/orchestrator/train_lane.py` (`real_effects`: `unstamped` through
`unheld`, the hold said once per tick; `unheld`; `ensure_stamps`: the skip-mark goes, since with held branches off the
list it closed a held branch's RED under a false reason and stranded its report once the hold was released). Case:
`scripts/selftests/orchestrator/train_lane/test_train_lane.py` `case_250`, over the real effects. Without the rule
(`real_effects` and the skip-mark undone; the `ensure_stamps` docstring, which rule 14 rewrote, kept): at the first
tick, held, the lane starts the stamp at the tip (`stamping`, its request `b-held` try 1) and says no hold.

**Rule 16: one subject is named once in the driver's stop.** The health line's stop counted a branch being stamped
twice, once as its stamp and once as its survey row. Sites: `scripts/orchestrator/lane_health.py` (`Health.stamping`
keyed by branch, `waiting_rows` keyed by branch, `lines`). Case:
`scripts/selftests/orchestrator/lane_health/test_lane_health.py` `case_051`, with exact lines (and `case_027` reads the
keyed entry). Without the rule: "driver NOT RUNNING (no run record) while 3 subject(s) of this lane are not terminal:
stamp b (try 1, 2 min), b READY, o1 WAITING FOR REVIEW", for "2 subject(s) ...: stamp b (try 1, 2 min), o1 WAITING
FOR REVIEW".

**Left, with why.** `train_lane.ensure_marked` (the LOCATED step) asks `fx.ready()` whether a named red member is
still READY, and `real_effects`' `ready` is filtered by `unheld`: a member the survey holds when the search names it is
journaled `marked` with "no longer READY: its newer tip rides a later train", a false reason, and is never turned back.
Both pieces are the jobs half's own, so it is no rule of this union; it is the sibling of rule 15's skip-mark, and its
fix (ask the unfiltered list, or the report itself) belongs with a note of its own. And
`docs/rearchitecture/DESIGN-orchestrator-loop.md` section 17.7 (the audit pre-check) still says the planner schedules
the finisher of a member dropped under `## Train audits RED`, which section 7.4 makes a turn-back, the lane's.
