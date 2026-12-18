      *>--- conformance-case
      *> id: 2002-GR-13_16_48_2-3
      *> rules: [2002-GR-13.16.48.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.48.2 GR3 (SECURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PW PIC X(8) VALUE "SECRET01".
       SCREEN SECTION.
       01 PW-SCREEN.
          05 LINE 1 COLUMN 1 VALUE "PASSWORD:".
          05 LINE 1 COLUMN 11 PIC X(8) FROM WS-PW SECURE.
       PROCEDURE DIVISION.
           DISPLAY PW-SCREEN
           DISPLAY WS-PW
           STOP RUN.
