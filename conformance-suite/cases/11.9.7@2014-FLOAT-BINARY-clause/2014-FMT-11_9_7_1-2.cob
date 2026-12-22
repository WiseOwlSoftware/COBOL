      *>--- conformance-case
      *> id: 2014-FMT-11_9_7_1-2
      *> rules: [2014-FMT-11.9.7.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.9.7.1 (FLOAT-BINARY clause). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0001 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF012.
       OPTIONS.
           FLOAT-BINARY DEFAULT IS HIGH-ORDER-LEFT
               HIGH-ORDER-RIGHT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
