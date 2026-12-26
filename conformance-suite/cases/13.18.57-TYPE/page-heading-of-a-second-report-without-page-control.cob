      *>--- conformance-case
      *> id: page-heading-of-a-second-report-without-page-control
      *> rules: [2002-SR-13.16.55.2-12, 2014-SR-13.18.57.2-12,
      *>    SR-13.18.57.3-12, 1985-SR-XIII.3.20.3-3]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of page-heading-of-a-second-report-without-page:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203PH2C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "m12ph2.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES FIRST DETAIL 3.
       01  DET-1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       RD  R2 PAGE LIMIT IS 20 LINES FIRST DETAIL 3.
       01  TYPE PH LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "H".
       01  DET-2 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
