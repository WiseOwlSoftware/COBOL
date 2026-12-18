      *>--- conformance-case
      *> id: 2002-SR-13_16_32_2-3
      *> rules: [2002-SR-13.16.32.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.32.2 SR3 (LINAGE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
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
       01  WS-LC PIC 9.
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
