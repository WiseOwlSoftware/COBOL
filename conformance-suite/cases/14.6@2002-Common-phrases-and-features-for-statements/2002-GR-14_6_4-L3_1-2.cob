      *>--- conformance-case
      *> id: 2002-GR-14_6_4-L3_1-2
      *> rules: [2002-GR-14.6.4-L3.1, 2014-GR-14.7.4-L3.1,
      *>    2002-GR-14.6.4-1, 2014-GR-14.7.4-1, GR-14.7.5-L3.1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.6.4 GRL3.1 (Common phrases and features for
      *> statements). An output test: the program must translate and run
      *> from 2002 on and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by
      *> inventory-2002 w4 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Q PIC S9 VALUE 0.
       01 N PIC S9 VALUE -8.
       01 R PIC S9(4) VALUE 7.
       01 R-E PIC -ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           DISPLAY "RAISED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           COMPUTE R = Q ** -1
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR 1"
           END-COMPUTE
           MOVE R TO R-E
           DISPLAY "R=" R-E
           COMPUTE R = N ** 0.5
               NOT ON SIZE ERROR DISPLAY "NOT SIZE ERROR 2"
           END-COMPUTE
           MOVE R TO R-E
           DISPLAY "R=" R-E
           STOP RUN.
