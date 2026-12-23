      *>--- conformance-case
      *> id: 2014-SR-11_5_2-1-2
      *> rules: [2014-SR-11.5.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.5.2 SR1 (FUNCTION-ID paragraph). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1794 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G1152F AS "".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R
           GOBACK.
       END FUNCTION G1152F.
