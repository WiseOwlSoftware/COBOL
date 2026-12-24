      *>--- conformance-case
      *> id: 2002-GR-13_16_48_2-2
      *> rules: [2002-GR-13.16.48.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.48.2 GR2 (SECURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR2: The SECURE clause has an effect only during
      *> the execution of an ACCEPT statement referencing the screen
      *> item; so DISPLAY of WS-PASS outside ACCEPT shows its value;
      *> what the text leaves to the implementor, which this test does
      *> not show: B.3 item 1: the screen section and the screen format
      *> of DISPLAY are dependent on the functionality of the processor.
      *> What DISPLAY PASS-SCREEN puts out, and whether it is a line of
      *> output at all, is left open (WiseOwl COBOL's determination:
      *> docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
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
001100     DISPLAY WS-PASS
001200     MOVE "OPENED" TO WS-PASS
001300     DISPLAY WS-PASS
001400     STOP RUN.
