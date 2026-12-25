      *>--- conformance-case
      *> id: absolute-lines-of-two-repetitions-out-of-order
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: absolute-lines-of-two-repetitions-in-order-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 a (§2014:13.18.35.2, §2002:13.16.33.2):
      *> "If any two or more absolute lines are defined using line
      *> numbers that are not in increasing numerical order, they shall
      *> each be subject to a different PRESENT WHEN clause." An OCCURS
      *> clause "causes the entry to define integer-2 distinct report
      *> items" (§2023:13.18.38.4 GR10), here the absolute lines 5, 9,
      *> 7 and 11, in this order: 7 comes after 9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "absout.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 25 FOOTING 27.
       01  D-1 TYPE DE.
           02  OCCURS 2 TIMES STEP 2.
<<             03  LINE 5.
                   04  COLUMN 1 PIC X VALUE "A".
               03  LINE 9.
                   04  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
