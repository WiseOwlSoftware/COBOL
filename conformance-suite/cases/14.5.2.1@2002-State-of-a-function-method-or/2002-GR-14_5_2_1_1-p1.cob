      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_1-p1
      *> rules: [2002-GR-14.5.2.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.1.1 p1 (State of a function, method, or program).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
           CALL "RECSUB"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECSUB RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DEPTH PIC 9 VALUE 0.
       01  LS-MY-E PIC X.
       LOCAL-STORAGE SECTION.
       01 LS-MY PIC 9.
       PROCEDURE DIVISION.
           ADD 1 TO WS-DEPTH
           MOVE WS-DEPTH TO LS-MY
           IF WS-DEPTH < 3
               CALL "RECSUB"
           END-IF
           MOVE LS-MY TO LS-MY-E
           DISPLAY "LEVEL " LS-MY-E
           GOBACK.
       END PROGRAM RECSUB.
