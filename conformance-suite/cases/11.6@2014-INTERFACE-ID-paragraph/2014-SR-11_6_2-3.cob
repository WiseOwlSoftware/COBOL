      *>--- conformance-case
      *> id: 2014-SR-11_6_2-3
      *> rules: [2014-SR-11.6.2-3, 2002-SR-11.5.2-3, SR-11.6.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_6_2-3-control
      *> source-format: fixed
      *>---
      *> §2014:11.6.2 SR3 (INTERFACE-ID paragraph). A refusal: the rule
      *> forbids line 2 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2791 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. I1623 INHERITS FROM I1623.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE I1623.
       END INTERFACE I1623.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1623M.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SR1623M.
