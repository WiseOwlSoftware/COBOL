## A hold is a status: `work.py check` refuses a hold written only in prose (PB6183)

Wave 20262303's plan came back with one group, PB5900, for the 13th time. The owner holds PB5900 for 2014 (order of
2026-11-15), but the hold lived only in the note's title and opening line while its frontmatter said `status: open`, so
`waiting_on`, `work.py next` and the planner's `ready_notes_view` read it as ready. The fix uses the hold the register
already has, `status: owner` (or `blocked`): `register_problems` now refuses an open or half note whose unquoted title or
opening line says "NOT to be fixed now" (`work.prose_hold`), and PB5900 moves to `status: owner`. With PB5900 back at
`status: open`, `work.py check` prints one problem naming PB5900.md; at `owner` it passes and `work.py next` no longer
lists it. `test_work.py` case_25 pins both refused shapes and the two that pass.

The branch's first gate (run 000001-20261203T200632Z) was RED only on harness non-observations (NIST OBSQ4A, OBSQ5A;
RepoDrift AnalyzerBuildsOnce) on a host at 100 % load. PB6643 (DEVLOG 4331) now reads that as `NOT RUN [host-exhausted]`;
the branch is gated again in its train.

On replay (wave 20262315), PB5900 had itself landed on main (0dc5905b2a), so its `status: owner` move and addendum were dropped; the check and case_25 stand.
