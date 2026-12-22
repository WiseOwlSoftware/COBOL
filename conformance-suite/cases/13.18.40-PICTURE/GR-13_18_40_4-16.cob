      *>--- conformance-case
      *> id: GR-13_18_40_4-16
      *> rules: [GR-13.18.40.4-16, SR-8.3.3.3.2-p1, GR-8.5.1.5-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.4 GR16 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICEDIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC Z,ZZ9.99.
       01  E2 PIC -999.99.
       01  E3 PIC ZZ9.99.
       PROCEDURE DIVISION.
           MOVE 1234.5 TO E1
           DISPLAY "[" E1 "]"
           MOVE 7 TO E1
           DISPLAY "[" E1 "]"
           MOVE -5.25 TO E2
           DISPLAY "[" E2 "]"
           MOVE 123.4 TO E3
           DISPLAY "[" E3 "]"
           STOP RUN.
