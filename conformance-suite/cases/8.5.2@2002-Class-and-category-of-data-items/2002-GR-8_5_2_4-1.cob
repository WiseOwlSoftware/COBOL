      *>--- conformance-case
      *> id: 2002-GR-8_5_2_4-1
      *> rules: [2002-GR-8.5.2.4-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.4 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. BOOLPIC.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WS-BOOL PIC 1(4) VALUE B"0000".
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     DISPLAY WS-BOOL
000900     MOVE B"1010" TO WS-BOOL
001000     DISPLAY WS-BOOL
001100     MOVE B"11" TO WS-BOOL
001200     DISPLAY WS-BOOL
001300     STOP RUN.
