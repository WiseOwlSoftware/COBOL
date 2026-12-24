      *>--- conformance-case
      *> id: 2002-SR-13_16_32_2-3
      *> rules: [2002-SR-13.16.32.2-3]
      *> accept: [2002]
      *> requires: [2002-B.3-21]
      *> source-format: fixed
      *>---
      *> §2002:13.16.32.2 SR3 (LINAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> Integer-3, integer-4 may be zero. LINAGE-COUNTER is set to one
      *> at OPEN OUTPUT and incremented by the ADVANCING integer, so it
      *> is 1, then 3; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINZERO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS 5 LINES
           WITH FOOTING AT 4
           LINES AT TOP 0
           LINES AT BOTTOM 0.
       01  PRT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-LC PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           MOVE LINAGE-COUNTER TO WS-LC.
           DISPLAY "LC=" WS-LC.
           MOVE "LINE ONE" TO PRT-REC.
           WRITE PRT-REC BEFORE ADVANCING 1 LINE.
           MOVE "LINE TWO" TO PRT-REC.
           WRITE PRT-REC BEFORE ADVANCING 1 LINE.
           MOVE LINAGE-COUNTER TO WS-LC.
           DISPLAY "LC=" WS-LC.
           CLOSE PRT-FILE.
           DISPLAY "DONE".
           STOP RUN.
