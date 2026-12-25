      *>--- conformance-case
      *> id: 2002-AR-15_20_2-4-2
      *> rules: [2002-AR-15.20.2-4, 2014-AR-15.22.2-4,
      *>    AR-15.25.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.20.2 AR4 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AR4RANGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9).
       01 R-E PIC +999999999.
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
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(10004 200 1601)
           MOVE R TO R-E
           DISPLAY "LOW1601 " R-E
           DISPLAY "LOW1600"
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(10004 200 1600)
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(10004 -1000 9999)
           MOVE R TO R-E
           DISPLAY "HIGH9999 " R-E
           DISPLAY "HIGH10000"
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(10004 -1000 10000)
           STOP RUN.
