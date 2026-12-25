      *>--- conformance-case
      *> id: 2002-AR-15_20_2-1-2
      *> rules: [2002-AR-15.20.2-1, 2014-AR-15.22.2-1, 2014-FMT-15.22.1,
      *>    AR-15.25.3-1]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.20.2 AR1 (DAY-TO-YYYYDDD function). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(8) VALUE 0.
       01 N PIC S9(8) VALUE 0.
       01 R-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 99999 TO N
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(N 50 2000)
           MOVE R TO R-E
           DISPLAY R-E
      *> The least value allowed: day 001 of year 00, which the years
      *> 1951 to 2050 make 2000. Fails if 1 is refused.
           MOVE 1 TO N
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(N 50 2000)
           MOVE R TO R-E
           DISPLAY R-E
           DISPLAY "OVER"
           MOVE 100000 TO N
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(N 50 2000)
           DISPLAY "ZERO"
           MOVE 0 TO N
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(N 50 2000)
           DISPLAY "NEG"
           MOVE -5 TO N
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD(N 50 2000)
           STOP RUN.
