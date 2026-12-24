      *>--- conformance-case
      *> id: 2014-GR-14_7_5-p5
      *> rules: [2014-GR-14.7.5-p5, 2014-GR-14.7.4-p1]
      *> accept: [2014]
      *> requires: [2014-A.3-16, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.7.5 p5; §2014:14.7.4 p1 (Common phrases and features
      *> for statements). An output test: the program must translate and
      *> run at 2014 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by
      *> inventory-2014 r34 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R92P5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 F USAGE FLOAT-LONG VALUE 1.0E308.
          05 N PIC S99 VALUE -99.
          05 K PIC 9 VALUE 1.
       01 G2.
          05 K PIC 99 VALUE 7.
          05 N PIC 9 VALUE 9.
          05 F USAGE FLOAT-LONG VALUE -1.0E308.
       01 KE PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           MOVE K OF G2 TO KE.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS " K=" KE.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           SUBTRACT CORRESPONDING G1 FROM G2
           DISPLAY "DONE"
           STOP RUN.
