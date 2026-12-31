---
cells: ["`recording-mode`", "`RECORDING MODE IS mode` in a file description entry, *mode* one of `F` (`FIXED`), `V` (`VARIABLE`), `U` and `S`; it chooses the record format of a record sequential file. No word is reserved", "IBM Enterprise COBOL, GnuCOBOL", "flagged", "`RECORD CONTAINS integer-1` for records of one length, `RECORD IS VARYING` for records of several (§2023:13.18.43)"]
---
**RECORDING MODE says how a record sequential file keeps its records.** `F`: every record has one length, and a shorter
record is filled, as in a file with no RECORD clause. `V`: the file keeps the length of each record, as with `RECORD IS
VARYING`; the sizes are those of the record descriptions, and a `RECORD CONTAINS integer-1` beside it states the largest.
`S` is `V`: a spanned record is one laid over blocks, and a file here has none. `U` makes a record a block whose length
only the device keeps: with records of one length the file is a fixed one.

A mode that contradicts the entry is refused (COBOL9840): `F` beside a variable-length RECORD clause or a record whose
length varies, and `U` with records of several lengths, because nothing in the file would tell them apart. A file whose
format is settled by its organization (line sequential, relative, indexed) or by its reports takes no choice, so the
clause draws the warning COBOL9841 there. The blocked forms of job control (`FB`, `VB`) are no modes in COBOL.

GnuCOBOL reads the clause and does nothing with it: a file it writes with `V` and records of two lengths has the format
its run-time configuration chooses. IBM's meaning is the one kept here, since a program that says `V` reads back the
lengths it wrote.
