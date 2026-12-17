      *>--- conformance-case
      *> id: 2002-GR-11_6_3-3
      *> rules: [2002-GR-11.6.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.6.3 GR3 (METHOD-ID paragraph). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0839 there; a compiler that accepts it fails.
      *> Placed from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. BASECLS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1 IS FINAL.
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M1.
       END OBJECT.
       END CLASS BASECLS.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUBCLS INHERITS FROM BASECLS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASECLS.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1 OVERRIDE.
       PROCEDURE DIVISION.
           EXIT METHOD.
       END METHOD M1.
       END OBJECT.
       END CLASS SUBCLS.
