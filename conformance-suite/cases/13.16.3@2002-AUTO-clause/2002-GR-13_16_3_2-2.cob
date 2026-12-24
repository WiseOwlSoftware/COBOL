      *>--- conformance-case
      *> id: 2002-GR-13_16_3_2-2
      *> rules: [2002-GR-13.16.3.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.3.2 GR2 (AUTO clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. AUTOIGN.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-A PIC X(3) VALUE "ABC".
000600 SCREEN SECTION.
000700 01 SCR-1.
000800    05 LINE 1 COLUMN 1 VALUE "TITLE" AUTO.
000900    05 LINE 2 COLUMN 1 PIC X(3) FROM WS-A AUTO.
001000 PROCEDURE DIVISION.
001100     DISPLAY "OK"
001200     STOP RUN.
