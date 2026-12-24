      *>--- conformance-case
      *> id: 2002-GR-13_15-p1
      *> rules: [2002-GR-13.15-p1]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.15 p1 (Data division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test IMPLEMENTOR:
      *> 13.15 p1: a screen description entry specifies attributes,
      *> behavior, size, and location of a screen item … referenced by
      *> an ACCEPT screen or a DISPLAY screen statement; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> item 1: 'the screen section, the screen format of the ACCEPT
      *> statement, and the screen format of the DISPLAY statement are
      *> dependent on the functionality of the processor'. How screen
      *> items appear and are keyed in is left open (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(5) VALUE "ALPHA".
       SCREEN SECTION.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "NAME:".
          05 LINE 1 COLUMN 7 PIC X(5) USING WS-NAME.
       PROCEDURE DIVISION.
           DISPLAY WS-NAME
           DISPLAY "DONE"
           STOP RUN.
