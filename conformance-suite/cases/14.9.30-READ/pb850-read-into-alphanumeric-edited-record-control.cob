*>--- conformance-case
*> id: pb850-read-into-alphanumeric-edited-record-control
*> rules: [SR-14.9.30.3-1, 2014-SR-14.9.29.2-1, 2002-SR-14.8.29.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb850-read-into-alphanumeric-edited-record: the same program with R2 of category alphanumeric.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB850RIAE-C.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SQF ASSIGN TO "pb850riae.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD SQF.
01 R1 PIC X(5).
01 R2 PIC X(5).
WORKING-STORAGE SECTION.
01 W PIC X(5).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT SQF
    MOVE "ABCDE" TO R1
    WRITE R1
    CLOSE SQF
    OPEN INPUT SQF
    READ SQF INTO W AT END CONTINUE END-READ
    CLOSE SQF
    DISPLAY "GOT " W
    STOP RUN.
