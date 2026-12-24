      *>--- conformance-case
      *> id: 2002-GR-13_16_7_2-2
      *> rules: [2002-GR-13.16.7.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.7.2 GR2 (BLANK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR2: "the screen is cleared and the cursor is placed at line 1,
      *> column 1 during the execution of a DISPLAY screen statement";
      *> the effect is only on the screen device; what the text leaves
      *> to the implementor, which this test does not show: B.3: "the
      *> screen section ... and the screen format of the DISPLAY
      *> statement are dependent on the functionality of the processor";
      *> how and whether the cleared screen shows in output is open
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLANKSC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG  PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 MAIN-SCREEN BLANK SCREEN.
          05 LINE 1 COLUMN 1 PIC X(5) FROM WS-MSG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BLANK SCREEN DONE"
           STOP RUN.
