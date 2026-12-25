      *>--- conformance-case
      *> id: GR-13_18_63_4-6
      *> rules: [GR-13.18.63.4-6, 2014-GR-13.18.63.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.4 GR6 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 2.
       01 GRP.
          05 ELEM OCCURS 1 TO 5 TIMES DEPENDING ON CNT
                  PIC X(3) VALUE "ABC".
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           DISPLAY GRP
           MOVE 5 TO CNT
           DISPLAY ELEM (5)
           DISPLAY GRP
           STOP RUN.
