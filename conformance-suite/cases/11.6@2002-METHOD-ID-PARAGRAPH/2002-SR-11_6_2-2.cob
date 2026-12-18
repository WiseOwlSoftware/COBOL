      *>--- conformance-case
      *> id: 2002-SR-11_6_2-2
      *> rules: [2002-SR-11.6.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR2 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. Speaker.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Speak.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TXT PIC X(6).
       PROCEDURE DIVISION RETURNING TXT.
       END METHOD Speak.
       END INTERFACE Speaker.
       IDENTIFICATION DIVISION.
       CLASS-ID. Animal INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE Speaker.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS Speaker.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Speak.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TXT PIC X(6).
       PROCEDURE DIVISION RETURNING TXT.
           MOVE "ANIMAL" TO TXT.
       END METHOD Speak.
       END OBJECT.
       END CLASS Animal.
       IDENTIFICATION DIVISION.
       CLASS-ID. Dog INHERITS Animal.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Speak OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TXT PIC X(6).
       PROCEDURE DIVISION RETURNING TXT.
           MOVE "DOG-OK" TO TXT.
       END METHOD Speak.
       END OBJECT.
       END CLASS Dog.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Animal
           CLASS Dog
           INTERFACE Speaker.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE Speaker.
       01 D USAGE OBJECT REFERENCE Animal.
       01 W PIC X(6).
       PROCEDURE DIVISION.
           INVOKE Animal "New" RETURNING S
           INVOKE S "Speak" RETURNING W
           DISPLAY W
           INVOKE Dog "New" RETURNING D
           INVOKE D "Speak" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM MAINPROG.
