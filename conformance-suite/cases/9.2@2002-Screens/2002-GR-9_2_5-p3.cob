      *>--- conformance-case
      *> id: 2002-GR-9_2_5-p3
      *> rules: [2002-GR-9.2.5-p3]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.5 p3 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURWIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CURSOR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CURSOR-POS.
          05 CUR-LINE PIC 9(3).
          05 CUR-COL  PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "003010" TO CURSOR-POS
           DISPLAY "LINE " CURSOR-POS(1:3) " COL " CURSOR-POS(4:3)
           STOP RUN.
