      *>--- conformance-case
      *> id: SR-13_18_19_3-1
      *> rules: [SR-13.18.19.3-1, GR-8.5.1.10.1-p1, 2014-FMT-13.18.19.1,
      *>    2014-SR-13.18.19.2-1, 2014-GR-8.5.1.7-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.19.3 SR1 (DYNAMIC LENGTH clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNLEN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           MOVE "HELLO" TO D
           DISPLAY "[" D "]"
           MOVE "AB" TO D
           DISPLAY "[" D "]"
           STOP RUN.
