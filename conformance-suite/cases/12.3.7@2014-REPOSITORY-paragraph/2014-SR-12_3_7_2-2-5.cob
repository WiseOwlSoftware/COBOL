      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2-5
      *> rules: [2014-SR-12.3.7.2-2, SR-12.3.8.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-12_3_7_2-2-5-control
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR2 (REPOSITORY paragraph). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL1761 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM S021P AS 12.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021L2.
