# PB7032 result at the PB7032 branch head (2026-12-12)

`partition.py` on this slice: **rows 0 · points 16 · NIST 0** (was rows 86 · points 101 · NIST 650).

18 tests were written in `cases/VIII.*@1985-*` and `cases/IX.*@1985-*`; Wise Owl passes all 18 (the two flagged SORT twins are
refused with COBOL1757 at their marked lines). The 16 points that remain cannot be earned by any program: kb/Work PB7095 holds
the three causes (the matcher never marks the unchosen optional of an alternative, the optional inside a repetition, or the
RELATIVE KEY phrase the grammar parses outside the ACCESS MODE clause node). The note stays `open`, blocked by PB7095; it
closes when PB7095 lands and the partition reads `points 0`.

GnuCOBOL (3.2): 14 of 18 pass or are out of its population. Seven recorded failures: five GnuCOBOL nonconformances with their
§1985 citations (DELETE and REWRITE of an absent relative record, READ INTO a variable-length record, the duplicate
alternate key status 02) and two RERUN forms tests classed `non-portable-test`, since §1985:VII.2.12.4 GR2 lets an implementor
provide one RERUN form only.
