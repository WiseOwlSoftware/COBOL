      *>--- conformance-case
      *> id: 2014-RV-15_78_3-2
      *> rules: [2014-RV-15.78.3-2, 2014-RV-15.81.3-1]
      *> accept: [2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.78.3 RV2; §2014:15.81.3 RV1 (SQRT function). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Standard arithmetic (2014). SQRT (2) is the exact root cut to
      *> 32 digits, 1.4142135623730950488016887242096 (rounding would
      *> give ...097). SUM is the left-to-right expression, each sum cut
      *> to 32 digits: 10**30 + .25 keeps .2, (10**30 + .5) + .25 keeps
      *> .7; one occurrence is the argument itself.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STDSQSM.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TWO PIC 9 VALUE 2.
       01 B   PIC 9(31) VALUE 1000000000000000000000000000000.
       01 H   PIC SV99 VALUE .25.
       01 HH  PIC SV9 VALUE .5.
       01 D   PIC -9V9(8).
       01 D4  PIC -9(3)V9(4).
       PROCEDURE DIVISION.
           COMPUTE D = (FUNCTION SQRT (TWO)
               - 1.41421356237309504880168872420) * 10 ** 29
           DISPLAY "SQRT " D
           COMPUTE D4 = FUNCTION SUM (7)
           DISPLAY "SUM1 " D4
           COMPUTE D4 = (FUNCTION SUM (B H) - B) * 100
           DISPLAY "SUM2 " D4
           COMPUTE D4 = (FUNCTION SUM (B HH H) - B) * 100
           DISPLAY "SUM3 " D4
           STOP RUN.
