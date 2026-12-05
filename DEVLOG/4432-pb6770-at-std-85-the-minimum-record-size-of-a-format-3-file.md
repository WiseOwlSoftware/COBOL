## Entry 4432 — 2026-12-05 15:07 PST — PB6770: at --std 85 the minimum record size of a format 3 file is the smaller of integer-4 and the smallest record

PB6682 made `FileModel.SpecifiedMinRecordSize` the one answer to "the minimum record size specified for the file" and
took integer-4 of a format 3 RECORD clause. The 1985 re-read (slice 1985-r0505-a) found the case it missed: with
`RECORD CONTAINS 30 TO 50` over a 10-character record, a key at 21..25 compiled, the WRITE of the short record
succeeded (00) because 1985 states no GR19, and a READ by that key answered 23. §1985:VII.3.8.4 GR14 says "the size of
each data record is completely defined in the record description entry", so the minimum is now `Math.Min(integer-4,
RecordSizeRange.Min)` where the integers bound no WRITE (85 only). Both readers (the indexed key rules and the SORT/MERGE key rule)
take it; the 2023 arm stays at integer-4 because §2023:13.18.43.4 GR19 refuses the shorter WRITE (44), so compile and
run already agree there. Four conformance cases witness it, one accepted at the exact minimum. FILES_DESIGN gains the
paragraph naming the member and its two editions' answers.

The first cut measured the smallest record by `VaryMin` (each OCCURS DEPENDING ON table at its minimum occurrences) and the
gate went red on PB5731's two accepted witnesses: §1985:VII.3.8.4 GR15 sizes a format 3 record with its variable length
items at their maximum, so the smallest record is `RecordSizeRange.Min`, the measure PB5731 already chose. Left for a
ruling: such an ODO record is still written at its current extent, below its GR15 size.

