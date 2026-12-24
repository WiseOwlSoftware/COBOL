      *>--- conformance-case
      *> id: 2002-AR-15_41_2-2-2
      *> rules: [2002-AR-15.41.2-2, 2014-AR-15.48.2-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.8, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:15.41.2 AR2 (LOCALE-DATE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft: 2002-AR-15.41.2-2 (§2002:15.41.2 AR2; §2002:15.2 sets
      *> EC-ARGUMENT-FUNCTION). Month 13 is not a valid returned value of
      *> CURRENT-DATE positions 5-6 (01 through 12).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4122.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAD  PIC X(8) VALUE "20021301".
       01 GOOD PIC X(8) VALUE "20021231".
       01 R    PIC X(40).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       ARG-ERR-P.
           DISPLAY "ARG-ERROR".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION LOCALE-DATE(GOOD) TO R
           DISPLAY "GOOD-OK"
           MOVE FUNCTION LOCALE-DATE(BAD) TO R
           DISPLAY "AFTER-BAD"
           STOP RUN.
