      *>--- conformance-case
      *> id: 2014-SR-7_3_6_1-1-legal
      *> rules: [2014-SR-7.3.6.1-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.6.1 SR1 (Compile-time boolean expressions). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BP.
       PROCEDURE DIVISION.
       >>IF (B"1") = B"1"
           DISPLAY "P1-T"
       >>ELSE
           DISPLAY "P1-F"
       >>END-IF
       >>IF (B"1" B-OR B"1") B-AND B"0" = B"0"
           DISPLAY "P2-T"
       >>ELSE
           DISPLAY "P2-F"
       >>END-IF
       >>IF B-NOT (B"1" B-AND B"0") = B"1"
           DISPLAY "P3-T"
       >>ELSE
           DISPLAY "P3-F"
       >>END-IF
           STOP RUN.
