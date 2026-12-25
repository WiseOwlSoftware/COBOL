      *>--- conformance-case
      *> id: suite23_page_clause_every_word
      *> rules: [FMT-13.18.39.2, SR-13.18.39.3-1,
      *>    2002-FMT-13.16.37.1, 2014-FMT-13.18.39.1, 2002-FMT-13.12.1, 2002-SR-13.16.37.2-1, 2014-SR-13.18.39.2-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.2: every phrase of the PAGE clause, and each
      *> alternative of its words in one of the two reports: LIMIT IS
      *> or LIMITS ARE, LINE or LINES, COLS or COLUMNS, DETAIL or DE,
      *> CONTROL HEADING or CH, IS written or left out.
      *> §2023:13.18.39.3 SR1: FIRST DE, LAST CH and LAST DE are
      *> synonyms of FIRST DETAIL, LAST CONTROL HEADING and LAST
      *> DETAIL. So the two reports, given the same data, place their
      *> groups alike. After each GENERATE the page and the line of
      *> both are shown.
      *> The first body group of a page is on line 4 (FIRST DETAIL):
      *>   K 1: heading 4, details 5 and 6.
      *>   K 2: footing 7; the heading would be on 8, past 6 (LAST
      *>   CONTROL HEADING): page 2, heading 4, details 5 to 8; the
      *>   next, 9, is past 8 (LAST DETAIL): page 3, line 4.
      *>   K 3: footing 5, heading 6, details 7 and 8. K 4: the
      *>   footing on 9 is not past 10 (FOOTING), the heading on 10
      *>   is past 6: page 4, heading 4, detail 5.
      *> §2014:13.18.39.1 and §2002:13.16.37.1 have the same format.
      *> Fails if a spelling is refused or names another region.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23PGWD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRA ASSIGN TO "S23PGWA.TXT".
           SELECT PRB ASSIGN TO "S23PGWB.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRA REPORT IS A.
       FD  PRB REPORT IS B.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 1.
       01  W-SHOW.
           05  W-PA PIC Z9.
           05  W-LA PIC Z9.
           05  FILLER PIC X(3) VALUE " / ".
           05  W-PB PIC Z9.
           05  W-LB PIC Z9.
       REPORT SECTION.
       RD  A CONTROL IS K
           PAGE LIMIT IS 12 LINE 20 COLUMNS
           HEADING 2 FIRST DETAIL 4 LAST CONTROL HEADING 6
           LAST DE 8 FOOTING 10.
       01  TYPE CONTROL HEADING K LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "H".
       01  D-A TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       01  TYPE CONTROL FOOTING K LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "F".
       RD  B CONTROL IS K
           PAGE LIMITS ARE 12 LINES 20 COLS
           HEADING IS 2 FIRST DE IS 4 LAST CH IS 6
           LAST DETAIL IS 8 FOOTING IS 10.
       01  TYPE CONTROL HEADING K LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "H".
       01  D-B TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       01  TYPE CONTROL FOOTING K LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "F".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRA PRB.
           INITIATE A B.
           PERFORM GEN-P 2 TIMES.
           MOVE 2 TO K.
           PERFORM GEN-P 5 TIMES.
           MOVE 3 TO K.
           PERFORM GEN-P 2 TIMES.
           MOVE 4 TO K.
           PERFORM GEN-P.
           TERMINATE A B.
           CLOSE PRA PRB.
           STOP RUN.
       GEN-P.
           GENERATE D-A.
           GENERATE D-B.
           MOVE PAGE-COUNTER OF A TO W-PA.
           MOVE LINE-COUNTER OF A TO W-LA.
           MOVE PAGE-COUNTER OF B TO W-PB.
           MOVE LINE-COUNTER OF B TO W-LB.
           DISPLAY W-SHOW.
