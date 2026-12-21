      *>--- conformance-case
      *> id: GR-14_9_40_4-19
      *> rules: [GR-14.9.40.4-19]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.4 GR19 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSORT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "21112312".
          05 E OCCURS 4 TIMES.
             10 K1 PIC 9.
             10 K2 PIC 9.
       PROCEDURE DIVISION.
           SORT E ASCENDING KEY K1 DESCENDING KEY K2
           DISPLAY T
           DISPLAY E (1)
           DISPLAY E (4)
           STOP RUN.
