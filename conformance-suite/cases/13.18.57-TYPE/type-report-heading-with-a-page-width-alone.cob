      *>--- conformance-case
      *> id: type-report-heading-with-a-page-width-alone
      *> rules: [2002-SR-13.16.55.2-12, 2014-SR-13.18.57.2-12,
      *>    SR-13.18.57.3-12]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of type-page-heading-with-a-page-width-alone-flagged:
      *> a REPORT HEADING needs no page limit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYRHWID.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "TYRHWID.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 PAGE LIMIT 80 COLUMNS. 01 TYPE RH LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "F".
       01  TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
