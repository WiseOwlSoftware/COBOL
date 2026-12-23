      *>--- conformance-case
      *> id: 2014-RV-15_54-T1_3
      *> rules: [2014-RV-15.54-T1.3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.54 Table 1 row 3 (Intrinsic functions). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r35 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOWNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E  PIC -ZZ9.9 USAGE NATIONAL.
       01 R  PIC -(5)9.99.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION LOWEST-ALGEBRAIC(E) + 0.5
           DISPLAY R
           STOP RUN.
