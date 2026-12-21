      *>--- conformance-case
      *> id: GR-14_9_40_4-24
      *> rules: [GR-14.9.40.4-24]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.4 GR24 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTTBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "3C1A5E2B4D".
          05 ENT OCCURS 5 TIMES.
             10 K PIC 9.
             10 V PIC X.
       01 I PIC 9.
       PROCEDURE DIVISION.
           SORT ENT ON ASCENDING KEY K
           DISPLAY TBL
           SORT ENT ON DESCENDING KEY K
           DISPLAY TBL
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
              DISPLAY V (I)
           END-PERFORM
           STOP RUN.
