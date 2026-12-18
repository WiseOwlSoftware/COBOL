      *>--- conformance-case
      *> id: 2002-GR-8_4_2_8_3-2
      *> rules: [2002-GR-8.4.2.8.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.8.3 GR2 (SELF and SUPER). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Animal INHERITS FROM Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           INVOKE SELF "KIND"
           GOBACK.
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. KIND.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL"
           GOBACK.
       END METHOD KIND.
       END OBJECT.
       END CLASS Animal.
       IDENTIFICATION DIVISION.
       CLASS-ID. Dog INHERITS FROM Animal.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. KIND OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "DOG"
           GOBACK.
       END METHOD KIND.
       END OBJECT.
       END CLASS Dog.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SELFTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal
           CLASS Dog.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-A USAGE OBJECT REFERENCE.
       01 OBJ-D USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE Animal "NEW" RETURNING OBJ-A
           INVOKE Dog "NEW" RETURNING OBJ-D
           INVOKE OBJ-A "SPEAK"
           INVOKE OBJ-D "SPEAK"
           STOP RUN.
       END PROGRAM SELFTEST.
