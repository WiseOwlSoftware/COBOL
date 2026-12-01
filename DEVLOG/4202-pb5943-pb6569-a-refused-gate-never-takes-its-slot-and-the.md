## Entry 4202 — 2026-11-30 18:47 PST — PB5943, PB6569: a refused gate never takes its slot, and the nightly of 2026-11-30

`GateSlots.acquire` took a free slot and only then asked the commit admission (PB5697), giving the slot back on every
refused poll, so a refused waiter looked like a holder to any reader in between. The PB5697 self-test arm caught it on a
Windows CI runner (`held={0: 'C'}`, merge group of PR #2220), which is the intermittent red PB5943 had never captured.
The loop now asks the admission first and takes the slot only when it admits; the arm counts takes instead of sampling
state, and fails on the old loop ("took the slot 7 time(s)").

The nightly's two reds (PB6569): the audits and Linux post-build self-test jobs get 35 and 25 minute limits (2x their
longest recent runs, 14.9 and 10.1 min, plus room), and the shard weights are regenerated (119 unnamed classes; PB5553,
the root, stays open).

