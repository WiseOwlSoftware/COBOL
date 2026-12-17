      *>--- conformance-case
      *> id: 2002-AR-15_43_2-2
      *> rules: [2002-AR-15.43.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.43.2 AR2 (LOG function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG    PIC 9 VALUE 0.
       01 WS-RES    PIC S9V9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       ARG-ERR-1.
           DISPLAY FUNCTION EXCEPTION-STATUS
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-1.
           COMPUTE WS-RES = FUNCTION LOG(WS-ARG)
           DISPLAY "NO EXCEPTION"
           STOP RUN.
