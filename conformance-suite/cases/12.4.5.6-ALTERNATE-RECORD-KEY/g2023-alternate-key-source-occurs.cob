*>--- conformance-case
*> id: g2023-alternate-key-source-occurs
*> rules: [SR-12.4.5.6.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-alternate-key-source-occurs-control
*> requires: [A.3-40]
*> source-format: free
*>---
*> §2023:12.4.5.6.3 SR1 - "Data-name-1 and data-name-2 shall not be subject to any OCCURS clauses":
*> IX-ALT, an item of the SOURCE phrase, has an OCCURS clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354ALOCB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IXF ASSIGN TO "P354ALOCB.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS IX-KEY
        ALTERNATE RECORD KEY IS PK SOURCE IS IX-DATA IX-ALT. *> <<
DATA DIVISION.
FILE SECTION.
FD IXF.
01 IX-REC.
   05 IX-KEY PIC X(6).
   05 IX-AG.
      10 IX-ALT PIC X(4) OCCURS 2 TIMES.
   05 IX-DATA PIC X(6).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT IXF CLOSE IXF
    STOP RUN.
