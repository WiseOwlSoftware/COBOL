      *>--- conformance-case
      *> id: 2014-AR-15_50_2-1-2
      *> rules: [2014-AR-15.50.2-1]
      *> accept: [2014]
      *> requires: [2014-A.4.8, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.50.2 AR1 (LOCALE-TIME-FROM-SECONDS function). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r24 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>LEAP-SECOND ON
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D072SEC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X(20).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "CAUGHT"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(86400 GER) TO S
           DISPLAY "IN=[" FUNCTION TRIM(S) "]"
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(86401 GER) TO S
           DISPLAY "AFTER"
           STOP RUN.
