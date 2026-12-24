      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_4-2
      *> rules: [2014-GR-8.8.1.3.1.3.4-2]
      *> accept: [2014]
      *> requires: [A.3-9, A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.4 GR2 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> INTEGER has no equivalent arithmetic expression (§2014:15.40.3):
      *> its argument BIG + H has 32 digits and is rounded to 31 "as
      *> described for the ROUNDED phrase" (§2014:8.8.1.3.1.3.4).
      *> No DEFAULT ROUNDED clause is written, so every reading of that
      *> takes NEAREST-AWAY-FROM-ZERO (§2014:11.9.5.2 GR2): BIG + 1. Unrounded it would be BIG.
      *> The other lines keep the 32 digits of 1 / 3 * 3, thirty-two
      *> nines, and show the last as 9; rounded to 31 it would be 10.
      *> ABS has an equivalent arithmetic expression (§2014:15.7.3 RV1);
      *> MAX compares among its arguments (situation 1); SQRT says that
      *> its argument is not rounded (§2014:15.78.3 RV1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STTRUNC.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC 9(31) VALUE 1000000000000000000000000000000.
       01 H   PIC V9 VALUE .5.
       01 K   PIC 9 VALUE 3.
       01 R   PIC S9(31).
       01 E   PIC -9(31).
       01 M   PIC 99.
       01 ME  PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION INTEGER (BIG + H)
           MOVE R TO E
           DISPLAY "INTEGER " E
           COMPUTE M = (FUNCTION ABS (1 / K * K)
               - .9999999999999999999999999999999) * 10 ** 32
           MOVE M TO ME
           DISPLAY "ABS " ME
           COMPUTE M = (FUNCTION MAX (1 / K * K, 0)
               - .9999999999999999999999999999999) * 10 ** 32
           MOVE M TO ME
           DISPLAY "MAX " ME
           COMPUTE M = (FUNCTION SQRT (1 / K * K)
               - .9999999999999999999999999999999) * 10 ** 32
           MOVE M TO ME
           DISPLAY "SQRT " ME
           STOP RUN.
