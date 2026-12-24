      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_4-2
      *> rules: [2014-GR-8.8.1.3.1.3.4-2]
      *> accept: [2014]
      *> requires: [2014-A.3-4, 2014-A.3-5, 2014-A.4.2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.1.3.1.3.4 GR2 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> INTEGER: BIG + H has 32 digits and is rounded to 31, half
      *> away from zero, so to BIG + 1. Unrounded, or rounded by the
      *> DEFAULT ROUNDED clause, which has no ROUNDED phrase to apply
      *> to (§2014:11.9.5.2 GR1), the value would be BIG. The other
      *> lines keep the 32 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STTRUNC.
       OPTIONS.
           ARITHMETIC IS STANDARD
           DEFAULT ROUNDED MODE IS TRUNCATION
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(31) VALUE 1000000000000000000000000000000.
       01 H   PIC V9 VALUE .5.
       01 K   PIC 9 VALUE 3.
       01 R   PIC S9(31).
       01 E   PIC -9(31).
       01 M   PIC 99.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION INTEGER (BIG + H)
           MOVE R TO E
           DISPLAY "INTEGER " E
           COMPUTE M = (FUNCTION ABS (1 / K * K)
               - .9999999999999999999999999999999) * 10 ** 32
           DISPLAY "ABS " M
           COMPUTE M = (FUNCTION MAX (1 / K * K, 0)
               - .9999999999999999999999999999999) * 10 ** 32
           DISPLAY "MAX " M
           COMPUTE M = (FUNCTION SQRT (1 / K * K)
               - .9999999999999999999999999999999) * 10 ** 32
           DISPLAY "SQRT " M
           STOP RUN.
