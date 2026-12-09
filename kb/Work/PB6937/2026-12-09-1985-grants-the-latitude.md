---
title: "PB6937 addendum - retired: 1985 grants the fixed-or-variable latitude for a file with no RECORD clause (§1985:II.2.1.4.3)"
kind: adjudication
filed: 2026-12-09
---

# PB6937 is not a defect, and 1985-GR-VII.4.4.4-13 conforms

**PB6937's premise is contradicted by the 1985 text.** The note says "1985 has no implied-RECORD-clause latitude; the only
fixed-or-variable latitude 1985 grants is Format 3". §1985:II.2.1.4.3 (Implementor-Defined Record Types): "Where no RECORD
clause is specified in the file description entry for a file, or where the RECORD clause specifies a range of character
positions, it is implementor defined whether fixed length or variable length records are obtained." The compiler obtains
FIXED records at the largest record description (determination D-FRA), so a REWRITE through the 8-character record of a
file whose fixed record is 16 writes the whole 16-character record area: `K002ABCDXXXXXXXX` is the fixed-length outcome, and
§1985:IX.4.6.4 GR3 (sizes "may or may not be equal") is met, as the 2026-12-09 code read of 1985-GR-IX.4.6.4-3 found and
its refuter upheld (E:/COBOL-coord/scratch/coderead-1985-owed-20261209/out/, probe rw3a A1 `[K001s1s1LLLLLLLLLLLL]`).
Status: retired.

**1985-GR-VII.4.4.4-13 (READ of a record whose size differs from the record area).** The refuter overturned the reader on
one probe: a file WRITTEN as `RECORD IS VARYING 1 TO 20` and READ through an FD `RECORD CONTAINS 10` returns 00 with the
4-byte length header in the record area. That program describes one file with two conflicting record types. The record
type and the minimum and maximum record size are FIXED FILE ATTRIBUTES (§1985:II.1, Amendment 2's text), and
§1985:VII.4.3.4 GR8: "The implementor defines which of the fixed file attributes are validated during the execution of the
OPEN statement." The owner's decision PB802 ("match GnuCOBOL's implementation in spirit. No sidecar of any type") is this
implementation's choice: OPEN validates no record type, as GnuCOBOL does not, so the READ of a file described against its
own attributes is outside what any rule of READ governs; §1985:II.2.1.4's sentence on record length headers describes a
file read under its own attributes. The rule as read (truncation and size of a correctly described file) conforms, upheld
by the refuter's own probe p1a. Code read adjudicated CONFORMS on this note.

Citations checked with `cite.py`: §1985:II.2.1.4.3 (OK), §1985:II.2.1.4 (located by --find), §1985:VII.4.3.4 GR8 (the
refuter's check, OK).
