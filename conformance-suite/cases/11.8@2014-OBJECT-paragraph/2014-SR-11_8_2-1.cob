      *>--- conformance-case
      *> id: 2014-SR-11_8_2-1
      *> rules: [2014-SR-11.8.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.8.2 SR1 (OBJECT paragraph). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0840 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. K1821B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS K1821B.
       IDENTIFICATION DIVISION.
       CLASS-ID. K1821 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS K1821B.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS K1821B.
       END OBJECT.
       END CLASS K1821.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1821M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1821M.
