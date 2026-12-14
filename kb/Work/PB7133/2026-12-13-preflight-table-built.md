# PB7133 — built: the preflight reads its failed cases by the population's table

**What landed.** The preflight's failed cases are classed by the table of DESIGN-landing-pipeline.md section 3.1 in the
one place the population's are (`scripts/gate_verdict.py` (`classed`), over `scripts/gate_legs.py` (`host_judgement`)),
read by `scripts/gate_legs.py` (`read_preflight`, `Legs.preflight`) and `scripts/preflight.py` (`preflight`). A
preflight with no FAILED case and an unjudged one ends the gate at the preflight through `scripts/gate.py`
(`Gate._lost`): `NOT RUN [host-exhausted]` or `NOT RUN [unobserved]`, exit 2; the next gate of the tree runs what it did
not pass. `Gate._lost` and the preflight's RED end read the red hosts as the verdict does (`Gate._judged_reds`) and name
every loss apart (`Gate._losses`). The words are one function each (`gate_verdict.unjudged_named`, `unobserved_named`),
for the gate and `preflight.py`.

**The table answers the recorded run with its second row, not its first.** Each of the recorded four carries the
`starved-child` primary signature (both attempts 100 % busy), and the table asks a signature first: they are UNJUDGED
(host), and the replay ends `NOT RUN [host-exhausted]`. The UNOBSERVED row is shown by the same four texts at 58 % busy.
The preflight had no reading of host exhaustion before this change; both rows are built through the one judgement
(`host_resources.judge`), with no second classifier.

**Witness tests.** `scripts/selftests/gate/test_preflight.py`: case_11 (the recorded trx read: no red, four UNJUDGED by
processor time; at 58 %, four UNOBSERVED; a log counting a failure the trx lacks stays red), case_12 (the recorded run
gated: NOT RUN [host-exhausted] at the preflight, exit 2, the record's `exhausted`, `unjudged` and preflight verdict, the
next gate GREEN running only the four and the population), case_13 (at 58 %: NOT RUN [unobserved]; the next gate RED —
UNJUDGED TWICE when unobserved again, GREEN with `observed_again` when observed; a preflight that passed nothing runs
again and is RED — UNJUDGED TWICE there), case_14 (the controls: a FAILED case beside three UNOBSERVED is PREFLIGHT RED
on it alone; a declared class that ran no case, and an exclusive stage's test red, beside them stay RED).
`scripts/selftests/preflight/test_verdict.py` case_12 (`preflight.py`: NOT RUN [host-exhausted], NOT RUN [unobserved],
RED beside them). `scripts/selftests/orchestrator/train_lane/test_train_lane.py` case_108 (the lane reads either
preflight end through `gate_outcome` as NONE and gates the same worktree again; the lane needed no change). On the code
at 520392e883 (its gate modules, with these cases and the planted host's `failures`) every new gate case fails: case_11
raises (no judgement exists there), case_12 fails 2 of its 3 expectations (the next gate's carry holds on either code),
case_13 5 of 5 and case_14 4 of 4, each line `RED — PREFLIGHT RED` naming all four; `preflight.py`'s case_12 fails 3 of
3 (`RED - 2 of 2 class(es) red`, exit 1). case_108 passes there too, as it confirms a path the lane already takes.

**Acceptance figure.** The recorded preflight, replayed: 4 reds before, 0 after; the gate's verdict `RED — PREFLIGHT
RED` before, `NOT RUN [host-exhausted]` (exit 2) after.

**What is left.** Nothing in this note's scope. The READY stamp on branch `pb7078-lane-stamp` (`ready.py` `Red`) reads
every preflight line that is not GREEN as a red and turns the report SPLIT; once both land, a `NOT RUN` preflight line
there is no verdict to stamp, to be run again, not a red.
