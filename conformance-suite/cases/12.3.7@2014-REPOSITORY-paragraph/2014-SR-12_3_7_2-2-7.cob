      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2-7
      *> rules: [2014-SR-12.3.7.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.3.7.2 SR2 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1761 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE S021I AS "".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021L4.
