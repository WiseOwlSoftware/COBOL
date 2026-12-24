      *>--- conformance-case
      *> id: 2014-AR-15_62_2-2
      *> rules: [2014-AR-15.62.2-2]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.62.2 AR2 (NUMVAL function). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
      *> NUMVAL: a space after the first digit is not ignored.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT073.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R   PIC S9(4)V9.
       01  E   PIC -(4)9.9.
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
           COMPUTE R = FUNCTION NUMVAL(" - 12 ").
           MOVE R TO E.
           DISPLAY E.
           DISPLAY "[1 2]".
           COMPUTE R = FUNCTION NUMVAL("1 2").
           DISPLAY "[12 .5]".
           COMPUTE R = FUNCTION NUMVAL("12 .5").
           DISPLAY "DONE".
           STOP RUN.
