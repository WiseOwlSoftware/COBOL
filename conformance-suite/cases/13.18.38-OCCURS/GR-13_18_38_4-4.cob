      *>--- conformance-case
      *> id: GR-13_18_38_4-4
      *> rules: [GR-13.18.38.4-4, 2014-GR-13.18.38.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR4 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCFIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(2) OCCURS 3 TIMES.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE "ABCDEF" TO T
           MOVE FUNCTION LENGTH(T) TO N
           MOVE N TO N-E
           DISPLAY N-E
           DISPLAY E(1)
           DISPLAY E(3)
           STOP RUN.
