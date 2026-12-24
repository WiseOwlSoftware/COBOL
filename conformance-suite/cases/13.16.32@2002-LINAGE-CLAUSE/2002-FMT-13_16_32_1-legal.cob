      *>--- conformance-case
      *> id: 2002-FMT-13_16_32_1-legal
      *> rules: [2002-FMT-13.16.32.1]
      *> accept: [2002]
      *> requires: [2002-B.3-21]
      *> source-format: fixed
      *>---
      *> §2002:13.16.32.1 (LINAGE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO "LINOUT.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE
           LINAGE IS WS-PAGE LINES WITH FOOTING AT WS-FOOT
           LINES AT TOP 2 LINES AT BOTTOM WS-BOT.
       01  PRT-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-PAGE PIC 99 VALUE 10.
       01  WS-FOOT PIC 99 VALUE 8.
       01  WS-BOT  PIC 99 VALUE 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE
           MOVE "LINE ONE" TO PRT-REC
           WRITE PRT-REC AFTER ADVANCING 1 LINE
           CLOSE PRT-FILE
           DISPLAY "LINAGE ACCEPTED"
           STOP RUN.
