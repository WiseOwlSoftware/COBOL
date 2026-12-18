      *>--- conformance-case
      *> id: 2002-GR-9_2_3-L2_1
      *> rules: [2002-GR-9.2.3-L2.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.2.3 GRL2.1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. UNDECIDED: the
      *> confirmation pass asked whether the text decides the outcome:
      *> What CRT status, if any, does the 2002 standard require a
      *> screen ACCEPT to set when no operator acts, so no enter key is
      *> pressed and no AUTO field is filled? Placed from the audit's
      *> draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CRTST00.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     CRT STATUS IS WS-CRT.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  WS-CRT      PIC X(4) VALUE "XXXX".
001000 01  WS-NAME     PIC X(5) VALUE SPACES.
001100 SCREEN SECTION.
001200 01  S1.
001300     05  LINE 1 COLUMN 1 VALUE "NAME:".
001400     05  LINE 1 COLUMN 7 PIC X(5) USING WS-NAME.
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     DISPLAY S1
001800     ACCEPT S1
001900     DISPLAY WS-CRT
002000     IF WS-CRT = "0000"
002100         DISPLAY "NORMAL"
002200     ELSE
002300         DISPLAY "OTHER"
002400     END-IF
002500     STOP RUN.
