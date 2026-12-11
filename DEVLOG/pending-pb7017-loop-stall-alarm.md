## The loop names a stall in the account's inbox

On 2026-12-11 the loop ran fourteen enqueue units that collected nothing, then waves and campaigns that each planned
0 groups. Every handoff read `done`, so the circuit breaker never fired, and no one was told (kb/Work PB7017).

`next_unit.py` now reads the last six units of `units.jsonl` as it chooses. If all six ended `done` in under 300 s
and they chose at most two distinct unit-and-reason pairs, it writes one `loop` question to the running account's
inbox. The question is not repeated while it stays open. The inbox watcher wakes the attended session, which acts on
what holds the work. Replayed over the day's history, the rule names the enqueue run from its sixth unit and nothing
else. `test_stall.py` covers both stalls of record, each condition that clears a stall, and the once-only message;
each case fails when its rule is removed.
