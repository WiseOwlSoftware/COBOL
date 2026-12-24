      *>--- conformance-case
      *> id: 2002-GR-13_16_45_2-7
      *> rules: [2002-GR-13.16.45.2-7]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.45.2 GR7 (REQUIRED clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR1: REQUIRED has an effect only during the
      *> execution of an ACCEPT statement referencing the screen item;
      *> GR3 rejects terminator keystrokes, so only operator input shows
      *> it; what the text leaves to the implementor, which this test
      *> does not show: B.3 item 1: the screen section and screen ACCEPT
      *> 'are dependent on the functionality of the processor'. GR7's
      *> effect needs a screen ACCEPT and operator keystrokes, so a
      *> batch test can show only that the form is accepted (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. REQGRP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NAME PIC X(5) VALUE "ABCDE".
000600 01 WS-CODE PIC 9(3) VALUE 42.
000650 01 WS-CODE-E PIC ZZ9.
000700 SCREEN SECTION.
000800 01 S-ENTRY REQUIRED.
000900    05 LINE 1 COLUMN 1 VALUE "NAME:".
001000    05 S-NAME LINE 1 COLUMN 7 PIC X(5) USING WS-NAME.
001100    05 LINE 2 COLUMN 1 VALUE "CODE:".
001200    05 S-CODE LINE 2 COLUMN 7 PIC 9(3) USING WS-CODE.
001300 PROCEDURE DIVISION.
001400 MAIN-PARA.
001500     DISPLAY "NAME=" WS-NAME
001550     MOVE WS-CODE TO WS-CODE-E
001600     DISPLAY "CODE=" WS-CODE-E
001700     DISPLAY "REQUIRED GROUP OK"
001800     STOP RUN.
