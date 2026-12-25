      *>--- conformance-case
      *> id: absolute-lines-of-two-repetitions-in-order-control
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of absolute-lines-of-two-repetitions-out-of-order:
      *> the lines are 5 and 9, 10 and 14.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "absctl.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 25 FOOTING 27.
       01  D-1 TYPE DE.
           02  OCCURS 2 TIMES STEP 5.
               03  LINE 5.
                   04  COLUMN 1 PIC X VALUE "A".
               03  LINE 9.
                   04  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
