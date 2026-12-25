      *>--- conformance-case
      *> id: 2014-AR-15_64_2-4
      *> rules: [2014-AR-15.64.2-4, 2002-AR-15.56.2-3, AR-15.69.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:15.64.2 AR4 (NUMVAL-F function). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r26 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
      *> DECIMAL-POINT IS COMMA: a period is no separator.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRAFT073.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R   PIC S9(4)V9.
       01  E   PIC -(4)9,9.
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
           COMPUTE R = FUNCTION NUMVAL-F("1,5E+1").
           MOVE R TO E.
           DISPLAY E.
           DISPLAY "[1.5E+1]".
           COMPUTE R = FUNCTION NUMVAL-F("1.5E+1").
           DISPLAY "DONE".
           STOP RUN.
