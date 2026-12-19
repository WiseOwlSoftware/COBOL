      *>--- conformance-case
      *> id: 2002-GR-14_1_3-12
      *> rules: [2002-GR-14.1.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.1.3 GR12 (Procedure division structure). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: 14.8.17.1 GOBACK: 'GOBACK RAISING { EXCEPTION
      *> exception-name-1 | identifier-1 | LAST EXCEPTION }'; without
      *> EXCEPTION, EC-USER-SUBERR is an undefined identifier-1; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(2) VALUE 3.
       01 WS-FLAG PIC X VALUE "N".
       01 WS-OUT PIC X(2) VALUE SPACES.
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING WS-N WS-FLAG
           MOVE WS-N TO WS-OUT
           DISPLAY "RESULT " WS-OUT
           DISPLAY "MAIN DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC 9(2).
       01 LS-FLAG PIC X.
       PROCEDURE DIVISION USING LS-N LS-FLAG
           RAISING EC-USER-SUBERR.
           DISPLAY "SUB ENTERED"
           IF LS-FLAG = "Y"
               GOBACK RAISING EXCEPTION EC-USER-SUBERR
           END-IF
           ADD 4 TO LS-N
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
