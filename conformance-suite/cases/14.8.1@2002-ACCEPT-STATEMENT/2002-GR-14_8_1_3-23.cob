      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-23
      *> rules: [2002-GR-14.8.1.3-23]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR23 (ACCEPT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CURTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CUR-POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CUR-POS.
          05 CUR-LINE PIC 99 VALUE 0.
          05 CUR-COL  PIC 99 VALUE 0.
       01 WS-IN PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 PIC X(5) USING WS-IN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           ACCEPT SCR
             ON EXCEPTION
               PERFORM CHECK-CUR
             NOT ON EXCEPTION
               PERFORM CHECK-CUR
           END-ACCEPT
           STOP RUN.
       CHECK-CUR.
           IF CUR-LINE > 0 AND CUR-COL > 0
             DISPLAY "CURSOR UPDATED"
           ELSE
             DISPLAY "CURSOR NOT UPDATED"
           END-IF.
