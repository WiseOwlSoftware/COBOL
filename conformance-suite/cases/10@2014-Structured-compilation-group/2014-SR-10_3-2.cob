      *>--- conformance-case
      *> id: 2014-SR-10_3-2
      *> rules: [2014-SR-10.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:10.3 SR2 (Structured compilation group). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL5506 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r8 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       ENVIRONMENT DIVISION.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "ORDER OK".
       END METHOD HELLO.
       END FACTORY.
       END CLASS GREETER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS GREETER.
       PROCEDURE DIVISION.
           INVOKE GREETER "HELLO"
           STOP RUN.
       END PROGRAM MAINPROG.
