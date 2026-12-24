      *>--- conformance-case
      *> id: 2002-AR-15_31_2-1-2
      *> rules: [2002-AR-15.31.2-1, 2014-AR-15.33.2-1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:15.31.2 AR1 (FACTORIAL function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FACNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC S9 VALUE -1.
       01 R PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       D1P.
           DISPLAY "RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       P0.
           COMPUTE R = FUNCTION FACTORIAL (V)
           DISPLAY "DONE"
           STOP RUN.
