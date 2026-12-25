      *>--- conformance-case
      *> id: step-keeps-every-repetition-apart-control
      *> rules: [2002-SR-13.16.36.2-23, 2014-SR-13.18.38.2-26,
      *>    SR-13.18.38.3-26]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR26 (§2014:13.18.38.2 SR26, §2002:13.16.36.2
      *> SR23): integer-3 "shall be sufficient to prevent the
      *> overlapping of any line (in the case of vertical repetition)
      *> or column (in the case of horizontal repetition) of any two
      *> consecutive repetitions of the associated report item." The
      *> control of step-puts-a-line-on-a-line-of-the-next-repetition
      *> and of step-puts-a-line-on-a-line-of-a-later-repetition: the
      *> lines are 4 and 8, 9 and 13, 14 and 18.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STEPCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "stepctl.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 25 FOOTING 27.
       01  D-1 TYPE DE.
           02  OCCURS 3 TIMES STEP 5.
               03  LINE PLUS 1.
                   04  COLUMN 1 PIC X VALUE "A".
               03  LINE PLUS 4.
                   04  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
