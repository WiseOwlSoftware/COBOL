      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-13
      *> rules: [2002-GR-13.16.61.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.61.3 GR13 (VALUE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 6 TIMES PIC X
                VALUE "A" "B" FROM (1) TO (5).
       PROCEDURE DIVISION.
           DISPLAY T(1:5)
           DISPLAY E(1) E(2) E(3) E(4) E(5)
           STOP RUN.
