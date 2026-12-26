      *>--- conformance-case
      *> id: c13r-line-clause-regions-legal
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>     SR-13.18.35.3-6, 1985-SR-XIII.3.8.3-8,
      *>    1985-SR-XIII.3.9.3-5]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal form of the page regions of a report heading,
      *> a control footing, a page footing and a report footing, whose
      *> violations are the flagged tests
      *> c13r-line-paged-*-region-flagged: each of those is this report
      *> with one line changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLNRL.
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
       01  TYPE RH.
           03  LINE 1.
               05  COLUMN 1 PIC X VALUE "H".
       01  TYPE DE.
           03  LINE 7.
               05  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF FINAL.
           03  LINE 16.
               05  COLUMN 1 PIC X VALUE "C".
       01  TYPE PF.
           03  LINE 18.
               05  COLUMN 1 PIC X VALUE "P".
       01  TYPE RF.
           03  LINE 19.
               05  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
