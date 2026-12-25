      *>--- conformance-case
      *> id: suite23_page_fit_test_every_form
      *> rules: [GR-13.18.35.4-4, 2002-GR-13.16.33.3-4,
      *>    2014-GR-13.18.35.3-4, FMT-13.18.35.2, 2014-FMT-13.18.35.1,
      *>    2002-FMT-13.16.33.1, GR-13.18.35.4-5, 2014-GR-13.18.35.3-5,
      *>    2002-GR-13.16.33.3-5, GR-13.18.35.4-2,
      *>    2002-GR-13.16.33.3-2, 2014-GR-13.18.35.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR4: the page fit test of a body group. The
      *> lower limit of a detail is LAST DETAIL, 10 here; the first
      *> detail of a page is on line 1 when its lines are relative.
      *> Each line shows PAGE-COUNTER and LINE-COUNTER after a
      *> GENERATE.
      *>   ABS   LINE 5, the first body group: no test       1  5
      *>   REL   one line: 5 + 2 = 7, fits (c)               1  7
      *>   REL   two lines: 7 + 2 + 2 = 11, past 10 (c, the
      *>         PRESENT WHEN clause counts); page 2, lines
      *>         1 and 3                                     2  3
      *>   REL   two lines: 3 + 2 + 2 = 7, fits              2  7
      *>   ABS   LINE 5 is not greater than 7 (b)            3  5
      *>   NEXT  LINE 8 would fit after 5, but NEXT PAGE is
      *>         written, so the fit is unsuccessful (a)     4  8
      *>   ALT   its first line is now LINE 9: 9 > 8, fits   4  9
      *>   ALT   its first line is now LINE 4: 4 < 9         5  4
      *>   ALT   LINE 9 again: 9 > 4, fits                   5  9
      *> §2014:13.18.35.3 GR4 and §2002:13.16.33.3 GR4 are the same
      *> rule.
      *> Fails if a form of the test gives the other answer, if a line
      *> that is not present is counted, or if the first LINE clause
      *> written is taken where another is the first present.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PFIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S23PFIT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  W-TWO  PIC X VALUE "N".
       01  W-LOW  PIC X VALUE "N".
       01  W-NAME PIC X(5).
       01  W-PC   PIC Z9.
       01  W-LC   PIC Z9.
       REPORT SECTION.
       RD  R PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 1
           LAST DETAIL 10.
       01  D-ABS TYPE DETAIL LINE 5.
           03  COLUMN 1 PIC X VALUE "A".
       01  D-REL TYPE DETAIL.
           03  LINE PLUS 2.
               05  COLUMN 1 PIC X VALUE "R".
           03  LINE PLUS 2 PRESENT WHEN W-TWO = "Y".
               05  COLUMN 1 PIC X VALUE "S".
       01  D-NEXT TYPE DETAIL LINE 8 ON NEXT PAGE.
           03  COLUMN 1 PIC X VALUE "N".
       01  D-ALT TYPE DETAIL.
           03  LINE 4 PRESENT WHEN W-LOW = "Y".
               05  COLUMN 1 PIC X VALUE "4".
           03  LINE 9 PRESENT WHEN W-LOW = "N".
               05  COLUMN 1 PIC X VALUE "9".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE "ABS" TO W-NAME.
           GENERATE D-ABS.
           PERFORM SHOW-P.
           MOVE "REL" TO W-NAME.
           GENERATE D-REL.
           PERFORM SHOW-P.
           MOVE "Y" TO W-TWO.
           GENERATE D-REL.
           PERFORM SHOW-P.
           GENERATE D-REL.
           PERFORM SHOW-P.
           MOVE "ABS" TO W-NAME.
           GENERATE D-ABS.
           PERFORM SHOW-P.
           MOVE "NEXT" TO W-NAME.
           GENERATE D-NEXT.
           PERFORM SHOW-P.
           MOVE "ALT" TO W-NAME.
           GENERATE D-ALT.
           PERFORM SHOW-P.
           MOVE "Y" TO W-LOW.
           GENERATE D-ALT.
           PERFORM SHOW-P.
           MOVE "N" TO W-LOW.
           GENERATE D-ALT.
           PERFORM SHOW-P.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
       SHOW-P.
           MOVE PAGE-COUNTER TO W-PC.
           MOVE LINE-COUNTER TO W-LC.
           DISPLAY W-NAME " " W-PC " " W-LC.
