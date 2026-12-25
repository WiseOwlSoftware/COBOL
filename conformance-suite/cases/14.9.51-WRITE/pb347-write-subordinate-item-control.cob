*>--- conformance-case
*> id: pb347-write-subordinate-item-control
*> rules: [SR-14.9.51.3-5, 2014-SR-14.9.47.2-5, 2002-SR-14.8.47.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb347-write-subordinate-item: the operand is the record,
*> qualified by its file.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB347WSIC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IOF ASSIGN TO "pb347-write-subordinate-item-c.dat"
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
    WRITE IO-REC OF IOF
    CLOSE IOF
    OPEN INPUT IOF
    READ IOF AT END DISPLAY "END" NOT AT END DISPLAY IO-REC END-READ
    CLOSE IOF
    STOP RUN.
