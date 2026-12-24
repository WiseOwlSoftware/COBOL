      *>--- conformance-case
      *> id: SR-11_3_3-4
      *> rules: [SR-11.3.3-4, 2014-SR-11.3.2-4, 2002-SR-11.2.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.3.3 SR4 (CLASS-ID paragraph). An output test: the
      *> program must translate and run and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. §2014:11.3.2
      *> SR4 and §2002:11.2.2 SR4 say the same: DOG inherits from ANIMAL,
      *> and ANIMAL from BASE alone, never from DOG. Placed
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
           DISPLAY "ANIMAL SPEAKS"
           GOBACK.
       END METHOD SPEAK.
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
       METHOD-ID. BARK.
       PROCEDURE DIVISION.
           DISPLAY "DOG BARKS"
           GOBACK.
       END METHOD BARK.
       END OBJECT.
       END CLASS DOG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE DOG.
       PROCEDURE DIVISION.
           INVOKE DOG "NEW" RETURNING OBJ
           INVOKE OBJ "SPEAK"
           INVOKE OBJ "BARK"
           STOP RUN.
       END PROGRAM MAINPROG.
