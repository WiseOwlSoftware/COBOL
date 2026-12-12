## Entry 4684 — 2026-12-11 15:23 PST — The loop names a stall in the account's inbox

On 2026-12-11 the loop ran fourteen enqueue units that collected nothing, then waves and campaigns that each planned
0 groups. Every handoff read `done`, so the circuit breaker never fired, and no one was told (kb/Work PB7017).

`next_unit.py` now reads the last six units of `units.jsonl` as it chooses. If all six ended `done` in under 300 s
and they were at most two unit types, it writes one `loop` question to the running account's inbox, cut to the
mailbox's body limit. The question is not repeated while it stays open, and one that cannot be written is said on
stderr without failing the choice. The inbox watcher wakes the attended session, which acts on
what holds the work. Replayed over the whole history it names 28 runs: 15 wave and campaign alternations planning
nothing, 12 involving quick enqueue units of the PB7014 kind and 1 campaign and resume; on 2026-12-11 the enqueue run from 13:36 and the 14:50 wave and campaign alternation. `test_stall.py` covers
both stalls of record, reasons that name different notes, each condition that clears a stall, the body cut, the stderr
fallback and the once-only message; each case fails when its rule is removed.

