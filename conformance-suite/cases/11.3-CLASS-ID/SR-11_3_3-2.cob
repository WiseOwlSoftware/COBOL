      *>--- conformance-case
      *> id: SR-11_3_3-2
      *> rules: [SR-11.3.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.3.3 SR2 (CLASS-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. ANIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(10).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE "ANIMAL" TO LS-OUT
           GOBACK.
       END METHOD SPEAK.
       IDENTIFICATION DIVISION.
       METHOD-ID. KIND.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(10).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE "MAMMAL" TO LS-OUT
           GOBACK.
       END METHOD KIND.
       END FACTORY.
       END CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. DOG INHERITS FROM ANIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-OUT PIC X(10).
       PROCEDURE DIVISION RETURNING LS-OUT.
           MOVE "DOG" TO LS-OUT
           GOBACK.
       END METHOD SPEAK.
       END FACTORY.
       END CLASS DOG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL
           CLASS DOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC X(10).
       PROCEDURE DIVISION.
           INVOKE ANIMAL "SPEAK" RETURNING WS-R
           DISPLAY WS-R(1:6)
           INVOKE DOG "SPEAK" RETURNING WS-R
           DISPLAY WS-R(1:3)
           INVOKE DOG "KIND" RETURNING WS-R
           DISPLAY WS-R(1:6)
           STOP RUN.
       END PROGRAM MAINPROG.
