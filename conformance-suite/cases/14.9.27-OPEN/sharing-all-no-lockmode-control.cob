*>--- conformance-case
*> id: sharing-all-no-lockmode-control
*> rules: [SR-14.9.27.3-8, 2002-SR-14.8.26.2-6, 2014-SR-14.9.26.2-6]
*> accept: {from: 2002}
*> requires: [A.4.7]
*> source-format: free
*>---
*> The control of
*> sharing-all-no-lockmode:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGSR8-C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "f.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER LOCK MODE IS AUTOMATIC.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(8).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F
    CLOSE F
    DISPLAY "OK"
    STOP RUN.
