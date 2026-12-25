      *>--- conformance-case
      *> id: 2014-SR-12_3_7_2-2-6
      *> rules: [2014-SR-12.3.7.2-2, SR-12.3.8.3-2]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-12_3_7_2-2-6-control
      *> source-format: fixed
      *>---
      *> §2014:12.3.7.2 SR2 (REPOSITORY paragraph). A refusal: the rule
      *> forbids the zero-length literal of the marked line. The class
      *> S021CZ is defined, so the line breaks no other rule: a
      *> compiler that takes AS "" for no AS phrase accepts it.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. S021CZ.
       END CLASS S021CZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021L3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         CLASS S021CZ AS "".
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM S021L3.
