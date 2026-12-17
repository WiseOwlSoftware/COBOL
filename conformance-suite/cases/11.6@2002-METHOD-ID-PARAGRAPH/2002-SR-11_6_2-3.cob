      *>--- conformance-case
      *> id: 2002-SR-11_6_2-3
      *> rules: [2002-SR-11.6.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR3 (METHOD-ID paragraph). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0838 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ACLS.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M0.
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M0.
       END OBJECT.
       END CLASS ACLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. BCLS INHERITS ACLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACLS.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1 OVERRIDE.
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M1.
       END OBJECT.
       END CLASS BCLS.
