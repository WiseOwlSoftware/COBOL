*>--- conformance-case
*> id: pb429-line-counter-receiving-control
*> rules: [SR-8.4.3.15.3-3, SR-14.9.25.3-4, 2002-SR-8.4.2.14.2-3,
*>    2014-SR-8.4.2.15.2-3]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of
*> pb429-line-counter-receiving:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB429LCR-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb429lcr.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS RPT1.
       WORKING-STORAGE SECTION.
       01  W PIC 9999 VALUE 0.
       REPORT SECTION.
       RD  RPT1 PAGE LIMIT 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT.
           INITIATE RPT1.
           GENERATE DETAIL-LINE.
            CONTINUE.
           MOVE LINE-COUNTER TO W.
           DISPLAY "OK".
           TERMINATE RPT1.
           CLOSE RPT.
           STOP RUN.
