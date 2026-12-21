      *>--- conformance-case
      *> id: GR-13_18_63_4-17
      *> rules: [GR-13.18.63.4-17]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.4 GR17 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 42.
       01 S PIC X(5) VALUE "AB".
       01 G.
          05 G1 PIC X(2) VALUE "XY".
          05 G2 PIC 9(2) VALUE 7.
       01  N-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY "[" S "]"
           DISPLAY G
           STOP RUN.
