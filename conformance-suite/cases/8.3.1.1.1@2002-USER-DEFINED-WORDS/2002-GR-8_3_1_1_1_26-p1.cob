      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_26-p1
      *> rules: [2002-GR-8.3.1.1.1.26-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1.26 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SCRNAME.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NAME PIC X(5) VALUE "ALPHA".
000550 01 WS-FLAG PIC 9 VALUE 0.
000600 SCREEN SECTION.
000700 01 MAIN-SCREEN.
000800    05 LINE 1 COLUMN 1 VALUE "NAME:".
000900    05 NAME-FIELD LINE 1 COLUMN 7 PIC X(5) USING WS-NAME.
001000 PROCEDURE DIVISION.
001100 MAIN-PARA.
001150     IF WS-FLAG = 1
001160         DISPLAY MAIN-SCREEN
001170     END-IF
001200     DISPLAY "SCREEN DEFINED"
001300     DISPLAY WS-NAME
001400     STOP RUN.
