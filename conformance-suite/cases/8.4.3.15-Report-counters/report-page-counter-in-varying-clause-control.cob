      *>--- conformance-case
      *> id: report-page-counter-in-varying-clause-control
      *> rules: [2002-SR-8.4.2.14.2-1, 2014-SR-8.4.2.15.2-1,
      *>    SR-8.4.3.15.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of report-page-counter-in-varying-clause: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTRVAR-C.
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
              VARYING V FROM K BY 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPTF.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPTF.
           DISPLAY "OK".
           STOP RUN.
