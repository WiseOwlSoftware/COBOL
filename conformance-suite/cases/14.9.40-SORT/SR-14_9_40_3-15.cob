      *>--- conformance-case
      *> id: SR-14_9_40_3-15
      *> rules: [SR-14.9.40.3-15, 2014-FMT-13.18.38.1,
      *>    2014-SR-14.9.36.2-15]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR15 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSORT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM OCCURS 3 TIMES DESCENDING KEY IS ELEM-K.
             10 ELEM-K PIC 9.
             10 ELEM-D PIC X.
       PROCEDURE DIVISION.
           MOVE "1A3C2B" TO TBL
           SORT ELEM
           DISPLAY TBL
           STOP RUN.
