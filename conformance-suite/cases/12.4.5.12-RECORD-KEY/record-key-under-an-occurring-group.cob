*>--- conformance-case
*> id: record-key-under-an-occurring-group
*> rules: [SR-12.4.5.12.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb354-record-key-occurs-control
*> source-format: free
*>---
*> §2023:12.4.5.12.3 SR1: "Data-name-1 and data-name-2 shall not be subject to any OCCURS clauses." The entry of
*> IX-KEY has no OCCURS clause; that of the group IX-KG, to which it is subordinate, has one, so IX-KEY is a table
*> element. A compiler that looks at the entry of the key only accepts it.
IDENTIFICATION DIVISION.
PROGRAM-ID. RKUOCC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "rkuocc.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY. *> <<
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KG OCCURS 2 TIMES.
      10 IX-KEY PIC X(3).
   05 IX-DATA PIC X(10).
PROCEDURE DIVISION.
MAIN.
    READ IXF NEXT AT END CONTINUE END-READ
    STOP RUN.
