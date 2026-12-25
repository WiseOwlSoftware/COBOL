      *>--- conformance-case
      *> id: c13r-type-report-no-page-legal
      *> rules: [2002-SR-13.16.55.2-12, 2014-SR-13.18.57.2-12,
      *>     SR-13.18.57.3-12]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form, without a PAGE clause, of the rule whose
      *> violations are the flagged tests c13r-type-report-page-*: each
      *> of those is this report with one report group entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RRPGL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rrpg.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 CONTROL IS CX.
       01  TYPE RH LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "R".
       01  TYPE CH CX LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "H".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       01  TYPE RF LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
