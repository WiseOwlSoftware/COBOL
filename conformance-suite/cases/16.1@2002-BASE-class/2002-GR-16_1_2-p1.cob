      *>--- conformance-case
      *> id: 2002-GR-16_1_2-p1
      *> rules: [2002-GR-16.1.2-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:16.1.2 p1 (BASE class). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. CLS INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "FACTORY HELLO".
       END METHOD HELLO.
       END FACTORY.
       END CLASS CLS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 INST USAGE OBJECT REFERENCE CLS.
       01 FACT USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE CLS "New" RETURNING INST
           INVOKE INST "FactoryObject" RETURNING FACT
           INVOKE FACT "HELLO"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MAINPROG.
