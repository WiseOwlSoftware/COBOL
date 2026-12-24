      *>--- conformance-case
      *> id: 2002-GR-13_16_33_3-12
      *> rules: [2002-GR-13.16.33.3-12]
      *> accept: [2002]
      *> requires: [2002-B.3-1]
      *> source-format: fixed
      *>---
      *> §2002:13.16.33.3 GR12 (LINE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR12: with PLUS or MINUS the line number is
      *> relative to the end of the preceding screen item; PLUS
      *> increases and MINUS decreases the line position; what the text
      *> leaves to the implementor, which this test does not show: B.3
      *> item 1: 'the screen section, ... the screen format of the
      *> DISPLAY statement are dependent on the functionality of the
      *> processor'. Where the screen item lands is shown only on a
      *> terminal, so no portable DISPLAY line can show it (WiseOwl
      *> COBOL's determination: docs/CONFORMANCE.md row 2002-DOC-B.3-1);
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LINEPLUS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N        PIC 9 VALUE 1.
       SCREEN SECTION.
       01 SCR1.
          05 LINE 3 COLUMN 1 VALUE "A".
          05 LINE PLUS 2 COLUMN 1 VALUE "B".
          05 LINE MINUS WS-N COLUMN 1 VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "LINE PLUS/MINUS ACCEPTED"
           STOP RUN.
