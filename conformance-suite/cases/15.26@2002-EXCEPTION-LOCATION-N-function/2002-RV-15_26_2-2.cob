      *>--- conformance-case
      *> id: 2002-RV-15_26_2-2
      *> rules: [2002-RV-15.26.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.26.2 RV2 (EXCEPTION-LOCATION-N function). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X    PIC 9 VALUE 9.
       01 WS-LEN  PIC 9.
       01 WS-LOC  PIC N(200).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           MOVE FUNCTION EXCEPTION-LOCATION-N TO WS-LOC
           DISPLAY FUNCTION DISPLAY-OF (WS-LOC (1:27))
           IF WS-LOC (28:2) = N"; "
               DISPLAY "SEP-OK"
           ELSE
               DISPLAY "SEP-BAD"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       START-PARA.
           MOVE FUNCTION LENGTH (FUNCTION EXCEPTION-LOCATION-N)
             TO WS-LEN
           DISPLAY WS-LEN.
       DO-ADD.
           ADD 1 TO WS-X.
           DISPLAY "NOT REACHED".
           STOP RUN.
