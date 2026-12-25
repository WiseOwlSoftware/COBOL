      *>--- conformance-case
      *> id: GR-14_9_40_4-23
      *> rules: [GR-14.9.40.4-23, 2014-FMT-13.18.38.1,
      *>    2014-GR-14.9.36.3-23, FMT-14.9.40.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR23 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSORT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 ELEM PIC 9 OCCURS 5 TIMES.
       PROCEDURE DIVISION.
           MOVE "31524" TO GRP
           SORT ELEM ASCENDING KEY
           DISPLAY GRP
           SORT ELEM DESCENDING KEY
           DISPLAY GRP
           STOP RUN.
