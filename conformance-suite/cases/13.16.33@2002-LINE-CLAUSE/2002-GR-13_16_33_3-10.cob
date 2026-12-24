      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-10
      *> rules: [2002-GR-13.16.33.3-10]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.3 GR10 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR10: LINE with COLUMN 'establishes the starting
      *> coordinates for a screen item'; this shows only on a terminal
      *> through a DISPLAY screen or ACCEPT screen statement; what the
      *> text leaves to the implementor, which this test does not show:
      *> B.3 item 1: 'the screen section, the screen format of the
      *> ACCEPT statement, and the screen format of the DISPLAY
      *> statement are dependent on the functionality of the processor'.
      *> Placement on a terminal is not portable output (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINETEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "ABCDE".
       SCREEN SECTION.
       01 SCR-REC.
          05 VALUE "HELLO" LINE 3 COLUMN 5.
          05 SCR-FLD LINE 5 COLUMN 10 PIC X(5) FROM WS-X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "LINE CLAUSE ACCEPTED".
           DISPLAY WS-X.
           STOP RUN.
