      *>--- conformance-case
      *> id: SR-11_7_3-2
      *> rules: [SR-11.7.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.7.3 SR2 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ANIMAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "GENERIC".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. DOG INHERITS FROM ANIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "WOOF".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS DOG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVRTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL
           CLASS DOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-OBJ USAGE OBJECT REFERENCE ANIMAL.
       01 D-OBJ USAGE OBJECT REFERENCE ANIMAL.
       PROCEDURE DIVISION.
           INVOKE ANIMAL "NEW" RETURNING A-OBJ
           INVOKE DOG "NEW" RETURNING D-OBJ
           INVOKE A-OBJ "SPEAK"
           INVOKE D-OBJ "SPEAK"
           STOP RUN.
       END PROGRAM OVRTEST.
