*>--- conformance-case
*> id: g2023-file-status-occurs
*> rules: [SR-12.4.5.8.3-1]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: g2023-file-status-occurs-control
*> source-format: free
*>---
*> §2023:12.4.5.8.3 SR1 - "Data-name-1 shall not be subject to any OCCURS clauses": WS-FS has an
*> OCCURS clause.
IDENTIFICATION DIVISION.
PROGRAM-ID. P354RKOCB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RLF ASSIGN TO "P354RKOCB.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS DYNAMIC
        RELATIVE KEY IS WS-R2
        FILE STATUS IS WS-FS. *> <<
DATA DIVISION.
FILE SECTION.
FD RLF.
01 RL-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-RKT.
   05 WS-FS PIC XX OCCURS 3 TIMES.
01 WS-R2 PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "DONE"
    STOP RUN.
