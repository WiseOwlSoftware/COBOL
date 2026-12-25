*>--- conformance-case
*> id: read-auto-with-lock
*> rules: [SR-14.9.30.3-4, 2014-SR-14.9.29.2-4, 2002-SR-14.8.29.2-5]
*> requires: [A.4.7]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: read-auto-with-lock-control
*>---
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR4.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "f.dat" ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM RELATIVE KEY IS K
        LOCK MODE IS AUTOMATIC.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(8).
WORKING-STORAGE SECTION.
01 K PIC 9(4).
PROCEDURE DIVISION.
MAIN.
    MOVE 1 TO K.
    READ F WITH LOCK.  *> <<
    STOP RUN.
