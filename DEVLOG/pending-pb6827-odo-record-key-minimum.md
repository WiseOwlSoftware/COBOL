## PB6827: at --std 85 the key check of a format 3 file measures an ODO record at the size the WRITE sends

Re-probe (probes a2.cob and a3.cob of the 1985 re-read, on this tree before the change): `RECORD CONTAINS 57 TO 60` over an
`OCCURS 1 TO 10 DEPENDING ON N` record accepted a key at 20..24 (x = 57, §1985:VII.3.8.4 GR15 sizes the table at its maximum) while
the connector wrote the record at N = 1 as 12 characters, so distinct prime keys collided (22) and READ answered 23.

Decision: the WRITE owns the size. GR15 states how a record is described ("may be different from the actual size"), GR14 gives
integer-4 no floor, and §1985:II.2.1.4.2 lets the OCCURS DEPENDING phrase affect a record's length. So x of §1985:IX.2.5.3 SR5 and
§1985:IX.2.7.3 SR4 is `min(integer-4, VaryMin)` (`FileModel.SpecifiedMinRecordSize`), the smallest record the WRITE sends; the
maximum-sized `RecordSizeRange` stays the SORT/MERGE comparison size. Both probes now answer COBOL0863 at 85. Other users of the
member (SORT/MERGE key rule, relative and sequential files, the 2002 arm where the integers bound the WRITE) read the same member
and need no further change. Goldens: two refused (prime, alternate), one accepted with a key inside the 12 characters. Targeted
runs: Conformance 16 passed, Unit 61 passed. COBOL9154 not used.
