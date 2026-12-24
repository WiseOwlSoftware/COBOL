      *>--- conformance-case
      *> id: 2002-SR-13_16_23_2-1
      *> rules: [2002-SR-13.16.23.2-1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.23.2 SR1 (FROM clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> 13.16.23.3 GR1: 'The subject of the entry is an output screen
      *> item.' This FROM is the screen-section clause; the test puts
      *> FROM in a report group, which 2002 does not define; what the
      *> text leaves to the implementor, which this test does not show:
      *> B.3 item 1: 'the screen section, the screen format of the
      *> ACCEPT statement, and the screen format of the DISPLAY
      *> statement are dependent on the functionality of the processor.'
      *> What a screen FROM sends is left open, so only acceptance is
      *> portable (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FROMTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01  SCR.
           05 LINE 1 COLUMN 1 PIC X(5) FROM WS-NAME.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-NAME
           DISPLAY "DONE"
           STOP RUN.
