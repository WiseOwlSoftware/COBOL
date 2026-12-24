      *>--- conformance-case
      *> id: 2002-GR-13_16_23_3-1
      *> rules: [2002-GR-13.16.23.3-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.23.3 GR1 (FROM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> 13.16.23.3 GR1: "The subject of the entry is an output screen
      *> item." Its effect shows only on a screen device through DISPLAY
      *> of a screen item; what the text leaves to the implementor,
      *> which this test does not show: B.3 item 1: "the screen section,
      *> ... and the screen format of the DISPLAY statement are
      *> dependent on the functionality of the processor." What DISPLAY
      *> OUT-SCREEN writes, and in what device form, is left open
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FROMSCR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME            PIC X(5) VALUE SPACES.
       SCREEN SECTION.
       01  OUT-SCREEN.
           05  LINE 1 COLUMN 1  PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "HELLO" TO WS-NAME
           DISPLAY WS-NAME
           STOP RUN.
