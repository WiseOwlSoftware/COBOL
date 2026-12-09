## Entry 4543 — 2026-12-08 17:07 PST — PB6941: gate_growth's FIRED message names the open levers, not the built differential

Re-probe: `evaluate` on a 400 s week printed "build step 10 of PB4323 ... measure the changed-program fraction first",
sending the reader to PB4333's finished differential. Fix: one `NEXT_STEP` text in `scripts/gate_growth.py` replaces `STEP`
and `BUILD_IF_FRACTION_UNDER`; it says the differential is built, points at the PROGRAM DIFFERENTIAL line of `status`, and
names the two open levers (case families no digest covers; harness keys that keep moving, the runtime keeping `everything`).
No counts in the text, so it cannot go stale. The self-test arm now requires the lever words and fails on "build step 10",
"emit_fraction.py" or "under 10%". `docs/DOC_INDEX.md` row updated. `gate_growth.py --self-test`: OK.

