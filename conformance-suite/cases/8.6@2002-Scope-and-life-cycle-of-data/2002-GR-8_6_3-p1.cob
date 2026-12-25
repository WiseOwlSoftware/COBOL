      *>--- conformance-case
      *> id: 2002-GR-8_6_3-p1
      *> rules: [2002-GR-8.6.3-p1, 2014-GR-8.6.3-p1, 2014-GR-8.6.3-p4,
      *>    2014-GR-8.6.3-p2,
      *>    2002-GR-8.6.3-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.6.3 p1 (Scope and life cycle of data). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG: Data
      *> items in the local-storage section are automatic and set to
      *> initial state on each activation. Working-storage items of a
      *> non-initial program are static; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           CALL "SUBP"
           CALL "SUBP"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT PIC 9 VALUE 0.
       01 WS-ED  PIC Z9.
       01 LS-ED  PIC Z9.
       LOCAL-STORAGE SECTION.
       01 LS-CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO WS-CNT
           ADD 1 TO LS-CNT
           MOVE WS-CNT TO WS-ED
           MOVE LS-CNT TO LS-ED
           DISPLAY "WS=" WS-ED " LS=" LS-ED
           EXIT PROGRAM.
       END PROGRAM SUBP.
