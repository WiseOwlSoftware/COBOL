      *>--- conformance-case
      *> id: SR-13_18_32_3-1
      *> rules: [SR-13.18.32.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.32.3 SR1 (JUSTIFIED clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. JUSTELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-J            PIC X(5) JUSTIFIED RIGHT.
       01  WS-GRP.
           05  WS-F        PIC X(4) JUST RIGHT.
           05  WS-N        PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO WS-J
           DISPLAY "[" WS-J "]"
           MOVE "ABCDEFG" TO WS-J
           DISPLAY "[" WS-J "]"
           MOVE "XY" TO WS-F
           MOVE "PQ" TO WS-N
           DISPLAY "[" WS-GRP "]"
           STOP RUN.
