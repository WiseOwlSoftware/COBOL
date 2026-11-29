## PB6401: the gate's audits before READY and before a train's gate

Two trains on 2026-11-28 went RED six times on gate audits before any test ran (RETIRED NAMES, LINE ENDINGS, CODE CITATIONS,
BUILD TARGETS). Each was a slip that one member could have seen in seconds, and each was fixed by hand on the train branch.
The implementer's "cheap audits" were a hand-copied subset of the gate's, and nothing ran the gate's audit set on its own.

The fix keeps one list. `python scripts/gate.py --audits-only` runs the gate's audit phase alone: the same lane, the same
change scope (`audit_change`, now shared with `Gate._audits`) and the same `Host.audits` over `gate_audits.AUDITS`. It prints
its own verdict line, `=== GATE AUDITS: ... ===`. The implementer definition (step 8), the dispatch-spec template, the report
template and MANDATORY-PRACTICES T1 require it GREEN before READY. `train.build` runs it on the merged train first and names
each member whose changed path a red audit spells (`audit_offenders`). It drops that member through PB6398's `mark_red` (its report
turns SPLIT under `## Train audits RED`, so no plan retakes it and the planner schedules its finisher) and rebuilds without
it, so an audit red costs no gate and no bisection. The train lane builds through the same `train.build`. A red that no member explains is left to the gate. `train.release`
now writes the gated tip as the report's HEAD and lists the commits made on the train after its build. The build-time HEAD
had kept two released trains out of the review lane until the operator fixed their reports by hand.

Tests: a new drift test, `scripts/selftests/gate/test_audits_only.py`. In four lanes the run and the gate hand `Host.audits`
the same tooling flag and change scope; the run's body names no audit; the three READY texts name the command. Train cases
100 to 120 cover parsing the real `Host.audits` output, attribution by path boundary, a build that drops the offender and
rebuilds, a red nobody explains left alone, and the release writing the tip. A mutation run of the old behaviour turned four
expectations red. The self-tests of the changed scripts are GREEN, and so is `gate.py --audits-only` on this branch.
