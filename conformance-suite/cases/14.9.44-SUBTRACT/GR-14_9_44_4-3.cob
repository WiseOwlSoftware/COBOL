      *>--- conformance-case
      *> id: GR-14_9_44_4-3
      *> rules: [GR-14.9.44.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.44.4 GR3 (SUBTRACT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC 99 VALUE 10.
          05 B PIC 99 VALUE 3.
          05 X PIC 99 VALUE 7.
       01 G2.
          05 A PIC 99 VALUE 25.
          05 B PIC 99 VALUE 8.
          05 Y PIC 99 VALUE 40.
       01  A-E1 PIC Z9.
       01  B-E1 PIC Z9.
       01  Y-E1 PIC Z9.
       01  A-E2 PIC Z9.
       01  X-E1 PIC Z9.
       PROCEDURE DIVISION.
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE A OF G2 TO A-E1
           DISPLAY A-E1.
           MOVE B OF G2 TO B-E1
           DISPLAY B-E1.
           MOVE Y OF G2 TO Y-E1
           DISPLAY Y-E1.
           MOVE A OF G1 TO A-E2
           DISPLAY A-E2.
           MOVE X OF G1 TO X-E1
           DISPLAY X-E1.
           STOP RUN.
