      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-23
      *> rules: [2002-GR-14.8.36.3-23]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR23 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TSORT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM OCCURS 4 TIMES.
             10 ELEM-KEY PIC 9.
             10 ELEM-VAL PIC X.
       01 I PIC 9.
       01  ELEM-KEY-E1 PIC X.
       PROCEDURE DIVISION.
           MOVE "3C1A4D2B" TO TBL.
           SORT ELEM ASCENDING KEY ELEM-KEY.
           DISPLAY TBL.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
              MOVE ELEM-KEY (I) TO ELEM-KEY-E1
              DISPLAY ELEM-KEY-E1 ELEM-VAL (I)
           END-PERFORM.
           STOP RUN.
