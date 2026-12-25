      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1-p5
      *> rules: [2002-GR-14.5.12.1-p5, 2014-GR-14.6.12.1-p5,
      *>    2014-GR-14.6.12.1-p1, 2014-GR-14.6.12.1-p2,
      *>    2002-GR-14.5.12.1-p1, 2002-GR-14.5.12.1-p2]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1 p5 (Condition handling). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECHIER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC 9(4) VALUE 10.
       01  WS-B        PIC 9(4) VALUE 0.
       01  WS-C        PIC 9(4) VALUE 0.
       01  WS-STAT     PIC X(31).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-HANDLER SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-PARA.
           MOVE FUNCTION EXCEPTION-STATUS TO WS-STAT
           IF WS-STAT = "EC-SIZE-ZERO-DIVIDE"
               DISPLAY "LEVEL-3 REPORTED"
           ELSE
               DISPLAY "NOT LEVEL-3"
           END-IF
           STOP RUN.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           DIVIDE WS-A BY WS-B GIVING WS-C
           DISPLAY "NOT RAISED"
           STOP RUN.
