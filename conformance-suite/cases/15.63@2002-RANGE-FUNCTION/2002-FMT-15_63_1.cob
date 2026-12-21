      *>--- conformance-case
      *> id: 2002-FMT-15_63_1
      *> rules: [2002-FMT-15.63.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.63.1 (RANGE function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.63.1 FUNCTION RANGE ( { argument-1 } ... ): one or more arguments.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNGFMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A   PIC 9(4) VALUE 7.
       01 W-B   PIC 9(4) VALUE 20.
       01 TBL.
          05 T   PIC 9(4) OCCURS 3 VALUE 4.
       01 E1    PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE 6 TO T (2)
           MOVE 15 TO T (3)
           MOVE FUNCTION RANGE (W-A) TO E1
           DISPLAY E1
           MOVE FUNCTION RANGE (W-A W-B 9) TO E1
           DISPLAY E1
           MOVE FUNCTION RANGE (W-A + 1, W-B * 2, 3) TO E1
           DISPLAY E1
           MOVE FUNCTION RANGE (T (1) T (2) T (3)) TO E1
           DISPLAY E1
           MOVE FUNCTION RANGE (T (ALL)) TO E1
           DISPLAY E1
           STOP RUN.
