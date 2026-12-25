*>--- conformance-case
*> id: lock-mode-multiple-sequential-control
*> rules: [SR-12.4.5.9.3-2, 2014-SR-12.4.4.8.2-1, 2002-SR-12.3.4.8.2-1]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*>---
*> The control of lock-mode-multiple-sequential:
*> the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR2K.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "f.dat" ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS AUTOMATIC.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(8).
PROCEDURE DIVISION.
MAIN. STOP RUN.
