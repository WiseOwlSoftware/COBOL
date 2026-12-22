      *>--- conformance-case
      *> id: 2014-SR-11_3_2-2
      *> rules: [2014-SR-11.3.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:11.3.2 SR2 (CLASS-ID paragraph). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL0821 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       CLASS-ID. G22A.
       END CLASS G22A.
       IDENTIFICATION DIVISION.
       CLASS-ID. G22B.
       END CLASS G22B.
       IDENTIFICATION DIVISION.
       CLASS-ID. G22C INHERITS FROM G22A G22B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G22A.
       END CLASS G22C.
