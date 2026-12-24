      *>--- conformance-case
      *> id: 2014-GR-14_7_5-p6
      *> rules: [2014-GR-14.7.5-p6]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.7.5 p6 (Common phrases and features for statements).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r34 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC 9(3).
          05 B PIC 9(3).
       01 X1 REDEFINES G1 PIC X(6).
       01 G2.
          05 A PIC 9(3) VALUE 9.
          05 B PIC 9(3) VALUE 9.
       01 B-E PIC ZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       H-1.
           DISPLAY "CAUGHT=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           MOVE "0Q1002" TO X1
           SUBTRACT CORRESPONDING G1 FROM G2
           MOVE B OF G2 TO B-E
           DISPLAY "B=" B-E
           STOP RUN.
