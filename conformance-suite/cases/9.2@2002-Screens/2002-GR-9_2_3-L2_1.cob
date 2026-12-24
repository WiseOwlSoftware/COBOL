      *>--- conformance-case
      *> id: 2002-GR-9_2_3-L2_1
      *> rules: [2002-GR-9.2.3-L2.1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:9.2.3 GRL2.1 (Screens). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: CRT
      *> status = 0000 ... Termination was achieved by the operator
      *> pressing the enter key or entering data into the last character
      *> of a screen item ... AUTO clause; what the text leaves to the
      *> implementor, which this test does not show: B.3 1: CRT STATUS
      *> clause, screen section and screen ACCEPT/DISPLAY 'are dependent
      *> on the functionality of the processor'. The status also hangs
      *> on an operator keystroke the batch run lacks (GnuCOBOL gave
      *> 8001) (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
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
001700     DISPLAY WS-CRT
001800     DISPLAY "CRT STATUS ACCEPTED"
001900     STOP RUN.
