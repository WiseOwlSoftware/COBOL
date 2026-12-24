      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-14
      *> rules: [2002-GR-13.16.14.3-14]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.3 GR14 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR14: without PLUS or MINUS the clause gives the
      *> column number relative to the first column of the screen
      *> record; COLUMN 1 is its first column; what the text leaves to
      *> the implementor, which this test does not show: B.3 item 1: the
      *> screen section and the screen format of DISPLAY "are dependent
      *> on the functionality of the processor". How and whether a
      *> screen record appears on a device, and in what byte stream, is
      *> left open (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLABS.
       DATA DIVISION.
       SCREEN SECTION.
       01 SCR-REC.
          05 LINE 1 COLUMN 1 VALUE "A".
          05 LINE 1 COLUMN 5 VALUE "B".
          05 LINE 2 COLUMN 3 VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "COLUMN CLAUSE ACCEPTED"
           STOP RUN.
