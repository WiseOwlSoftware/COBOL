*>--- conformance-case
*> id: lock-mode-multiple-sequential
*> rules: [SR-12.4.5.9.3-2, 2014-SR-12.4.4.8.2-1, 2002-SR-12.3.4.8.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: lock-mode-multiple-sequential-control
*> requires: [A.4.7]
*> source-format: free
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR2.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "f.dat" ORGANIZATION IS SEQUENTIAL *> <<
        LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(8).
PROCEDURE DIVISION.
MAIN. STOP RUN.
