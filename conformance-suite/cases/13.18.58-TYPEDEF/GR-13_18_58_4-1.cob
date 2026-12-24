      *>--- conformance-case
      *> id: GR-13_18_58_4-1
      *> rules: [GR-13.18.58.4-1, GR-13.12-p1, 2014-GR-13.12-p1,
      *>    2014-GR-13.18.58.3-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.58.4 GR1 (TYPEDEF clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 POINT-T TYPEDEF.
          05 X-COORD PIC 99.
          05 Y-COORD PIC 99.
       01 P1 TYPE POINT-T.
       01 P2 TYPE POINT-T.
       01  X-COORD-E1 PIC Z9.
       01  Y-COORD-E1 PIC Z9.
       01  X-COORD-E2 PIC Z9.
       01  Y-COORD-E2 PIC Z9.
       01  P2-E PIC X(4).
       PROCEDURE DIVISION.
           MOVE 12 TO X-COORD OF P1
           MOVE 34 TO Y-COORD OF P1
           MOVE 56 TO X-COORD OF P2
           MOVE 78 TO Y-COORD OF P2
           MOVE X-COORD OF P1 TO X-COORD-E1
           MOVE Y-COORD OF P1 TO Y-COORD-E1
           DISPLAY X-COORD-E1 Y-COORD-E1
           MOVE X-COORD OF P2 TO X-COORD-E2
           MOVE Y-COORD OF P2 TO Y-COORD-E2
           DISPLAY X-COORD-E2 Y-COORD-E2
           MOVE P2 TO P2-E
           DISPLAY P2-E
           STOP RUN.
