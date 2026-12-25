      *>--- conformance-case
      *> id: 2014-AR-15_20_2-1
      *> rules: [2014-AR-15.20.2-1, AR-15.23.3-1, 2002-AR-15.18.2-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:15.20.2 AR1 (DATE-TO-YYYYMMDD function). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYARG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(8).
       01 E PIC Z(7)9.
       01 N PIC S9(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "LOW1"
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(1 50 2000)
           MOVE R TO E
           DISPLAY "  " E
           DISPLAY "HIGH999999"
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(999999 50 2000)
           MOVE R TO E
           DISPLAY "  " E
           MOVE 1000000 TO N
           DISPLAY "OVER"
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(N 50 2000)
           MOVE 0 TO N
           DISPLAY "ZERO"
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(N 50 2000)
           MOVE -5 TO N
           DISPLAY "NEG"
           COMPUTE R =
               FUNCTION DATE-TO-YYYYMMDD(N 50 2000)
           STOP RUN.
