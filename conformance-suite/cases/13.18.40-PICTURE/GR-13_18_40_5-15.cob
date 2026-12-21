      *>--- conformance-case
      *> id: GR-13_18_40_5-15
      *> rules: [GR-13.18.40.5-15]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.40.5 GR15 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZSUPP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1  PIC ZZZ9.99.
       01  E2  PIC ZZZZ.ZZ.
       01  E3  PIC ZZZZ.ZZ.
       01  E4  PIC ZZ99.
       01  E5  PIC ZZZZ.ZZ.
       PROCEDURE DIVISION.
           MOVE 5.5 TO E1
           DISPLAY "[" E1 "]"
           MOVE 0 TO E2
           DISPLAY "[" E2 "]"
           MOVE 12.3 TO E3
           DISPLAY "[" E3 "]"
           MOVE 7 TO E4
           DISPLAY "[" E4 "]"
           MOVE 0.05 TO E5
           DISPLAY "[" E5 "]"
           STOP RUN.
