      *>--- conformance-case
      *> id: 2014-GR-8_8_1_5-p3
      *> rules: [2014-GR-8.8.1.5-p3]
      *> accept: [2014]
      *> requires: [2014-A.3-3, 2014-A.3-16, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.5 p3 (Arithmetic expressions). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-INCOMPATIBLE EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INFG.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 H PIC X(8).
       01 GF REDEFINES G.
          05 J USAGE FLOAT-LONG.
       01 G4.
          05 H4 PIC X(4).
       01 GF4 REDEFINES G4.
          05 S USAGE FLOAT-SHORT.
       01 Z USAGE FLOAT-LONG VALUE 0.
       01 R PIC S9(4)V99 VALUE 7.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE EC-SIZE.
       D1P.
           DISPLAY "  " FUNCTION TRIM (FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MP.
           MOVE X"7FF0000000000000" TO H
           DISPLAY "SUBTRACT"
           COMPUTE R = J - J
           DISPLAY "MULTIPLY"
           COMPUTE R = J * Z
           DISPLAY "ADD"
           COMPUTE R = J + 1
           DISPLAY "DIVIDE"
           COMPUTE R = J / J
           DISPLAY "PHRASE"
           COMPUTE R = J - J
               ON SIZE ERROR DISPLAY "  SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "  STORED"
           END-COMPUTE
           MOVE X"FFF0000000000000" TO H
           DISPLAY "NEGATIVE"
           COMPUTE R = J * Z
           MOVE X"7F800000" TO H4
           DISPLAY "SHORT"
           COMPUTE R = S - S
           DISPLAY "R " R
           STOP RUN.
