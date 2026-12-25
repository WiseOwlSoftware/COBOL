      *>--- conformance-case
      *> id: 2002-GR-14_5_4-p1
      *> rules: [2002-GR-14.5.4-p1, 2014-GR-14.6.4-4, 2014-GR-14.6.4-7,
      *>    2014-GR-14.6.5-p2, 2014-GR-14.6.4-p1, 2014-GR-14.6.5-p1,
      *>    2014-GR-14.6.2.1-p1, 2002-GR-14.5.5-p1, 2002-GR-14.5.5-p2,
      *>    2002-GR-14.5.4-4, 2002-GR-14.5.4-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.4 p1 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. NEXTV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO CNT
           MOVE CNT TO R
           GOBACK.
       END FUNCTION NEXTV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ITEMID.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION NEXTV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM PIC X(5) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO ELEM(1)
           MOVE "FGHIJ" TO ELEM(2)
           MOVE "KLMNO" TO ELEM(3)
           DISPLAY ELEM(FUNCTION NEXTV)(FUNCTION NEXTV:1)
           STOP RUN.
       END PROGRAM ITEMID.
