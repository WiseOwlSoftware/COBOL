      *>--- conformance-case
      *> id: 2002-RV-15_26_2-2-2
      *> rules: [2002-RV-15.26.2-2, 2014-RV-15.28-p1, 2014-RV-15.28.2-2,
      *>    2014-GR-14.6.12.1-p2, 2002-GR-14.5.12.1-p2,
      *>    GR-14.6.13.1.1-p3]
      *> accept: {from: 2002}
      *> requires: [A.4.12, A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:15.26.2 RV2 (EXCEPTION-LOCATION-N function). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON WITH LOCATION
       >>TURN EC-USER-LOC CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DRIVER.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "LOCA"
           CALL "LOCC"
           CALL "CALLER"
           STOP RUN.
       END PROGRAM DRIVER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X   PIC 9 VALUE 9.
       01 WS-LOC PIC N(80).
       PROCEDURE DIVISION.
           RAISE EXCEPTION EC-USER-LOC
           MOVE FUNCTION EXCEPTION-LOCATION-N TO WS-LOC
           IF WS-LOC(1:8) = N"LOCA; ; "
               DISPLAY "LOCA; ; |"
           ELSE
               DISPLAY "LOCA WRONG"
           END-IF
           GOBACK.
       END PROGRAM LOCA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X   PIC 9 VALUE 9.
       01 WS-LOC PIC N(80).
       PROCEDURE DIVISION.
       SEC1 SECTION.
           RAISE EXCEPTION EC-USER-LOC
           MOVE FUNCTION EXCEPTION-LOCATION-N TO WS-LOC
           IF WS-LOC(1:12) = N"LOCC; SEC1; "
               DISPLAY "LOCC; SEC1; |"
           ELSE
               DISPLAY "LOCC WRONG"
           END-IF
           GOBACK.
       END PROGRAM LOCC.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LOC PIC N(80).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       HP.
           MOVE FUNCTION EXCEPTION-LOCATION-N TO WS-LOC
           IF WS-LOC(1:30) = N"CALLEE; CALLEE-P OF CALLEE-S; "
               DISPLAY "CALLEE; CALLEE-P OF CALLEE-S; |"
           ELSE
               DISPLAY "CALLEE WRONG"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-P.
           CALL "CALLEE"
           GOBACK.
       END PROGRAM CALLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLEE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       CALLEE-S SECTION.
       CALLEE-P.
           ADD 5 TO WS-X
           GOBACK.
       END PROGRAM CALLEE.
