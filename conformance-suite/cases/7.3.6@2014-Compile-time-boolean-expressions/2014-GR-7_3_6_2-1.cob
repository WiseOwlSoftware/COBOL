      *>--- conformance-case
      *> id: 2014-GR-7_3_6_2-1
      *> rules: [2014-GR-7.3.6.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.6.2 GR1 (Compile-time boolean expressions). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XP.
       PROCEDURE DIVISION.
       >>IF B"1" B-XOR B"1" B-AND B"0" = B"1"
           DISPLAY "AND-BEFORE-XOR-T"
       >>ELSE
           DISPLAY "AND-BEFORE-XOR-F"
       >>END-IF
       >>IF (B"1" B-OR B"1") B-AND B"0" = B"0"
           DISPLAY "PARENS-T"
       >>ELSE
           DISPLAY "PARENS-F"
       >>END-IF
       >>IF B"1100" B-OR B"1" = B"1100"
           DISPLAY "EXTEND-T"
       >>ELSE
           DISPLAY "EXTEND-F"
       >>END-IF
       >>IF B"1100" B-AND B"1" = B"1000"
           DISPLAY "EXTEND-AND-T"
       >>ELSE
           DISPLAY "EXTEND-AND-F"
       >>END-IF
           STOP RUN.
