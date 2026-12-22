      *>--- conformance-case
      *> id: 2014-GR-7_3_5_2-2
      *> rules: [2014-GR-7.3.5.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.5.2 GR2 (Compile-time arithmetic expressions). An
      *> output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS 7 / 2.
       01 N CONSTANT AS 0 - 7 / 2.
       01 T.
          05 E OCCURS K TIMES PIC X.
       PROCEDURE DIVISION.
           DISPLAY "[" K "][" N "]"
           DISPLAY FUNCTION LENGTH(T)
           STOP RUN.
