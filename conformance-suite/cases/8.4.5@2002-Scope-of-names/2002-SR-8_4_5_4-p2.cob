      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p2
      *> rules: [2002-SR-8.4.5.4-p2, 2014-SR-8.4.5.4-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.5.4 p2 (Scope of names). A refusal: the rule forbids
      *> line 6 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL0822 there; a compiler that accepts it fails. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. C1.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1. END METHOD M1.
       METHOD-ID. M1. END METHOD M1.
       END OBJECT.
       END CLASS C1.
