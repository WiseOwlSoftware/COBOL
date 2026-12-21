      *>--- conformance-case
      *> id: SR-13_18_32_3-3
      *> rules: [SR-13.18.32.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.32.3 SR3 (JUSTIFIED clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A     PIC X(5) JUSTIFIED RIGHT.
       01  WS-B     PIC A(4) JUST RIGHT.
       01  WS-C     PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE "ABCDEFG" TO WS-A
           DISPLAY "[" WS-A "]"
           MOVE "XYZ" TO WS-B
           DISPLAY "[" WS-B "]"
           MOVE "AB" TO WS-C
           DISPLAY "[" WS-C "]"
           STOP RUN.
