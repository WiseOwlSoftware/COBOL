      *>--- conformance-case
      *> id: 2014-SR-11_6_2-7
      *> rules: [2014-SR-11.6.2-7, 2014-SR-11.3.2-9, SR-11.3.3-9,
      *>    SR-11.6.3-7]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-11_6_2-7-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:11.6.2 SR7 (INTERFACE-ID paragraph). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2239 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. I1627 USING T T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       END INTERFACE I1627.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1627M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1627M.
