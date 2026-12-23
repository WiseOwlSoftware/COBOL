      *>--- conformance-case
      *> id: 2014-SR-7_3_9_2-2-2
      *> rules: [2014-SR-7.3.9.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.9.2 SR2 (DEFINE directive). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1618 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE V AS "1"
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2C.
       PROCEDURE DIVISION.
           DISPLAY "X"
           STOP RUN.
