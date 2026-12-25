      *>--- conformance-case
      *> id: 2002-SR-11_6_2-4
      *> rules: [2002-SR-11.6.2-4]
      *> flag: {kind: syntax, at: [2002]}
      *> control: 2002-SR-11_6_2-4-control
      *> source-format: fixed
      *>---
      *> §2002:11.6.2 SR4 (METHOD-ID paragraph). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL0837 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. PARENTC.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "PARENT".
       END METHOD GREET.
       END OBJECT.
       END CLASS PARENTC.
       IDENTIFICATION DIVISION.
       CLASS-ID. CHILDC INHERITS PARENTC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PARENTC.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. GREET.
       PROCEDURE DIVISION.
           DISPLAY "CHILD".
       END METHOD GREET.
       END OBJECT.
       END CLASS CHILDC.
