      *>--- conformance-case
      *> id: SR-13_18_38_3-16
      *> rules: [SR-13.18.38.3-16, 2014-GR-13.18.38.3-7,
      *>    2014-SR-13.18.38.2-16, GR-13.18.38.4-8,
      *>    2014-GR-13.18.38.3-8, GR-13.18.38.4-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR16 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01 WS-L PIC 99 VALUE 99.
       01 WS-TAB.
          05 WS-E PIC X OCCURS 0 TO 5 TIMES DEPENDING ON WS-N.
       01  WS-L-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE 3 TO WS-N
           MOVE "A" TO WS-E(1)
           MOVE "B" TO WS-E(2)
           MOVE "C" TO WS-E(3)
           DISPLAY WS-TAB
           MOVE FUNCTION LENGTH(WS-TAB) TO WS-L
           MOVE WS-L TO WS-L-E
           DISPLAY WS-L-E
           MOVE 0 TO WS-N
           MOVE FUNCTION LENGTH(WS-TAB) TO WS-L
           MOVE WS-L TO WS-L-E
           DISPLAY WS-L-E
           STOP RUN.
