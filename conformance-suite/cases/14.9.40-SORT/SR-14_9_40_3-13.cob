      *>--- conformance-case
      *> id: SR-14_9_40_3-13
      *> rules: [SR-14.9.40.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR13 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSORT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 5 TIMES.
             10 K PIC 9.
             10 V PIC X.
       PROCEDURE DIVISION.
           MOVE "3C1A5E2B4D" TO TBL
           SORT ENT ON ASCENDING KEY K
           DISPLAY TBL
           SORT ENT ON DESCENDING KEY K
           DISPLAY TBL
           STOP RUN.
