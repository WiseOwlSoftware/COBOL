# PB5943 - the failing arm captured on CI, and its root fixed (2026-11-30)

**Captured.** Merge group run 46531364887 (merge d4085b8902, Windows script self-tests, 2026-11-30 22:56 UTC):

```
FAIL  a first ticket with a slot free waits for COMMIT while the admission refuses, then takes it (kb/Work PB5697):
      a refused waiter kept a slot or left the queue: SlotState(... cap=1, held={0: 'C'}, waiting=[(1, 'implementer', 'C')],
      held_s={0: 0.00059...} ... admission=Admission(ok=False, why='planted: room False, 1 held'))
```

**Root cause.** `GateSlots.acquire` took a free slot (`_try_slot`, which writes the label) and only THEN asked the commit
admission, giving the slot back on refusal, on every poll. A refused waiter therefore held the slot for an instant every
0.05 s. `held_s` 0.0006 s is the label's write time, so the reader caught a take, not a lock probe. The same window let a
real gate see the pool full. The arm's state read landed in it on a loaded runner.

**Fix.** `acquire` looks first (`_held`, a slot below the cap free), asks the admission with that held set, and calls
`_try_slot` only when it admits; a slot lost between the look and the take waits as a full pool does. The arm now counts
`_try_slot` calls while the admission refuses (exact, no sampling): the previous loop fails it with "took the slot 7
time(s)", the fix passes it (3 of 3 runs, 16 arms).

**Left, narrower:** `_held` probes each slot by lock-then-unlock, so two concurrent readers can still see one another's
probe as a hold for microseconds. No run has shown it; it is not this failure (a probe writes no label).
