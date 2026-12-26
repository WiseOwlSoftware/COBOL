      *>--- conformance-case
      *> id: suite02_line_of_each_report_group
      *> rules: [FMT-13.18.35.2, 2014-FMT-13.18.35.1,
      *>    2002-FMT-13.16.33.1, GR-13.18.35.4-5,
      *>    2014-GR-13.18.35.3-5, 2002-GR-13.16.33.3-5, 2002-GR-13.16.55.3-7, 2014-GR-13.18.57.3-7, GR-13.18.57.4-7,
      *>    2002-GR-13.16.33.3-4, 2002-GR-13.16.33.3-6,
      *>    2014-GR-13.18.35.3-6, GR-13.18.35.4-6]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR5 (§2014:13.18.35.3 GR5,
      *> §2002:13.16.33.3 GR5): the first line of each group of a
      *> report. R1 has HEADING 1, FIRST DETAIL 5, LAST DETAIL 8
      *> and FOOTING 9. Report heading: 1 + 2 - 1 = 2. Page heading
      *> after it: 2 + 1 = 3, and 1 + 1 - 1 = 1 on the other pages.
      *> Details: 5 for the first of a page, then 5 + 2 = 7, and 9
      *> does not fit. DN is written with ON NEXT PAGE alone, so a
      *> new page starts, for which no line is given. Page footing:
      *> 9 + 1 = 10. Report footing: 10 + 1 = 11 after a page
      *> footing. R2 has no page footing: 9 + 2 = 11. The footing
      *> of R3 has NEXT PAGE: page 2, line 5. R4 is not divided
      *> into pages: 0 + 2 and 2 + 2. The footing of R5 is LINE 11
      *> without NEXT PAGE: it stays on page 1 (GR5 a). DP of R6 is
      *> LINE NEXT PAGE without the optional words NUMBER, IS and
      *> ON: it starts page 2.
      *> Each line prints its group, PAGE-COUNTER and LINE-COUNTER.
      *> A compiler with another formula for one of the groups
      *> prints another number, and one without the form ON NEXT
      *> PAGE refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02LRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S02LRGR".
           SELECT CHK ASSIGN TO "S02LRGR".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2 R3 R4 R5 R6.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-END PIC X VALUE "N".
       01  W-I PIC 99 VALUE 0.
       01  W-LINE PIC X(12) VALUE SPACES.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 8 FOOTING 9.
       01  TYPE REPORT HEADING.
           03  LINE NUMBER IS PLUS 2.
               05  COLUMN 1 PIC X(2) VALUE "RH".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       01  TYPE PAGE HEADING.
           03  LINE IS + 1.
               05  COLUMN 1 PIC X(2) VALUE "PH".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       01  D1 TYPE DETAIL.
           03  LINE NUMBER IS + 2.
               05  COLUMN 1 PIC X(2) VALUE "D1".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       01  DN TYPE DETAIL LINE NUMBER IS ON NEXT PAGE.
               05  COLUMN 1 PIC X(2) VALUE "DN".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  TYPE PAGE FOOTING.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "PF".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       01  TYPE REPORT FOOTING.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "RF".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       RD  R2 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 9.
       01  D2 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "D2".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       01  TYPE REPORT FOOTING.
           03  LINE PLUS 2.
               05  COLUMN 1 PIC X(2) VALUE "RF".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       RD  R3 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 9.
       01  D3 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "D3".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       01  TYPE REPORT FOOTING.
           03  LINE 5 ON NEXT PAGE.
               05  COLUMN 1 PIC X(2) VALUE "RF".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       RD  R4.
       01  D4 TYPE DETAIL.
           03  LINE PLUS 2.
               05  COLUMN 1 PIC X(2) VALUE "D4".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       RD  R5 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 9.
       01  D5 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "D5".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       01  TYPE REPORT FOOTING.
           03  LINE 11.
               05  COLUMN 1 PIC X(2) VALUE "RF".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       RD  R6 PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 9.
       01  D6 TYPE DETAIL.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X(2) VALUE "D6".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
               05  COLUMN 6 PIC Z9 SOURCE LINE-COUNTER.
       01  DP TYPE DETAIL LINE NEXT PAGE.
               05  COLUMN 1 PIC X(2) VALUE "DP".
               05  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE D1
           GENERATE D1
           GENERATE D1
           GENERATE DN
           TERMINATE R1
           INITIATE R2
           GENERATE D2
           TERMINATE R2
           INITIATE R3
           GENERATE D3
           TERMINATE R3
           INITIATE R4
           GENERATE D4
           GENERATE D4
           TERMINATE R4
           INITIATE R5
           GENERATE D5
           TERMINATE R5
           INITIATE R6
           GENERATE D6
           GENERATE DP
           TERMINATE R6
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL W-END = "Y"
               READ CHK
                   AT END MOVE "Y" TO W-END
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           PERFORM SHOW-LINE
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = X"0A" OR CHK-REC = X"0C"
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = X"0D"
                   ADD 1 TO W-I
                   MOVE CHK-REC TO W-LINE (W-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF W-LINE NOT = SPACES
               DISPLAY "[" W-LINE "]"
           END-IF
           MOVE SPACES TO W-LINE
           MOVE 0 TO W-I.
