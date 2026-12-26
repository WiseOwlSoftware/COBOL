      *>--- conformance-case
      *> id: suite23_next_group_every_form
      *> rules: [FMT-13.18.37.2, GR-13.18.37.4-6, 2002-GR-13.16.35.3-6,
      *>    2014-GR-13.18.37.3-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.2: NEXT GROUP IS and an integer, PLUS or + and
      *> an integer, or NEXT PAGE, which may have WITH RESET; IS is
      *> left out in one of them.
      *> FIRST DETAIL is 2, LAST DETAIL 15 and FOOTING 18; each group
      *> has one line, LINE PLUS 1. PAGE-COUNTER and LINE-COUNTER are
      *> shown after each GENERATE (§2023:13.18.37.4 GR4).
      *>   ABS   line 2, 2 < 10, so 10               1 10
      *>   PLUS  line 11, 11 + 3                     1 14
      *>   SIGN  line 15, 15 + 2                     1 17
      *>   PAGE  18 is past 15: page 2, line 2; the
      *>         FOOTING integer                     2 18
      *>   RESET page 3, line 2; the FOOTING integer 3 18
      *>   RESET the page counter was set to 1 after
      *>         the advance (GR6): page 1, line 2   1 18
      *>   PAGE  the same again                      1 18
      *>   PLUS  no RESET this time: 1 + 1; line 2,
      *>         2 + 3                               2  5
      *> A procedure run before each page heading shows PAGE-COUNTER,
      *> so GR6's "effective from the start of the next page" is seen.
      *> Fails if a form is refused or places the next group
      *> elsewhere, if RESET sets the counter before the advance or
      *> not at all, or if NEXT PAGE alone resets it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23NGRP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S23NGRP.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  W-NAME PIC X(5).
       01  W-PC   PIC Z9.
       01  W-LC   PIC Z9.
       01  W-HEAD PIC Z9.
       REPORT SECTION.
       RD  R PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 15 FOOTING 18.
       01  P-H TYPE PAGE HEADING LINE 1.
           03  COLUMN 1 PIC 9 SOURCE PAGE-COUNTER.
       01  D-ABS TYPE DETAIL LINE PLUS 1 NEXT GROUP IS 10.
           03  COLUMN 1 PIC X VALUE "A".
       01  D-PLUS TYPE DETAIL LINE PLUS 1 NEXT GROUP IS PLUS 3.
           03  COLUMN 1 PIC X VALUE "P".
       01  D-SIGN TYPE DETAIL LINE PLUS 1 NEXT GROUP + 2.
           03  COLUMN 1 PIC X VALUE "S".
       01  D-PAGE TYPE DETAIL LINE PLUS 1 NEXT GROUP NEXT PAGE.
           03  COLUMN 1 PIC X VALUE "N".
       01  D-RES TYPE DETAIL LINE PLUS 1
           NEXT GROUP IS NEXT PAGE WITH RESET.
           03  COLUMN 1 PIC X VALUE "R".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H-S SECTION.
           USE BEFORE REPORTING P-H.
       H-P.
           MOVE PAGE-COUNTER TO W-HEAD.
           DISPLAY "HEADING OF PAGE " W-HEAD.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE "ABS" TO W-NAME.
           GENERATE D-ABS.
           PERFORM SHOW-P.
           MOVE "PLUS" TO W-NAME.
           GENERATE D-PLUS.
           PERFORM SHOW-P.
           MOVE "SIGN" TO W-NAME.
           GENERATE D-SIGN.
           PERFORM SHOW-P.
           MOVE "PAGE" TO W-NAME.
           GENERATE D-PAGE.
           PERFORM SHOW-P.
           MOVE "RESET" TO W-NAME.
           GENERATE D-RES.
           PERFORM SHOW-P.
           GENERATE D-RES.
           PERFORM SHOW-P.
           MOVE "PAGE" TO W-NAME.
           GENERATE D-PAGE.
           PERFORM SHOW-P.
           MOVE "PLUS" TO W-NAME.
           GENERATE D-PLUS.
           PERFORM SHOW-P.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
       SHOW-P.
           MOVE PAGE-COUNTER TO W-PC.
           MOVE LINE-COUNTER TO W-LC.
           DISPLAY W-NAME " " W-PC " " W-LC.
