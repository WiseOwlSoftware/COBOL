      *>--- conformance-case
      *> id: 2002-FMT-8_4_2_13_1
      *> rules: [2002-FMT-8.4.2.13.1, 2014-FMT-8.4.2.1.1,
      *>    2002-FMT-8.4.2.1.1]
      *> accept: [2002, 2014]
      *> requires: [A.3-37, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:8.4.2.13.1 (LINAGE-COUNTER). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "PRTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE LINAGE IS 10 LINES.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 99.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
           OPEN OUTPUT PRT-FILE
           MOVE LINAGE-COUNTER OF PRT-FILE TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE "LINE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER IN PRT-FILE TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           CLOSE PRT-FILE
           STOP RUN.
