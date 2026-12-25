      *>--- conformance-case
      *> id: 2002-AR-15_55_2-3-2
      *> rules: [2002-AR-15.55.2-3, 2014-AR-15.63.2-3, 2002-AR-15.55.2-5,
      *>    AR-15.68.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.55.2 AR3 (NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVCCASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-R PIC 9(3).99.
       01  WS-N PIC 9(3)V99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE WS-N = FUNCTION NUMVAL-C("usd123.45" "USD" ANYCASE)
           MOVE WS-N TO WS-R
           DISPLAY "ANY=" WS-R
           COMPUTE WS-N = FUNCTION NUMVAL-C("USD123.45" "USD")
           MOVE WS-N TO WS-R
           DISPLAY "UPPER=" WS-R
           COMPUTE WS-N = FUNCTION NUMVAL-C("usd123.45" "USD")
           DISPLAY "AFTER"
           STOP RUN.
