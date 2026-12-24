      *>--- conformance-case
      *> id: GR-14_9_20_4-7
      *> rules: [GR-14.9.20.4-7]
      *> accept: {from: 2023}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.4 GR7 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-D  PIC X DYNAMIC LENGTH.
       01  WS-N  PIC 9(4).
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO WS-D
           MOVE FUNCTION LENGTH(WS-D) TO WS-N
           DISPLAY "[" WS-D "]"
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           INITIALIZE WS-D
           MOVE FUNCTION LENGTH(WS-D) TO WS-N
           DISPLAY "[" WS-D "]"
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
