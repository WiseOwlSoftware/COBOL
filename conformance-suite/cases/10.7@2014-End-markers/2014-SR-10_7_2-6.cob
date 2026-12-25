      *>--- conformance-case
      *> id: 2014-SR-10_7_2-6
      *> rules: [2014-SR-10.7.2-6, 2002-SR-10.6.2-6, SR-10.7.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-10_7_2-6-control
      *> source-format: fixed
      *>---
      *> §2014:10.7.2 SR6 (End markers). A refusal: the rule forbids
      *> line 7 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2793 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. G1672I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
<<     END INTERFACE G1672J.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
