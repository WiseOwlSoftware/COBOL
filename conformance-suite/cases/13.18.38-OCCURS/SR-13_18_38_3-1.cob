      *>--- conformance-case
      *> id: SR-13_18_38_3-1
      *> rules: [SR-13.18.38.3-1, GR-8.5.1.3.1-p3, GR-8.5.1.3.3-p1,
      *>    2014-SR-13.18.38.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR1 (OCCURS clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TRW OCCURS 2 TIMES.
             10 TCL PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           MOVE "ABCDEF" TO TBL
           DISPLAY TCL (2, 1)
           DISPLAY TRW (1)
           MOVE "Z" TO TCL (1, 3)
           DISPLAY TBL
           STOP RUN.
