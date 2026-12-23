      *>--- conformance-case
      *> id: 2002-GR-14_1_3-12-2
      *> rules: [2002-GR-14.1.3-12, 2014-GR-14.2.3-12, 2014-RV-15.30-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR12 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.1.3 GR12: exception-name-1 in the RAISING phrase of
      *> the header may be raised by an EXIT statement of the element.
      *> EXIT PROGRAM RAISING and EXIT FUNCTION RAISING (2002 formats
      *> 2 and 4, §2002:14.8.13.3 GR3a) each raise their declared
      *> EC-USER exception in the activator, whose declarative runs.
       >>TURN EC-USER-PGM CHECKING ON
       >>TURN EC-USER-FN CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RFN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(2).
       PROCEDURE DIVISION RETURNING R RAISING EC-USER-FN.
       F-P.
           MOVE 5 TO R
           DISPLAY "IN FN".
       F-X.
           EXIT FUNCTION RAISING EXCEPTION EC-USER-FN.
       END FUNCTION RFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-EC PIC X(16).
       01 WS-N PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-PGM.
       D1-P.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EC
           DISPLAY "CAUGHT [" WS-EC "]".
       D2 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-FN.
       D2-P.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-EC
           DISPLAY "CAUGHT [" WS-EC "]".
       END DECLARATIVES.
       M SECTION.
       M-P.
           CALL "SUBP"
           DISPLAY "AFTER CALL"
           MOVE FUNCTION RFN TO WS-N
           DISPLAY "AFTER FN " WS-N
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       PROCEDURE DIVISION RAISING EC-USER-PGM.
       S-P.
           DISPLAY "IN SUB".
       S-X.
           EXIT PROGRAM RAISING EXCEPTION EC-USER-PGM.
       END PROGRAM SUBP.
