      *>--- conformance-case
      *> id: 2002-RV-15_26_2-2
      *> rules: [2002-RV-15.26.2-2, 2014-RV-15.28-p1,
      *>    2014-GR-14.6.12.1-p2, 2014-RV-15.28-p2,
      *>    2002-GR-14.5.12.1-p2]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:15.26.2 RV2 (EXCEPTION-LOCATION-N function). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: RV2 a) no exception raised: one national space; b)
      *> name, semicolon and space, paragraph ' OF ' section, semicolon
      *> and space. Line 27 DISPLAYs an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X    PIC 9 VALUE 9.
       01 WS-LOC  PIC N(200).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           MOVE FUNCTION EXCEPTION-LOCATION-N TO WS-LOC
           IF WS-LOC (1:27) = N"LOCTEST; DO-ADD OF MAIN-SEC"
               DISPLAY "LOCTEST; DO-ADD OF MAIN-SEC"
           ELSE
               DISPLAY "LOCATION WRONG"
           END-IF
           IF WS-LOC (28:2) = N"; "
               DISPLAY "SEP-OK"
           ELSE
               DISPLAY "SEP-BAD"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       START-PARA.
           IF FUNCTION LENGTH (FUNCTION EXCEPTION-LOCATION-N) = 1
               DISPLAY "LEN-OK"
           ELSE
               DISPLAY "LEN-BAD"
           END-IF.
       DO-ADD.
           ADD 1 TO WS-X.
           DISPLAY "NOT REACHED".
           STOP RUN.
