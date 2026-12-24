      *>--- conformance-case
      *> id: 2002-GR-13_16_24_2-5
      *> rules: [2002-GR-13.16.24.2-5]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.24.2 GR5 (FULL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULLTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       01 WS-FLAG PIC 9 VALUE 0.
       01 RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01 SCR-1.
           05 SCR-NAME LINE 1 COLUMN 1 PIC X(5) USING WS-NAME FULL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
               ACCEPT SCR-1
           END-IF
           DISPLAY RESULT-GAP
           DISPLAY WS-NAME
           DISPLAY RESULT-GAP
           DISPLAY "FULL OK"
           STOP RUN.
