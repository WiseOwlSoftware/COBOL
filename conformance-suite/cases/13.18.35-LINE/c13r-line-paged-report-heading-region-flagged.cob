      *>--- conformance-case
      *> id: c13r-line-paged-report-heading-region-flagged
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6, 1985-SR-XIII.3.8.3-8, 2002-GR-13.16.55.3-8,
      *>    2014-GR-13.18.57.3-8, GR-13.18.57.4-8, 2002-GR-13.16.37.3-2,
      *>    2014-GR-13.18.39.3-2, GR-13.18.39.4-2, 2002-GR-13.16.37.3-4,
      *>    2014-GR-13.18.39.3-4, GR-13.18.39.4-4,
      *>    1985-SR-XIII.3.15.3-1]
      *> flag: {kind: syntax, at: {from: 85}, why: "the line and the
      *>    limits of the page are integers in the source"}
      *> control: c13r-line-clause-regions-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 "Any absolute report lines shall be defined
      *> in such a way that no line appears above the upper limit or
      *> below the lower limit allowed for the report group."
      *> A report heading that shares its page ends above FIRST DETAIL,
      *> line 4, and this line is 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLN41.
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
<<         03  LINE 4.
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
