      *>--- conformance-case
      *> id: RV-15_75_4-2
      *> rules: [RV-15.75.4-2, RV-15.4.1-p3]
      *> accept: {from: 2023}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:15.75.4 RV2 (RANDOM function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNDSEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A1 USAGE FLOAT-LONG.
       01  A2 USAGE FLOAT-LONG.
       01  A3 USAGE FLOAT-LONG.
       01  B1 USAGE FLOAT-LONG.
       01  B2 USAGE FLOAT-LONG.
       01  B3 USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
           COMPUTE A1 = FUNCTION RANDOM (5)
           COMPUTE A2 = FUNCTION RANDOM
           COMPUTE A3 = FUNCTION RANDOM
           COMPUTE B1 = FUNCTION RANDOM (5)
           COMPUTE B2 = FUNCTION RANDOM
           COMPUTE B3 = FUNCTION RANDOM
           IF A1 = B1 AND A2 = B2 AND A3 = B3
               DISPLAY "SAME SEQUENCE"
           ELSE
               DISPLAY "DIFFERENT SEQUENCE"
           END-IF
           IF A1 >= 0 AND A1 < 1 AND A2 >= 0 AND A2 < 1
               DISPLAY "RANGE OK"
           ELSE
               DISPLAY "RANGE BAD"
           END-IF
           STOP RUN.
