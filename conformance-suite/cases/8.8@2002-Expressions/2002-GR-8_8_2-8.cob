      *>--- conformance-case
      *> id: 2002-GR-8_8_2-8
      *> rules: [2002-GR-8.8.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.2 GR8 (Expressions). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BOOLLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BA PIC 1(4) USAGE DISPLAY VALUE B"0001".
       01  BS PIC 1(2) USAGE DISPLAY VALUE B"11".
       01  BR PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE BR = BA B-OR BS
           DISPLAY BR
           STOP RUN.
