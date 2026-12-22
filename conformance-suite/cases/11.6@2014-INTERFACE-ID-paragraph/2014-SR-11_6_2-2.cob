      *>--- conformance-case
      *> id: 2014-SR-11_6_2-2
      *> rules: [2014-SR-11.6.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.6.2 SR2 (INTERFACE-ID paragraph). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0840 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. K1622 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS K1622.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. I1622B INHERITS FROM K1622.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K1622.
       END INTERFACE I1622B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1622M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1622M.
