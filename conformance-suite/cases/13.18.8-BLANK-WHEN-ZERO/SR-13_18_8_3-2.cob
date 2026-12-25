      *>--- conformance-case
      *> id: SR-13_18_8_3-2
      *> rules: [SR-13.18.8.3-2, 2014-SR-13.18.8.2-2, SR-13.18.8.3-1,
      *>    2014-SR-13.18.8.2-1, 2002-SR-13.16.8.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.8.3 SR2 (BLANK WHEN ZERO clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A  PIC 9(3) USAGE DISPLAY BLANK WHEN ZERO.
       01  WS-B  PIC ZZ9.99 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
           MOVE 0 TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE 42 TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE 0 TO WS-B
           DISPLAY "[" WS-B "]"
           MOVE 7.5 TO WS-B
           DISPLAY "[" WS-B "]"
           STOP RUN.
