      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-13-legal
      *> rules: [2002-SR-14.8.35.2-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.2 SR13 (SET statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Animal.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL".
       END METHOD SPEAK.
       END FACTORY.
       END CLASS Animal.
       IDENTIFICATION DIVISION.
       CLASS-ID. Dog INHERITS FROM Animal.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "DOG".
       END METHOD SPEAK.
       END FACTORY.
       END CLASS Dog.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal
           CLASS Dog.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F-REF USAGE OBJECT REFERENCE FACTORY OF Animal.
       PROCEDURE DIVISION.
           SET F-REF TO Animal
           INVOKE F-REF "SPEAK"
           SET F-REF TO Dog
           INVOKE F-REF "SPEAK"
           STOP RUN.
       END PROGRAM MAINPROG.
