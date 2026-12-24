      *>--- conformance-case
      *> id: 2014-GR-14_7_5-p3
      *> rules: [2014-GR-14.7.5-p3]
      *> accept: [2014]
      *> requires: [2014-A.3-16, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.7.5 p3 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r34 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 F USAGE FLOAT-LONG VALUE 1.0E308.
          05 N PIC 9 VALUE 9.
       01 G2.
          05 N PIC 9 VALUE 9.
          05 F USAGE FLOAT-LONG VALUE 1.0E308.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           ADD CORRESPONDING G1 TO G2
           DISPLAY "DONE"
           STOP RUN.
