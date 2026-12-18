      *>--- conformance-case
      *> id: 2002-GR-13_15_3-2
      *> rules: [2002-GR-13.15.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.15.3 GR2 (Screen description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HILOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ABCDE".
       SCREEN SECTION.
       01 SCR-MAIN HIGHLIGHT.
          05 SCR-GRP LOWLIGHT.
             10 LINE 1 COLUMN 1 VALUE "NAME:".
             10 LINE 1 COLUMN 7 PIC X(5) FROM WS-NAME HIGHLIGHT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY SCR-MAIN
           DISPLAY "SCREEN SHOWN" UPON CONSOLE
           STOP RUN.
