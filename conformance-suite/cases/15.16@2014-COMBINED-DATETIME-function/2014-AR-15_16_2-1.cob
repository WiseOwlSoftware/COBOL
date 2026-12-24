      *>--- conformance-case
      *> id: 2014-AR-15_16_2-1
      *> rules: [2014-AR-15.16.2-1]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.16.2 AR1 (COMBINED-DATETIME function). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDARG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(7)V9(5).
       01 E PIC Z(6)9.9(5).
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
               FUNCTION COMBINED-DATETIME(1, 1)
           MOVE R TO E
           DISPLAY "  " E
           DISPLAY "HIGH3067671"
           COMPUTE R =
               FUNCTION COMBINED-DATETIME(3067671, 1)
           MOVE R TO E
           DISPLAY "  " E
           DISPLAY "ZERO"
           COMPUTE R =
               FUNCTION COMBINED-DATETIME(0, 1)
           DISPLAY "OVER3067672"
           COMPUTE R =
               FUNCTION COMBINED-DATETIME(3067672, 1)
           STOP RUN.
