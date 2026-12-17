      *>--- conformance-case
      *> id: 2002-SR-11_6_2-1
      *> rules: [2002-SR-11.6.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR1 (METHOD-ID paragraph). A refusal: the rule
      *> forbids line 7 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1794 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1 AS SPACE.
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M1.
       END OBJECT.
       END CLASS C1.
