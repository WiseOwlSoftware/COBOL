      *>--- conformance-case
      *> id: 2014-SR-11_9_6_2-1-2
      *> rules: [2014-SR-11.9.6.2-1, 2002-SR-11.8.5.2-1, SR-11.9.7.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-11_9_6_2-1-2-control
      *> source-format: fixed
      *>---
      *> §2014:11.9.6.2 SR1 (ENTRY-CONVENTION clause). A refusal: the
      *> rule forbids line 16 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL2385 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. EC18C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       OPTIONS.
<<         ENTRY-CONVENTION IS COBOL.
       PROCEDURE DIVISION.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS EC18C.
