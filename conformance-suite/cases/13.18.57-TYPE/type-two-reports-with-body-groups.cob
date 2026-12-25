      *>--- conformance-case
      *> id: type-two-reports-with-body-groups
      *> rules: [2002-SR-13.16.55.2-15, 2014-SR-13.18.57.2-15,
      *>    SR-13.18.57.3-15]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of type-second-report-without-a-body-group-flagged:
      *> the one group of R2 is a DETAIL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TY2RPTC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TY2RPTC.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R1 R2.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  R1.
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       RD  R2.
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
