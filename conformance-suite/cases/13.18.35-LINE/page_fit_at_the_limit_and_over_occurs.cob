      *>--- conformance-case
      *> id: page_fit_at_the_limit_and_over_occurs
      *> rules: [GR-13.18.35.4-4, 2002-GR-13.16.33.3-4,
      *>    2014-GR-13.18.35.3-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.35.4 GR4, the page fit test of a body group, where
      *> the two numbers compared are equal and where the group has an
      *> OCCURS clause. LAST DETAIL is 10; relative lines begin a page
      *> on line 1. Each line shows PAGE-COUNTER and LINE-COUNTER after
      *> a GENERATE; D-OCC has a line PLUS 1 and occurrences 2 apart.
      *>   LINE 5, the first body group: no test           1  5
      *>   3 occurrences: 5 + 1 + 2 + 2 = 10, "less than
      *>   or equal to the lower limit" (c)                1 10
      *>   one line: 11, past 10                           2  1
      *>   LINE 5 "is greater than" 1 (b)                  2  5
      *>   LINE 5 is not greater than 5                    3  5
      *>   one line: 6                                     3  6
      *>   3 occurrences: 6 + 1 + 2 + 2 = 11, past 10;
      *>   page 4, lines 1, 3 and 5                        4  5
      *>   one line: 6                                     4  6
      *>   2 occurrences by DEPENDING ON: 6 + 1 + 2 = 9    4  9
      *> §2014:13.18.35.3 GR4 and §2002:13.16.33.3 GR4 are the same.
      *> Fails if a sum equal to the limit does not fit, if a line equal
      *> to LINE-COUNTER does, if the interval of an OCCURS clause is
      *> not in the sum, or if the greatest number of occurrences is
      *> taken for the present one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGFITL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PGFITL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  W-N    PIC 9 VALUE 3.
       01  W-PC   PIC Z9.
       01  W-LC   PIC Z9.
       REPORT SECTION.
       RD  R PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 1
           LAST DETAIL 10 FOOTING 12.
       01  D-ABS TYPE DETAIL LINE 5.
           03  COLUMN 1 PIC X VALUE "A".
       01  D-ONE TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "O".
       01  D-OCC TYPE DETAIL.
           03  LINE PLUS 1
               OCCURS 1 TO 3 TIMES DEPENDING ON W-N STEP 2.
               05  COLUMN 1 PIC X VALUE "R".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D-ABS. PERFORM SHOW-P.
           GENERATE D-OCC. PERFORM SHOW-P.
           GENERATE D-ONE. PERFORM SHOW-P.
           GENERATE D-ABS. PERFORM SHOW-P.
           GENERATE D-ABS. PERFORM SHOW-P.
           GENERATE D-ONE. PERFORM SHOW-P.
           GENERATE D-OCC. PERFORM SHOW-P.
           GENERATE D-ONE. PERFORM SHOW-P.
           MOVE 2 TO W-N.
           GENERATE D-OCC. PERFORM SHOW-P.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
       SHOW-P.
           MOVE PAGE-COUNTER TO W-PC.
           MOVE LINE-COUNTER TO W-LC.
           DISPLAY W-PC " " W-LC.
