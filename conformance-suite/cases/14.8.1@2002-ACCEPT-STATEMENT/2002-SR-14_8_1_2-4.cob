      *>--- conformance-case
      *> id: 2002-SR-14_8_1_2-4
      *> rules: [2002-SR-14.8.1.2-4]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:14.8.1.2 SR4 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR4ACC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-IN    PIC X(5) VALUE "ABCDE".
       01 WS-FLAG  PIC 9 VALUE 0.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) TO WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = 1
              ACCEPT SCR
           END-IF
           DISPLAY "ACCEPT OF MIXED GROUP COMPILED"
           DISPLAY WS-IN
           STOP RUN.
