      *>--- conformance-case
      *> id: 2002-GR-13_16_3_2-5
      *> rules: [2002-GR-13.16.3.2-5]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.3.2 GR5 (AUTO clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AUTOGR5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-IN    PIC X(3) VALUE "ABC".
       01  WS-FLAG  PIC X    VALUE "N".
       01  RESULT-GAP PIC X(60) VALUE ALL "*".
       SCREEN SECTION.
       01  SCR-1.
           05  LINE 1 COLUMN 1 PIC X(3) USING WS-IN AUTO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-FLAG = "Y"
               ACCEPT SCR-1
           END-IF
           DISPLAY RESULT-GAP
           DISPLAY WS-IN
           DISPLAY RESULT-GAP
           DISPLAY "AUTO ACCEPTED"
           STOP RUN.
