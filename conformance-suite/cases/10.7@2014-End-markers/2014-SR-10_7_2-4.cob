      *>--- conformance-case
      *> id: 2014-SR-10_7_2-4
      *> rules: [2014-SR-10.7.2-4, 2002-SR-10.6.2-4]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: 2014-SR-10_7_2-4-control
      *> source-format: fixed
      *>---
      *> §2014:10.7.2 SR4 (End markers). A refusal: the rule forbids
      *> line 20 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2793 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "HELLO"
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO".
       END METHOD HELLO.
       END FACTORY.
<<     END CLASS GREETEX.
