      *>--- conformance-case
      *> id: 2002-GR-13_16_48_2-2
      *> rules: [2002-GR-13.16.48.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.48.2 GR2 (SECURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SECTEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-PASS            PIC X(6) VALUE "SECRET".
000600 SCREEN SECTION.
000700 01  PASS-SCREEN.
000800     05  LINE 1 COLUMN 1 PIC X(6) USING WS-PASS SECURE.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     DISPLAY PASS-SCREEN
001200     DISPLAY WS-PASS
001300     STOP RUN.
