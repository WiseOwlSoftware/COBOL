      *>--- conformance-case
      *> id: 2002-SR-13_16_59_2-2
      *> rules: [2002-SR-13.16.59.2-2]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.59.2 SR2 (USING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: SR2: identifier-1 shall be a permissible MOVE
      *> sending operand to the screen item's PICTURE; WS-NUM 9(4) to
      *> Z,ZZ9 is permitted, so the entry is valid; what the text leaves
      *> to the implementor, which this test does not show: B.3 item 1:
      *> 'the screen section, the screen format of the ACCEPT statement,
      *> and the screen format of the DISPLAY statement are dependent on
      *> the functionality of the processor'. Whether any screen I/O is
      *> shown is left open, so only acceptance is portable (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USINGT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(4) VALUE 1234.
       01 WS-ED  PIC Z,ZZ9.
       SCREEN SECTION.
       01 SCR.
          05 SCR-F LINE 1 COLUMN 1 PIC Z,ZZ9 USING WS-NUM.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           DISPLAY 'USING ACCEPTED'
           STOP RUN.
