## Entry 4589 — 2026-12-09 13:18 PST — 1985 code reads: the owed five read, PB6937 retired on §1985:II.2.1.4.3

Account 2 read the five 1985 rows `code_reads.py plan` owed at f9ece4b18d: three KEPT rows never read
(1985-GR-VII.4.4.4-13, 1985-GR-VII.4.6.4-5, 1985-GR-IX.4.6.4-3) and two whose fix had landed since their read
(1985-SR-IV.4.3.8.1-L2.2 after PB6498, 1985-GR-VIII.2.4.4-8 after PB6771). The reader found all five CONFORMS; the refuter
upheld four and overturned READ GR13 on a file written VARYING and read through a fixed FD. Adjudicated CONFORMS: record type
is a fixed file attribute whose OPEN validation §1985:VII.4.3.4 GR8 leaves to the implementor, and PB802 validates none.

The IX.4.6.4-3 read probed PB6937's own symptom and found it the fixed-length outcome. PB6937 said 1985 has no latitude
for a file with no RECORD clause; §1985:II.2.1.4.3 grants exactly that, so PB6937 is retired (addendum
`kb/Work/PB6937/2026-12-09-1985-grants-the-latitude.md`). 1985 code reads: 1347 confirmed, 0 contradicted, 0 undecided,
0 owed, 9 stale (were 1342 · 2 · 3 · 3 KEPT owed).

