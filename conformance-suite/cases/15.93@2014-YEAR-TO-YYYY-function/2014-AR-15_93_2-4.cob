      *>--- conformance-case
      *> id: 2014-AR-15_93_2-4
      *> rules: [2014-AR-15.93.2-4, 2002-AR-15.81.2-4, AR-15.100.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:15.93.2 AR4 (YEAR-TO-YYYY function). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADJY2Y.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC 9(4).
       01 E PIC ZZZ9.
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
           DISPLAY "1600"
           COMPUTE Y = FUNCTION YEAR-TO-YYYY(30 100 1600)
           DISPLAY "1601"
           COMPUTE Y = FUNCTION YEAR-TO-YYYY(30 99 1601)
           MOVE Y TO E
           DISPLAY E
           DISPLAY "10000"
           COMPUTE Y = FUNCTION YEAR-TO-YYYY(30 -1 10000)
           DISPLAY "9999"
           COMPUTE Y = FUNCTION YEAR-TO-YYYY(30 0 9999)
           MOVE Y TO E
           DISPLAY E
           STOP RUN.
