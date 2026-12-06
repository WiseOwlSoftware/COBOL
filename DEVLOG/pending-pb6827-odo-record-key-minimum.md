## PB6827: at --std 85 a format 3 record of an indexed or sort-merge file is released no shorter than its key minimum

Re-probe (probes a2.cob and a3.cob of the 1985 re-read, on main before the change): `RECORD CONTAINS 57 TO 60` over an
`OCCURS 1 TO 10 DEPENDING ON N` record accepted a key at 20..24 (x = 57, §1985:VII.3.8.4 GR15 sizes the table at its maximum,
kb/Work PB5731) while the connector wrote the record at N = 1 as 12 characters, so distinct prime keys collided (22), a READ
answered 23, and a SORT input procedure ordered its records on spaces.

The branch first refused the entry by measuring x at the minimum occurrences. Review round 1 found that this silently overturned
PB5731 (its two accept-at-85 goldens were refused) and leaned on GR15's "may be different from the actual size" sentence, which
is about representation, not OCCURS DEPENDING. The fix now keeps PB5731's x and repairs the WRITE side: §1985:IX.4.9.4 GR11
keys the record by "the contents of the record keys" the program set (GR13), and 1985 has no size failure for a format 3
record ('44' is the RECORD IS VARYING clause's), so `FileModel.ReleaseFloor` sends a record shorter than x at x, with the
record area's content past its occurrences (D-WRT1), on the indexed WRITE and REWRITE and the RELEASE. Records already as long
as x and sequential and relative files are unchanged.

Witnesses, accepted at 85: prime key (WRITE 00 00, duplicate 22, READ, REWRITE, absent key 23), alternate keys (02 on a
duplicate AK, 22 on a duplicate AU through a USE procedure, READ by either key, 23), and a SORT RELEASE of an ODO record
sorted on a key past its 12 characters. PB5731's goldens accept again. COBOL9154 not used.
