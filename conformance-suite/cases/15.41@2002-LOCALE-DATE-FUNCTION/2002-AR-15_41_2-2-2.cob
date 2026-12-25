      *>--- conformance-case
      *> id: 2002-AR-15_41_2-2-2
      *> rules: [2002-AR-15.41.2-2, 2014-AR-15.48.2-2, AR-15.52.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.41.2 AR2 (LOCALE-DATE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft: 2002-AR-15.41.2-2 (§2002:15.41.2 AR2; §2002:15.2 sets
      *> EC-ARGUMENT-FUNCTION). Month 13 is not a valid returned value of
      *> CURRENT-DATE positions 5-6 (01 through 12), and the days 32 and
      *> 00 are none of positions 7-8 (01 through 31). A compiler that
      *> checks the year and the month only prints no ARG-ERROR for them.
      *> Month 00 is none either. "The content of argument-1 shall be a
      *> date": 30 February is none in any year, 29 February none in 2002.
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
           MOVE "20021232" TO BAD
           MOVE FUNCTION LOCALE-DATE(BAD) TO R
           DISPLAY "AFTER-DAY-32"
           MOVE "20021200" TO BAD
           MOVE FUNCTION LOCALE-DATE(BAD) TO R
           DISPLAY "AFTER-DAY-00"
           MOVE "20020001" TO BAD
           MOVE FUNCTION LOCALE-DATE(BAD) TO R
           DISPLAY "AFTER-MONTH-00"
           MOVE "20020230" TO BAD
           MOVE FUNCTION LOCALE-DATE(BAD) TO R
           DISPLAY "AFTER-FEB-30"
           MOVE "20020229" TO BAD
           MOVE FUNCTION LOCALE-DATE(BAD) TO R
           DISPLAY "AFTER-FEB-29"
           STOP RUN.
