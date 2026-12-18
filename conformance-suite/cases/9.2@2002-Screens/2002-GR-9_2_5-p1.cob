      *>--- conformance-case
      *> id: 2002-GR-9_2_5-p1
      *> rules: [2002-GR-9.2.5-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.5 p1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CURSOR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CURSOR-POS.
          05 CUR-LINE PIC 9(3).
          05 CUR-COL  PIC 9(3).
       01 WS-IN   PIC X(5) VALUE SPACES.
       01 WS-FLAG PIC X VALUE "N".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO CUR-LINE
           MOVE 1 TO CUR-COL
           IF WS-FLAG = "Y"
              ACCEPT SCR
           END-IF
           DISPLAY CURSOR-POS
           STOP RUN.
