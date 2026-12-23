      *>--- conformance-case
      *> id: SR-8_3_3_3_2-1
      *> rules: [SR-8.3.3.3.2-1, GR-8.3.3.1-p1, GR-8.3.3.3.1-p1,
      *>    SR-8.3.3.3.2-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.3.2 SR1 (Numeric literals). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9V9.
       01 WS-E PIC 9.9.
       01 WS-B PIC 99.
       01 WS-C PIC 9V99.
       01 WS-F PIC 9.99.
       01  WS-B-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE WS-A = .5 + 1
           MOVE WS-A TO WS-E
           DISPLAY WS-E
           MOVE 7 TO WS-B
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           COMPUTE WS-C = 0.25 * 4
           MOVE WS-C TO WS-F
           DISPLAY WS-F
           STOP RUN.
