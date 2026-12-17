      *>--- conformance-case
      *> id: 2002-SR-10_5_2-4
      *> rules: [2002-SR-10.5.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.5.2 SR4 (COBOL compilation group). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1519 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS1.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       COMMUNICATION SECTION.
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M1.
       END FACTORY.
       END CLASS CLS1.
