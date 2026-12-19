      *>--- conformance-case
      *> id: SR-13_18_40_3-22
      *> rules: [SR-13.18.40.3-22]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.3 SR22 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) BLANK WHEN ZERO.
       01 WS-B PIC ZZ9.99 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
           MOVE 0 TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE 5 TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE 0 TO WS-B
           DISPLAY "[" WS-B "]"
           MOVE 12.5 TO WS-B
           DISPLAY "[" WS-B "]"
           STOP RUN.
