      *>--- conformance-case
      *> id: c13r-line-paged-lines-overlap-flagged
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>     SR-13.18.35.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: c13r-line-clause-repeated-legal
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 "If any two or more lines, or groups of
      *> lines, overlap each other, they shall each be subject to a
      *> different PRESENT WHEN clause."
      *> The group of lines is lines 7 and 9, and line 8, a higher number
      *> than 7, stands inside it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RLN07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "c13rlovl.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 15 FOOTING 17.
       01  D1 TYPE DE.
           03  LINE 7 OCCURS 2 TIMES STEP 2.
               05  COLUMN 1 PIC X VALUE "A".
<<         03  LINE 8.
               05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
