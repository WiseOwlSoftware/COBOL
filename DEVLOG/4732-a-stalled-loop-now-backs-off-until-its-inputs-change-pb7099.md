## Entry 4732 — 2026-12-12 22:26 PST — A stalled loop now backs off until its inputs change (PB7099)

The loop's stall detector named a spin and left the choice alone, so six campaign units in 30 minutes each re-ran the
planner and dispatched nothing. A named stall now holds the loop: the choice is `idle` until main, the register or the
dispatch ledger changes, then one unit runs, and a no-op one takes the hold again. An operator's steer is never held.

