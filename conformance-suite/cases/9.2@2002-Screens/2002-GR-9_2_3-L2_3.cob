      *>--- conformance-case
      *> id: 2002-GR-9_2_3-L2_3
      *> rules: [2002-GR-9.2.3-L2.3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.3 GRL2.3 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CRT PIC 9(4) VALUE 0.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT SCR
           IF WS-CRT = 8000
              DISPLAY "CRT 8000"
           ELSE
              DISPLAY "CRT OTHER"
           END-IF
           STOP RUN.
