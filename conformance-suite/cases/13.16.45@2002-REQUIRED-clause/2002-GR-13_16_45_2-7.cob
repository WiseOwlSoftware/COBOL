      *>--- conformance-case
      *> id: 2002-GR-13_16_45_2-7
      *> rules: [2002-GR-13.16.45.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.45.2 GR7 (REQUIRED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: How can REQUIRED on a group screen item be observed in
      *> a non-interactive run? Its effect arises only at an ACCEPT with
      *> operator input. Must a 2002 compiler accept the SCREEN SECTION
      *> at all? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REQGRP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NAME PIC X(5) VALUE "ABCDE".
000600 01 WS-CODE PIC 9(3) VALUE 42.
000700 SCREEN SECTION.
000800 01 S-ENTRY REQUIRED.
000900    05 LINE 1 COLUMN 1 VALUE "NAME:".
001000    05 S-NAME LINE 1 COLUMN 7 PIC X(5) USING WS-NAME.
001100    05 LINE 2 COLUMN 1 VALUE "CODE:".
001200    05 S-CODE LINE 2 COLUMN 7 PIC 9(3) USING WS-CODE.
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     DISPLAY "NAME=" WS-NAME
001600     DISPLAY "CODE=" WS-CODE
001700     DISPLAY "REQUIRED GROUP OK"
001800     STOP RUN.
