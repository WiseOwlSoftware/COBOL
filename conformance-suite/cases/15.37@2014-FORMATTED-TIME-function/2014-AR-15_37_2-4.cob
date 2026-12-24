      *>--- conformance-case
      *> id: 2014-AR-15_37_2-4
      *> rules: [2014-AR-15.37.2-4]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.37.2 AR4 (FORMATTED-TIME function). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r23 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FTOFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(20) VALUE "UNTOUCHED".
       01 OF1 PIC S9(4) VALUE 1440.
       01 OF2 PIC S9(4) VALUE -1440.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 45296 1439) TO R.
           DISPLAY "[" R "]".
           MOVE "UNTOUCHED" TO R.
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 45296 OF1) TO R.
           MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 45296 OF2) TO R.
           DISPLAY "[" R "]".
           STOP RUN.
