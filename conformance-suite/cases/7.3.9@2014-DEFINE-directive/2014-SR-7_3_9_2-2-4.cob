      *>--- conformance-case
      *> id: 2014-SR-7_3_9_2-2-4
      *> rules: [2014-SR-7.3.9.2-2, 2014-SR-8.4.5.8-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:7.3.9.2 SR2 (DEFINE directive). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1618 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r5 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R1.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM R1.
       >>DEFINE V AS 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R2.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM R2.
