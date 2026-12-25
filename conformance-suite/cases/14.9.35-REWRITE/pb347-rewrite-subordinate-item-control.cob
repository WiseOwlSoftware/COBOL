*>--- conformance-case
*> id: pb347-rewrite-subordinate-item-control
*> rules: [SR-14.9.35.3-1, 2014-SR-14.9.33.2-1, 2002-SR-14.8.33.2-2]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*>---
*> The control of pb347-rewrite-subordinate-item: the operand is the record,
*> qualified by its file.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB347RSIC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IOF ASSIGN TO "pb347-rewrite-subordinate-item-c.dat"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD IOF.
01 IO-REC.
   05 IR-KEY PIC X(3).
   05 IR-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT IOF
    MOVE "AAAaaaaa" TO IO-REC
    WRITE IO-REC
    CLOSE IOF
    OPEN I-O IOF
    READ IOF AT END DISPLAY "END" END-READ
    MOVE "BBBbbbbb" TO IO-REC
    REWRITE IO-REC OF IOF
    CLOSE IOF
    OPEN INPUT IOF
    READ IOF AT END DISPLAY "END" NOT AT END DISPLAY IO-REC END-READ
    CLOSE IOF
    STOP RUN.
