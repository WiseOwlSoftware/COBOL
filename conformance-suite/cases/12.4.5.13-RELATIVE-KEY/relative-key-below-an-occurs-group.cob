*>--- conformance-case
*> id: relative-key-below-an-occurs-group
*> rules: [SR-12.4.5.13.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb354-relative-key-occurs-control
*> source-format: free
*>---
*> §2023:12.4.5.13.3 SR1: "Data-name-1 shall not be subject to any OCCURS clauses." The entry of WS-RK has no OCCURS
*> clause; the group above it has one, and WS-RK is subject to it.
*> Fails if the clause is looked for in the entry of data-name-1 only.
IDENTIFICATION DIVISION.
PROGRAM-ID. P31RKOG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "p31rkog.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS WS-RK. *> <<
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-RKT.
   05 WS-G OCCURS 3 TIMES.
      10 WS-RK PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    READ RLF NEXT AT END CONTINUE END-READ
    STOP RUN.
