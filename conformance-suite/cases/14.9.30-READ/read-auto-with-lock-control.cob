*>--- conformance-case
*> id: read-auto-with-lock-control
*> rules: [SR-14.9.30.3-4, 2014-SR-14.9.29.2-4, 2002-SR-14.8.29.2-5]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*>---
*> The control of
*> read-auto-with-lock:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR4-C.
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
    OPEN OUTPUT F.
    CLOSE F.
    OPEN INPUT F.
    MOVE 1 TO K.
    READ F INVALID KEY DISPLAY "NONE" END-READ.
    STOP RUN.
