      *>--- conformance-case
      *> id: 2002-GR-8_8_1_3_1_2-p1
      *> rules: [2002-GR-8.8.1.3.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.1.3.1.2 p1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDINT.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R    PIC V9(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = 1 / 3000000 * 1000000
           DISPLAY R
           STOP RUN.
