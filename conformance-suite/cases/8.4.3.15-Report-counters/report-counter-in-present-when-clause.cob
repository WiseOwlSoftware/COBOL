      *>--- conformance-case
      *> id: report-counter-in-present-when-clause
      *> rules: [2002-SR-8.4.2.14.2-1, SR-8.4.3.15.3-1,
      *>    2014-SR-8.4.2.15.2-1]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: report-counter-in-present-when-clause-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTRPW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "ctrpw.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS R1.
       REPORT SECTION.
       RD R1 PAGE LIMIT 20 LINES.
<<     01 D1 TYPE DETAIL LINE PLUS 1 PRESENT WHEN PAGE-COUNTER > 0.
          05 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPTF
           INITIATE R1
           GENERATE D1
           TERMINATE R1
           CLOSE RPTF
           DISPLAY "OK"
           STOP RUN.
