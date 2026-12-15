## Entry 4779 — 2026-12-14 23:08 PST — The gate's checks lower themselves and wait in a pool of their own

At 21:05 the owner reported the host pegged at 100 %. Among the processes was a train-lane READY stamp's
`gate.py --audits-only`, at Normal priority, beside a gate that build-local had started BelowNormal. The stamp
was doing what it was written to do: it held a landing-class gate slot and ran the gate's 45 audits, then the
preflight. The cause was that priority was left to whoever started the checks, and that same pattern shows up in
every other place the checks run outside a gate. The train's pre-check, the probe's controls, `ready.py stamp`
run by hand, and every implementer's and finisher's READY proof each start `gate.py --audits-only` or
`preflight.py` at their own priority. All but the lane's stamp and the probe hold no slot, so nothing limits
how many run at once.

Fixing each caller would have left the next caller to forget the rule, so the fix puts it in the work itself.
`process_job.below_normal()` lowers the process to BelowNormal. Windows children inherit that class, and POSIX
children inherit niceness 10. The function never raises a process that is already lower. `gate.py` (every form
that runs work), `self_tests.py` and `probe.py` call it first in `main`. `gate_slot.hold_check()` calls it too,
then holds a slot of a new CHECK POOL, a second pool beside the gate pool in the slot directory. The pool has its
own tickets, settings (`set-check-cap`) and hold history, and no commit admission. `gate.py --audits-only` and
`preflight.py` take that slot in `main`, so a hand run, a lane run and an agent's run all wait in the same queue.
A check started inside a holder's tree inherits `WISEOWL_CHECK_SLOT` and takes no slot, so it cannot deadlock on
its own holder. The lane's stamp passes `landing` as the class for its children.

The measurement ran the 44 non-self-test audits as named audits, the same fan-out without the self-tests (which
already have a machine-wide budget). Four concurrent runs on the old code: 314.5 s wall, 3,097 CPU seconds, a mean of 9.8 cores and a 5-second peak of 18.7. The same four with the
check pool at cap 2: 617.8 s wall, 2,798 CPU seconds, a mean of 4.5 and a peak of 9.4; the second pair waited about 315 s, and each run's own audits took as long as before. The audits turned out to be bound by their slowest audit, not by CPU. The cap is still 2, because the pool also holds the preflight, which is a solution build and its test hosts, the same shape the gate cap of 2 bounds. DESIGN-test-build-ci.md section 3.14.6 records the trade and the reading that would raise the cap. The pool is separate from the gate slots: a gate slot would have put every READY proof behind the gates it is meant to spare.

A drift test (`scripts/selftests/_tree/check_pool/`) checks that every entry calls its guard. It also refuses a
live script that runs the work without being an entry, and an in-process call to a check's body. On real
processes it shows that a Normal-started holder and its child run BelowNormal, that the second check waits at
cap 1, and that a nested check takes no slot. On main the test is RED on all three counts.

