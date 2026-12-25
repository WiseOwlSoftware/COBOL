*>--- conformance-case
*> id: pb1431-linage-counter-report-present-when-control
*> rules: [SR-8.4.3.14.3-1, 2002-SR-8.4.2.13.2-1,
*>    2014-SR-8.4.2.14.2-1]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*>---
*> The control of
*> pb1431-linage-counter-report-present-when:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1431PWH-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb1431pwh.lst".
           SELECT RPT-F ASSIGN TO "pb1431pwh.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 5 LINES.
       01  LREC PIC X(10).
       FD  RPT-F REPORT IS R1.
        WORKING-STORAGE SECTION.
        01  N PIC 9 VALUE 2.
        REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
        01  D1 TYPE DETAIL LINE 3 PRESENT WHEN N > 1.
           05  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
