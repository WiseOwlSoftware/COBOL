      *>--- conformance-case
      *> id: 2002-GR-13_16_8_3-1
      *> rules: [2002-GR-13.16.8.3-1, 2014-GR-13.18.8.3-1,
      *>    2002-FMT-13.14.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.8.3 GR1 (BLANK WHEN ZERO clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ITEM PIC 9(3) BLANK WHEN ZERO.
       PROCEDURE DIVISION.
           MOVE 0 TO WS-ITEM
           DISPLAY "[" WS-ITEM "]"
           MOVE 5 TO WS-ITEM
           DISPLAY "[" WS-ITEM "]"
           STOP RUN.
