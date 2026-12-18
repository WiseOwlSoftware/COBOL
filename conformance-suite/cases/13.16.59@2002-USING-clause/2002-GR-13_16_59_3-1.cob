      *>--- conformance-case
      *> id: 2002-GR-13_16_59_3-1
      *> rules: [2002-GR-13.16.59.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.59.3 GR1 (USING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * USING ACTS AS FROM WHEN THE SCREEN IS DISPLAYED (13.16.59)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USINGSC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME             PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01  SCR-MAIN.
           05  SCR-NAME  LINE 1 COLUMN 1  PIC X(5) USING WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-NAME
           DISPLAY SCR-MAIN
           STOP RUN.
