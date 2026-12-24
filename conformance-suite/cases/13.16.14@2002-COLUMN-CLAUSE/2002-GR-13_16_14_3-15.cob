      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-15
      *> rules: [2002-GR-13.16.14.3-15]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.3 GR15 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR15: with PLUS or MINUS the column number is
      *> relative to the end of the preceding screen item; it acts only
      *> when an ACCEPT screen or DISPLAY screen statement runs; what
      *> the text leaves to the implementor, which this test does not
      *> show: B.3 item 1: 'the screen section, ... the screen format of
      *> the DISPLAY statement are dependent on the functionality of the
      *> processor.' Where a screen item lands is visible only on a
      *> terminal, never on portable output (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-GAP PIC 9 VALUE 2.
       SCREEN SECTION.
       01  S1.
           05  LINE 1 COLUMN 1 VALUE "AB".
           05  COLUMN PLUS 1 VALUE "CD".
           05  COLUMN PLUS W-GAP VALUE "EF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SCREEN DEFINED"
           STOP RUN.
