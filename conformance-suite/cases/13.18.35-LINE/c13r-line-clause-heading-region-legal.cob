      *>--- conformance-case
      *> id: c13r-line-clause-heading-region-legal
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>     SR-13.18.35.3-6, 1985-SR-XIII.3.8.3-8]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the page region of a page heading,
      *> whose violation is the flagged test
      *> c13r-line-paged-page-heading-region-flagged: that test is this
      *> report with the page heading line changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLNHL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rlreg.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL CX
           PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  TYPE PH.
           03  LINE 2.
               05  COLUMN 1 PIC X VALUE "H".
       01  TYPE DE.
           03  LINE 7.
               05  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
