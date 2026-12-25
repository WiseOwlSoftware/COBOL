      *>--- conformance-case
      *> id: pb1431-linage-counter-report-source-bare-control
      *> rules: [SR-8.4.3.14.3-1, 2014-SR-8.4.2.14.2-1,
      *>    2014-GR-13.18.34.3-7, 2002-GR-13.16.32.3-7, GR-13.18.34.4-7]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of pb1431-linage-counter-report-source-bare: the
      *> same program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1431BARC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LPF ASSIGN TO "pb1431bar.lst".
           SELECT RPT-F ASSIGN TO "pb1431bar.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  LPF LINAGE IS 5 LINES.
       01  LREC PIC X(10).
       FD  RPT-F REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-N PIC 99 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  D1 TYPE DETAIL LINE 3.
           05  COLUMN 1 PIC 99 SOURCE W-N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
