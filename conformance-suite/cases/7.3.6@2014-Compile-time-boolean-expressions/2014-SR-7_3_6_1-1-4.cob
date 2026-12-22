      *>--- conformance-case
      *> id: 2014-SR-7_3_6_1-1-4
      *> rules: [2014-SR-7.3.6.1-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.6.1 SR1 (Compile-time boolean expressions). A
      *> refusal: the rule forbids line 4 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1619 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r5 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF.
       PROCEDURE DIVISION.
       >>IF (B"1" B-AND B"1" = B"1"
           DISPLAY "X"
       >>END-IF
           STOP RUN.
