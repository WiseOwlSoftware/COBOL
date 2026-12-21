      *>--- conformance-case
      *> id: GR-14_9_20_4-2
      *> rules: [GR-14.9.20.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.4 GR2 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A PIC X(3) VALUE "ABC".
          05 N PIC 9(3) VALUE 123.
          05 E PIC 9(3).99 VALUE 45.6.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO A
           MOVE 999 TO N
           MOVE 1 TO E
           INITIALIZE GRP ALL TO VALUE
           DISPLAY A
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY E
           STOP RUN.
