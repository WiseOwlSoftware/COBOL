      *>--- conformance-case
      *> id: 2014-SR-8_4_2_8_2-1
      *> rules: [2014-SR-8.4.2.8.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.8.2 SR1 (SELF and SUPER). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL6002 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9SUPP.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SUPER "NAME".
           STOP RUN.
       END PROGRAM S9SUPP.
