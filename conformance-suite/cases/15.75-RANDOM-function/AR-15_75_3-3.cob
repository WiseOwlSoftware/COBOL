      *>--- conformance-case
      *> id: AR-15_75_3-3
      *> rules: [AR-15.75.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-22]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.75.3 AR3 (RANDOM function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDSEED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 USAGE FLOAT-LONG.
       01 R2 USAGE FLOAT-LONG.
       01 R3 USAGE FLOAT-LONG.
       01 R4 USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION RANDOM(7)
           COMPUTE R2 = FUNCTION RANDOM
           COMPUTE R3 = FUNCTION RANDOM(7)
           COMPUTE R4 = FUNCTION RANDOM
           IF R1 = R3
               DISPLAY "SEED RESTART OK"
           ELSE
               DISPLAY "SEED RESTART BAD"
           END-IF
           IF R2 = R4
               DISPLAY "SEQUENCE REPEATS OK"
           ELSE
               DISPLAY "SEQUENCE REPEATS BAD"
           END-IF
           IF R1 >= 0 AND R1 < 1 AND R2 >= 0 AND R2 < 1
               DISPLAY "RANGE OK"
           ELSE
               DISPLAY "RANGE BAD"
           END-IF
           STOP RUN.
