      *>--- conformance-case
      *> id: report-line-counter-in-varying-clause
      *> rules: [2002-SR-8.4.2.14.2-1, 2014-SR-8.4.2.15.2-1,
      *>    SR-8.4.3.15.3-1]
      *> requires: [A.4.11]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: report-page-counter-in-varying-clause-control
      *>---
      *> §2023:8.4.3.15.3 SR1: "In the report section, PAGE-COUNTER and
      *> LINE-COUNTER may be referenced only in a SOURCE clause." The
      *> marked line refers to LINE-COUNTER in the VARYING clause, whose
      *> own rules admit any arithmetic expression after FROM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTRVAR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "ctrvar.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 1.
       REPORT SECTION.
       RD R1 PAGE LIMIT 20 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
          05 COLUMNS 1 4 7 PIC 9 SOURCE V
<<            VARYING V FROM LINE-COUNTER BY 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPTF.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPTF.
           DISPLAY "OK".
           STOP RUN.
