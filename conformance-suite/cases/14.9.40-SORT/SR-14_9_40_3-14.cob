      *>--- conformance-case
      *> id: SR-14_9_40_3-14
      *> rules: [SR-14.9.40.3-14]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR14 (SORT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTTBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 4 TIMES.
             10 V PIC X.
             10 K PIC 9.
       01 I PIC 9.
       PROCEDURE DIVISION.
           MOVE "A3B1C2D0" TO TBL
           SORT ENT ON ASCENDING KEY K
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
              DISPLAY ENT(I)
           END-PERFORM
           STOP RUN.
