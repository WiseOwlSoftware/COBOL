      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-19
      *> rules: [2002-GR-14.8.36.3-19]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.36.3 GR19 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CNT PIC 9 VALUE 5.
       01 TBL.
          05 ELEM OCCURS 1 TO 5 TIMES DEPENDING ON WS-CNT.
             10 EKEY PIC 99.
       01  EKEY-E1 PIC Z9.
       01  EKEY-E2 PIC Z9.
       01  EKEY-E3 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO WS-CNT
           MOVE 30 TO EKEY (1)
           MOVE 10 TO EKEY (2)
           MOVE 20 TO EKEY (3)
           MOVE 05 TO EKEY (4)
           MOVE 01 TO EKEY (5)
           MOVE 3 TO WS-CNT
           SORT ELEM ON ASCENDING KEY EKEY
           MOVE EKEY (1) TO EKEY-E1
           DISPLAY EKEY-E1
           MOVE EKEY (2) TO EKEY-E2
           DISPLAY EKEY-E2
           MOVE EKEY (3) TO EKEY-E3
           DISPLAY EKEY-E3
           STOP RUN.
