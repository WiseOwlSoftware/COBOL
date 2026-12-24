      *>--- conformance-case
      *> id: 2002-GR-13_16_36_3-6
      *> rules: [2002-GR-13.16.36.3-6]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> SR13 of §2002:13.16.33.2 (LINE) and of §2002:13.16.14.2
      *> (COLUMN) forbid PLUS on the first elementary item of a
      *> screen record, so an item with an absolute LINE and COLUMN
      *> comes first.
      *> §2002:13.16.36.3 GR6 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR6 a/c: an occurrence with LINE PLUS 1 COLUMN 1
      *> behaves as though it had the same clauses, so the 3 A's go on
      *> successive lines at column 1. That is screen placement, not
      *> line output; what the text leaves to the implementor, which
      *> this test does not show: B.3 item 1: 'the screen section, ...
      *> and the screen format of the DISPLAY statement are dependent on
      *> the functionality of the processor.' Nothing is displayed
      *> here: the test shows that the entries are accepted
      *> (WiseOwl COBOL's determination: docs/CONFORMANCE.md row
      *> 2002-DOC-B.3-1); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSCR.
       DATA DIVISION.
       SCREEN SECTION.
       01 SCR1.
          05 LINE 1 COLUMN 1 VALUE "H".
          05 OCC-ITEM OCCURS 3 TIMES
             LINE PLUS 1 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SCREEN OCCURS ACCEPTED"
           STOP RUN.
