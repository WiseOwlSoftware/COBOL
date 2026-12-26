      *>--- conformance-case
      *> id: absolute_line_under_present_when_before_relative
      *> rules: [2002-SR-13.16.33.2-6, 2014-SR-13.18.35.2-6,
      *>    SR-13.18.35.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.3 SR6 d) (§2014:13.18.35.2, §2002:13.16.33.2):
      *> "If the report group consists of one or more absolute lines,
      *> not subject to any PRESENT WHEN clause, and ends in a set of
      *> relative lines", these shall not pass the lower limit. Line 14
      *> is subject to a PRESENT WHEN clause, so the rule does not add
      *> the two lines of PLUS 2 to it: line 16 would be past LAST
      *> DETAIL, line 15, but the two lines are never printed together.
      *> For K = 1 the group is line 14. For K = 2 its first line is
      *> relative, and the first body group of the page begins on FIRST
      *> DETAIL, line 2 (§2023:13.18.35.4 GR5 b 3). Fails if the group
      *> is refused, or if PLUS 2 counts from an absent line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWABSREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pwabsrel.txt".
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
           03  LINE 14 PRESENT WHEN K = 1.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 2 PRESENT WHEN K = 2.
               05  COLUMN 1 PIC X VALUE "B".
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
