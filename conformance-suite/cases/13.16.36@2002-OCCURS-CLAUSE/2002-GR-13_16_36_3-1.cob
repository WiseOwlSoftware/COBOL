      *>--- conformance-case
      *> id: 2002-GR-13_16_36_3-1
      *> rules: [2002-GR-13.16.36.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.3 GR1 (OCCURS clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X(3) JUSTIFIED RIGHT OCCURS 3 TIMES.
          05 N PIC 9(2) OCCURS 2 TIMES.
       01  N-E1 PIC Z9.
       01  N-E2 PIC Z9.
       PROCEDURE DIVISION.
           MOVE "A" TO E(1)
           MOVE "B" TO E(2)
           MOVE "C" TO E(3)
           MOVE 7 TO N(1)
           MOVE 4 TO N(2)
           DISPLAY "[" E(1) "][" E(2) "][" E(3) "]"
           MOVE N (1) TO N-E1
           MOVE N (2) TO N-E2
           DISPLAY N-E1 "," N-E2
           STOP RUN.
