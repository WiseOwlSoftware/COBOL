## Entry 4456 — 2026-12-06 15:03 PST — PB6841: Stage 2's clearing reaches every folder that holds a test accepted at 85

PB6562 ran `clear.py` and `rewrite.py` over `cases/*@1985-*`, which reaches 50 of the 172 tests that name the 338
accepted-uncleared rows; the other 122 sit in 2023-numbered clause folders (`11.10-PROGRAM-ID`, ...) that accept at 85.
This entry runs the same procedure over the 178 folders that hold a test marked `portable: unverified` and accepted at 85.

What the re-probe showed: `suite_status.py --edition 85` at 10c61b1bba read 1,035 rows with no cleared test, 338 of them
accepted-uncleared. `clear.py` took 671 candidates, cleared 367 and refused 304 by the lint; `rewrite.py --apply` over the
273 numeric-DISPLAY refusals rewrote 227 (32 SKIP, 14 DIFF, each rewrite proven by a run at 85 equal to the old `.out` under
zero suppression); a second `clear.py` cleared 217 more and refused 87, a third none.

Recorded: `coverage.py --record`, `generate.py` (1,927 to 2,414 tests in the suites), WiseOwl 2,285 of 2,285 PASS at 85 and
664 of 664 at 2002, 2014 and 2023, GnuCOBOL 3.2.0 under WSL over the whole 85 population (PASS 1,678, FAIL 582, NOT
APPLICABLE 8, NO VERDICT 17) recorded by `measurements.py record`. The two tests accepted at later editions whose
per-edition `.out` had the unsuppressed digits (pb526 at 2002, pb5120 at 2023) took the same zero suppression; a run at
those editions had found them. Eight new GnuCOBOL failures were adjudicated `gnucobol-nonconformance` with the test's own
checked rule. Status line after: rows 786 (accepted-uncleared 89), second compiler 0, points 1,006, NIST 6,660.

The 87 tests that stay marked are the lint's residue: 55 numeric DISPLAY forms the rewrite does not reach (30 unsigned items
it cannot place, 16 signed with the sign not separate, 9 computational usage), 10 text past column 72, 8 DISPLAY UPON a
device, 7 symbolic-character or national items, and 7 others, each with its reason in the addendum. Design §8 Stage 2 now
says the tools run over every folder holding a test accepted at 85.

The review (round 1) found the rewrite routing a numeric item with BLANK WHEN ZERO through a second BLANK WHEN ZERO
edited item, which hid the clause pb566, pb510 and l1c04 test; such an item is numeric edited (§1985:VI.5.4.4 GR2), so
the lint now passes it as written and the rewrite never touches it. The rewrite also moved every DISPLAY that followed a
statement, and pseudo-text with it, which undid l1c17_separator_spaces's witness of a period and spaces between two
sentences on one line; it now moves only a DISPLAY it rewrites. The 65 tests either change reached were rewritten again
from main and re-proved, the headers that quoted an old zero-padded image now quote the `.out`, and pb518 cleared with
the lint fix: rows 782 (accepted-uncleared 85), NIST 6,660 (NC107A's VALUE tests, met by the cleared pb577).

