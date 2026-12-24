      *>--- conformance-case
      *> id: GR-14_9_40_4-21
      *> rules: [GR-14.9.40.4-21]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR21 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSORT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
      *> The sequence is named, so no order rests on the native one.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM OCCURS 4 TIMES DESCENDING KEY IS V.
             10 K PIC 9.
             10 V PIC X.
       01 I PIC 9.
       01  K-E1 PIC X.
       PROCEDURE DIVISION.
           MOVE "1D2B3A4C" TO TBL.
           SORT ELEM.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
              MOVE K (I) TO K-E1
              DISPLAY K-E1 V(I)
           END-PERFORM.
           STOP RUN.
