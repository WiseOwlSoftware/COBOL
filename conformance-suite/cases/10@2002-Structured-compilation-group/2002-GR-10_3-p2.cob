      *>--- conformance-case
      *> id: 2002-GR-10_3-p2
      *> rules: [2002-GR-10.3-p2, 2014-GR-10.4-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:10.3 p2 (Structured compilation group). A refusal: the
      *> rule forbids line 6 of the program below, and WiseOwl refuses
      *> it at 2002 with COBOL5506 there; a compiler that accepts it
      *> fails. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. GREETER.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "HELLO FROM FACTORY".
       END METHOD HELLO.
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
