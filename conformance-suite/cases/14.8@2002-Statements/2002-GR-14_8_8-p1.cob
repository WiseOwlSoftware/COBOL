      *>--- conformance-case
      *> id: 2002-GR-14_8_8-p1
      *> rules: [2002-GR-14.8.8-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.8 p1 (Statements). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-N = 1
               CONTINUE
           ELSE
               DISPLAY "ELSE BRANCH"
           END-IF
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E
           CONTINUE
           ADD 1 TO WS-N
           CONTINUE
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E
           PERFORM EMPTY-PARA
           DISPLAY "DONE"
           STOP RUN.
       EMPTY-PARA.
           CONTINUE.
