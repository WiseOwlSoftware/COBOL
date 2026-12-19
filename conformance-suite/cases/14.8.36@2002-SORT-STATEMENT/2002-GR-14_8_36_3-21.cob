      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-21
      *> rules: [2002-GR-14.8.36.3-21]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR21 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-TAB.
          05 T-ENT OCCURS 3 TIMES ASCENDING KEY IS T-K.
             10 T-K PIC 9.
       01 I PIC 9.
       01  T-K-E1 PIC X.
       PROCEDURE DIVISION.
           MOVE "213" TO T-TAB.
           SORT T-ENT DESCENDING KEY T-K.
           DISPLAY T-TAB.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 3
              MOVE T-K (I) TO T-K-E1
              DISPLAY T-K-E1
           END-PERFORM.
           STOP RUN.
