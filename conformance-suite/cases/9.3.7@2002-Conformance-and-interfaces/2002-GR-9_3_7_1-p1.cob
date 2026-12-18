      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1-p1
      *> rules: [2002-GR-9.3.7.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.3.7.1 p1 (Conformance and interfaces). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ANIMAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "GENERIC SOUND".
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. KIND.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL".
       END METHOD KIND.
       END OBJECT.
       END CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. DOG INHERITS FROM ANIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "WOOF".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS DOG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONFTEST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL
           CLASS DOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-REF USAGE OBJECT REFERENCE ANIMAL.
       PROCEDURE DIVISION.
           INVOKE DOG "NEW" RETURNING A-REF
           INVOKE A-REF "SPEAK"
           INVOKE A-REF "KIND"
           STOP RUN.
       END PROGRAM CONFTEST.
