      *>--- conformance-case
      *> id: 2014-GR-14_9_31_3-3
      *> rules: [2014-GR-14.9.31.3-3]
      *> accept: [2014]
      *> requires: [2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.31.3 GR3 (RESUME statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR3SEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T PIC 9 OCCURS 3 TIMES.
       01 IDX PIC 9 VALUE 5.
       01 R PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H1.
           DISPLAY "H"
           RESUME AT TAIL-S.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE T (IDX) TO R
           DISPLAY "NOT-REACHED".
       SKIPPED SECTION.
       S1.
           DISPLAY "SKIPPED-NOT-REACHED".
       TAIL-S SECTION.
       T1.
           DISPLAY "T1".
       T2.
           DISPLAY "T2"
           STOP RUN.
