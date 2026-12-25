      *>--- conformance-case
      *> id: 2014-RV-15_84_3-1
      *> rules: [2014-RV-15.84.3-1, 2002-RV-15.74.3-1, RV-15.91.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.84.3 RV1 (TEST-DAY-YYYYDDD function). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r25 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R15843-1-BOUNDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC 9.
       01 E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(1600999)
           MOVE T TO E
           DISPLAY "1600999=" E
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(1601000)
           MOVE T TO E
           DISPLAY "1601000=" E
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(1601001)
           MOVE T TO E
           DISPLAY "1601001=" E
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(2023365)
           MOVE T TO E
           DISPLAY "2023365=" E
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(2023366)
           MOVE T TO E
           DISPLAY "2023366=" E
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(2024366)
           MOVE T TO E
           DISPLAY "2024366=" E
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(2024367)
           MOVE T TO E
           DISPLAY "2024367=" E
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(9999365)
           MOVE T TO E
           DISPLAY "9999365=" E
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(9999999)
           MOVE T TO E
           DISPLAY "9999999=" E
           COMPUTE T = FUNCTION TEST-DAY-YYYYDDD(10000000)
           MOVE T TO E
           DISPLAY "10000000=" E
           STOP RUN.
