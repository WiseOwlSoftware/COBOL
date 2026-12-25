      *>--- conformance-case
      *> id: c13n2-value-condition-name-in-report-ok
      *> rules: [SR-13.18.63.3-30, 2014-SR-13.18.63.2-25,
      *>    2002-SR-13.16.61.2-22]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-condition-name-in-report: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2637F552F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "c13n2cn.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DT TYPE DETAIL.
           05 LINE 1 COLUMN 1 PIC 9 SOURCE W.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DT
           TERMINATE R1
           CLOSE PRT
           DISPLAY "DONE"
           STOP RUN.
