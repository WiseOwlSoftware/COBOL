      *>--- conformance-case
      *> id: 2014-SR-11_3_2-9
      *> rules: [2014-SR-11.3.2-9, 2014-SR-11.6.2-7, SR-11.3.3-9,
      *>    SR-11.6.3-7]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-11_3_2-9-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:11.3.2 SR9 (CLASS-ID paragraph). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2239 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. G29G INHERITS FROM BASE USING P P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS P.
       END CLASS G29G.
