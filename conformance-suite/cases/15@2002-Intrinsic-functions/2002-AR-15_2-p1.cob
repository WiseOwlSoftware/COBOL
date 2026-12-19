      *>--- conformance-case
      *> id: 2002-AR-15_2-p1
      *> rules: [2002-AR-15.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.2 p1 (Intrinsic functions). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ARGORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NUM PIC 99.
       01  W-NUM-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION MOD (11 3) TO W-NUM
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           MOVE FUNCTION MOD (3 11) TO W-NUM
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           MOVE FUNCTION ORD-MAX (3 9 4) TO W-NUM
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           MOVE FUNCTION ORD-MAX (9 3 4 1) TO W-NUM
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           MOVE FUNCTION MAX (3 9 4 7 2) TO W-NUM
           MOVE W-NUM TO W-NUM-E
           DISPLAY W-NUM-E
           STOP RUN.
