      *>--- conformance-case
      *> id: step-puts-a-line-on-a-line-of-a-later-repetition
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: step-keeps-every-repetition-apart-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 b (§2014:13.18.35.2, §2002:13.16.33.2):
      *> "If any two or more lines, or groups of lines, overlap each
      *> other, they shall each be subject to a different PRESENT WHEN
      *> clause." The two lines are four lines apart and two
      *> repetitions two lines: 4 and 8, 6 and 10, 8 and 12. The second
      *> line of the first repetition is the first line of the third,
      *> and no line has a PRESENT WHEN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STEPLAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "steplat.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 4
           LAST DETAIL 25 FOOTING 27.
       01  D-1 TYPE DE.
           02  OCCURS 3 TIMES STEP 2.
<<             03  LINE PLUS 1.
                   04  COLUMN 1 PIC X VALUE "A".
               03  LINE PLUS 4.
                   04  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
