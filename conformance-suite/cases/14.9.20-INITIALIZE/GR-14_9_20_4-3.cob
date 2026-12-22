      *>--- conformance-case
      *> id: GR-14_9_20_4-3
      *> rules: [GR-14.9.20.4-3, 2014-FMT-13.5.1, 2014-GR-14.9.19.3-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.4 GR3 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABCD".
       01 Y REDEFINES X PIC 9(4).
       PROCEDURE DIVISION.
           INITIALIZE X Y
           DISPLAY "[" X "]"
           MOVE "ABCD" TO X
           INITIALIZE Y X
           DISPLAY "[" X "]"
           STOP RUN.
