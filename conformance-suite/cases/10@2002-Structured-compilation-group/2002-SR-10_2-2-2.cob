      *>--- conformance-case
      *> id: 2002-SR-10_2-2-2
      *> rules: [2002-SR-10.2-2, 2014-SR-10.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.2 SR2 (Structured compilation group). A refusal: the
      *> rule forbids line 9 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL5506 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
       ENVIRONMENT DIVISION.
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
