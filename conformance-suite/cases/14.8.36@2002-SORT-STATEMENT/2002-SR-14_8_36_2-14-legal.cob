      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-14-legal
      *> rules: [2002-SR-14.8.36.2-14]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.2 SR14 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3 TIMES.
             10 K PIC 9.
             10 V PIC X.
       01 T2.
          05 E2 PIC X OCCURS 4 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "3C1A2B" TO TBL.
           SORT ENT ON ASCENDING KEY K OF ENT.
           DISPLAY TBL.
           SORT ENT ON DESCENDING KEY V OF ENT.
           DISPLAY TBL.
           MOVE "DBCA" TO T2.
           SORT E2 ON ASCENDING KEY E2.
           DISPLAY T2.
           STOP RUN.
