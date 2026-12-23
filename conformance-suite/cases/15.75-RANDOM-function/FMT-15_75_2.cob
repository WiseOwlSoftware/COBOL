      *>--- conformance-case
      *> id: FMT-15_75_2
      *> rules: [FMT-15.75.2, RV-15.75.1-p2, 2014-FMT-15.70.1]
      *> accept: {from: 2002}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2023:15.75.2 (RANDOM function). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RANDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1 USAGE FLOAT-LONG.
       01 R2 USAGE FLOAT-LONG.
       01 R3 USAGE FLOAT-LONG.
       01 R4 USAGE FLOAT-LONG.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION RANDOM (5)
           COMPUTE R2 = FUNCTION RANDOM
           COMPUTE R3 = FUNCTION RANDOM ( )
           COMPUTE R4 = FUNCTION RANDOM (5)
           IF R1 >= 0 AND R1 < 1
               DISPLAY "R1 IN RANGE"
           ELSE
               DISPLAY "R1 OUT OF RANGE"
           END-IF
           IF R2 >= 0 AND R2 < 1
               DISPLAY "R2 IN RANGE"
           ELSE
               DISPLAY "R2 OUT OF RANGE"
           END-IF
           IF R3 >= 0 AND R3 < 1
               DISPLAY "R3 IN RANGE"
           ELSE
               DISPLAY "R3 OUT OF RANGE"
           END-IF
           IF R1 = R4
               DISPLAY "SAME SEED SAME VALUE"
           ELSE
               DISPLAY "SAME SEED DIFFERENT VALUE"
           END-IF
           STOP RUN.
