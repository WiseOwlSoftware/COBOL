      *>--- conformance-case
      *> id: 2002-GR-13_16_24_2-4
      *> rules: [2002-GR-13.16.24.2-4]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.24.2 GR4 (FULL clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FULLUSE2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC X(5) VALUE "ABCDE".
       SCREEN SECTION.
       01 SCR-MAIN.
           05 SCR-CODE LINE 1 COLUMN 1 PIC X(5)
                 USING WS-CODE FULL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FULL USING OK"
           DISPLAY WS-CODE
           STOP RUN.
