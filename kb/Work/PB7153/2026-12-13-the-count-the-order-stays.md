# PB7153 — the count, and the verdict: the gate's order stays

## The count

Every gate verdict file on this host was read (`TestResults/build-local/<run>/verdict.json` under each worktree): 140
files in 56 worktrees, from 2026-10-23 to 2026-12-14, both accounts.

**1. Code-lane gates that touched tooling: 69.** GREEN 41. RED 26: on an audit alone 22, on an audit and a host 1, on
no audit 3. NOT RUN 2.

**2. The 22 red on an audit alone.**

- 14 ended before any host had run, the audit phase a median 94 s. Their first red audits: COMMENT HISTORY ADDED 4,
  POINTS RECORD 85 3, BUILD TARGETS 2, and one each of PIN GROWTH, RETIRED NAMES, WORK REGISTER, RENDERED VIEWS and
  LINE ENDINGS. For these the order is already the fast one: a red audit stops the gate before the slot.
- 8 ended after a host had run, all of them on SELF-TESTS, the audit phase a median 810 s. These are the gates the
  note is about. The next gate of the same worktree found a host up to date in 6 of them and none in 1; 1 had no
  later gate.

**3. The 41 green.** Wall time a median 1236 s, the audit phase a median 411 s. The wait for the audits after the
hosts had finished was 0 s in 25 and over 60 s in 15, 113 minutes in all.

## What audits-first would have cost and saved

Waiting for the audits before the slot adds the audit phase to every green gate and takes away the wait after the
hosts. At the audits' measured times that is a median 5.5 minutes more on each green gate, 362 minutes over the 41. If
the audits ran in six tenths of their time with no host beside them, it is 3.0 minutes each, 189 minutes in all. It
would have brought the 8 red verdicts about 45 minutes sooner in all.

## Verdict

**The order stays.** The note's condition was that the red ones be common and the green cost under a minute. Eight of
69 gates are the case, and the green cost is three to five and a half minutes a gate: four to eight times the minutes
saved, paid on the gates that land.

The pre-check (`python scripts/gate.py --audits-only`) stays the way to get an audit verdict without a slot, at the
head and base the gate will measure.

## What the count showed beside the question

In the 8 gates the runner knew of the red self-test minutes before the gate said anything: an audit's output is
captured and printed as one block when the audit ends, and SELF-TESTS ends when its last self-test does. The cost
measured here is the wait for the verdict, and a line the moment a self-test is red would remove most of it without
changing the order. That is a change to the gate's printing, filed on its own.
