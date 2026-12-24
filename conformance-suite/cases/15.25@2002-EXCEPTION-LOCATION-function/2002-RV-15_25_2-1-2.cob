      *>--- conformance-case
      *> id: 2002-RV-15_25_2-1-2
      *> rules: [2002-RV-15.25.2-1, 2014-RV-15.27.2-1, 2014-FMT-15.27.1]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.25.2 RV1 (EXCEPTION-LOCATION function). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Its expected outcome rests on the implementor's
      *> determination DOC-A.1-204 (no location information is saved
      *> when the LOCATION option is not specified), not on the rule
      *> alone. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X   PIC 9 VALUE 9.
       01 WS-LEN PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       H-P.
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) TO WS-LEN
           DISPLAY "LEN=" WS-LEN
           IF FUNCTION EXCEPTION-LOCATION = SPACE
               DISPLAY "SPACE"
           ELSE
               DISPLAY "NOT SPACE"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           ADD 5 TO WS-X
           DISPLAY "DONE"
           STOP RUN.
