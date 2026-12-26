      *>--- conformance-case
      *> id: different-present-when-largest-line-first
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: different-present-when-largest-line-first-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 d) (§2014:13.18.35.2, §2002:13.16.33.2):
      *> the relative lines at the end "shall not cause the report
      *> group's lower limit to be exceeded unless each of them is
      *> subject to a different PRESENT WHEN clause, in which case this
      *> rule applies only to the vertically largest of them." The
      *> largest is PLUS 2, the first of the two: line 14 and two lines
      *> more is line 16, past LAST DETAIL, line 15. A compiler that
      *> judges the last relative line only accepts the group and
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWLFST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pwlfst.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 0.
       01  L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 17.
       01  D1 TYPE DETAIL.
           03  LINE 14.
               05  COLUMN 1 PIC X VALUE "A".
<<         03  LINE PLUS 2 PRESENT WHEN K = 2.
               05  COLUMN 1 PIC X VALUE "B".
           03  LINE PLUS 1 PRESENT WHEN K = 1.
               05  COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM 2 TIMES
               ADD 1 TO K
               OPEN OUTPUT RPT
               INITIATE R1
               GENERATE D1
               MOVE LINE-COUNTER TO L-E
               DISPLAY "LINE " L-E
               TERMINATE R1
               CLOSE RPT
           END-PERFORM.
           STOP RUN.
