      *>--- conformance-case
      *> id: 2002-GR-13_16_7_2-3
      *> rules: [2002-GR-13.16.7.2-3]
      *> accept: [2002]
      *> requires: [2002-B.3-1, 2002-B.3-2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.7.2 GR3 (BLANK clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> GR3: BLANK SCREEN with BACKGROUND-COLOR 'establishes the
      *> default background color'; the effect is only on a screen,
      *> which the test never DISPLAYs; what the text leaves to the
      *> implementor, which this test does not show: B.3: 'the screen
      *> section, ... the screen format of the DISPLAY statement are
      *> dependent on the functionality of the processor';
      *> BACKGROUND-COLOR rendition 'is dependent upon a terminal device
      *> capable of supporting them'. No color is portably visible
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BLNKBG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(20) VALUE "BLANK SCREEN BG OK".
       SCREEN SECTION.
       01 SCR-ONE BLANK SCREEN BACKGROUND-COLOR 1.
          05 LINE 1 COLUMN 1 VALUE "FIRST".
       01 SCR-TWO BACKGROUND-COLOR 2.
          05 BLANK SCREEN LINE 2 COLUMN 1 VALUE "SECOND".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-MSG.
           STOP RUN.
