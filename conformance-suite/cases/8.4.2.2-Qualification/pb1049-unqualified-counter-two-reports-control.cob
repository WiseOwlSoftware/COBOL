*>--- conformance-case
*> id: pb1049-unqualified-counter-two-reports-control
*> rules: [SR-8.4.2.2.3-9, SR-8.4.2.2.3-10, 2014-SR-8.4.1.1.2-10,
*>    2014-SR-8.4.2.15.2-2, 2002-SR-8.4.1.1.2-8]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of
*> pb1049-unqualified-counter-two-reports:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1049N1-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P1 ASSIGN TO "pb1049n1a.txt".
           SELECT P2 ASSIGN TO "pb1049n1b.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  P1 REPORT IS R1.
       FD  P2 REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 99 VALUE 0.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE PAGE-COUNTER.
       RD  R2 PAGE LIMIT IS 30 LINES.
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE PAGE-COUNTER.
       PROCEDURE DIVISION.
           OPEN OUTPUT P1 P2.
           INITIATE R1 R2.
            MOVE PAGE-COUNTER OF R1 TO WS-N.
           TERMINATE R1 R2.
           CLOSE P1 P2.
           DISPLAY "OK"
           STOP RUN.
