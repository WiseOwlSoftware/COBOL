      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-18
      *> rules: [2002-GR-14.8.36.3-18]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR18 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSORT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM OCCURS 5 TIMES.
             10 K1 PIC 9.
             10 K2 PIC 9.
       01 I PIC 9.
       PROCEDURE DIVISION.
           MOVE "2112231139" TO TBL
           SORT ELEM ON ASCENDING KEY K1 ON DESCENDING KEY K2
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
              DISPLAY ELEM (I)
           END-PERFORM
           STOP RUN.
