      *>--- conformance-case
      *> id: GR-13_18_19_4-1
      *> rules: [GR-13.18.19.4-1, DOC-A.4.5-1, 2014-GR-8.5.1.7.3-p2,
      *>    2014-GR-8.5.1.7.3-p1, 2014-GR-13.18.19.3-1, FMT-13.18.19.2,
      *>    GR-8.5.1.10.4-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.19.4 GR1 (DYNAMIC LENGTH clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO D
           DISPLAY "[" D "]"
           MOVE "AB" TO D
           DISPLAY "[" D "]"
           MOVE "" TO D
           DISPLAY "[" D "]"
           STOP RUN.
