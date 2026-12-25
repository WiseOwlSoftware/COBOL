      *>--- conformance-case
      *> id: SR-13_18_32_3-2
      *> rules: [SR-13.18.32.3-2, 2014-FMT-13.16.1, FMT-13.16.2,
      *>    2014-SR-13.18.32.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.32.3 SR2 (JUSTIFIED clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) JUST RIGHT.
       01 WS-B PIC X(5) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
           MOVE "AB" TO WS-A
           MOVE "AB" TO WS-B
           DISPLAY "[" WS-A "]"
           DISPLAY "[" WS-B "]"
           MOVE "ABCDEFG" TO WS-A
           DISPLAY "[" WS-A "]"
           STOP RUN.
