      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_2-1
      *> rules: [2014-GR-8.8.1.3.1.3.2-1]
      *> accept: [2014]
      *> requires: [A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.2 GR1 (Standard intermediate data item). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SGARG.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9.
       01  R-E PIC X.
       PROCEDURE DIVISION.
      *> 1 / 3 has 32 threes; the literal has 31. Unrounded, the
      *> second argument is the greater.
           MOVE FUNCTION ORD-MAX(
               .3333333333333333333333333333333,
               1 / 3) TO R
           MOVE R TO R-E
           DISPLAY "ORD-MAX " R-E
           STOP RUN.
