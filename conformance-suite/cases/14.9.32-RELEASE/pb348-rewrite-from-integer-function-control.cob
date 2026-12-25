*>--- conformance-case
*> id: pb348-rewrite-from-integer-function-control
*> rules: [SR-14.9.32.3-2, SR-14.9.35.3-9, 2014-SR-14.9.33.2-8,
*>    2002-SR-14.8.33.2-9]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*>---
*> The control of
*> pb348-rewrite-from-integer-function:
*> the same program with the violation removed.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB348N3-C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F-IO ASSIGN TO "pb348n3.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F-IO.
01 F-REC PIC X(8).
WORKING-STORAGE SECTION.
01 WS-A PIC X(8) VALUE "ABCDEFGH".
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT F-IO
    MOVE SPACE TO F-REC
    WRITE F-REC
    CLOSE F-IO
    OPEN I-O F-IO
    READ F-IO AT END CONTINUE END-READ
    REWRITE F-REC FROM FUNCTION UPPER-CASE(WS-A)
    CLOSE F-IO
    DISPLAY "OK"
    STOP RUN.
