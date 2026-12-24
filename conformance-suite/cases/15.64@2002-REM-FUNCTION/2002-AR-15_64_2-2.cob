      *>--- conformance-case
      *> id: 2002-AR-15_64_2-2
      *> rules: [2002-AR-15.64.2-2, 2014-AR-15.72.2-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:15.64.2 AR2 (REM function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REMZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC 9 VALUE 0.
       01 W PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       ARG-ERR-P.
           DISPLAY "EXCEPTION"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE W = FUNCTION REM(11, D)
           DISPLAY "NO EXCEPTION"
           STOP RUN.
