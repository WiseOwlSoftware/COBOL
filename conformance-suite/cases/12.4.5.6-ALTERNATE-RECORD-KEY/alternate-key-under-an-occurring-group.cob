*>--- conformance-case
*> id: alternate-key-under-an-occurring-group
*> rules: [SR-12.4.5.6.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb354-alternate-key-occurs-control
*> source-format: free
*>---
*> §2023:12.4.5.6.3 SR1: "Data-name-1 and data-name-2 shall not be subject to any OCCURS clauses." The entry of the
*> alternate key has no OCCURS clause; that of the group IX-AG, to which it is subordinate, has one, so the key is a
*> table element. A compiler that looks at the entry of the key only accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. AKUOCC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "akuocc.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS IX-ALT. *> <<
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(6).
   05 IX-AG OCCURS 2 TIMES.
      10 IX-ALT PIC X(4).
   05 IX-DATA PIC X(6).
PROCEDURE DIVISION.
MAIN.
    READ IXF NEXT AT END CONTINUE END-READ
    STOP RUN.
